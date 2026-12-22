import '../concept.dart';

const distributedTracing = Concept(
  id: 'distributed-tracing',
  name: 'Distributed tracing',
  category: ConceptCategory.observability,
  definition:
      'Tracking a single request as it flows across multiple services by propagating a shared trace ID and recording timed spans at each hop.',
  eli5Definition:
      "A relay baton with a barcode; as it's passed from runner to runner, each leg's start and finish time gets logged against that same barcode, so you can reconstruct the whole race afterward.",
  technicalDefinition:
      'A trace ID and parent span ID are propagated via headers across every service hop; each service emits a span with timing and metadata to a collector (Jaeger, Zipkin, or an OpenTelemetry backend), letting engineers reconstruct the full request path and pinpoint which hop added the latency or threw the error.',
  whyItExists: [
    "A single user request can touch a dozen microservices, and logs alone can't show the causal chain",
    'Pinpoints exactly which service or downstream call is responsible for latency or failure',
    'Essential for debugging tail latency and cascading failures across service boundaries',
  ],
  examples: [
    "Jaeger visualizing a checkout request's full multi-service call tree",
    'OpenTelemetry standardizing trace propagation across polyglot microservices',
  ],
  whenNotToUse:
      'Do not sample every trace at high traffic without a cost plan. Combine targeted sampling with metrics and logs rather than treating traces as the only signal.',
  tools: ['AWS X-Ray', 'OpenTelemetry'],
  color: 0xFFFFBF69,
);

const slisAndSlos = Concept(
  id: 'slis-and-slos',
  name: 'SLIs and SLOs',
  category: ConceptCategory.observability,
  definition:
      'SLIs are measured indicators of service health; SLOs are the target thresholds for those indicators that define acceptable reliability.',
  eli5Definition:
      "The SLI is your thermometer reading; the SLO is the doctor's rule for what temperature counts as healthy.",
  technicalDefinition:
      'A service level indicator is a directly measured metric such as p99 latency or success rate; a service level objective sets a target over a rolling window, and the gap between actual performance and the SLO becomes an error budget that governs how much risk a team can spend before it must prioritize reliability work.',
  whyItExists: [
    "Vague reliability goals can't be tracked or enforced",
    'Error budgets give teams an objective, shared way to balance feature velocity against reliability',
    'SLOs tie directly to what actually matters to users, unlike raw uptime',
  ],
  examples: [
    'Google SRE practice of defining SLOs and burning error budgets before freezing risky launches',
    'A team setting a 99.95% availability SLO and paging on-call when the error budget burns too fast',
  ],
  whenNotToUse:
      'Do not set an SLO from intuition alone. It should reflect user experience, business risk, dependency limits, and a realistic error budget.',
  tools: ['CloudWatch SLOs', 'Prometheus and Grafana'],
  color: 0xFFFF8FAB,
);

const structuredLogging = Concept(
  id: 'structured-logging',
  name: 'Structured logging',
  category: ConceptCategory.observability,
  definition:
      'Emitting logs as structured, machine-parseable records instead of free-form text lines.',
  eli5Definition:
      'Filling out a form with labeled boxes instead of scribbling a paragraph that someone has to re-read to find the same information.',
  technicalDefinition:
      'Structured logs attach consistent key-value fields (timestamp, service, trace_id, user_id, level) to every log line, letting log aggregators index, filter, and correlate logs programmatically; critically, including the trace_id lets logs be joined with distributed traces for a single request.',
  whyItExists: [
    'Free-text logs require fragile regex parsing to extract useful fields at scale',
    'Consistent fields let you filter and aggregate logs the same way across every service',
    'Including trace/request IDs lets logs be correlated with traces and metrics for one incident',
  ],
  examples: [
    'A Node.js service emitting JSON logs with trace_id, ingested by Datadog',
    "Kubernetes' structured audit logs enabling programmatic security analysis",
  ],
  whenNotToUse:
      'Do not log secrets, credentials, payment data, or unrestricted personal data simply because structured logs are easy to search.',
  tools: ['CloudWatch Logs', 'OpenSearch Dashboards'],
  color: 0xFFBBA6FF,
);

const healthChecks = Concept(
  id: 'health-checks',
  name: 'Health checks',
  category: ConceptCategory.observability,
  definition:
      'Endpoints or probes that report whether a service instance is alive and ready to receive traffic.',
  eli5Definition:
      "A pulse check before letting someone join a relay team; if there's no pulse, you don't hand them the baton.",
  technicalDefinition:
      'Liveness checks tell an orchestrator whether to restart a crashed/deadlocked process; readiness checks tell a load balancer whether to send it traffic; shallow checks catch crashes, while deep checks catch broader dependency failures but risk cascading false negatives if the checked dependency itself is flaky.',
  whyItExists: [
    'Load balancers need a fast, reliable signal of which instances can actually serve traffic',
    'Orchestrators need to know when to restart a stuck process automatically',
    "Prevents routing traffic to an instance that's still starting up or draining during shutdown",
  ],
  examples: [
    'Kubernetes liveness and readiness probes gating pod traffic and restarts',
    'An ALB target group deregistering an instance that fails its /health endpoint',
  ],
  whenNotToUse:
      'Do not make a liveness check depend on every downstream service. A dependency outage could restart healthy instances and amplify the incident.',
  tools: ['Route 53 health checks', 'Kubernetes probes'],
  color: 0xFF69E3C5,
);

const logAggregationPipeline = Concept(
  id: 'log-aggregation-pipeline',
  name: 'Log aggregation pipeline',
  category: ConceptCategory.observability,
  definition:
      'A pipeline that ships logs from thousands of hosts into a centralized, indexed store so engineers can search across the whole fleet instead of SSH-ing into individual machines.',
  eli5Definition:
      'Instead of visiting every branch of a store chain to read their individual notebooks, all notes get photographed and uploaded to one searchable binder.',
  technicalDefinition:
      'Agents on each host (Fluentd, Filebeat, Vector) tail log files or receive structured events, buffer them locally, and ship them to a collector that batches, parses, and indexes into a store like Elasticsearch or a columnar log store (Loki, ClickHouse). Backpressure and local disk buffering on the agent prevent a slow indexing tier from causing log loss or blocking the application under high log volume.',
  whyItExists: [
    'Debugging a distributed system by SSH-ing into hundreds of hosts individually does not scale',
    'Centralized, indexed logs make cross-service correlation during an incident possible',
    'Local buffering protects against log loss when the central pipeline is temporarily overloaded',
  ],
  examples: [
    'The ELK stack (Elasticsearch, Logstash, Kibana) centralizing application logs',
    "Grafana Loki's label-indexed log aggregation across a Kubernetes cluster",
  ],
  whenNotToUse:
      'Do not centralize unrestricted debug logs forever. Apply redaction, sampling, retention tiers, and access controls before volume and sensitivity become liabilities.',

  color: 0xFFFF8FAB,
);
