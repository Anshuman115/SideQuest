import '../concepts/reliability.dart';
import '../side_quest.dart';

const thunderingHerdRestartStorm = SideQuest(
  id: 'thundering-herd-restart-storm',
  topic: 'RELIABILITY',
  minutes: 4,
  title:
      'Recovery brings every client back at once. How do you survive the herd?',
  hook:
      'The network drops for two seconds, then recovers.\n\nAll 400 servers lost their database connection. All 400 reconnect in the same second.\n\nThe database was healthy before the recovery and dead after it.\n\nWhy did recovery create the outage?',
  question: 'How do you stop every client reconnecting at once?',
  options: [
    QuestOption(
      id: 'data-corruption',
      label:
          'The network blip corrupted data in transit, and the database is now processing bad writes.',
      feedback:
          "TCP and the database's own transaction guarantees protect against silently corrupted writes from a transient network blip; this does not explain a load-related failure on reconnection, which points to volume, not data integrity.",
    ),
    QuestOption(
      id: 'synchronized-reconnect-burst',
      label:
          'All 400 instances lost their connection at the same moment and, having no jitter in their reconnect logic, all attempt to reconnect at the same moment too; a synchronized burst the database was never sized to absorb all at once.',
      isCorrect: true,
      feedback:
          "Exactly; a thundering herd. Every instance shares the same trigger (the network recovering) with no randomization in when it acts, so 400 independent, otherwise-reasonable reconnect attempts collapse into a single synchronized spike that dwarfs the database's normal connection-establishment rate.",
    ),
    QuestOption(
      id: 'replication-lag',
      label:
          "The database's replication lag increased during the blip and never recovered.",
      feedback:
          'Replication lag is a real concern but does not explain a sudden capacity failure specifically timed to the network recovery moment; that timing signature is the fingerprint of a reconnect storm, not lag catching up.',
    ),
  ],
  answer:
      "The two-second blip disconnected every one of the 400 instances at essentially the same moment, and if their reconnect logic has no randomized jitter, they all detect the recovery and attempt to reconnect in the same moment too; turning 400 individually reasonable reconnect attempts into one synchronized burst that hits the database's connection-establishment path (TCP handshake, TLS negotiation, auth, connection pool warm-up) far harder than 400 connections arriving gradually over normal operation ever would. The database, sized for steady-state connection churn, gets overwhelmed by the spike itself even though its steady-state capacity was never actually the problem.",
  eli5:
      "A power outage ends and every refrigerator, air conditioner, and water heater on the block switches back on in the exact same instant, tripping the neighborhood transformer that could have handled all of them fine if they'd come back on gradually over a minute instead of all at once.",
  engineering:
      'Use capped exponential backoff with a defined jitter algorithm. Full Jitter samples between zero and the current capped exponential delay; Decorrelated Jitter derives the next delay from the previous one using a different formula. Both can spread synchronized clients when implemented correctly. Backoff without jitter can keep their peaks aligned. Also cap concurrent reconnects, enforce a retry budget, stop retries with a circuit breaker, and honor server retry guidance so randomization does not merely spread more attempts than the dependency can handle.',
  architecture: [
    ArchitectureStep(
      'Synchronized clients',
      'Observe the same failure or restart at nearly the same time.',
    ),
    ArchitectureStep(
      'Retry policy',
      'Uses capped exponential backoff with a correctly chosen jitter algorithm.',
    ),
    ArchitectureStep(
      'Concurrency and retry budget',
      'Limits total attempts while the dependency is recovering.',
    ),
    ArchitectureStep(
      'Recovering dependency',
      'Admits a spread-out workload instead of another synchronized spike.',
    ),
  ],
  concepts: [
    thunderingHerd,
    retriesAndBackoff,
    connectionPoolExhaustion,
    circuitBreaker,
  ],
  scaleTwist:
      'Jittered reconnects fix the database connection storm, but now every one of those 400 instances also needs to re-warm its local in-memory cache from the database right after reconnecting, causing a second, delayed thundering herd against the database a few seconds later. How do you stagger cache warm-up separately from connection reconnection?',
  tradeoff:
      'Adding jitter to reconnect logic spreads recovery over a longer window, meaning some instances take noticeably longer to become healthy again after an outage than they would with an immediate reconnect; a real cost in overall recovery time, traded for not causing a second, worse outage on top of the first.',
  interviewFollowup:
      "How would you derive the backoff cap, retry budget, and reconnect concurrency from the database's measured connection-accept rate?",
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'AWS Architecture Blog, "Exponential Backoff and Jitter"',
      'https://aws.amazon.com/blogs/architecture/exponential-backoff-and-jitter/',
    ),
  ],
);
