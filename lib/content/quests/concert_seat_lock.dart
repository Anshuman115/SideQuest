import '../concepts/architecture.dart';
import '../concepts/databases.dart';
import '../concepts/reliability.dart';
import '../side_quest.dart';

const concertSeatLock = SideQuest(
  id: 'concert-seat-lock',
  topic: 'DISTRIBUTED SYSTEMS',
  minutes: 4,
  title:
      '25 lakh requests hit four seats. Who gets through without an oversell?',
  hook:
      'IRCTC opens Tatkal at 10:00 AM.\n\n25 lakh people hit the button at 10:00:00.\n\nThere are 4 seats left.\n\nHow do 4 requests win without selling the same seat twice?',
  question: 'How do four requests win four seats without an oversell?',
  options: [
    QuestOption(
      id: 'silent-first-commit',
      label:
          'Both requests first read “available,” then each performs an unconditional write.',
      feedback:
          'This check-then-write race allows both callers to believe they acquired the same seat.',
    ),
    QuestOption(
      id: 'distributed-lock-or-conditional-update',
      label: 'Use an atomic reservation or conditional update.',
      isCorrect: true,
      feedback:
          'Correct. Keep the invariant in the system of record instead of relying on timing or an unprotected external lock.',
    ),
    QuestOption(
      id: 'lb-routes-same-server',
      label:
          'The load balancer routes both requests to the same server, which handles it in order.',
      feedback:
          "Load balancers don't guarantee same-seat requests land on the same instance, and even if they did, that instance would still need explicit synchronization.",
    ),
  ],
  answer:
      'Use a database-level atomic conditional update or unique reservation constraint. Only one concurrent request can transition the seat from available to held. A multi-step checkout should persist a short-lived reservation and state transitions rather than hold a lock while payment happens.',
  eli5:
      'The ticket scanner accepts the first valid claim and immediately marks that seat held; every later scan sees that it is no longer available.',
  engineering:
      'Run a conditional update guarded by status and inspect the affected-row count. For checkout, create a uniquely constrained reservation with an expiry time, then atomically reclaim expired holds. Add request idempotency for client retries. If an external lease is unavoidable, use fencing tokens and still retain the database invariant because an expired lock holder may continue running.',
  architecture: [
    ArchitectureStep(
      'Reservation API',
      'Receives an idempotent request to hold one seat.',
    ),
    ArchitectureStep(
      'Atomic inventory update',
      'Lets only one request transition the seat from available to held.',
    ),
    ArchitectureStep(
      'Expiring reservation',
      'Records ownership and expiry so abandoned holds can be reclaimed safely.',
    ),
    ArchitectureStep(
      'Payment and confirmation',
      'Confirms the reservation after payment without holding a distributed lock during checkout.',
    ),
  ],
  concepts: [reservationHoldPattern, idempotency, optimisticConcurrencyControl],
  scaleTwist:
      'A flash sale opens for a stadium show and 500,000 people hit "buy" on general-admission tickets within one second. Does the same conditional-update approach still hold up?',
  tradeoff:
      'A conditional update is simple and authoritative, but a checkout also needs reservation expiry, idempotent payment transitions, and cleanup. Long-lived distributed locks add failure modes and should not span user think time.',
  interviewFollowup:
      'How would you handle a user who successfully locks a seat but then closes the app before completing payment?',
  status: VerificationStatus.engineeringInference,
  sources: [],
);
