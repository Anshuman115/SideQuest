import '../concepts/architecture.dart';
import '../concepts/distributed_systems.dart';
import '../concepts/reliability.dart';
import '../side_quest.dart';

const distributedCronExactlyOnceIllusion = SideQuest(
  id: 'distributed-cron-exactly-once-illusion',
  topic: 'RELIABILITY',
  minutes: 4,
  title:
      'Your job scheduler has three replicas for high availability. Why did the nightly billing job run twice last night?',
  hook:
      'Running three copies of a scheduler for redundancy is good instinct.\n\nBut if you do not coordinate which one actually fires a given job, redundancy just means three chances for the same job to run.',
  question:
      'How do you ensure one logical scheduled run is claimed at a time and make retries safe when a scheduler or worker crashes?',
  options: [
    QuestOption(
      id: 'three-independent-schedulers',
      label:
          'Run the same schedule config on three independent scheduler processes so at least one always fires each job.',
      feedback:
          "This directly causes the duplicate-firing bug described; all three replicas independently decide it's time to run the job and all three fire it.",
    ),
    QuestOption(
      id: 'lock-plus-idempotent',
      label:
          'Create a durable occurrence ID from the job and scheduled time, claim it atomically with a lease, and make every side effect idempotent against that occurrence ID.',
      isCorrect: true,
      feedback:
          'Correct. The unique occurrence prevents concurrent claims, the lease enables crash recovery, and idempotent effects make a necessary retry safe.',
    ),
    QuestOption(
      id: 'single-instance-only',
      label:
          'Only ever run a single scheduler instance to avoid any coordination problem.',
      feedback:
          'Trades the duplicate-firing bug for a single point of failure; if that one instance crashes, no scheduled jobs fire at all, which is worse for anything business-critical like billing.',
    ),
  ],
  answer:
      'Exactly-once execution cannot be guaranteed across a crash boundary. Persist one row per logical occurrence, identified by job ID plus scheduled time, with a unique constraint. Workers atomically claim an occurrence using a lease and retry it if the lease expires. The practical guarantee is at-least-once attempts with effectively-once effects inside clearly defined idempotency or transaction boundaries.',
  eli5:
      "Three alarm clocks set for the same time in the same house, but only whoever wakes up first is allowed to actually make the coffee; the other two check a note on the fridge first ('coffee already started') before doing anything.",
  engineering:
      'Separate recurring job definitions from durable occurrence rows. Insert each occurrence with a unique (job_id, scheduled_at) key. Claim one specific row with a conditional update or SELECT FOR UPDATE SKIP LOCKED, recording owner and lease expiry. Long jobs heartbeat the lease; expired claims are retried. For internal state, record the occurrence and apply its effects in the same database transaction. For an external charge, pass the occurrence ID as the provider idempotency key. A check-then-record table outside the side-effect transaction still has a crash window and is not sufficient.',
  architecture: [
    ArchitectureStep(
      'Schedule store',
      'Persists due times and stable job identities.',
    ),
    ArchitectureStep(
      'Lease or claim',
      'Lets one worker own an attempt for a bounded period.',
    ),
    ArchitectureStep(
      'Idempotent executor',
      'Makes repeated attempts safe at the business side-effect boundary.',
    ),
    ArchitectureStep(
      'Attempt history',
      'Records completion, retries, expiry, and manual recovery state.',
    ),
  ],
  concepts: [cronSchedulingService, distributedLock, idempotency],
  scaleTwist:
      'The billing job itself takes 40 minutes to run and the claim lease is only 10 minutes. How do you avoid the reaper releasing the claim (and another replica double-firing) on a job that is actually still healthily running?',
  tradeoff:
      'Leases and retries favor availability but cannot prevent duplicate attempts around every crash. Correctness comes from occurrence identity plus an atomic or provider-supported idempotency boundary, not from the scheduler lock alone.',
  interviewFollowup:
      'How would you extend the claim lease automatically while a long-running job is still healthy, without risking a stuck claim if that same job actually crashes?',
  status: VerificationStatus.engineeringInference,
  sources: [
    Source(
      'Kubernetes documentation, "CronJob limitations"',
      'https://kubernetes.io/docs/concepts/workloads/controllers/cron-jobs/#cronjob-limitations',
    ),
  ],
);
