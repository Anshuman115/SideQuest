import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/models.dart';
import '../concept_cautions.dart';
import 'database.dart';

List<String> decodeStringList(String json) =>
    (jsonDecode(json) as List).cast<String>();

String encodeStringList(List<String> values) => jsonEncode(values);

Concept conceptFromRow(ConceptRow row) => Concept(
  id: row.id,
  slug: row.slug,
  name: row.name,
  category: ConceptCategory.fromDb(row.category),
  definition: row.shortDefinition,
  eli5Definition: row.eli5Definition,
  technicalDefinition: row.technicalDefinition,
  whyItExists: decodeStringList(row.whyItExists),
  examples: decodeStringList(row.examples),
  whenNotToUse: row.whenNotToUse,
  color: row.color,
);

ConceptsCompanion conceptToCompanion(Concept concept) =>
    ConceptsCompanion.insert(
      id: concept.id,
      slug: concept.slug,
      name: concept.name,
      category: concept.category.dbValue,
      shortDefinition: concept.definition,
      eli5Definition: concept.eli5Definition,
      technicalDefinition: concept.technicalDefinition,
      whyItExists: Value(encodeStringList(concept.whyItExists)),
      examples: Value(encodeStringList(concept.examples)),
      whenNotToUse: Value(concept.whenNotToUse ?? conceptCautions[concept.id]),
      color: concept.color,
    );

SideQuest sideQuestFromRow(
  SidequestRow row,
  List<QuestOption> options,
  List<String> conceptIds,
) => SideQuest(
  id: row.id,
  slug: row.slug,
  eyebrow: row.eyebrow,
  title: row.title,
  hook: row.hook,
  question: row.question,
  estimate: '${(row.estimatedSeconds / 60).round()} min',
  estimatedSeconds: row.estimatedSeconds,
  difficulty: row.difficulty,
  options: options,
  answer: row.answerExplanation,
  eli5: row.eli5,
  engineering: row.engineeringExplanation,
  concepts: conceptIds,
  scaleTwist: row.scaleTwist,
  tradeoff: row.tradeoffs,
  status: VerificationStatus.fromDb(row.verificationStatus),
  sources: decodeStringList(row.sources),
  interviewFollowup: row.interviewFollowup,
);

SidequestsCompanion sideQuestToCompanion(SideQuest quest) =>
    SidequestsCompanion.insert(
      id: quest.id,
      slug: quest.slug,
      title: quest.title,
      hook: quest.hook,
      question: quest.question,
      answerExplanation: quest.answer,
      eli5: quest.eli5,
      engineeringExplanation: quest.engineering,
      difficulty: Value(quest.difficulty),
      estimatedSeconds: Value(quest.estimatedSeconds),
      scaleTwist: quest.scaleTwist,
      tradeoffs: quest.tradeoff,
      interviewFollowup: Value(quest.interviewFollowup),
      verificationStatus: quest.status.dbValue,
      sources: Value(encodeStringList(quest.sources)),
      eyebrow: quest.eyebrow,
    );

QuestOption questOptionFromRow(SidequestOptionRow row) => QuestOption(
  row.label,
  row.isCorrect,
  row.explanation,
  id: row.id,
  position: row.position,
);
