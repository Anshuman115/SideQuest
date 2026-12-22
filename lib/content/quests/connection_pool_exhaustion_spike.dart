import '../concepts/reliability.dart';
import '../concepts/scalability.dart';
import '../side_quest.dart';

const connectionPoolExhaustionSpike = SideQuest(
  id: 'connection-pool-exhaustion-spike',
  topic: 'RELIABILITY',
  minutes: 4,
  title:
      'Traffic goes up 3x during a flash sale. The database itself is fine; CPU and disk are barely moving. Requests still time out. Why?',
  hook:
      'Traffic goes up 3x during a flash sale.\n\nDatabase CPU is barely moving.\n\nEvery application connection is busy and new requests wait at the door.\n\nWhy is a healthy database still timing out?',
  question: 'Why can a healthy database still time out?',
  options: [
    QuestOption(
      id: 'pool-cap-exhausted',
      label:
          "The application's connection pool to the database has a fixed size that was sized for normal load, and every connection is checked out, so new requests queue for a free connection instead of ever reaching the database.",
      isCorrect: true,
      feedback:
          'Exactly. The pool is fully occupied and its available set is empty. Arrival rate multiplied by connection hold time now exceeds the configured concurrency.',
    ),
    QuestOption(
      id: 'lb-dropping',
      label:
          'The load balancer is dropping requests before they even reach the application.',
      feedback:
          'The requests reached the application and entered its connection-acquisition queue. That evidence rules out the load balancer for these failures.',
    ),
    QuestOption(
      id: 'dns-timeout',
      label:
          'DNS resolution for the database hostname is timing out under load.',
      feedback:
          'DNS can fail under load, but the observed metric is waiting for a pooled connection, not name-resolution latency. Diagnose DNS separately if its timing or errors increase.',
    ),
  ],
  answer:
      'Every application connection is checked out, so new requests wait until acquisition timeout even though the database receives little new work. Traffic alone is not the complete cause: concurrency grows from arrival rate times connection hold time. Measure whether slow queries, long transactions, connection leaks, or work performed while holding a connection increased that time before changing the cap.',
  eli5:
      'A restaurant with only ten tables and a full kitchen staffed for fifty covers an hour: once all ten tables are seated, the eleventh party waits at the door no matter how much idle capacity the kitchen has, because the bottleneck is table count, not cooking speed.',
  engineering:
      'Instrument acquisition wait, active and idle counts, transaction hold time, query latency, and leak detection. Release connections promptly, shorten transactions, move unrelated work outside the transaction, and apply admission control or load shedding. Size the fleet-wide pool against measured database throughput while reserving connections and failover headroom. PgBouncer helps when idle client fanout or connection setup is the bottleneck; it cannot increase query capacity when every server connection is actively executing, and transaction pooling has session-state constraints.',
  architecture: [
    ArchitectureStep(
      'Request admission',
      'Bounds incoming database work before it creates an unbounded acquisition queue.',
    ),
    ArchitectureStep(
      'Application pool',
      'Reuses a fleet-wide connection budget and measures acquisition wait.',
    ),
    ArchitectureStep(
      'Database sessions',
      'Run short transactions and expose query time, hold time, and leaks.',
    ),
    ArchitectureStep(
      'Optional pooler',
      'Reduces idle client sessions or setup overhead without creating query capacity.',
    ),
  ],
  concepts: [
    connectionPoolExhaustion,
    bulkheadPattern,
    gracefulDegradation,
    horizontalScaling,
  ],
  scaleTwist:
      'For a workload with many idle client connections, PgBouncer reduces connection fanout. Under the next spike its server pool queues active queries. Why can multiplexing remove connection overhead but not create database execution capacity?',
  tradeoff:
      'Connection pools protect the database by bounding concurrency, but requests queue when demand exceeds that bound. Choose the limit from workload measurements and load tests, then pair it with timeouts and admission control rather than assuming one exact formula.',
  interviewFollowup:
      'Which workload measurements, reserved connections, failover headroom, and instance-count limits would you use to choose and validate a fleet-wide pool budget?',
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source('PgBouncer documentation', 'https://www.pgbouncer.org/usage.html'),
    Source(
      'HikariCP wiki, "About Pool Sizing"',
      'https://github.com/brettwooldridge/HikariCP/wiki/About-Pool-Sizing',
    ),
  ],
);
