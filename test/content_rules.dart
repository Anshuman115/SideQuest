import 'package:sidequest/content/picture.dart';
import 'package:sidequest/content/quest.dart';

/// The most words each part may have, so a quest stays a two-minute read.
const _wordLimits = {
  'title': 6,
  'story': 50,
  'fact': 20,
  'question': 14,
  'choice': 20,
  'result': 10,
  'because': 40,
  'onlyIf': 14,
  'caption': 12,
  'takeaway': 22,
  'limit': 35,
  'alternative': 35,
  'why question': 12,
  'why answer': 60,
};

/// Everything read before the first decision.
const _beforeDeciding = 160;

final _hype = RegExp(
  r'\b(best practices?|robust|seamless(ly)?|simply|just use|obviously|utili[sz]e|crucial|delve|ensure[sd]?)\b',
  caseSensitive: false,
);

/// What is wrong with [quest], in words its author can act on.
List<String> problemsWith(Quest quest) {
  final problems = <String>[];
  void check(bool isMet, String problem) {
    if (!isMet) problems.add('${quest.id}: $problem');
  }

  void text(String part, String value) {
    final limit = _wordLimits[part]!;
    final words = _words(value);
    check(value.trim() == value && value.isNotEmpty, '$part has loose spaces');
    check(words <= limit, '$part has $words words, limit $limit: "$value"');
    check(!value.contains(';'), '$part has a semicolon: "$value"');
    check(
      !value.contains(RegExp('[\u2013\u2014]')),
      '$part has a dash character: "$value"',
    );
    final hype = _hype.firstMatch(value)?.group(0);
    check(hype == null, '$part says "$hype": "$value"');
  }

  void sentence(String part, String value) {
    text(part, value);
    check(
      value.endsWith('.') || value.endsWith('?') || value.endsWith('."'),
      '$part does not end like a sentence: "$value"',
    );
  }

  void picture(Picture picture) {
    text('caption', picture.caption);
    for (final problem in _pictureProblems(picture)) {
      check(false, 'picture "${picture.caption}": $problem');
    }
  }

  void scene(Scene scene, {required bool namesConcept}) {
    void inScene(bool isMet, String problem) =>
        check(isMet, '${scene.id}: $problem');
    sentence('story', scene.story);
    for (final fact in scene.facts) {
      sentence('fact', fact);
    }
    sentence('question', scene.question);
    inScene(scene.question.endsWith('?'), 'question needs a question mark');
    inScene(scene.facts.length <= 4, 'more than four facts');
    inScene(
      scene.choices.length >= 2 && scene.choices.length <= 4,
      'needs two to four choices',
    );
    inScene(
      scene.choices.where((c) => c.verdict == Verdict.fits).length == 1,
      'needs exactly one best fit',
    );
    inScene(
      {for (final choice in scene.choices) choice.id}.length ==
          scene.choices.length,
      'choice IDs repeat',
    );
    final wrong = scene.choices
        .where((choice) => choice.verdict != Verdict.fits)
        .map((choice) => _words(choice.text));
    if (wrong.isNotEmpty) {
      final longest = wrong.reduce((a, b) => a > b ? a : b);
      final best = _words(scene.best.text);
      inScene(
        best <= longest * 1.3 + 1,
        'best fit has $best words and the longest other choice $longest',
      );
    }
    if (!namesConcept) {
      final before = [
        scene.story,
        ...scene.facts,
        scene.question,
        for (final choice in scene.choices) choice.text,
      ].join(' ').toLowerCase();
      inScene(
        !before.contains(quest.concept.name.toLowerCase()),
        'names "${quest.concept.name}" before the answer',
      );
    }
    for (final choice in scene.choices) {
      sentence('choice', choice.text);
      sentence('result', choice.result);
      sentence('because', choice.because);
      if (choice.onlyIf case final onlyIf?) {
        text('onlyIf', onlyIf);
        inScene(
          !onlyIf.endsWith('.') && !onlyIf.toLowerCase().startsWith('if '),
          'onlyIf reads after "Happens if", so no "if" and no full stop: "$onlyIf"',
        );
      }
      if (choice.picture case final value?) picture(value);
    }
  }

  text('title', quest.title);
  check(!quest.title.endsWith('.'), 'title ends with a full stop');
  check(quest.level >= 1 && quest.level <= 3, 'level must be 1, 2 or 3');
  check(quest.related.length <= 3, 'more than three related concepts');
  check(!quest.related.contains(quest.concept), 'concept is also related');
  scene(quest.scene, namesConcept: false);
  final before = [
    quest.scene.story,
    ...quest.scene.facts,
    quest.scene.question,
    for (final choice in quest.scene.choices) choice.text,
  ].fold(0, (sum, part) => sum + _words(part));
  check(
    before <= _beforeDeciding,
    '$before words before the decision, limit $_beforeDeciding',
  );
  check(quest.scene.best.picture != null, 'the best fit needs a picture');
  check(
    quest.scene.choices.where((choice) => choice.picture != null).length >= 2,
    'at least one other choice needs a picture',
  );
  sentence('takeaway', quest.takeaway);
  sentence('limit', quest.limit);
  sentence('alternative', quest.alternative);
  check(
    quest.why.length >= 2 && quest.why.length <= 4,
    'needs two to four explanations',
  );
  for (final Explanation(:question, :answer) in quest.why) {
    sentence('why question', question);
    sentence('why answer', answer);
  }
  scene(quest.twist, namesConcept: true);
  check(quest.reviews.length == 2, 'needs two review stories');
  for (final review in quest.reviews) {
    scene(review, namesConcept: false);
  }
  for (final source in quest.sources) {
    check(
      Uri.parse(source.url).isScheme('https'),
      'source needs https: ${source.url}',
    );
  }
  return problems;
}

/// Limits that keep every drawing readable on a screen 320 wide.
List<String> _pictureProblems(Picture picture) => switch (picture) {
  Messages(:final actors, :final signals) => [
    if (actors.length < 2 || actors.length > 4) 'needs two to four actors',
    for (final actor in actors)
      if (actor.length > (actors.length == 4 ? 9 : 12)) 'long actor "$actor"',
    if (signals.length > 9) 'more than nine signals',
    for (final signal in signals) ...[
      if (signal.text.length > (actors.length == 2 ? 32 : 26))
        'long signal "${signal.text}"',
      if (signal.from >= actors.length || signal.to >= actors.length)
        'signal to an unknown actor "${signal.text}"',
    ],
  ],
  Slots(:final rows) => [
    if (rows.isEmpty || rows.length > 3) 'needs one to three rows',
    for (final row in rows) ...[
      if (row.of > 24) 'more than 24 places in "${row.label}"',
      if (row.used > row.of) 'more used than there are in "${row.label}"',
      if (row.label.length > 28) 'long label "${row.label}"',
    ],
  ],
  Bars(:final bars, :final limit) => [
    if (bars.isEmpty || bars.length > 7) 'needs one to seven bars',
    for (final bar in bars) ...[
      if (bar.end < bar.start) 'bar "${bar.label}" ends before it starts',
      if (bar.label.length > 28) 'long label "${bar.label}"',
    ],
    if (limit != null && limit.label.length > 28) 'long label "${limit.label}"',
  ],
  Holders(:final holders) => [
    if (holders.isEmpty || holders.length > 4) 'needs one to four holders',
    for (final holder in holders) ...[
      if (holder.name.length > 20) 'long name "${holder.name}"',
      if (holder.holds.isEmpty || holder.holds.length > 3)
        '"${holder.name}" needs one to three lines',
      for (final line in holder.holds)
        if (line.length > 40) 'long line "$line"',
    ],
  ],
};

int _words(String text) => text.trim().split(RegExp(r'\s+')).length;
