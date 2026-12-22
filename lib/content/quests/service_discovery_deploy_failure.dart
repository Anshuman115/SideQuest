import '../concepts/architecture.dart';
import '../concepts/observability.dart';
import '../concepts/reliability.dart';
import '../concepts/scalability.dart';
import '../side_quest.dart';

const serviceDiscoveryDeployFailure = SideQuest(
  id: 'service-discovery-deploy-failure',
  topic: 'ARCHITECTURE',
  minutes: 4,
  title:
      'You deploy a new version. For 30 seconds, requests start failing with connection refused. Why?',
  hook:
      'The rollout looked clean in the dashboard; old pods terminating, new pods starting.\n\nBut for half a minute, some fraction of calls hit an address that no longer has anything listening on it.',
  question: 'What happens when discovery serves a dead address?',
  options: [
    QuestOption(
      id: 'startup-speed',
      label:
          'The new pods are slower to start than the old ones are to shut down.',
      feedback:
          'Startup speed is a real factor in readiness, but it does not explain calls landing on a pod that has already terminated; that specifically points to a stale entry in the discovery layer, not a slow-starting replacement.',
    ),
    QuestOption(
      id: 'stale-registry-entry',
      label: 'Remove dead targets and refresh endpoint state.',
      isCorrect: true,
      feedback:
          'Exactly. Once target telemetry ties the errors to terminating pod IPs, endpoint propagation and connection draining become the likely cause rather than a guess from the error alone.',
    ),
    QuestOption(
      id: 'db-pool-exhaustion',
      label: 'The database ran out of connections during the deploy.',
      feedback:
          'Connection pool exhaustion is a real failure mode but produces slow responses or pool timeouts, not "connection refused"; that specific error means nothing was listening at the address the client dialed, which is a discovery problem, not a database one.',
    ),
  ],
  answer:
      'A connection refusal has several possible causes, so first correlate failures with target pod IPs and lifecycle events. If they point to terminating pods, stop advertising readiness, allow endpoint and load-balancer state to converge, stop accepting new work, handle SIGTERM, and drain in-flight requests within the termination grace period. A bounded retry may protect idempotent requests, but it must respect a retry budget.',
  eli5:
      "A company directory app that shows an employee's old desk number for a few minutes after they've actually moved; call it during that window and you get nobody picking up, because the print-out and reality briefly disagree.",
  engineering:
      'A robust shutdown path handles SIGTERM, stops accepting new work, fails readiness, and waits for active requests to finish before exiting. Kubernetes marks terminating endpoints so integrations can drain them, but external load balancers, DNS caches, proxies, and existing connections may converge on different schedules. A preStop delay can provide extra propagation time when an integration needs it, but a fixed sleep is a workaround rather than the correctness mechanism. Verify the sequence with target-IP, endpoint, connection-reset, and shutdown metrics.',
  architecture: [
    ArchitectureStep(
      'Workload readiness',
      'Stops advertising the instance before shutdown begins.',
    ),
    ArchitectureStep(
      'Endpoint registry',
      'Propagates the new healthy endpoint set to routing components.',
    ),
    ArchitectureStep(
      'Load balancer',
      'Stops sending new requests to the terminating instance.',
    ),
    ArchitectureStep(
      'Graceful drain',
      'Finishes accepted work inside the termination grace period.',
    ),
  ],
  concepts: [
    serviceDiscovery,
    healthChecks,
    loadBalancing,
    gracefulDegradation,
  ],
  scaleTwist:
      'The same class of bug shows up as a spike in 5xx errors during every deploy, cluster-wide, not just for one service. How would you add a retry policy at the mesh layer so it masks this specific failure without masking genuine downstream errors?',
  tradeoff:
      'Graceful draining lengthens termination and temporarily consumes overlap capacity. Too short risks failed requests; too long slows rollouts and resource reclamation, so measure propagation and request duration instead of copying one sleep value.',
  interviewFollowup:
      'How would you distinguish, from client-side metrics alone, between connection-refused errors caused by this deploy-time race versus a genuine service outage?',
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'Kubernetes documentation, "Pod Lifecycle and termination"',
      'https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/#pod-termination',
    ),
    Source(
      'Kubernetes documentation, "EndpointSlices and terminating endpoints"',
      'https://kubernetes.io/docs/concepts/services-networking/endpoint-slices/#terminating-endpoints',
    ),
  ],
);
