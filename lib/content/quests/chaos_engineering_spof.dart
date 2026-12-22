import '../concepts/observability.dart';
import '../concepts/reliability.dart';
import '../side_quest.dart';

const chaosEngineeringSpof = SideQuest(
  id: 'chaos-engineering-spof',
  topic: 'RELIABILITY',
  minutes: 4,
  title:
      'Your architecture diagram shows full redundancy everywhere. A chaos experiment found a single point of failure anyway. How?',
  hook:
      'Every service has three replicas.\n\nEvery database has a standby.\n\nOn paper, nothing should be able to take the whole system down.\n\nThen someone killed one specific pod in a game day, and checkout went dark for everyone.',
  question: 'How do you find a hidden single point of failure?',
  options: [
    QuestOption(
      id: 'cannot-happen',
      label:
          'It cannot; if every layer has redundancy, there is no single point of failure by definition.',
      feedback:
          "Redundancy at each layer individually does not guarantee the absence of a shared dependency underneath all of them; that shared dependency is exactly where hidden SPOFs hide, and it's invisible on a diagram that only shows the redundant layers.",
    ),
    QuestOption(
      id: 'shared-hidden-dependency',
      label: 'Find the shared config, DNS, or secrets dependency.',
      isCorrect: true,
      feedback:
          "Exactly. Redundant replicas often all depend on one shared piece of infrastructure (a config service, a certificate authority, a DNS resolver) that the architecture diagram does not show as a dependency edge, and killing that one thing takes down every 'redundant' replica simultaneously.",
    ),
    QuestOption(
      id: 'experiment-caused-it',
      label:
          'The chaos experiment itself caused the outage by generating unrealistic load.',
      feedback:
          'A well-scoped chaos experiment (killing one pod) is a small, realistic failure; the fact that it caused a full outage is the actual finding, not an artifact of the experiment being unrealistic.',
    ),
  ],
  answer:
      "The redundant replicas at the application layer were all correctly running, but all of them depended on a single shared piece of infrastructure that had no redundancy of its own; commonly a config service, a secrets manager, a single DNS resolver, or a shared certificate authority. Killing one pod that happened to be that shared dependency (not an application replica) took down every 'redundant' checkout replica at once, because they all failed the same underlying call in the same instant. The architecture diagram only showed redundancy within each layer, not the cross-cutting dependency edges between layers.",
  eli5:
      'A building with three separate emergency exits, each individually solid; but all three exits share one electronic lock system, and when that one lock controller fails, all three doors are stuck at once. Redundant exits, single point of failure in the thing that opens them.',
  engineering:
      'A hidden dependency can be a singleton resolver, certificate authority, configuration service, or identity path omitted from the main diagram. Map dependencies from traces and network telemetry, then test them with a bounded blast radius. Last-known-good configuration may be cached only where policy permits. Credentials must remain within their validity and revocation rules, so use redundant issuance paths, refresh before expiry, and define an explicit secure failure policy instead of blindly failing open.',
  architecture: [
    ArchitectureStep(
      'Experiment controller',
      'Defines a narrow hypothesis, blast radius, safety check, and abort condition.',
    ),
    ArchitectureStep(
      'Fault injection',
      'Introduces a controlled dependency or infrastructure failure.',
    ),
    ArchitectureStep(
      'System under test',
      'Exercises its redundancy, failover, and degraded behavior.',
    ),
    ArchitectureStep(
      'Observability and stop control',
      'Measures user impact and halts the experiment when safety limits are crossed.',
    ),
  ],
  concepts: [
    chaosEngineering,
    circuitBreaker,
    gracefulDegradation,
    healthChecks,
  ],
  scaleTwist:
      'The team fixes the secrets manager SPOF by adding replicas to it too. Six months later, a similar chaos experiment finds a new hidden SPOF one layer further down; the network load balancer in front of the secrets manager replicas. What does this tell you about how to run chaos experiments as an ongoing practice, not a one-time audit?',
  tradeoff:
      'Chaos experiments in production carry real risk of causing the exact outage they are testing for; the standard mitigation is starting with a tightly scoped blast radius (one pod, one AZ, business hours with on-call watching) and only expanding scope once confidence is built.',
  interviewFollowup:
      'How would you design a dependency map, automatically generated from real traffic rather than hand-drawn, to catch shared hidden dependencies before a chaos experiment has to find them the hard way?',
  status: VerificationStatus.hypothetical,
  sources: [
    Source(
      'Netflix Technology Blog, "The Netflix Simian Army"',
      'https://netflixtechblog.com/the-netflix-simian-army-16e57fbab116',
    ),
    Source('Principlesofchaos.org', 'https://principlesofchaos.org/'),
  ],
);
