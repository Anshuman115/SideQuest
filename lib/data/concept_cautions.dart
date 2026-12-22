/// Editorial guidance used when a seed concept does not define its own
/// `whenNotToUse` text. Keeping this explicit prevents vague, universal advice.
const conceptCautions = <String, String>{
  'load-balancing':
      'Do not add a load balancer to a single-instance system that has no immediate availability or scaling need. It adds another operational layer without removing a bottleneck.',
  'rate-limiting':
      'Do not use one global limit for workloads with very different costs. A cheap read and an expensive export should not consume capacity as if they were equal.',
  'hot-partition':
      'Do not shard preemptively when measured traffic is balanced and the database still has ample headroom. Sharding makes queries and operations harder.',
  'database-replication':
      'Do not treat replicas as backups or as a substitute for recovery testing. Replication can copy corruption and accidental deletes immediately.',
  'read-replica-lag':
      'Do not route read-after-write flows to an asynchronous replica unless stale results are acceptable or the client can pin those reads to the writer.',
  'cache-aside':
      'Do not add cache-aside to low-traffic or strongly consistent reads when the database already meets the latency target. Invalidation complexity may cost more than it saves.',
  'cdn':
      'Do not cache private, rapidly changing, or authorization-sensitive responses at the edge without a carefully designed cache key and invalidation policy.',
  'cache-stampede':
      'Do not introduce locking or refresh coordination for cold keys. The coordination overhead is justified only for keys whose simultaneous misses can overload the origin.',
  'message-queue':
      'Do not use a queue when the caller requires an immediate result and the operation cannot be made asynchronous. A queue changes both latency and failure semantics.',
  'at-least-once-delivery':
      'Do not choose at-least-once processing for non-idempotent effects unless duplicates can be detected or compensated at the business boundary.',
  'exactly-once-semantics':
      'Do not assume an exactly-once guarantee extends beyond the system and transaction boundary that explicitly documents it.',
  'dead-letter-queue':
      'Do not use a dead-letter queue as permanent storage. Messages need ownership, alerts, diagnosis, replay rules, and a retention limit.',
  'raft-leader-election':
      'Do not implement Raft yourself for ordinary application coordination. Prefer a proven system such as etcd or Consul unless consensus is the product you are building.',
  'quorum-reads-writes':
      'Do not pay quorum latency when stale reads are harmless and availability matters more. Quorums also do not automatically resolve concurrent writes.',
  'idempotency':
      'Do not reuse an idempotency key across distinct business operations. The key scope and retention window must match the operation it protects.',
  'circuit-breaker':
      'Do not wrap every local or reliably fast call in a circuit breaker. Use it around dependencies whose repeated failures would otherwise consume scarce resources.',
  'graceful-degradation':
      'Do not degrade correctness-critical operations such as authorization or ledger writes. Fail closed when a fallback would create unsafe or misleading state.',
  'dns-resolution':
      'Do not rely on very short DNS TTLs as an instant failover mechanism. Resolvers and clients may cache longer, so critical failover needs additional controls.',
  'tcp-vs-udp':
      'Do not choose UDP merely because it is faster. If the application needs ordering, retransmission, or congestion control, those responsibilities still have to exist somewhere.',
  'tls-handshake':
      'Do not disable certificate validation to remove handshake failures or latency. Reuse connections and fix trust configuration instead.',
  'write-ahead-log':
      'Do not expose a write as durable before the required log record has reached the durability boundary promised to the caller.',
  'append-only-log':
      'Do not keep an append-only log forever without compaction, retention, or archival. Storage and replay time otherwise grow without bound.',
  'change-data-capture':
      'Do not use CDC as an undocumented replacement for domain events when consumers need stable business meaning rather than low-level row changes.',
  'api-gateway':
      'Do not put domain logic and every cross-service transformation in the gateway. It should not become a central monolith and deployment bottleneck.',
  'distributed-tracing':
      'Do not sample every trace at high traffic without a cost plan. Combine targeted sampling with metrics and logs rather than treating traces as the only signal.',
  'slis-and-slos':
      'Do not set an SLO from intuition alone. It should reflect user experience, business risk, dependency limits, and a realistic error budget.',
  'structured-logging':
      'Do not log secrets, credentials, payment data, or unrestricted personal data simply because structured logs are easy to search.',
  'health-checks':
      'Do not make a liveness check depend on every downstream service. A dependency outage could restart healthy instances and amplify the incident.',
  'oauth2-authorization':
      'Do not use OAuth 2.0 alone as proof of user identity. Use OpenID Connect when authentication and identity claims are required.',
  'encryption-at-rest':
      'Do not treat encryption at rest as protection from an application or account that already has legitimate decryption access. Authorization and key isolation still matter.',
  'ddos-protection':
      'Do not rely only on application rate limits for volumetric attacks. Traffic must be absorbed or filtered before it exhausts the application network path.',
  'cap-theorem':
      'Do not use CAP as a generic reason to label an entire product CP or AP. Evaluate the behavior of a specific operation during a network partition.',
  'back-of-envelope-estimation':
      'Do not present rough estimates as measured capacity. State assumptions, include headroom, and validate critical numbers with load tests or production data.',
  'latency-vs-throughput':
      'Do not maximize throughput by batching when the user-facing latency budget cannot tolerate waiting for a batch to fill.',
  'consistency-models':
      'Do not require strong consistency for every read by default. Reserve its latency and availability cost for invariants that genuinely need it.',
  'split-brain':
      'Do not solve split brain only with time-based leases when clocks, pauses, or delayed messages can let an old leader continue writing.',
  'service-discovery':
      'Do not build a custom discovery system when the deployment platform already provides a reliable registry and health-aware routing.',
  'sidecar-proxy':
      'Do not add a sidecar to every workload without measuring memory, CPU, latency, and operational cost. A shared or node-level proxy may be sufficient.',
  'clock-skew':
      'Do not use wall-clock timestamps alone to order distributed events or enforce correctness across machines.',
  'fencing-token':
      'Do not rely on a lock without fencing when an expired or paused holder can still reach the protected resource.',
  'canary-release':
      'Do not judge a canary only by aggregate error rate when the changed path serves a small segment. Choose metrics that actually exercise the release.',
  'feature-flags':
      'Do not leave temporary flags indefinitely. Every flag needs an owner, expiry plan, safe default, and cleanup after rollout.',
  'api-versioning':
      'Do not create a new API version for every additive change. Prefer backward-compatible evolution when old clients can safely ignore new fields.',
  'graphql-n-plus-one':
      'Do not add batching blindly when requests need different authorization or consistency rules. Keys may only be combined when those boundaries match.',
  'mtls':
      'Do not adopt mutual TLS without automated certificate issuance, rotation, revocation, and observability. Manual certificate operations will become an outage source.',
  'connection-pool-exhaustion':
      'Do not fix pool exhaustion only by increasing the pool. The database has a connection limit, and slow queries or leaked connections may be the real cause.',
  'thundering-herd':
      'Do not give every client the same retry delay. Coordinated retries recreate the spike, so use exponential backoff with jitter and an upper bound.',
  'container-orchestration':
      'Do not introduce a full orchestrator for a small, stable deployment unless its scheduling and recovery benefits justify the operational burden.',
  'memory-pressure-eviction':
      'Do not set memory limits without profiling normal peaks. Limits that are too low create repeated evictions, while missing limits can destabilize the node.',
  'multi-region-active-active':
      'Do not choose active-active writes when the product cannot define deterministic conflict rules or justify the consistency and operational complexity.',
  'geospatial-indexing':
      'Do not use one fixed cell size for every query. Dense cities and sparse regions often need different resolution or adaptive search expansion.',
  'client-side-prediction':
      'Do not let client prediction become authoritative for competitive or valuable state. The server must validate and reconcile outcomes.',
  'write-heavy-ingestion':
      'Do not update expensive secondary indexes synchronously for every event when the product can tolerate asynchronous aggregation or delayed visibility.',
  'reservation-hold-pattern':
      'Do not create holds without expiry, ownership, idempotency, and release handling. Abandoned holds can make available inventory appear sold out.',
  'batch-window-aggregation':
      'Do not batch urgent or individually actionable events merely to save writes. The batching window must fit the product latency requirement.',
  'recommendation-serving-layer':
      'Do not compute a complex recommendation model synchronously on every request when precomputation or a simpler fallback can meet the latency budget.',
  'content-moderation-pipeline':
      'Do not make an automated classifier the only authority for high-impact enforcement. Confidence thresholds, appeals, and human review may be required.',
  'ledger-reconciliation':
      'Do not use reconciliation to hide an unreliable ledger. It is a detection and repair control, not a substitute for immutable entries and balanced transactions.',
  'read-receipt-fan-out':
      'Do not store one row per reader and message when a monotonic conversation cursor can answer the product question.',
  'surge-pricing-calculation':
      'Do not react directly to noisy local ratios without minimum sample sizes, smoothing, safety limits, and abuse monitoring.',
  'log-aggregation-pipeline':
      'Do not centralize unrestricted debug logs forever. Apply redaction, sampling, retention tiers, and access controls before volume and sensitivity become liabilities.',
  'derived-thumbnail-generation':
      'Do not block the original upload on every derived image size unless those variants are required before the upload can be considered successful.',
  'experiment-assignment-service':
      'Do not change assignment keys or allocation rules mid-experiment without accounting for users who may switch variants and contaminate results.',
  'sync-conflict-detection':
      'Do not resolve every conflict with last-write-wins when concurrent edits can destroy meaningful user work.',
  'game-state-authority':
      'Do not trust client-reported competitive state as authoritative. Prediction can improve feel, but validation must remain server-side.',
  'dispatch-matching-algorithm':
      'Do not focus only on nearest distance. Pickup time, driver availability, fairness, batching, cancellations, and marketplace health may matter more.',
  'cron-scheduling-service':
      'Do not promise exactly-once job effects from a distributed scheduler alone. Use leases or claims plus idempotent execution at the side-effect boundary.',
};
