import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/content/catalog.dart';
import 'package:sidequest/content/side_quest.dart';

/// Word limits for each authored field.
const _limits = {
  'definition': (5, 45),
  'simple definition': (8, 65),
  'technical definition': (12, 120),
  'title': (8, 35),
  'hook': (8, 100),
  'question': (5, 55),
  'answer': (25, 190),
  'simple version': (10, 75),
  'engineering': (40, 280),
  'trade-off': (18, 120),
  'architecture role': (6, 40),
  'option feedback': (8, 80),
};

void main() {
  test('every concept meets the editorial contract', () {
    final issues = <String>[];
    for (final concept in concepts) {
      _checkWords(issues, concept.id, {
        'definition': concept.definition,
        'simple definition': concept.eli5Definition,
        'technical definition': concept.technicalDefinition,
      });
      _check(issues, concept.id, {
        'needs two reasons it exists': concept.whyItExists.length >= 2,
        'needs two examples': concept.examples.length >= 2,
        'needs guidance on when to avoid it': concept.whenNotToUse.isNotEmpty,
      });
    }
    expect(issues, isEmpty, reason: issues.join('\n'));
  });

  test('every quest meets the editorial contract', () {
    final issues = <String>[];
    for (final quest in quests) {
      _checkWords(issues, quest.id, {
        'title': quest.title,
        'hook': quest.hook,
        'question': quest.question,
        'answer': quest.answer,
        'simple version': quest.eli5,
        'engineering': quest.engineering,
        'trade-off': quest.tradeoff,
      });
      for (final step in quest.architecture) {
        _checkWords(issues, quest.id, {'architecture role': step.role});
      }
      for (final option in quest.options) {
        _checkWords(issues, quest.id, {'option feedback': option.feedback});
      }
      final options = quest.options;
      _check(issues, quest.id, {
        'hook needs a lead line and a story':
            quest.hook.split('\n').where((line) => line.isNotEmpty).length >= 2,
        for (final text in [
          quest.title,
          quest.question,
          quest.scaleTwist,
          quest.interviewFollowup,
        ])
          'must be a question: $text': text.endsWith('?'),
        'needs three or four options':
            options.length == 3 || options.length == 4,
        'needs exactly one correct option':
            options.where((option) => option.isCorrect).length == 1,
        'option IDs must be unique':
            {for (final option in options) option.id}.length == options.length,
        'needs four architecture steps': quest.architecture.length >= 4,
        'needs two to five concepts':
            quest.concepts.length >= 2 && quest.concepts.length <= 5,
        'uses a concept missing from the catalog': quest.concepts.every(
          concepts.contains,
        ),
        'needs a reference tool': quest.referenceTools.isNotEmpty,
        'takes two to ten minutes': quest.minutes >= 2 && quest.minutes <= 10,
        'documented content needs a source':
            quest.status != VerificationStatus.publiclyDocumented ||
            quest.sources.isNotEmpty,
        'sources need an HTTPS address': quest.sources.every(
          (source) => Uri.parse(source.url).isScheme('https'),
        ),
      });
    }
    expect(issues, isEmpty, reason: issues.join('\n'));
  });

  test('every authored quest and concept is in the catalog once', () {
    final questFiles = Directory('lib/content/quests').listSync();
    final authoredConcepts = Directory('lib/content/concepts')
        .listSync()
        .cast<File>()
        .expand(
          (file) => RegExp(
            r"^  id: '",
            multiLine: true,
          ).allMatches(file.readAsStringSync()),
        );

    expect({
      for (final quest in quests) quest.id,
    }, hasLength(questFiles.length));
    expect(quests, hasLength(questFiles.length));
    expect({
      for (final concept in concepts) concept.id,
    }, hasLength(authoredConcepts.length));
    expect(concepts, hasLength(authoredConcepts.length));
  });

  test('IDs stored on phones never disappear', () {
    final current = {
      for (final quest in quests) ...[
        'quest ${quest.id}',
        for (final option in quest.options) 'option ${quest.id}/${option.id}',
      ],
      for (final concept in concepts) 'concept ${concept.id}',
    };

    expect(
      current,
      File('test/fixtures/shipped_ids.txt').readAsLinesSync().toSet(),
    );
  });

  test('only a quarantined quest says what is wrong with it', () {
    for (final quest in quests) {
      expect(quest.problem != null, quest.isQuarantined, reason: quest.id);
    }
  });

  test('the best answer has no usual place in the list', () {
    final places = [0, 0, 0, 0];
    for (final quest in quests) {
      places[quest
          .optionsInOrder(0)
          .indexWhere((option) => option.isCorrect)]++;
    }

    expect(places.every((count) => count <= quests.length / 2), isTrue);
  });

  test('audited explanations keep their corrected guarantees', () {
    expect(
      questsById['webhook-exactly-once-illusion']!.answer,
      contains('transactional boundary'),
    );
    expect(
      questsById['chat-read-receipts-at-scale']!.tradeoff,
      contains('exact seen-by list'),
    );
    expect(
      questsById['surge-pricing-live-calculation']!.status,
      VerificationStatus.engineeringInference,
    );
  });
}

void _check(List<String> issues, String id, Map<String, bool> rules) {
  for (final MapEntry(key: rule, value: isMet) in rules.entries) {
    if (!isMet) issues.add('$id: $rule');
  }
}

void _checkWords(List<String> issues, String id, Map<String, String> fields) {
  for (final MapEntry(key: field, value: text) in fields.entries) {
    final words = text.trim().split(RegExp(r'\s+')).length;
    final (min, max) = _limits[field]!;
    if (words < min || words > max) {
      issues.add('$id: $field has $words words, expected $min to $max');
    }
  }
}
