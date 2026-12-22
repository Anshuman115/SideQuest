import '../concepts/architecture.dart';
import '../concepts/messaging.dart';
import '../side_quest.dart';

const cdcSearchIndexSync = SideQuest(
  id: 'cdc-search-index-sync',
  topic: 'ARCHITECTURE',
  minutes: 4,
  title: 'Postgres changed. Why is search still showing the old price?',
  hook:
      'A shop changes the price of a product.\n\nThe product page shows the new price. Search still shows the old one.\n\nWhich system is the source of truth while the index catches up?',
  question: 'How does search catch up after a price change?',
  options: [
    QuestOption(
      id: 'dual-writes',
      label:
          'The application code writes to Postgres and Elasticsearch in the same request, one after another.',
      feedback:
          'The two writes are not atomic. A partial failure can create drift unless reconciliation detects and repairs it.',
    ),
    QuestOption(
      id: 'nightly-batch-export',
      label:
          'A nightly batch job re-exports the entire catalog to Elasticsearch.',
      feedback:
          'That reintroduces hours of staleness, which defeats the goal of near-real-time search freshness.',
    ),
    QuestOption(
      id: 'cdc-tails-wal',
      label: 'Tail the database log and update the index from events.',
      isCorrect: true,
      feedback:
          'Correct. CDC reads committed WAL with durable offsets, but recovery can replay records, so the sink must be idempotent and version-aware.',
    ),
  ],
  answer:
      "Debezium streams committed row changes from PostgreSQL's WAL. Failure recovery can redeliver events, so key them by product ID and apply them idempotently, using source LSN or version information to stop an older update overwriting a newer one. Search remains eventually consistent with PostgreSQL.",
  eli5:
      "Instead of the original writer notifying every interested party by hand, someone reads over the accountant's shoulder and reports each new ledger line the moment it's written.",
  engineering:
      'A PostgreSQL logical replication slot lets the connector read WAL and resume from recorded offsets. Events for the same product should retain ordering through key-based partitioning, while the sink uses a source version or LSN to reject stale replays. Monitor connector lag and retained WAL, and handle snapshots, schema evolution, poison records, and Elasticsearch retries explicitly.',
  architecture: [
    ArchitectureStep(
      'PostgreSQL WAL',
      'Records committed row changes in database order.',
    ),
    ArchitectureStep(
      'CDC connector',
      'Reads changes and durable offsets, with possible replay after failure.',
    ),
    ArchitectureStep(
      'Durable event stream',
      'Buffers change events and exposes consumer lag.',
    ),
    ArchitectureStep(
      'Version-aware indexer',
      'Applies events idempotently and prevents old updates from replacing newer ones.',
    ),
  ],
  concepts: [changeDataCapture, eventDrivenArchitecture, kafka],
  scaleTwist:
      'A backfill script updates 50 million rows overnight for a one-time data migration. Does your CDC pipeline handle that burst the same way as normal traffic?',
  tradeoff:
      'CDC removes the non-atomic application dual write, but it adds logical-decoding load, replication-slot and WAL-retention risk, schema coupling, replay handling, and propagation lag. Correctness still depends on durable offsets, retention, monitoring, and an idempotent sink.',
  interviewFollowup:
      "What happens to your CDC pipeline if the consumer falls behind and the database's replication slot's retained WAL grows unbounded?",
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'Debezium documentation: PostgreSQL delivery guarantees',
      'https://debezium.io/documentation/reference/stable/connectors/postgresql.html#postgresql-when-things-go-wrong',
    ),
    Source(
      'Netflix Tech Blog: DBLog / CDC at Netflix',
      'https://netflixtechblog.com/dblog-a-generic-change-data-capture-framework-69351fb9099b',
    ),
  ],
);
