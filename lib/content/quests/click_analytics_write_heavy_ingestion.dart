import '../concepts/architecture.dart';
import '../concepts/databases.dart';
import '../concepts/messaging.dart';
import '../concepts/scalability.dart';
import '../side_quest.dart';

const clickAnalyticsWriteHeavyIngestion = SideQuest(
  id: 'click-analytics-write-heavy-ingestion',
  topic: 'DATABASES',
  minutes: 4,
  title: 'A million clicks a second. Which counter do you refuse to update?',
  hook:
      'A million clicks arrive every second.\n\nThe database has plenty of total capacity.\n\nOne viral link still turns a single counter row into a hot key.\n\nWhich write do you refuse to perform directly?',
  question:
      'How do you design a click-analytics ingestion pipeline that can absorb a massive, bursty write rate without a hot row or table becoming the bottleneck?',
  options: [
    QuestOption(
      id: 'direct-counter-increment',
      label:
          'Increment a single counter row per link directly in the primary database on every click.',
      feedback:
          'A single row can only be updated so many times per second before row-level contention itself becomes the bottleneck, regardless of how much overall database capacity exists.',
    ),
    QuestOption(
      id: 'append-log-async-aggregate',
      label:
          'Append immutable click events to a partitioned log, salt exceptionally hot link keys or pre-aggregate locally, then merge partial counts in a second stage.',
      isCorrect: true,
      feedback:
          'Correct. The log decouples ingestion, while salting or local partial aggregation prevents one viral link from concentrating all work on one partition.',
    ),
    QuestOption(
      id: 'buffer-until-page-exit',
      label:
          'Buffer clicks in the browser and only send a batch once the user leaves the page.',
      feedback:
          'Client batching can reduce network overhead, but waiting only for page exit loses events when a tab crashes or never closes cleanly. It is a complementary optimization, not the ingestion durability design.',
    ),
  ],
  answer:
      'Append each click to a durable log and aggregate asynchronously. Hashing only by link ID spreads different links but sends every click for one viral link to one partition. For exceptional hot keys, use link ID plus a bounded shard suffix or producer-local partial counts, aggregate each shard independently, then merge partial counts by link and time window into the serving store.',
  eli5:
      'A tollbooth that just scans your pass and waves you through instantly, tallying the exact toll amount later overnight in a batch; nobody stands at the gate doing arithmetic on every single car.',
  engineering:
      'Choose event IDs, event-time windows, late-event watermarks, and bot filtering explicitly. A first aggregation stage maintains partial counts per (link, shard, window); a second combines the mergeable partials into one link total. Kafka offsets alone do not make an external serving-store update exactly-once. Use checkpointed or transactional stream state, or publish a versioned absolute total whose upsert is idempotent. For unique clickers, HyperLogLog sketches can be merged across shards when bounded error is acceptable.',
  architecture: [
    ArchitectureStep(
      'Click collector',
      'Accepts compact, validated events under a strict latency budget.',
    ),
    ArchitectureStep(
      'Durable event stream',
      'Partitions events for parallel processing and finite burst absorption.',
    ),
    ArchitectureStep(
      'Stream aggregation',
      'Builds time-windowed counters and handles late or duplicate events explicitly.',
    ),
    ArchitectureStep(
      'Analytics stores',
      'Separates raw event retention from fast aggregate queries.',
    ),
  ],
  concepts: [writeHeavyIngestion, kafka, hotPartition, approximateCounting],
  scaleTwist:
      'Marketing wants "unique clickers per link" in addition to total click count, at the same write volume. How does adding a uniqueness requirement change your aggregation approach, given that unique counting doesn\'t simply sum across partitions the way a raw count does?',
  tradeoff:
      'Decoupling ingestion from aggregation via an async log means click counts are eventually consistent; a dashboard might lag reality by seconds to a couple of minutes; which is an acceptable tradeoff for analytics but would not be acceptable if click counts fed a real-time bidding decision.',
  interviewFollowup:
      'How would you extend this pipeline to also compute "unique clickers per link" without requiring an exact, expensive distinct count across a partitioned, high-volume stream?',
  status: VerificationStatus.engineeringInference,
  sources: [],
);
