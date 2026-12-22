import '../concepts/messaging.dart';
import '../concepts/reliability.dart';
import '../concepts/scalability.dart';
import '../side_quest.dart';

const queueBackpressureFlood = SideQuest(
  id: 'queue-backpressure-flood',
  topic: 'MESSAGING',
  minutes: 4,
  title:
      'The queue is healthy, but its backlog never stops growing. What gives?',
  hook:
      'The queue is durable and the messages are safe.\n\nThe queue still grows every minute.\n\nWorkers are processing slower than producers are publishing.\n\nWhen does durability become the outage?',
  question: 'What do you do when workers cannot keep up?',
  options: [
    QuestOption(
      id: 'unlimited-storage-fine',
      label: 'Nothing bad happens as long as the queue has unlimited storage.',
      feedback:
          'An ever-growing backlog means ever-growing end-to-end latency for every message, and eventually storage or retention limits will be hit anyway.',
    ),
    QuestOption(
      id: 'scale-and-signal-backpressure',
      label: 'Slow or reject producers when workers fall behind.',
      isCorrect: true,
      feedback:
          'Correct. Scaling adds capacity; backpressure propagates saturation toward the source instead of hiding it in an ever-growing queue.',
    ),
    QuestOption(
      id: 'restart-consumers',
      label: 'Restart the consumers; that always clears a backlog.',
      feedback:
          'Restarting does not increase processing capacity; it may briefly lose in-flight work and does nothing to address the actual throughput mismatch.',
    ),
  ],
  answer:
      'A queue absorbs finite bursts. If the long-run arrival rate exceeds service rate, message age and lag keep growing. Scale consumers within partition and downstream limits; admission control then slows or rejects producers, while priority and TTL policies can discard obsolete work. Scaling adds capacity, while backpressure propagates saturation.',
  eli5:
      'A funnel poured into faster than it can drain will overflow eventually, no matter how big the funnel is; at some point you have to slow down what is being poured in.',
  engineering:
      'Monitor oldest-message age, lag per partition, arrival and service rates, retry volume, and downstream saturation. More consumers cannot exceed partition parallelism and may overload the database they call. Admission control uses quotas, hysteresis, and retry guidance to avoid oscillation; priorities, deadlines, and dead-letter handling prevent poison or obsolete work from blocking useful traffic.',
  architecture: [
    ArchitectureStep(
      'Producer admission control',
      'Slows or rejects new work when downstream capacity remains saturated.',
    ),
    ArchitectureStep(
      'Durable queue',
      'Absorbs finite bursts and exposes message age, lag, and retry pressure.',
    ),
    ArchitectureStep(
      'Bounded consumer fleet',
      'Scales within partition count and downstream connection limits.',
    ),
    ArchitectureStep(
      'Downstream service',
      'Defines the sustainable service rate and must be protected from consumer overload.',
    ),
  ],
  concepts: [messageQueue, rateLimiting, gracefulDegradation],
  scaleTwist:
      'Some of the backlogged messages are now hours old and no longer useful. How would you avoid processing work that is already obsolete?',
  tradeoff:
      'Buffering preserves work during a short spike but increases user-visible delay and storage pressure. Scaling costs capacity and can amplify downstream overload; shedding protects the system but deliberately rejects or expires lower-priority work.',
  interviewFollowup:
      'Which metrics distinguish catch-up from sustained overload, and how do you stop consumer autoscaling from overwhelming the downstream database?',
  status: VerificationStatus.engineeringInference,
  sources: [],
);
