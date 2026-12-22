import '../concepts/architecture.dart';
import '../concepts/messaging.dart';
import '../side_quest.dart';

const pushNotificationFanoutStorm = SideQuest(
  id: 'push-notification-fanout-storm',
  topic: 'MESSAGING',
  minutes: 4,
  title:
      '50 million phones need a sale alert. How does fan-out avoid a provider meltdown?',
  hook:
      'Zomato starts a sale.\n\n50 million phones need the notification. The team wants it sent within 60 seconds.\n\nAre you really making 50 million Firebase calls at once?\n\nWhat absorbs the spike, and what happens when the provider throttles you?',
  question: 'How do you send one alert to millions of phones?',
  options: [
    QuestOption(
      id: 'synchronous-loop',
      label:
          "One service loops through all 50 million device tokens and calls the push provider's API synchronously for each.",
      feedback:
          "At any provider's realistic rate limit, a single-threaded synchronous loop over 50 million tokens would take far longer than 60 seconds and offers no fault tolerance.",
    ),
    QuestOption(
      id: 'parallel-batch-workers',
      label: 'Queue durable fan-out jobs and process them with rate limits.',
      isCorrect: true,
      feedback:
          'Correct. Durable jobs, provider-specific rate limits, and adaptive worker concurrency can scale provider acceptance while preserving retryable work.',
    ),
    QuestOption(
      id: 'phones-poll-server',
      label:
          'Every phone polls a server every few seconds to check for new notifications.',
      feedback:
          'That would create massive polling load across 50 million devices for what should be a rare, latency-sensitive push event.',
    ),
  ],
  answer:
      'Publish the alert once, expand the audience into durable partitions, and process them with independently rate-limited worker pools for APNs, FCM, and any other provider. Workers use the interface each provider supports, adapt concurrency to quotas and throttling, and retry only transient failures. Whether 60 seconds is possible depends on the quota each provider gives you. Even then, the target can only cover the provider accepting the messages. No backend can guarantee that an offline or throttled phone shows the alert in time.',
  eli5:
      'Instead of one person hand-delivering 50 million letters, a whole fleet of delivery trucks each carries a stack of letters and delivers them in parallel.',
  engineering:
      'Store audience partitions as idempotent jobs, isolate one queue and rate limiter per provider, and adjust concurrency from quota and throttling responses. Retry transient failures with bounded backoff and jitter. Delete or quarantine tokens when the provider reports a permanent invalid-token error; reserve a dead-letter queue for malformed or repeatedly unclassified jobs that need investigation. Track accepted, rejected, invalid, and delayed outcomes separately from device delivery.',
  architecture: [
    ArchitectureStep(
      'Notification event',
      'Creates one logical campaign with stable identity and targeting rules.',
    ),
    ArchitectureStep(
      'Audience partitioner',
      'Splits recipients into durable, independently retryable delivery jobs.',
    ),
    ArchitectureStep(
      'Provider-specific workers',
      'Use adaptive concurrency and each provider supported token, batch, or topic interface.',
    ),
    ArchitectureStep(
      'APNs or FCM',
      'Accepts valid requests but does not guarantee immediate delivery to every device.',
    ),
  ],
  concepts: [fanOutOnWrite, messageQueue, deadLetterQueue],
  scaleTwist:
      '5% of the 50 million tokens are stale from uninstalled apps. How do you avoid repeatedly wasting worker capacity retrying sends that will never succeed?',
  tradeoff:
      "Parallelizing across many workers achieves the required throughput but requires careful coordination to stay within the provider's rate limits; too aggressive and you get globally throttled, too conservative and you miss the delivery window.",
  interviewFollowup:
      'How would you prioritize provider submission if only 80% of the audience can fit inside the 60-second quota budget?',
  status: VerificationStatus.hypothetical,
  sources: [
    Source(
      'Firebase documentation, "Scale FCM delivery"',
      'https://firebase.google.com/docs/cloud-messaging/scale-fcm',
    ),
    Source(
      'Apple documentation, "Sending notification requests to APNs"',
      'https://developer.apple.com/documentation/usernotifications/sending-notification-requests-to-apns',
    ),
  ],
);
