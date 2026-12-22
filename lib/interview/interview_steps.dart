class InterviewStep {
  const InterviewStep(this.label, this.prompt, this.starter, this.checkpoints);

  final String label;
  final String prompt;
  final String starter;
  final List<String> checkpoints;
}

/// Answers are stored by index, so add new steps only at the end.
const interviewSteps = <InterviewStep>[
  InterviewStep(
    'Requirements',
    'What must the system do? What is explicitly out of scope?',
    'Core flows:\n- ...\n\nOut of scope:\n- ...\n\nQuality targets:\n- ...',
    [
      'Core user flows and explicit exclusions',
      'Correctness or safety invariants',
      'Latency, availability, and durability expectations',
      'One clarifying question that changes the design',
    ],
  ),
  InterviewStep(
    'Scale',
    'Estimate users, requests per second, storage growth, and latency targets.',
    'Assumptions:\n- Daily users: ...\n- Busy-minute requests: ...\n- Request size: ...\n- Data kept for: ...',
    [
      'Daily and concurrent active users',
      'Average and peak read/write throughput',
      'Payload size, retention, and storage growth',
      'A stated peak factor and capacity headroom',
    ],
  ),
  InterviewStep(
    'APIs',
    'What are the two or three most important API calls?',
    'POST /...\nRequest: ...\nResponse: ...\nErrors and idempotency: ...',
    [
      'Request and response contracts',
      'Authentication, authorization, and abuse limits',
      'Idempotency, pagination, and error behavior',
      'Versioning or client compatibility',
    ],
  ),
  InterviewStep(
    'Data model',
    'What entities exist and what needs durable storage?',
    'Entity: ...\nPrimary key: ...\nImportant indexes: ...\nRetention: ...',
    [
      'Entities, primary keys, and access patterns',
      'Indexes and partition keys driven by those reads',
      'Source of truth and required consistency',
      'Retention, deletion, and lifecycle rules',
    ],
  ),
  InterviewStep(
    'High-level design',
    'Draw or describe the main request path and service boundaries.',
    'Client -> ... -> ... -> Storage\n\nAsync path: ...\nSource of truth: ...',
    [
      'End-to-end read and write paths',
      'Clear service and data ownership',
      'Synchronous versus asynchronous boundaries',
      'Caches, queues, and potential single points of failure',
    ],
  ),
  InterviewStep(
    'Deep dive',
    'Which component is most likely to become the bottleneck?',
    'Likely bottleneck: ...\nWhy: ...\nWhat I would change: ...\nMetric to watch: ...',
    [
      'A bottleneck justified by the scale estimate',
      'Partitioning, batching, or caching strategy',
      'Backpressure and overload behavior',
      'Metrics that prove whether the design works',
    ],
  ),
  InterviewStep(
    'Failure scenarios',
    'What happens when a dependency, region, or database node fails?',
    'Failure: ...\nDetection: ...\nUser impact: ...\nRecovery: ...',
    [
      'Timeouts, bounded retries, and idempotency',
      'Failover and data recovery behavior',
      'Partial failure and ambiguous outcome handling',
      'A safe degraded mode and an alerting signal',
    ],
  ),
  InterviewStep(
    'Trade-offs',
    'What did you optimise for and what did you deliberately give up?',
    'Decision: ...\nOptimises for: ...\nCosts: ...\nAlternative rejected: ...',
    [
      'The requirement that drove the decision',
      'At least one credible alternative',
      'Latency, consistency, availability, and cost impact',
      'How the design can evolve at ten times the scale',
    ],
  ),
];

const interviewTopics = [
  'Design WhatsApp',
  'Design Instagram Feed',
  'Design Uber',
  'Design YouTube',
  'Design Dropbox',
  'Design a URL Shortener',
  'Design Google Docs',
  'Design Ticketmaster',
];
