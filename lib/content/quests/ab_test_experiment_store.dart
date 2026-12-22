import '../concepts/architecture.dart';
import '../concepts/reliability.dart';
import '../side_quest.dart';

const abTestExperimentStore = SideQuest(
  id: 'ab-test-experiment-store',
  topic: 'ARCHITECTURE',
  minutes: 4,
  title: 'Variant A on web, variant B in push. Who owns the bucket?',
  hook:
      'Variant A appears on the web. Variant B appears in push.\n\nThe same user received both experiences.\n\nHow do every service and every channel agree on one experiment bucket?',
  question:
      'How do you design a system that assigns each user a consistent A/B test variant across every service, without a central stateful lookup on every request?',
  options: [
    QuestOption(
      id: 'independent-random-roll',
      label:
          'Each service independently rolls a random number per request to decide the variant.',
      feedback:
          "Produces exactly the described bug; the same user gets different, uncoordinated variants across channels, which corrupts the experiment's validity entirely.",
    ),
    QuestOption(
      id: 'deterministic-hash-bucket',
      label:
          'Use one versioned assignment library to hash a canonical subject ID with an experiment-specific salt into fixed buckets.',
      isCorrect: true,
      feedback:
          'Correct. Identical inputs, encoding, hash version, experiment configuration, and targeting rules let every service compute the same assignment locally.',
    ),
    QuestOption(
      id: 'global-db-sync-lookup',
      label:
          "Store every user's assignment in a single global database and have every service query it synchronously before rendering anything.",
      feedback:
          'Adds a hard synchronous dependency and single point of failure/latency to every single request across every service, just to look up something that could instead be computed locally and deterministically.',
    ),
  ],
  answer:
      'Hash a canonical stable subject ID with an experiment-specific salt into a large fixed bucket range, then map configured bucket intervals to variants. Every evaluator must share the same input encoding, hash implementation, salt, configuration version, and targeting rules. This is deterministic bucketing, not the consistent-hashing ring used to distribute keys among servers.',
  eli5:
      'A festival wristband stamped once at the door; whichever stage or vendor you visit afterward, they just read the same stamp on your wrist and treat you consistently, instead of each vendor deciding independently what type of guest you are.',
  engineering:
      'A shared library evaluates (canonical_subject_id, experiment_salt, config_version) with a stable cross-language hash and unsigned bucket mapping. Services consume versioned configuration snapshots rather than calling a database per request, and define how anonymous identities merge after login. Assignment and exposure are different: log an exposure only when the user actually receives the variant. If configuration snapshots disagree, metrics should reveal sample-ratio mismatches rather than silently trusting the experiment.',
  architecture: [
    ArchitectureStep(
      'Canonical subject key',
      'Identifies the same user or device consistently across requests.',
    ),
    ArchitectureStep(
      'Deterministic assignment',
      'Hashes the subject with an experiment salt into a stable allocation bucket.',
    ),
    ArchitectureStep(
      'Exposure logging',
      'Records when the subject actually encountered the variant.',
    ),
    ArchitectureStep(
      'Outcome analysis',
      'Joins exposures to metrics while checking sample ratio and guardrails.',
    ),
  ],
  concepts: [experimentAssignmentService, idempotency],
  scaleTwist:
      "An experiment's traffic allocation changes mid-flight from 10% to 50% treatment. Users already assigned to control must stay in control for statistical validity, but new users need the new split applied. How does deterministic hashing alone handle a live-changing allocation without reshuffling existing users?",
  tradeoff:
      'Changing allocation thresholds intentionally reassigns affected buckets. If enrolled users must never move, persist their first assignment or pin them to an immutable experiment version; deterministic hashing alone cannot satisfy that requirement.',
  interviewFollowup:
      'How would you extend this system to support mutually exclusive experiments, where a user in experiment A must never also be bucketed into a conflicting experiment B?',
  status: VerificationStatus.engineeringInference,
  sources: [
    Source(
      'LaunchDarkly documentation, "Percentage rollouts"',
      'https://launchdarkly.com/docs/home/releases/percentage-rollouts',
    ),
  ],
);
