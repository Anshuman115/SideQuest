import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/content/catalog.dart';
import 'package:sidequest/practice/brief.dart';
import 'package:sidequest/practice/briefs.dart';

import 'content_rules.dart';

void main() {
  test('every quest follows the writing rules', () {
    final problems = [for (final quest in quests) ...problemsWith(quest)];
    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('every quest file is in the catalog once', () {
    final files = Directory('lib/content/quests').listSync();
    expect(quests.toSet(), hasLength(files.length));
    expect(quests, hasLength(files.length));
  });

  test('scene IDs are stored on phones, so none repeats', () {
    final ids = [
      for (final quest in quests) ...[
        quest.id,
        quest.twist.id,
        for (final review in quest.reviews) review.id,
      ],
    ];
    expect(ids.toSet(), hasLength(ids.length));
  });

  test('quest IDs from earlier versions never disappear', () {
    expect({
      for (final quest in quests) quest.id,
    }, containsAll(File('test/fixtures/shipped_ids.txt').readAsLinesSync()));
  });

  test('every concept can be reached from a quest', () {
    final written = Directory('lib/content/concepts')
        .listSync()
        .cast<File>()
        .expand(
          (file) => RegExp(
            r"^  id: '([^']+)'",
            multiLine: true,
          ).allMatches(file.readAsStringSync()).map((match) => match[1]!),
        );
    expect({
      for (final quest in quests)
        for (final concept in [quest.concept, ...quest.related]) concept.id,
    }, written.toSet());
  });

  test('every quest teaches its own concept', () {
    expect({
      for (final quest in quests) quest.concept,
    }, hasLength(quests.length));
  });

  test('the best answer has no usual place in the list', () {
    final places = [0, 0, 0, 0];
    for (final quest in quests) {
      places[quest.scene.inOrder(0).indexOf(quest.scene.best)]++;
    }
    expect(places.every((count) => count <= quests.length / 2), isTrue);
  });

  test('every design brief has all its parts', () {
    for (final brief in briefs) {
      expect(brief.tasks.keys, Part.values, reason: brief.id);
      for (final task in brief.tasks.values) {
        expect(task.points.length, inInclusiveRange(3, 4), reason: brief.id);
      }
    }
  });
}
