import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/catalog.dart';
import '../content/quest.dart';
import '../progress/progress_repository.dart';
import '../storage/database.dart';

/// The steps of a quest, in order, the same for every answer. A review stops at
/// [why]. The names are stored on the device.
enum Stage { decide, result, why, twist, twistResult }

/// An honest answer. It counts the same as a wrong one.
const dontKnow = Choice(
  'dont-know',
  "I don't know",
  verdict: Verdict.breaks,
  result: 'Not sure yet.',
  because: 'That is a fair answer. What works is below, and it will come back.',
);

/// The answer stored as [id], or null when [scene] no longer has it.
Choice? answerIn(Scene scene, String id) =>
    id == dontKnow.id ? dontKnow : scene.choice(id);

class QuestFlow {
  const QuestFlow({
    this.stage = Stage.decide,
    this.selected,
    this.answer,
    this.twistAnswer,
    this.hasChanged = false,
    this.isUnsaved = false,
  });

  final Stage stage;

  /// Marked, but not answered yet.
  final Choice? selected;
  final Choice? answer;
  final Choice? twistAnswer;

  /// The choice someone made last time is no longer part of the quest.
  final bool hasChanged;

  /// Saving the last answer failed.
  final bool isUnsaved;

  /// Every step up to the next question without an answer.
  bool canOpen(Stage stage) => switch (stage) {
    Stage.decide => true,
    Stage.result || Stage.why || Stage.twist => answer != null,
    Stage.twistResult => twistAnswer != null,
  };

  QuestFlow copyWith({
    Stage? stage,
    Choice? Function()? selected,
    Choice? answer,
    Choice? twistAnswer,
    bool? isUnsaved,
  }) => QuestFlow(
    stage: stage ?? this.stage,
    selected: selected == null ? this.selected : selected(),
    answer: answer ?? this.answer,
    twistAnswer: twistAnswer ?? this.twistAnswer,
    hasChanged: hasChanged,
    isUnsaved: isUnsaved ?? this.isUnsaved,
  );
}

/// Keyed by scene ID, so an open quest is the same one on every screen.
final questFlowProvider = AsyncNotifierProvider.autoDispose
    .family<QuestFlowNotifier, QuestFlow, String>(QuestFlowNotifier.new);

class QuestFlowNotifier
    extends AutoDisposeFamilyAsyncNotifier<QuestFlow, String> {
  late final Lesson _lesson = lessons[arg]!;
  String get _placeKey => 'place/$arg';
  KeepAliveLink? _unsaved;

  @override
  Future<QuestFlow> build(String sceneId) async {
    // Only the record when the quest opens matters. Its own answer must not
    // start it again.
    await ref.read(answersProvider.future);
    final place = _restore(await ref.read(databaseProvider).setting(_placeKey));
    final record = ref.read(learningRecordProvider).requireValue;
    final asksAgain = record.asksAgain(_lesson);
    if (place != null && (place.answer == null || !asksAgain)) {
      return place;
    }
    final last = record.latest(sceneId);
    if (last == null || asksAgain) return const QuestFlow();
    final answer = answerIn(_lesson.scene, last.choiceId);
    return answer == null
        ? const QuestFlow(hasChanged: true)
        : QuestFlow(stage: Stage.result, answer: answer);
  }

  void select(Choice choice) =>
      _show(state.requireValue.copyWith(selected: () => choice));

  /// Answers with the marked choice, or with [choice].
  Future<void> answer([Choice? choice]) async {
    final flow = state.requireValue;
    final answer = choice ?? flow.selected;
    // The button can be pressed again before the next page is drawn.
    final isAsking = switch (flow.stage) {
      Stage.decide => flow.answer == null,
      Stage.twist => flow.twistAnswer == null,
      _ => false,
    };
    if (answer == null || !isAsking) return;
    if (flow.stage == Stage.twist) {
      return _show(
        flow.copyWith(
          stage: Stage.twistResult,
          twistAnswer: answer,
          selected: () => null,
        ),
      );
    }
    final answered = flow.copyWith(
      stage: Stage.result,
      answer: answer,
      selected: () => null,
    );
    state = AsyncData(answered);
    await save();
    await _keepPlace(state.requireValue);
  }

  /// Adds the answer to the log. Called again when it failed. Until it works,
  /// the quest stays in memory even when nobody looks at it.
  Future<void> save() async {
    _unsaved ??= ref.keepAlive();
    final answer = state.requireValue.answer!;
    var isUnsaved = false;
    try {
      await ref
          .read(progressRepositoryProvider)
          .add(arg, answer, ref.read(todayProvider));
    } on Exception {
      isUnsaved = true;
    }
    state = AsyncData(state.requireValue.copyWith(isUnsaved: isUnsaved));
    if (isUnsaved) return;
    _unsaved?.close();
    _unsaved = null;
  }

  Future<void> goTo(Stage stage) =>
      _show(state.requireValue.copyWith(stage: stage));

  Future<void> restart() => _show(const QuestFlow());

  /// The quest is over, so opening it again starts from its record.
  Future<void> finish() =>
      ref.read(databaseProvider).saveSetting(_placeKey, null);

  Future<void> _show(QuestFlow flow) {
    state = AsyncData(flow);
    return _keepPlace(flow);
  }

  Future<void> _keepPlace(QuestFlow flow) => ref
      .read(databaseProvider)
      .saveSetting(
        _placeKey,
        [
          flow.stage.name,
          flow.answer?.id ?? '',
          flow.twistAnswer?.id ?? '',
          flow.selected?.id ?? '',
        ].join('|'),
      );

  /// Null when nothing was saved, or when the quest has changed since.
  QuestFlow? _restore(String? place) {
    if (place == null) return null;
    final [stageName, answerId, twistId, selectedId] = place.split('|');
    // Up to version 2.2.2 the best answer had a step of its own.
    final stage = stageName == 'best'
        ? Stage.result
        : Stage.values.byName(stageName);
    final scene = _lesson.scene;
    final twist = _lesson.quest.twist;
    final answer = answerIn(scene, answerId);
    final flow = QuestFlow(
      stage: stage,
      answer: answer,
      twistAnswer: answerIn(twist, twistId),
      // Once the first question has an answer, only the second can be marked.
      selected: answerIn(answer == null ? scene : twist, selectedId),
    );
    final isComplete = switch (stage) {
      Stage.decide => flow.answer != null || flow.selected != null,
      Stage.twistResult => flow.answer != null && flow.twistAnswer != null,
      _ => flow.answer != null,
    };
    return isComplete ? flow : null;
  }
}
