import '../concepts/reliability.dart';
import '../side_quest.dart';

const paymentGatewayCircuitBreaker = SideQuest(
  id: 'payment-gateway-circuit-breaker',
  topic: 'RELIABILITY',
  minutes: 4,
  title:
      'Your third-party payment gateway starts timing out. Why does your entire checkout service grind to a halt too?',
  hook:
      'The payment provider starts timing out.\n\nYour checkout retries every request.\n\nThe provider recovers, but your retry storm keeps it down.\n\nWhere does the circuit open, and who gets a safe answer?',
  question: 'When should checkout stop calling a failing provider?',
  options: [
    QuestOption(
      id: 'increase-timeout',
      label: 'Increase the timeout so calls have more time to succeed.',
      feedback:
          'A longer timeout holds connections, concurrency slots, memory, or threads for longer, increasing saturation rather than containing it.',
    ),
    QuestOption(
      id: 'circuit-breaker-fail-fast',
      label: 'Set deadlines and fail fast when the provider is unhealthy.',
      isCorrect: true,
      feedback:
          'Correct. The breaker protects new calls, while deadlines and bulkheads bound slow or already in-flight work.',
    ),
    QuestOption(
      id: 'retry-immediately',
      label: 'Just retry every failed call immediately.',
      feedback:
          'Immediate retries against an already-struggling dependency add more load exactly when it can least handle it, making the outage worse.',
    ),
  ],
  answer:
      'Use an end-to-end deadline, bounded gateway concurrency, and a circuit breaker. The breaker observes failures or slow calls and temporarily rejects new attempts when the dependency appears unhealthy. Deadlines bound each attempt, while a bulkhead prevents gateway traffic from consuming capacity needed by unrelated work.',
  eli5:
      'An electrical circuit breaker trips and cuts power during a surge, instead of letting the wiring keep overheating until something catches fire.',
  engineering:
      'Configure the breaker over a rolling sample with minimum volume, failure and slow-call thresholds, and a small half-open probe budget. Classify business declines separately from transport failures. Use bounded concurrency and retry budgets with jitter. A payment timeout has an unknown outcome, so reconcile the first attempt and reuse its idempotency key before retrying or failing over.',
  architecture: [
    ArchitectureStep(
      'Payment request',
      'Carries a stable operation reference and a strict end-to-end deadline.',
    ),
    ArchitectureStep(
      'Bulkhead and breaker',
      'Bounds concurrent work and fails fast when recent dependency calls are unhealthy.',
    ),
    ArchitectureStep(
      'Payment provider',
      'May complete, fail, or leave an ambiguous outcome after a timeout.',
    ),
    ArchitectureStep(
      'Reconciliation path',
      'Checks unknown outcomes before retrying or changing providers.',
    ),
  ],
  concepts: [circuitBreaker, bulkheadPattern, gracefulDegradation],
  scaleTwist:
      'You have two gateway providers. After the first times out, how do you fail over without charging through both providers when the first outcome is still unknown?',
  tradeoff:
      "Circuit breakers protect your own service's capacity and fail fast for users, but during the open window you are rejecting some requests that might actually have succeeded; it is a deliberate tradeoff of some availability for overall system stability.",
  interviewFollowup:
      'How would you choose the failure-rate threshold and cooldown duration for a circuit breaker in front of a critical, low-latency dependency versus a non-critical one?',
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'Resilience4j documentation: CircuitBreaker',
      'https://resilience4j.readme.io/docs/circuitbreaker',
    ),
    Source(
      'Azure Architecture Center, Circuit Breaker pattern',
      'https://learn.microsoft.com/en-us/azure/architecture/patterns/circuit-breaker',
    ),
  ],
);
