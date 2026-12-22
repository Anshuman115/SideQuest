# Architecture

## Product loop

Curated SideQuest content maps to reusable Concepts. User interactions update `UserConceptState`; the recommendation service scores unseen, weak, and due-for-review quests.

```
SideQuest -> SideQuestConcept -> Concept graph -> UserConceptState -> Recommendation service -> Feed
```

## Flutter client

SideQuest is entirely on-device: no backend, no account. Riverpod holds app state; Drift (SQLite) is the only persistence layer, for both curated content and user progress. Production boundaries are separated into `data`, `domain`, and `features`.

Curated content (`lib/data/seed_data.dart`) is upserted into the local Drift database on launch (`ContentRepository.seedIfEmpty`). Shipping a new app build can therefore correct content while preserving local user progress. There is no remote content source.

The only network calls are optional AI requests sent directly to Gemini or Groq using personal keys supplied in AI Settings. `AiMentorService` routes shared mentor and interview-review prompts plus the selected model through provider adapters in `lib/services/ai_provider_client.dart`. `AiSettingsStore` persists the active provider, each provider's model choice, and both keys in platform secure storage. The app publishes the complete configuration to Riverpod only after the save succeeds. Keys never touch a SideQuest-operated server.

Interview reviews use a strict JSON schema and are validated again locally before persistence. `interview_reviews` stores provider, model, rating, strengths, gaps, incorrect assumptions, and the follow-up question. Overwriting an answer deletes its old review so stale feedback is never displayed.

The Drift schema is in `lib/data/local/tables.dart`.

## Core relational model

- `Concept(id, slug, name, category, definitions, why_it_exists, examples, when_not_to_use)`
- `SideQuest(id, slug, hook, question, answer, provenance, estimated_seconds)`
- `SideQuestConcept(sidequest_id, concept_id)`
- `ConceptRelationship(concept_id, related_concept_id, relationship_type)`
- `UserConceptState(concept_id, exposure_count, correct_answers, mastery_score, next_review_at)`
- `UserSideQuestInteraction(sidequest_id, selected_option_id, completed_at)`
- `Bookmark(sidequest_id, created_at)`

Single local user per install, so state/interaction/bookmark tables key off content id alone (no `user_id`).

## Recommendation score

`novelty + weakConceptWeight + spacedRepetitionWeight + interestWeight + prerequisiteReadiness - recentlySeenPenalty`

This is deterministic and explainable. It can later be replaced without changing the feed contract.

The implementation is in `lib/domain/recommendation_engine.dart` and is covered by a regression test. It ranks concepts that are new, weak, or due for review, while penalising material encountered very recently.

Opened SideQuests are persisted in `user_sidequest_interactions` along with `last_opened_at`, `reopen_count`, answer selection, and completion time. A completed quest is eligible for Discover again only if an associated `next_review_at` is due. The History screen remains the permanent, sorted record of all opened quests.

`daily_recommendations` persists the ranked three-quest plan for a calendar day, preventing the daily experience from shuffling between launches. `interview_sessions`, `interview_messages`, and `interview_reviews` hold the local Interview Brain process. `mentor_messages` stores per-SideQuest AI conversations; the client refuses more than five mentor requests inside one minute.
