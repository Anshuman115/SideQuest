import '../concepts/messaging.dart';
import '../side_quest.dart';

const notificationDigestBatching = SideQuest(
  id: 'notification-digest-batching',
  topic: 'MESSAGING',
  minutes: 3,
  title: 'Forty likes in ten minutes. One push or a digest?',
  hook:
      'Forty people like your photo in ten minutes.\n\nOne push per like gets the app muted.\n\nOne push per day is too late.\n\nHow do you batch the right events without losing the meaning?',
  question:
      'How do you design a notification system that batches many rapid events into a single meaningful digest instead of one push per event?',
  options: [
    QuestOption(
      id: 'push-every-event-immediately',
      label:
          'Send a push notification immediately for every single like, comment, or follow event as it happens.',
      feedback:
          'Technically correct but produces exactly the notification fatigue described; a viral moment generates dozens of pushes in minutes, which drives users to disable notifications entirely.',
    ),
    QuestOption(
      id: 'buffer-then-digest',
      label:
          'Aggregate events into a bounded window, optionally flush early at a count threshold, then enforce a cooldown and send through an idempotent outbox.',
      isCorrect: true,
      feedback:
          'Correct. A maximum window prevents endless delay during continuous activity, while the outbox and digest ID make crash retries safe.',
    ),
    QuestOption(
      id: 'fixed-once-daily-digest',
      label:
          'Only send push notifications once per day, summarizing everything that happened that day.',
      feedback:
          "A fixed once-daily digest loses the timeliness users expect for a viral moment happening right now; they want to know it's happening within minutes, not tomorrow morning.",
    ),
  ],
  answer:
      'Group eligible events by recipient, content, and notification type. Open a window at the first event, set a maximum flush time, and optionally flush early at a count threshold. After a flush, apply a cooldown or frequency cap so sustained viral activity cannot create back-to-back digests. This is a bounded aggregation window, not a pure debounce that resets forever on every new event.',
  eli5:
      "Instead of your phone buzzing for every single 'like,' it waits a few minutes and tells you once: '12 people liked your photo'; you get the same information with a tenth of the interruptions.",
  engineering:
      'Keep source events durable and maintain aggregation state keyed by recipient, content, type, and window. When a window closes, atomically mark its event range consumed and write one outbox row with a unique digest ID. A sender retries that outbox row using the digest ID for deduplication. Sending and then clearing can duplicate after a crash; clearing and then sending can lose the digest. Late events belong to the next window. Re-evaluate actor visibility and current count when formatting if users can unlike, block, or delete activity.',
  architecture: [
    ArchitectureStep(
      'Notification events',
      'Carry recipient, event type, actor, and a stable identity.',
    ),
    ArchitectureStep(
      'Per-recipient buffer',
      'Groups compatible events inside a short debounce window or count threshold.',
    ),
    ArchitectureStep(
      'Digest formatter',
      'Builds one meaningful summary while preserving urgent exceptions.',
    ),
    ArchitectureStep(
      'Push delivery',
      'Sends one idempotent digest and advances the aggregation window.',
    ),
  ],
  concepts: [batchWindowAggregation, messageQueue],
  scaleTwist:
      'A post goes properly viral and accumulates 50,000 likes within an hour. Does your debounce-and-flush design still produce one clean digest, or does it start sending many digests back-to-back as each window elapses? How would you cap notification frequency even under sustained viral growth?',
  tradeoff:
      'A longer window creates better summaries but delays awareness. High-intent events such as direct replies may bypass batching, while high-volume likes use longer windows and stricter frequency caps. Durable outbox state costs more than an ephemeral counter but avoids silent loss and duplicate sends around crashes.',
  interviewFollowup:
      'How would you tune the debounce window differently for a "someone replied to your comment" notification versus a "someone liked your photo" notification, and why?',
  status: VerificationStatus.engineeringInference,
  sources: [],
);
