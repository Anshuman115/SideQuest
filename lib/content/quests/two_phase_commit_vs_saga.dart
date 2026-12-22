import '../concepts/architecture.dart';
import '../concepts/distributed_systems.dart';
import '../concepts/reliability.dart';
import '../side_quest.dart';

const twoPhaseCommitVsSaga = SideQuest(
  id: 'two-phase-commit-vs-saga',
  topic: 'DISTRIBUTED SYSTEMS',
  minutes: 5,
  title: 'Reserve, charge, ship. Which step gets undone after a crash?',
  hook:
      'Nothing shares a database anymore.\n\nInventory, payments, and shipping are each owned by a different microservice with its own store.\n\nYet the business still needs "reserve, charge, ship" to either all happen or all get cleanly undone.',
  question: 'When should a workflow compensate instead of block?',
  options: [
    QuestOption(
      id: '2pc-atomic',
      label:
          'Two-phase commit, even though the services cannot participate in one shared transaction protocol.',
      feedback:
          'Two-phase commit requires every participant to support the same protocol. It can provide atomicity when that constraint is acceptable, but it may block during coordinator or participant failures and reduces availability.',
    ),
    QuestOption(
      id: 'saga-compensate',
      label: 'Use local steps with a compensating action for each failure.',
      isCorrect: true,
      feedback:
          'Right. Under the stated constraints, each step commits locally and a durable workflow can request refund and release operations after a later failure. Those compensations are fallible business actions, not an atomic rollback.',
    ),
    QuestOption(
      id: 'retry-forever',
      label:
          'Just let each service call the next one directly and retry until it succeeds.',
      feedback:
          'Retrying without compensations only handles transient failures. If payment succeeds but shipping is permanently unavailable (e.g. address invalid), retrying forever leaves inventory reserved and payment charged with no path to resolution.',
    ),
  ],
  answer:
      'Under these constraints, use a saga. Each service commits locally, and a durable orchestrator or event chain records progress and triggers semantic compensations after a later failure. If every participant supports a common transaction protocol and strict atomicity outweighs availability, two-phase commit remains a valid alternative. A compensation is not a true rollback, so irreversible actions need forward recovery or human resolution.',
  eli5:
      'Booking a flight, hotel, and rental car separately: if the car booking fails, you request cancellation of the hotel and flight because the three companies do not share one transaction.',
  engineering:
      'An orchestrated saga durably records its state before advancing from inventory reservation to payment and shipping. Each command carries a stable operation ID, and each participant uses an inbox or idempotency record so a retry cannot double-charge. If shipping fails, refund and release are new business transactions that can fail independently and need their own retries and escalation path. The system is temporarily inconsistent by design, and the saga log plus transactional outbox lets a crashed coordinator resume without losing the next command.',
  architecture: [
    ArchitectureStep(
      'Saga coordinator or events',
      'Tracks a multi-service workflow without one shared transaction manager.',
    ),
    ArchitectureStep(
      'Service-local transactions',
      'Commit each service state change in an independent transaction.',
    ),
    ArchitectureStep(
      'Durable step events',
      'Advance the workflow with retry and idempotent handling.',
    ),
    ArchitectureStep(
      'Compensation or recovery',
      'Runs semantic compensations when possible and escalates irreversible failures.',
    ),
  ],
  concepts: [sagaPattern, twoPhaseCommit, microservices, idempotency],
  scaleTwist:
      'The saga coordinator itself crashes mid-saga, after payment charged but before shipping was called. How does it know, on restart, exactly which step it left off at, instead of double-charging or leaking a stale reservation?',
  tradeoff:
      'Sagas trade strict atomicity for availability and throughput; the system is briefly inconsistent during a failure, and every service must implement a compensating action, which is real ongoing engineering work that two-phase commit would not require.',
  interviewFollowup:
      'How would you design the saga log so that a crashed coordinator can safely resume without re-running a step that actually already completed?',
  status: VerificationStatus.engineeringInference,
  sources: [
    Source(
      'Garcia-Molina and Salem, "Sagas"',
      'https://doi.org/10.1145/38714.38742',
    ),
  ],
);
