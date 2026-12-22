import '../concept.dart';

const capTheorem = Concept(
  id: 'cap-theorem',
  name: 'CAP theorem',
  category: ConceptCategory.interviewFundamentals,
  definition:
      'A theorem stating that a distributed system experiencing a network partition must choose between consistency and availability; it cannot guarantee both.',
  eli5Definition:
      'If two bank branches lose their phone line to each other during a storm, each branch must choose: stop serving customers until the line is back, or keep serving and risk disagreeing about balances later.',
  technicalDefinition:
      'Under a network partition, a distributed system must pick consistency (refusing requests that cannot be guaranteed consistent) or availability (serving requests using potentially stale or divergent local state); since partitions are unavoidable in real networks, CAP is really a forced choice between CP and AP during partitions, while PACELC extends the framework to the latency/consistency tradeoff even absent a partition.',
  whyItExists: [
    'Real networks experience partitions, so this tradeoff is unavoidable, not optional',
    'Forces explicit, deliberate design decisions instead of accidentally inconsistent behavior',
    'Different parts of the same product can make different choices',
  ],
  examples: [
    'DynamoDB and Cassandra defaulting to AP with tunable consistency',
    'Zookeeper and etcd choosing CP, refusing writes without a quorum',
  ],
  whenNotToUse:
      'Do not use CAP as a generic reason to label an entire product CP or AP. Evaluate the behavior of a specific operation during a network partition.',

  color: 0xFFC6F66A,
);

const backOfEnvelopeEstimation = Concept(
  id: 'back-of-envelope-estimation',
  name: 'Back-of-envelope estimation',
  category: ConceptCategory.interviewFundamentals,
  definition:
      "Quickly approximating a system's scale using rough numbers to sanity-check a design, rather than exact measurement.",
  eli5Definition:
      "Guessing how many jellybeans are in a jar by estimating the jar's volume and an average jellybean's size, instead of counting every single one.",
  technicalDefinition:
      'Interview-style estimation combines known reference numbers with stated assumptions to derive rough QPS, storage growth, and bandwidth needs, rounding aggressively to keep the arithmetic tractable; the goal is confirming a design is remotely plausible at the stated scale, not precision.',
  whyItExists: [
    'Rough scale numbers reveal whether a naive design will obviously fail',
    'Interviewers use it to see whether a candidate reasons quantitatively',
    'Sanity-checking storage/bandwidth early avoids designing a mismatched architecture',
  ],
  examples: [
    'Estimating daily tweet storage from DAU times tweets per day times average tweet size',
    "Sizing a URL shortener's key space from expected total URLs over five years",
  ],
  whenNotToUse:
      'Do not present rough estimates as measured capacity. State assumptions, include headroom, and validate critical numbers with load tests or production data.',

  color: 0xFF9DD8FF,
);

const latencyVsThroughput = Concept(
  id: 'latency-vs-throughput',
  name: 'Latency vs throughput',
  category: ConceptCategory.interviewFundamentals,
  definition:
      'Latency is the time to complete one request; throughput is how many requests a system completes per unit time; improving one can trade off against the other.',
  eli5Definition:
      'Latency is how long it takes one car to drive from A to B; throughput is how many cars per hour can pass through the same road.',
  technicalDefinition:
      'Batching improves throughput via amortized overhead but can increase per-request latency, since a request waits for its batch to fill; percentile latency (p50/p95/p99) matters more than averages because tail latency dominates user-perceived experience at scale.',
  whyItExists: [
    'Many optimizations improve one metric at the cost of the other',
    'Interviewers probe whether a candidate focuses on the metric that actually matters',
    'Tail latency, not average, usually determines real user experience at scale',
  ],
  examples: [
    'A Kafka producer batching messages to raise throughput at the cost of per-message latency',
    'A checkout API prioritizing low p99 latency over raw requests-per-second',
  ],
  whenNotToUse:
      'Do not maximize throughput by batching when the user-facing latency budget cannot tolerate waiting for a batch to fill.',

  color: 0xFFFFBF69,
);

const consistencyModels = Concept(
  id: 'consistency-models',
  name: 'Consistency models',
  category: ConceptCategory.interviewFundamentals,
  definition:
      'The set of formal guarantees a distributed system offers about when and in what order writes become visible to reads.',
  eli5Definition:
      'Strong consistency is a live phone call where you both hear the news together; eventual consistency is a text message everyone will eventually read, just not necessarily at the same moment.',
  technicalDefinition:
      'Strong consistency guarantees every read sees the latest write immediately, often at the cost of availability/latency; eventual consistency guarantees replicas converge given no new writes but allows a window of staleness; causal consistency guarantees causally related operations are seen in order everywhere, even if unrelated operations may be seen differently on different nodes.',
  whyItExists: [
    'Different features tolerate different amounts of staleness',
    'Choosing a weaker consistency model buys availability and lower latency where staleness is acceptable',
    'Naming the model precisely avoids the ambiguous, often-misused term consistent',
  ],
  examples: [
    'DynamoDB offering both eventually consistent and strongly consistent reads per request',
    "Git's causally consistent history, where commits always appear after their parent commits",
  ],
  whenNotToUse:
      'Do not require strong consistency for every read by default. Reserve its latency and availability cost for invariants that genuinely need it.',

  color: 0xFFFF8FAB,
);
