import '../concept.dart';

const idempotency = Concept(
  id: 'idempotency',
  name: 'Idempotency',
  category: ConceptCategory.reliability,
  definition:
      'A property where performing an operation multiple times has the same effect as performing it once.',
  eli5Definition:
      "Like a light switch you can flip to on as many times as you want; it's still just on, not extra-on.",
  technicalDefinition:
      "Idempotency is typically implemented with a client-generated idempotency key stored durably alongside the operation's result; a retry with the same key returns the original result instead of re-executing the side effect. HTTP PUT and DELETE are idempotent by spec; POST is not, which is why payment and order-creation APIs add explicit idempotency keys.",
  whyItExists: [
    'Networks are unreliable, so clients must retry without knowing if the first attempt succeeded',
    'At-least-once delivery in queues and event streams means consumers will see duplicates',
    'Without it, retries silently double-charge, double-ship, or double-count',
  ],
  examples: [
    "Stripe's Idempotency-Key header on payment intent creation",
    "A Kafka consumer using the event's unique ID as a database upsert key",
  ],
  whenNotToUse:
      'Do not reuse an idempotency key across distinct business operations. The key scope and retention window must match the operation it protects.',

  color: 0xFFBBA6FF,
);

const retriesAndBackoff = Concept(
  id: 'retries-and-backoff',
  name: 'Retries and backoff',
  category: ConceptCategory.reliability,
  definition:
      'Automatically re-attempting a failed operation, with increasing delay between attempts, instead of failing immediately or hammering the target continuously.',
  eli5Definition:
      "If a friend doesn't pick up, you don't call back every second; you wait a bit longer each time before trying again.",
  technicalDefinition:
      'Exponential backoff multiplies the delay after each failure (often capped) to give an overloaded or recovering service breathing room; adding random jitter prevents many clients from retrying in synchronized waves. Retries should be bounded and paired with idempotency, since retrying a non-idempotent operation risks duplicate effects.',
  whyItExists: [
    'Immediate retries against a struggling service make the outage worse, not better',
    'Jitter prevents synchronized retry storms across many clients',
    'Bounded retries with backoff give transient failures a chance to self-heal',
  ],
  examples: [
    "AWS SDKs' default exponential backoff with jitter on throttled API calls",
    'gRPC clients backing off retryable status codes like UNAVAILABLE',
  ],
  whenNotToUse:
      "Don't blindly retry non-idempotent operations without a dedup key; retries can turn one failure into a duplicate side effect.",

  color: 0xFF69E3C5,
);

const circuitBreaker = Concept(
  id: 'circuit-breaker',
  name: 'Circuit breaker',
  category: ConceptCategory.reliability,
  definition:
      'A pattern that stops calling a failing downstream dependency for a cooldown period, failing fast instead of piling up timeouts.',
  eli5Definition:
      'An electrical circuit breaker that trips and cuts power during a surge, instead of letting the wiring keep overheating.',
  technicalDefinition:
      'A circuit breaker tracks recent failure rate; once it crosses a threshold it opens and short-circuits calls immediately without hitting the network, then periodically allows a half-open trial request to check if the dependency has recovered before fully closing again.',
  whyItExists: [
    'Slow, failing dependencies otherwise consume threads/connections waiting on doomed calls',
    "Failing fast protects the caller's own capacity and latency budget",
    'Gives a struggling downstream service room to recover instead of being retried into the ground',
  ],
  examples: [
    'Netflix Hystrix pioneering the pattern for service-to-service calls',
    'Resilience4j circuit breakers wrapping calls to a flaky third-party payment API',
  ],
  whenNotToUse:
      'Do not wrap every local or reliably fast call in a circuit breaker. Use it around dependencies whose repeated failures would otherwise consume scarce resources.',
  tools: ['Resilience4j', 'AWS SDK retries'],
  color: 0xFFFFD166,
);

const bulkheadPattern = Concept(
  id: 'bulkhead-pattern',
  name: 'Bulkhead pattern',
  category: ConceptCategory.reliability,
  definition:
      "Isolating resources (thread pools, connections) per dependency so one failing dependency can't exhaust resources needed by unrelated calls.",
  eli5Definition:
      "A ship's hull is divided into separate watertight compartments, so a leak in one compartment doesn't sink the whole ship.",
  technicalDefinition:
      'Bulkheading assigns separate, bounded thread pools or connection pools per downstream dependency (or per tenant), so a slow or saturated dependency exhausts only its own pool instead of starving the shared pool every request depends on.',
  whyItExists: [
    'Shared resource pools let one misbehaving dependency starve every other call path',
    'Bounded per-dependency pools cap the blast radius of a single slow downstream',
    "Essential in multi-tenant systems so one noisy tenant can't degrade everyone else",
  ],
  examples: [
    "Hystrix's per-command thread pool isolation",
    'A service giving each downstream API its own bounded HTTP connection pool',
  ],
  whenNotToUse:
      'Adds operational complexity; not worth it for a service with only one or two low-risk dependencies.',
  tools: ['Kubernetes resource limits', 'Resilience4j bulkheads'],
  color: 0xFFEF6461,
);

const gracefulDegradation = Concept(
  id: 'graceful-degradation',
  name: 'Graceful degradation',
  category: ConceptCategory.reliability,
  definition:
      'Continuing to serve a reduced but still useful experience when part of a system is unavailable, instead of failing the entire request.',
  eli5Definition:
      'If the espresso machine breaks at a cafe, they still serve drip coffee instead of closing the whole shop.',
  technicalDefinition:
      'Graceful degradation means designing fallback paths; serving cached or default data, disabling a non-critical feature, or returning a partial response; when a non-critical dependency is down, guarded by circuit breakers and timeouts, so a single subsystem outage does not cascade into a full outage.',
  whyItExists: [
    'Not every feature on a page is equally critical to the core user journey',
    'Cascading failures often start with one non-critical dependency taking down the whole request',
    'Users tolerate a missing feature far better than a blank error page',
  ],
  examples: [
    "Amazon's product page still loading if the recommendations service is down",
    'A news feed showing cached posts if the ranking service times out',
  ],
  whenNotToUse:
      'Do not degrade correctness-critical operations such as authorization or ledger writes. Fail closed when a fallback would create unsafe or misleading state.',
  tools: ['CloudFront stale-while-revalidate', 'Fallback caches'],
  color: 0xFF8AC6D1,
);

const fencingToken = Concept(
  id: 'fencing-token',
  name: 'Fencing token',
  category: ConceptCategory.reliability,
  definition:
      'A monotonically increasing number issued each time a lock or leadership role changes hands, so downstream systems can reject stale writes from a previous holder.',
  eli5Definition:
      "A bouncer stamps a new, higher number on your hand each time you re-enter the club; if someone shows up with an old number, the doorman at the bar knows to refuse them even if they still think they're inside.",
  technicalDefinition:
      'When a client acquires a lock or lease, the lock service returns a token that strictly increases on every acquisition, such as a ZooKeeper zxid or an etcd revision. Redlock on Redis does not provide one. The client must send this token with every write to the protected resource, and the resource rejects any token lower than the highest one it has already seen. This closes the gap where a client whose lock expired (due to a GC pause or clock skew) keeps writing under the mistaken belief it still holds the lock.',
  whyItExists: [
    'A lock alone does not stop a client that assumes it still holds the lock after it has actually expired',
    'GC pauses and clock skew make "I still think I hold the lock" a real and common failure mode',
    'Without fencing, distributed locks provide an illusion of mutual exclusion, not an actual guarantee',
  ],
  examples: [
    "Google Chubby's sequence numbers used as fencing tokens for GFS lease holders",
    "etcd's revision numbers used to fence stale leaders in Kubernetes leader election",
  ],
  whenNotToUse:
      'Do not rely on a lock without fencing when an expired or paused holder can still reach the protected resource.',

  color: 0xFFBBA6FF,
);

const chaosEngineering = Concept(
  id: 'chaos-engineering',
  name: 'Chaos engineering',
  category: ConceptCategory.reliability,
  definition:
      'The discipline of deliberately injecting failures into a production or production-like system to surface weaknesses before real incidents do.',
  eli5Definition:
      'A fire drill where you actually set off the alarm and watch what people do, instead of just hoping the escape plan on paper works.',
  technicalDefinition:
      "Tools like Netflix's Chaos Monkey (random instance termination) and Gremlin (targeted latency, CPU, and network-partition injection) run controlled experiments with a defined hypothesis, blast radius, and rollback plan, typically starting in staging and graduating to production once confidence is built. The goal is to validate that redundancy, retries, and failover actually work under real failure conditions rather than only in the architecture diagram.",
  whyItExists: [
    'Redundancy that has never been tested under real failure is a hypothesis, not a guarantee',
    'Failures compound in ways architecture reviews rarely anticipate; chaos experiments find them safely, on your schedule',
    'Builds organizational muscle memory for on-call response before a real incident forces it',
  ],
  examples: [
    "Netflix's Chaos Monkey randomly terminating production instances during business hours",
    "Gremlin's game days injecting network latency between specific services to test timeout handling",
  ],
  whenNotToUse:
      "Don't run untested chaos experiments directly in production without a blast-radius limit and a rollback plan; that's just causing an outage, not learning from one.",

  color: 0xFFFF8FAB,
);

const connectionPoolExhaustion = Concept(
  id: 'connection-pool-exhaustion',
  name: 'Connection pool exhaustion',
  category: ConceptCategory.reliability,
  definition:
      'A failure mode where all connections in a fixed-size pool (to a database, cache, or downstream service) are checked out and in use, so new requests queue or fail outright.',
  eli5Definition:
      'A restaurant with only ten tables: once all ten are seated, the eleventh party waits at the door, no matter how much kitchen capacity is left.',
  technicalDefinition:
      "Connection pools (e.g. HikariCP, PgBouncer) cap concurrent connections to protect the downstream resource from being overwhelmed; under a load spike or a slow downstream query, connections are held longer than usual, the pool empties, and new callers block on pool.getConnection() until a configured timeout, which itself then cascades into request timeouts and retries that make the pressure worse. Correctly sizing a pool requires knowing the downstream's own max-connections limit, since many small services each running their own pool can collectively exceed it.",
  whyItExists: [
    'Databases and downstream services have a hard limit on concurrent connections they can serve well',
    'Unbounded connection creation under load can crash the downstream resource entirely',
    'A fixed pool provides backpressure; a visible, controlled failure point; instead of an invisible overload',
  ],
  examples: [
    'A Postgres instance hitting max_connections during a traffic spike because every service pod pool summed above the limit',
    'PgBouncer used as a connection multiplexer in front of Postgres specifically to avoid per-app-instance pool exhaustion',
  ],
  whenNotToUse:
      'Do not fix pool exhaustion only by increasing the pool. The database has a connection limit, and slow queries or leaked connections may be the real cause.',
  tools: ['RDS Proxy', 'PgBouncer'],
  color: 0xFFC6F66A,
);

const thunderingHerd = Concept(
  id: 'thundering-herd',
  name: 'Thundering herd',
  category: ConceptCategory.reliability,
  definition:
      'A surge where many clients or processes act at the exact same moment; reconnecting, retrying, or requesting; overwhelming a shared resource that could have handled them if spread out over time.',
  eli5Definition:
      'A power outage ends and every fridge, air conditioner, and appliance on the block switches back on in the same instant, tripping the breaker that could have handled them fine one at a time.',
  technicalDefinition:
      "Thundering herds arise whenever many independent actors share a trigger with no jitter: a fleet-wide restart reconnecting to a database simultaneously, every client's TTL-based cache entry expiring at the same wall-clock second, or a health check flapping and causing every load balancer to re-probe at once. Mitigations include adding random jitter to reconnect/retry delays, staggering restarts, and exponential backoff with decorrelated jitter so retries spread out over time instead of re-synchronizing.",
  whyItExists: [
    'Any shared timer, deploy, or outage recovery point naturally synchronizes many independent clients',
    'Fixed-interval retries and TTLs, without jitter, keep resynchronizing herds instead of dispersing them',
    'Capacity planning based on average load misses these synchronized-spike failure modes entirely',
  ],
  examples: [
    'A Kubernetes cluster-wide restart after a node pool upgrade causing every pod to reconnect to RDS in the same second',
    "AWS's recommended jittered exponential backoff specifically to prevent client fleets from retrying in lockstep",
  ],
  whenNotToUse:
      'Do not give every client the same retry delay. Coordinated retries recreate the spike, so use exponential backoff with jitter and an upper bound.',
  tools: ['Redis request coalescing', 'Jittered backoff'],
  color: 0xFF9DD8FF,
);

const memoryPressureEviction = Concept(
  id: 'memory-pressure-eviction',
  name: 'Memory pressure eviction',
  category: ConceptCategory.reliability,
  definition:
      "A container orchestrator's response to a node running low on memory, killing or rescheduling pods to protect the node from crashing entirely.",
  eli5Definition:
      'An overloaded lifeboat: the crew has to throw some cargo overboard, choosing the least essential first, to keep the boat itself from sinking with everyone on it.',
  technicalDefinition:
      "The Linux kernel's OOM killer picks a process to kill using a badness score once available memory is exhausted; Kubernetes tries to preempt this by having the kubelet proactively evict pods when node memory pressure crosses a configured eviction threshold, choosing pods exceeding their memory requests first, then ranking by priority class. A pod with no memory limit set can be OOM-killed abruptly with exit code 137, and if its restart is instant and its memory usage pattern is unchanged, it enters a crash-restart loop that itself adds load to the struggling node.",
  whyItExists: [
    'A single runaway process consuming all node memory can crash every other workload on that node if nothing intervenes',
    'Proactive eviction based on requests/limits gives predictable behavior instead of the kernel OOM killer picking arbitrarily',
    "Understanding it explains why 'my pod keeps restarting' incidents often trace back to memory limits, not application bugs",
  ],
  examples: [
    'A Kubernetes pod hitting exit code 137 (OOMKilled) because its memory limit was set below its actual peak usage',
    'A noisy-neighbor pod without a memory limit triggering node-level eviction of unrelated, well-behaved pods',
  ],
  whenNotToUse:
      'Do not set memory limits without profiling normal peaks. Limits that are too low create repeated evictions, while missing limits can destabilize the node.',
  tools: ['Kubernetes QoS classes', 'EKS node groups'],
  color: 0xFFFF8FAB,
);

const ledgerReconciliation = Concept(
  id: 'ledger-reconciliation',
  name: 'Ledger reconciliation',
  category: ConceptCategory.reliability,
  definition:
      'Periodically comparing two independent records of the same money movement (internal ledger vs. external processor) to catch and explain any mismatch.',
  eli5Definition:
      'Like balancing your checkbook against your bank statement at the end of the month to make sure both sides agree.',
  technicalDefinition:
      'Reconciliation jobs pull settlement files or APIs from external payment processors and diff them line-by-line against the internal double-entry ledger, matching on transaction ID and amount; unmatched or mismatched entries are routed to an exceptions queue for investigation rather than silently auto-corrected. This catches processor-side failures, race conditions in webhook processing, and currency/rounding discrepancies that unit tests never see.',
  whyItExists: [
    'Distributed systems can silently drop or duplicate a webhook that represents real money movement',
    'Processors and internal systems can disagree due to timing, retries, or partial failures',
    'Regulators and auditors require a documented process for catching and explaining discrepancies',
  ],
  examples: [
    "Stripe's reporting API used by merchants to reconcile payouts against internal order records",
    'A bank running nightly batch reconciliation between its core ledger and card network settlement files',
  ],
  whenNotToUse:
      'Do not use reconciliation to hide an unreliable ledger. It is a detection and repair control, not a substitute for immutable entries and balanced transactions.',

  color: 0xFFC6F66A,
);
