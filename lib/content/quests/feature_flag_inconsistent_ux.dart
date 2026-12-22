import '../concepts/architecture.dart';
import '../concepts/interview_fundamentals.dart';
import '../side_quest.dart';

const featureFlagInconsistentUx = SideQuest(
  id: 'feature-flag-inconsistent-ux',
  topic: 'ARCHITECTURE',
  minutes: 3,
  title: 'Same plan, same app, different checkout. Is that a bug?',
  hook:
      'A feature flag turns on for half your users.\n\nOne request sees the new checkout. The next sees the old one.\n\nWhat does a consistent rollout mean when caches and regions disagree?',
  question: 'How does one user get one stable feature choice?',
  options: [
    QuestOption(
      id: 'db-inconsistent',
      label:
          'The flag service database is inconsistent and returning random results to different queries.',
      feedback:
          'A flag service returning genuinely random, non-deterministic results per user would be a real bug; but percentage rollouts are normally deterministic per user via a stable hash, not random per request, so this misdiagnoses the mechanism.',
    ),
    QuestOption(
      id: 'deterministic-bucketing',
      label: 'Hash each user into one stable rollout bucket.',
      isCorrect: true,
      feedback:
          'Exactly. With the same context key and rule configuration, two users can hash to different stable buckets even when their other attributes match.',
    ),
    QuestOption(
      id: 'corrupted-cache',
      label: 'One of the two users has a corrupted local app cache.',
      feedback:
          'Possible in principle, but it is not what a rollout percentage actually guarantees; the flag system working exactly as designed already fully explains the observation without needing to invoke a client-side cache bug.',
    ),
  ],
  answer:
      'A percentage rollout hashes a canonical user or account key with flag-specific configuration into a bucket. Similar account attributes do not imply the same bucket, so two users on the same plan can correctly see different variants. The assignment stays stable only while the context key and rollout configuration remain compatible; changing identity, rules, salt, or allocation can change the result.',
  eli5:
      "A raffle where tickets are assigned by your name's hash, not by which line you stood in; two friends who signed up at the same counter, in the same order, can still get tickets that land in different halves of the drawing, because the assignment rule was never 'people who signed up together get the same result.'",
  engineering:
      'Percentage rollout systems hash a flag-specific salt and a canonical context key into a stable bucket. Stability requires the same key, rule, salt, evaluation path, and configuration version; changing those inputs can change the result. SDKs may receive rule updates through streaming or polling and can briefly evaluate stale configurations. Log the context key, flag version, matched rule, and evaluation reason so cross-device differences can be diagnosed instead of blamed on randomness.',
  architecture: [
    ArchitectureStep(
      'Canonical user context',
      'Uses the same account key and attributes on every platform.',
    ),
    ArchitectureStep(
      'Versioned flag rules',
      'Evaluates a stable key, salt, rule set, and configuration version.',
    ),
    ArchitectureStep(
      'SDK cache and updates',
      'Receives rules by streaming or polling and may briefly use stale configuration.',
    ),
    ArchitectureStep(
      'Evaluation telemetry',
      'Logs the context, version, matched rule, and reason for diagnosis.',
    ),
  ],
  concepts: [featureFlags, canaryRelease, consistencyModels],
  scaleTwist:
      'The same user, logged into the same account on their phone and their laptop, sees the new checkout on one device and the old one on the other, at the same moment. Now diagnose that; is it the same explanation, or a different bug?',
  tradeoff:
      'Deterministic bucketing gives a user a stable experience for a stable identity and configuration, but different users legitimately see different variants. Support tooling needs evaluation metadata to explain that result.',
  interviewFollowup:
      'How would you ensure two devices use the same canonical identity and rule version, and what evaluation metadata would you log when they disagree?',
  status: VerificationStatus.publiclyDocumented,
  state: PublicationState.quarantined,
  problem:
      'The story shows one person switching between versions, which is a bug. The answer explains two different people and calls it normal.',
  sources: [
    Source(
      'LaunchDarkly documentation, "Percentage rollouts"',
      'https://launchdarkly.com/docs/home/releases/percentage-rollouts',
    ),
  ],
);
