import '../concepts/architecture.dart';
import '../side_quest.dart';

const blueGreenSchemaBreak = SideQuest(
  id: 'blue-green-schema-break',
  topic: 'ARCHITECTURE',
  minutes: 4,
  title:
      'You flip traffic to the green environment. Immediately, both blue and green start throwing database errors. What did the migration miss?',
  hook:
      'Green has the new code and ran its schema migration cleanly.\n\nThe traffic cutover looked instant and successful.\n\nThen blue; still running the old code, kept warm for instant rollback; started failing every query.',
  question: 'How do you change a schema while old code still runs?',
  options: [
    QuestOption(
      id: 'shared-db-migration',
      label: 'Keep the old schema working until traffic moves.',
      isCorrect: true,
      feedback:
          'Right. Both environments point at the same database, so a non-backward-compatible migration (dropping a column, renaming a table, changing a type) breaks whichever version does not expect the new shape; and if that is blue, your rollback path is now also broken.',
    ),
    QuestOption(
      id: 'lb-mixed-traffic',
      label:
          'The load balancer sent some traffic to blue and some to green at the same time by mistake.',
      feedback:
          'Existing connections and propagation can briefly mix versions during a cutover. That is why compatibility matters, but mixed traffic does not itself explain blue failing immediately after a destructive schema migration.',
    ),
    QuestOption(
      id: 'green-warmup-connections',
      label:
          'Green ran out of database connections because it warmed up too aggressively.',
      feedback:
          'Connection pool exhaustion produces slow queries or timeouts, not both environments failing identically right after a migration; that specific symptom pattern points to a schema mismatch, not a connection limit.',
    ),
  ],
  answer:
      'When both environments share a database, the schema is a contract used by the active release, the rollback release, and often other consumers. A destructive migration can break blue before traffic moves and remove the rollback path. Use expand and contract: introduce a compatible shape first, migrate code and data while both shapes work, then remove the old shape only after every consumer and rollback target has aged out.',
  eli5:
      "Swapping in a stunt double who is fully rehearsed for a new script; but they're standing on a stage that got remodeled specifically for the new scene, so if you have to send the original actor back out for a re-take, the stage no longer matches what they rehearsed for.",
  engineering:
      'First expand with a backward-compatible nullable field or table and avoid a blocking table rewrite. Deploy code that tolerates both schemas, backfill historical rows in bounded batches, and verify counts and semantics. Switch reads and writes only after backfill and compatibility checks pass. Keep the old representation until blue, background jobs, analytics, and every other consumer can no longer need it, then contract in a later migration. Dual-writing is one migration technique, not a universal requirement.',
  architecture: [
    ArchitectureStep(
      'Expand schema',
      'Adds backward-compatible fields or tables before either application version needs them.',
    ),
    ArchitectureStep(
      'Blue and green versions',
      'Both operate safely against the expanded schema during overlap.',
    ),
    ArchitectureStep(
      'Backfill and validate',
      'Migrates historical data and proves it is complete before switching reads.',
    ),
    ArchitectureStep(
      'Contract later',
      'Removes old fields only after consumers and rollback targets have aged out.',
    ),
  ],
  concepts: [blueGreenDeployment, canaryRelease],
  scaleTwist:
      "A downstream analytics pipeline (not blue, not green) was also reading directly from the same table and breaks from the same migration. How does this change how you think about who your 'blue' and 'green' actually need to account for?",
  tradeoff:
      'Additive-only, multi-step schema migrations take longer and require an extra deploy for cleanup, but the alternative; a single destructive migration coupled to the code deploy; removes your instant-rollback safety net at exactly the moment a deploy goes wrong.',
  interviewFollowup:
      'How would you write an automated check in CI that flags a migration as unsafe for blue-green before it ever reaches production?',
  status: VerificationStatus.engineeringInference,
  sources: [
    Source(
      'Martin Fowler, "Parallel Change"',
      'https://martinfowler.com/bliki/ParallelChange.html',
    ),
  ],
);
