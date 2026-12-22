import '../concepts/architecture.dart';
import '../concepts/observability.dart';
import '../concepts/security.dart';
import '../side_quest.dart';

const serviceMeshSidecarLatency = SideQuest(
  id: 'service-mesh-sidecar-latency',
  topic: 'ARCHITECTURE',
  minutes: 4,
  title: 'Your mesh adds 4ms to every hop. Keep it or rip it out?',
  hook:
      'The platform team rolled out Istio for uniform mTLS and retries across 200 services.\n\nLatency dashboards now show an extra 2-4ms on every hop; and some request chains have a dozen hops.',
  question: 'When does a sidecar hop cost too much?',
  options: [
    QuestOption(
      id: 'control-plane-path',
      label:
          'The mesh control plane sits in the request path, adding a round trip to it on every call.',
      feedback:
          "The control plane (e.g. Istio's istiod) only pushes configuration to sidecars periodically; it is not in the per-request data path, so it is not the source of per-call latency.",
    ),
    QuestOption(
      id: 'sidecar-hop-overhead',
      label: 'Count the extra proxy hop on both sides of every call.',
      isCorrect: true,
      feedback:
          'Right. Each request traverses caller and callee data-plane proxies, adding scheduling, protocol parsing, policy, telemetry, encryption, and possible queueing. The cost depends on the workload and filter chain.',
    ),
    QuestOption(
      id: 'tls-per-request',
      label:
          'mTLS certificate validation happens fresh on every single request.',
      feedback:
          'TLS session resumption means the expensive handshake happens once per connection, not per request; the sidecar processing overhead itself, not repeated handshakes, is the dominant recurring cost.',
    ),
  ],
  answer:
      'Every mesh-managed service call traverses an outbound and inbound data-plane proxy. Those proxies perform real work such as connection management, protocol parsing, mTLS, routing-policy evaluation, and telemetry. The overhead compounds across a deep call graph, but there is no portable milliseconds-per-hop number: measure p50, p99, CPU saturation, payload sizes, protocols, and enabled filters on the actual platform.',
  eli5:
      'Adding a personal translator to every phone call, even between two people who already speak the same language; each call takes a little longer because the translator has to actually listen and repeat everything, even though nothing else about the conversation changed.',
  engineering:
      'Istio commonly redirects pod traffic through Envoy, which usually reuses pooled upstream connections rather than creating one for every request. Envoy parses the relevant transport or application protocol; it does not normally deserialize application objects. Under load, proxy CPU throttling and queueing can hurt tail latency more than the median. Profile the call graph and filter chain first, then reduce unnecessary service hops, tune proxy resources, sample expensive telemetry, or evaluate an approved sidecarless data plane without bypassing authentication or policy.',
  architecture: [
    ArchitectureStep(
      'Caller service',
      'Creates an internal request and its deadline.',
    ),
    ArchitectureStep(
      'Caller data-plane proxy',
      'Applies protocol parsing, policy, telemetry, encryption, and possible queueing.',
    ),
    ArchitectureStep(
      'Callee data-plane proxy',
      'Authenticates and routes the inbound connection according to mesh policy.',
    ),
    ArchitectureStep(
      'Callee service',
      'Runs application work after the two proxy traversals.',
    ),
  ],
  concepts: [serviceMesh, sidecarProxy, mtls, distributedTracing],
  scaleTwist:
      'One deep call chain now dominates p99 while p50 barely moved. How would you distinguish proxy queueing from application latency, then reduce overhead without bypassing mTLS or authorization?',
  tradeoff:
      'A service mesh centralizes and standardizes cross-cutting concerns across every service, but pays for that uniformity with real per-hop latency and extra CPU/memory per pod; worth it once you have enough services that duplicated per-service networking code is the bigger cost, not before.',
  interviewFollowup:
      'How would you benchmark whether mesh overhead or actual application logic is the dominant contributor to p99 latency on a specific slow endpoint?',
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'Istio performance and scalability documentation',
      'https://istio.io/latest/docs/ops/deployment/performance-and-scalability/',
    ),
    Source(
      'Envoy proxy architecture overview',
      'https://www.envoyproxy.io/docs/envoy/latest/intro/arch_overview/arch_overview',
    ),
  ],
);
