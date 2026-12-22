import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/catalog.dart';
import '../content/quest.dart';
import '../progress/progress_repository.dart';
import '../storage/database.dart';

/// The steps of a quest, in order. A review stops at [why].
enum Stage { decide, result, best, why, twist, twistResult }

/// An honest answer. It counts the same as a wrong one.
const dontKnow = Choice(
  'dont-know',
  "I don't know",
  verdict: Verdict.breaks,
  result: 'Not sure yet.',
  because: 'That is a fair answer. See what works, and it will come back soon.',
);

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

  @override
  Future<QuestFlow> build(String sceneId) async {
    // Only the record when the quest opens matters. Its own answer must not
    // start it again.
    await ref.read(answersProvider.future);
    final place = await ref.read(databaseProvider).setting(_placeKey);
    if (_restore(place) case final flow?) return flow;

    final record = ref.read(learningRecordProvider).requireValue;
    final last = record.latest(sceneId);
    final answeredToday = last?.day == record.today;
    if (last == null ||
        (!answeredToday && record.isDue(_lesson.quest.concept))) {
      return const QuestFlow();
    }
    final answer = _choiceIn(_lesson.scene, last.choiceId);
    return answer == null
        ? const QuestFlow(hasChanged: true)
        : QuestFlow(stage: Stage.result, answer: answer);
  }

  void select(Choice choice) =>
      _show(state.requireValue.copyWith(selected: () => choice));

  /// Answers with the marked choice, or with [choice].
  Future<void> answer([Choice? choice]) async {
    final flow = state.requireValue;
    final answer = choice ?? flow.selected!;
    if (flow.stage == Stage.twist) {
      return _show(
        flow.copyWith(
          stage: Stage.twistResult,
          twistAnswer: answer,
          selected: () => null,
        ),
      );
    }
    await _show(
      flow.copyWith(stage: Stage.result, answer: answer, selected: () => null),
    );
    await save();
  }

  /// Adds the answer to the log. Called again when it failed.
  Future<void> save() async {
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
  }

  Future<void> goTo(Stage stage) =>
      _show(state.requireValue.copyWith(stage: stage, selected: () => null));

  Future<void> restart() => _show(const QuestFlow());

  /// The quest is over, so opening it again starts from its record.
  Future<void> finish() =>
      ref.read(databaseProvider).saveSetting(_placeKey, null);

  Future<void> _show(QuestFlow flow) {
    state = AsyncData(flow);
    return ref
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
  }

  /// Null when nothing was saved, or when the quest has changed since.
  QuestFlow? _restore(String? place) {
    if (place == null) return null;
    final [stageName, answerId, twistId, selectedId] = place.split('|');
    final stage = Stage.values.byName(stageName);
    final scene = _lesson.scene;
    final twist = _lesson.quest.twist;
    final flow = QuestFlow(
      stage: stage,
      answer: _choiceIn(scene, answerId),
      twistAnswer: _choiceIn(twist, twistId),
      selected: _choiceIn(stage == Stage.twist ? twist : scene, selectedId),
    );
    final isComplete = switch (stage) {
      Stage.decide => flow.selected != null,
      Stage.twistResult => flow.answer != null && flow.twistAnswer != null,
      _ => flow.answer != null,
    };
    return isComplete ? flow : null;
  }

  static Choice? _choiceIn(Scene scene, String id) =>
      id == dontKnow.id ? dontKnow : scene.choice(id);
}
