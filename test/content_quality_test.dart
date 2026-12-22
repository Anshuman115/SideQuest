import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/data/concept_cautions.dart';
import 'package:sidequest/data/hld_tool_catalog.dart';
import 'package:sidequest/data/quest_editorial.dart';
import 'package:sidequest/data/seed_data.dart';
import 'package:sidequest/data/source_catalog.dart';
import 'package:sidequest/domain/models.dart';
import 'package:sidequest/features/quest/quest_architecture_catalog.dart';

void main() {
  test('curated learning content meets the editorial quality contract', () {
    final issues = <String>[];
    final conceptIds = concepts.map((concept) => concept.id).toSet();
    final questIds = quests.map((quest) => quest.id).toSet();

    expect(
      questStory(
        quests.firstWhere(
          (quest) => quest.id == 'webhook-exactly-once-illusion',
        ),
      ),
      contains('The provider says exactly once.'),
    );

    if (quests.length < 58 || concepts.length < 102) {
      issues.add('the reviewed content library was unexpectedly reduced');
    }

    _requireUnique(issues, 'concept id', concepts.map((value) => value.id));
    _requireUnique(issues, 'concept slug', concepts.map((value) => value.slug));
    _requireUnique(issues, 'quest id', quests.map((value) => value.id));
    _requireUnique(issues, 'quest slug', quests.map((value) => value.slug));

    final missingArchitectures = questIds.difference(
      questArchitectures.keys.toSet(),
    );
    final orphanArchitectures = questArchitectures.keys.toSet().difference(
      questIds,
    );
    if (missingArchitectures.isNotEmpty) {
      issues.add(
        'quests missing architecture: ${missingArchitectures.join(', ')}',
      );
    }
    if (orphanArchitectures.isNotEmpty) {
      issues.add(
        'architecture without quest: ${orphanArchitectures.join(', ')}',
      );
    }
    for (final entry in questArchitectures.entries) {
      if (entry.value.length < 4) {
        issues.add(
          '${entry.key}: architecture needs at least four clear steps',
        );
      }
      for (final step in entry.value) {
        _requireWords(issues, entry.key, 'architecture role', step.role, 6, 40);
      }
    }

    for (final concept in concepts) {
      _requirePlainPunctuation(issues, concept.id, [
        concept.definition,
        concept.eli5Definition,
        concept.technicalDefinition,
        ...concept.whyItExists,
        ...concept.examples,
        concept.whenNotToUse ?? '',
      ]);
      _requireWords(
        issues,
        concept.id,
        'definition',
        concept.definition,
        5,
        45,
      );
      _requireWords(
        issues,
        concept.id,
        'ELI5 definition',
        concept.eli5Definition,
        8,
        65,
      );
      _requireWords(
        issues,
        concept.id,
        'technical definition',
        concept.technicalDefinition,
        12,
        120,
      );
      if (concept.whyItExists.length < 2) {
        issues.add('${concept.id}: needs at least two reasons it exists');
      }
      if (concept.examples.length < 2) {
        issues.add('${concept.id}: needs at least two examples');
      }
      if ((concept.whenNotToUse ?? conceptCautions[concept.id])
              ?.trim()
              .isEmpty ??
          true) {
        issues.add('${concept.id}: missing when-not-to-use guidance');
      }
    }

    for (final quest in quests) {
      final story = questStory(quest);
      _requirePlainPunctuation(issues, quest.id, [
        quest.title,
        quest.hook,
        quest.question,
        quest.answer,
        quest.eli5,
        quest.engineering,
        quest.scaleTwist,
        quest.tradeoff,
        quest.interviewFollowup ?? '',
        ...quest.options.map((option) => option.label),
        ...quest.options.map((option) => option.feedback),
        story,
      ]);
      _requireWords(issues, quest.id, 'title', quest.title, 8, 35);
      _requireWords(issues, quest.id, 'hook', quest.hook, 8, 70);
      _requireWords(issues, quest.id, 'scenario story', story, 8, 100);
      if (story
              .split(RegExp(r'\n+'))
              .where((line) => line.trim().isNotEmpty)
              .length <
          2) {
        issues.add('${quest.id}: scenario story needs at least two beats');
      }
      _requireWords(issues, quest.id, 'question', quest.question, 8, 55);
      _requireWords(issues, quest.id, 'reveal', quest.answer, 25, 190);
      _requireWords(issues, quest.id, 'ELI5', quest.eli5, 10, 75);
      _requireWords(
        issues,
        quest.id,
        'engineering explanation',
        quest.engineering,
        40,
        280,
      );
      _requireWords(issues, quest.id, 'trade-off', quest.tradeoff, 18, 120);
      if (hldToolsFor(quest.concepts).isEmpty) {
        issues.add('${quest.id}: needs at least one concrete reference tool');
      }

      if (!quest.question.trim().endsWith('?')) {
        issues.add('${quest.id}: main question must end with a question mark');
      }
      if (!quest.title.trim().endsWith('?')) {
        issues.add('${quest.id}: title must create an interview question');
      }
      if (!quest.scaleTwist.trim().endsWith('?')) {
        issues.add('${quest.id}: scale twist must ask a question');
      }
      if (!(quest.interviewFollowup?.trim().endsWith('?') ?? false)) {
        issues.add('${quest.id}: interview follow-up must ask a question');
      }
      if (quest.options.length < 3 || quest.options.length > 4) {
        issues.add('${quest.id}: needs three or four answer options');
      }
      if (quest.options.where((option) => option.isCorrect).length != 1) {
        issues.add('${quest.id}: must have exactly one correct answer');
      }
      _requireUnique(
        issues,
        '${quest.id} option id',
        quest.options.map((option) => option.id ?? ''),
      );
      for (final option in quest.options) {
        _requireWords(
          issues,
          quest.id,
          'option feedback',
          option.feedback,
          8,
          80,
        );
      }
      if (quest.difficulty < 1 || quest.difficulty > 5) {
        issues.add('${quest.id}: difficulty must be between one and five');
      }
      if (quest.estimatedSeconds < 120 || quest.estimatedSeconds > 600) {
        issues.add('${quest.id}: estimate must stay within two to ten minutes');
      }
      if (quest.concepts.length < 2 || quest.concepts.length > 5) {
        issues.add('${quest.id}: link two to five focused concepts');
      }
      final unknownConcepts = quest.concepts.toSet().difference(conceptIds);
      if (unknownConcepts.isNotEmpty) {
        issues.add(
          '${quest.id}: unknown concepts ${unknownConcepts.join(', ')}',
        );
      }
      if (quest.status == VerificationStatus.publiclyDocumented &&
          quest.sources.isEmpty) {
        issues.add('${quest.id}: documented content needs a primary source');
      }
      for (final source in quest.sources) {
        final url = sourceUrls[source];
        if (url == null || !Uri.parse(url).isScheme('https')) {
          issues.add('${quest.id}: source has no valid HTTPS URL: $source');
        }
      }
    }

    expect(issues, isEmpty, reason: issues.join('\n'));
  });
}

void _requirePlainPunctuation(
  List<String> issues,
  String id,
  Iterable<String> values,
) {
  if (values.any(
    (value) => value.contains('\u2014') || value.contains('\u2013'),
  )) {
    issues.add('$id: content contains an em dash or en dash');
  }
}

void _requireUnique(
  List<String> issues,
  String label,
  Iterable<String> values,
) {
  final seen = <String>{};
  for (final value in values) {
    if (value.trim().isEmpty) {
      issues.add('$label: value cannot be empty');
    } else if (!seen.add(value)) {
      issues.add('$label: duplicate value $value');
    }
  }
}

void _requireWords(
  List<String> issues,
  String id,
  String field,
  String value,
  int minimum,
  int maximum,
) {
  final count = value
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .length;
  if (count < minimum || count > maximum) {
    issues.add('$id: $field has $count words, expected $minimum to $maximum');
  }
}
