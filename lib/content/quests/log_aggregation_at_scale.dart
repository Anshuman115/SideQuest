import '../concepts/messaging.dart';
import '../concepts/observability.dart';
import '../side_quest.dart';

const logAggregationAtScale = SideQuest(
  id: 'log-aggregation-at-scale',
  topic: 'OBSERVABILITY',
  minutes: 4,
  title: '3,000 hosts are on fire. Which log line matters first?',
  hook:
      "During an incident, minutes matter.\n\nIf finding the relevant log line requires manually connecting to individual machines one at a time, you have already lost the race before you've even started debugging.",
  question:
      'How do you make logs searchable across thousands of hosts while tolerating central backpressure and defining what happens when buffers fill?',
  options: [
    QuestOption(
      id: 'local-disk-ssh-only',
      label:
          'Have each host write logs only to its own local disk, and require engineers to SSH in during an incident.',
      feedback:
          "Does not scale past a handful of hosts and makes cross-service correlation during an incident practically impossible when the relevant hosts aren't even known yet.",
    ),
    QuestOption(
      id: 'agent-ship-with-buffering',
      label:
          'Run a lightweight agent with a bounded disk queue, ship asynchronously through a durable collector or broker, then index centrally with explicit overflow policy.',
      isCorrect: true,
      feedback:
          'Correct. Buffering tolerates temporary slowdowns and a durable middle tier decouples indexing, but capacity limits and host failure still require an explicit loss or backpressure policy.',
    ),
    QuestOption(
      id: 'sync-write-blocking',
      label:
          'Have every host synchronously write each log line directly to the central index over the network, blocking the application until the write is acknowledged.',
      feedback:
          "Coupling application performance to the central logging system's availability and latency means a slow or down log store can now degrade or block the actual application, which is a much worse failure mode than delayed logs.",
    ),
  ],
  answer:
      'A host agent tails structured events into a bounded disk queue and ships batches asynchronously to collectors or a durable broker. Indexers consume at their own rate and write a searchable store. This absorbs temporary outages without coupling application requests to the index, but it cannot promise zero loss if the host dies or every buffer fills. Define disk quotas, retention, priority classes, and overflow behavior.',
  eli5:
      'Instead of visiting every branch of a store chain to read their individual paper notebooks during a crisis, every branch photographs and uploads their notes continuously to one shared, searchable binder; and if the upload connection briefly drops, each branch just keeps its notes on hand until it reconnects.',
  engineering:
      'The agent persists batches before acknowledging local input, rotates its queue within a disk quota, and retries with backoff. Collectors enrich records and publish to a durable broker so a slow index does not immediately push back to every host. Apply fair per-service quotas and priority classes: sample repetitive debug logs first, but preserve security, audit, and low-volume error streams according to policy. Elasticsearch can index selected fields for search; Loki can index labels and retain compressed log bodies to reduce cost.',
  architecture: [
    ArchitectureStep(
      'Structured log producers',
      'Emit redacted events with stable fields and correlation identifiers.',
    ),
    ArchitectureStep(
      'Local agent and buffer',
      'Batches logs and survives short collector or network failures.',
    ),
    ArchitectureStep(
      'Ingestion pipeline',
      'Applies parsing, sampling, routing, and backpressure.',
    ),
    ArchitectureStep(
      'Indexed and archive tiers',
      'Keeps searchable recent data and cheaper long-term storage with retention controls.',
    ),
  ],
  concepts: [logAggregationPipeline, structuredLogging, messageQueue],
  scaleTwist:
      'During a major incident, error-level logging volume across the fleet increases 100x in seconds because every service starts logging the same downstream failure repeatedly. How does your pipeline avoid the log system itself becoming the next thing that falls over?',
  tradeoff:
      'Centralized, indexed log aggregation makes cross-service search possible during an incident, but indexing every log line at high cardinality is expensive; many systems index only a subset of high-value fields and keep the rest as compressed, less-searchable text to control cost.',
  interviewFollowup:
      'How would you design rate limiting or sampling in the logging agent itself to survive a 100x volume spike from a single misbehaving service without dropping logs from every other healthy service?',
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'Elastic Filebeat documentation, persistent queue',
      'https://www.elastic.co/guide/en/beats/filebeat/current/configuring-internal-queue.html',
    ),
    Source(
      'Grafana Loki documentation',
      'https://grafana.com/docs/loki/latest/',
    ),
  ],
);
