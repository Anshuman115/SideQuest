import 'architecture_diagram.dart';

/// Simplified teaching flows. They explain a valid design without claiming to
/// reproduce a proprietary production architecture.
const questArchitectures = <String, List<ArchitectureStep>>{
  'upi-double-tap': [
    ArchitectureStep(
      'Client',
      'Creates one stable idempotency key for the logical payment and reuses it on retries.',
    ),
    ArchitectureStep(
      'Payment API',
      'Validates that the same key is not reused with different payment parameters.',
    ),
    ArchitectureStep(
      'Transactional store',
      'Atomically claims the key and records the local payment state.',
    ),
    ArchitectureStep(
      'Processor and reconciler',
      'Forwards a stable reference where supported and reconciles ambiguous external outcomes.',
    ),
  ],
  'whatsapp-group': [
    ArchitectureStep(
      'Sender and message API',
      'Authenticates the sender and accepts one canonical message.',
    ),
    ArchitectureStep(
      'Message store',
      'Persists message content once under a stable message ID.',
    ),
    ArchitectureStep(
      'Membership and fan-out',
      'Resolves recipients and asynchronously creates pointers or delivery work where required.',
    ),
    ArchitectureStep(
      'Recipient delivery',
      'Delivers online or offline and records compact delivery or read state.',
    ),
  ],
  'celebrity-post': [
    ArchitectureStep(
      'CDN edge',
      'Serves cached media close to viewers and shields the origin from most media traffic.',
    ),
    ArchitectureStep(
      'Metadata cache',
      'Serves the hot post object with staggered expiry or stale-while-revalidate behavior.',
    ),
    ArchitectureStep(
      'Request coalescer',
      'Allows one refresh per local scope while concurrent callers reuse the result.',
    ),
    ArchitectureStep(
      'Origin store',
      'Remains authoritative and is protected by admission control during cold misses.',
    ),
  ],
  'rate-limiter-abuse': [
    ArchitectureStep(
      'Edge limiter',
      'Applies coarse IP, device, or network limits before expensive application work.',
    ),
    ArchitectureStep(
      'Tenant quota coordinator',
      'Uses shared atomic state, owner routing, or bounded token leases for a global tenant budget.',
    ),
    ArchitectureStep(
      'Policy decision',
      'Returns an allow or reject result with explicit failure and retry behavior.',
    ),
    ArchitectureStep(
      'Application service',
      'Processes only traffic that passed every relevant limit layer.',
    ),
  ],
  'url-shortener-collisions': [
    ArchitectureStep(
      'Shorten API',
      'Validates the destination and chooses a predictable or non-enumerable allocation policy.',
    ),
    ArchitectureStep(
      'Code allocator',
      'Allocates disjoint IDs or generates random tokens with collision retry.',
    ),
    ArchitectureStep(
      'Uniqueness boundary',
      'Routes by code and enforces that only one destination owns each code.',
    ),
    ArchitectureStep(
      'Redirect cache and store',
      'Serves hot redirects quickly while retaining an authoritative mapping.',
    ),
  ],
  'instagram-explore-fanout': [
    ArchitectureStep(
      'Post event',
      'Publishes a reference when an author creates a post.',
    ),
    ArchitectureStep(
      'Hybrid fan-out',
      'Pushes ordinary authors into timelines but defers very high-fanout authors.',
    ),
    ArchitectureStep(
      'Timeline candidates',
      'Stores precomputed candidate references for fast feed reads.',
    ),
    ArchitectureStep(
      'Read-time merge and rank',
      'Merges deferred candidates and ranks the final page for the reader.',
    ),
  ],
  'chat-presence-status': [
    ArchitectureStep(
      'Device sessions',
      'Represents each active device independently rather than equating one socket with one user.',
    ),
    ArchitectureStep(
      'Gateway heartbeats',
      'Refreshes leased sessions while balancing detection speed against battery and bandwidth.',
    ),
    ArchitectureStep(
      'Presence store',
      'Marks a user offline only after all authorized sessions expire.',
    ),
    ArchitectureStep(
      'Presence pub/sub',
      'Sends eventually consistent changes only to authorized subscribers.',
    ),
  ],
  'search-autocomplete-latency': [
    ArchitectureStep(
      'Prefix request',
      'Normalizes a short prefix and checks a cache for common queries.',
    ),
    ArchitectureStep(
      'Prefix index',
      'Uses a trie, FST, or edge-ngram structure to retrieve candidates efficiently.',
    ),
    ArchitectureStep(
      'Top-k ranker',
      'Ranks a bounded candidate set by relevance, popularity, and policy.',
    ),
    ArchitectureStep(
      'Freshness overlay',
      'Blends a small real-time trend set without rebuilding the full index.',
    ),
  ],
  'concert-seat-lock': [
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
  'database-leader-crash': [
    ArchitectureStep(
      'Current leader',
      'Appends a proposed command but acknowledges it only after the required commitment rule.',
    ),
    ArchitectureStep(
      'Replicated log',
      'Copies entries to followers while tracking their term and index.',
    ),
    ArchitectureStep(
      'Majority election',
      'Elects at most one new leader per term because voters grant one vote per term.',
    ),
    ArchitectureStep(
      'Committed state machine',
      'Applies only committed entries and may overwrite entries that were never committed.',
    ),
  ],
  'cache-cluster-resize': [
    ArchitectureStep(
      'Membership view',
      'Distributes a consistent view of active cache nodes and their virtual nodes.',
    ),
    ArchitectureStep(
      'Consistent hash ring',
      'Changes ownership for roughly the new node share instead of remapping every key.',
    ),
    ArchitectureStep(
      'Migration or warm-up',
      'Moves newly owned keys or accepts temporary misses while they warm.',
    ),
    ArchitectureStep(
      'Origin protection',
      'Coalesces cold misses so resizing does not overload the backing store.',
    ),
  ],
  'cdn-video-thumbnails': [
    ArchitectureStep(
      'Object store',
      'Keeps the authoritative thumbnail object under a stable versioned URL.',
    ),
    ArchitectureStep(
      'Origin or shield',
      'Serves a cold request and reduces duplicate origin fetches across edges.',
    ),
    ArchitectureStep(
      'CDN point of presence',
      'Caches the response according to its cache key and freshness policy.',
    ),
    ArchitectureStep(
      'Viewer',
      'Receives a nearby cached response when the object is warm at that edge.',
    ),
  ],
  'load-balancer-choice': [
    ArchitectureStep(
      'Client connection',
      'Carries transport and, when visible, application-protocol metadata.',
    ),
    ArchitectureStep(
      'L4 load balancer',
      'Routes using addresses, ports, protocol, and connection state.',
    ),
    ArchitectureStep(
      'L7 load balancer',
      'Parses protocols such as HTTP and can route by host, path, method, query, or headers.',
    ),
    ArchitectureStep(
      'Service pool',
      'Receives traffic according to health and routing policy.',
    ),
  ],
  'replica-failover-lag': [
    ArchitectureStep(
      'Primary commit',
      'Durably records the write and returns a version or log position.',
    ),
    ArchitectureStep(
      'Replication stream',
      'Transfers committed changes asynchronously or synchronously according to policy.',
    ),
    ArchitectureStep(
      'Replica apply',
      'May trail the writer even after receiving data, depending on apply progress.',
    ),
    ArchitectureStep(
      'Session-aware read router',
      'Pins or waits when the caller requires read-your-writes consistency.',
    ),
  ],
  'cap-theorem-checkout': [
    ArchitectureStep(
      'Regional request',
      'Attempts an inventory operation while some replicas may be unreachable.',
    ),
    ArchitectureStep(
      'Consistency boundary',
      'Requires quorum, one authoritative region, or a preallocated regional quota.',
    ),
    ArchitectureStep(
      'Pending response path',
      'Defers confirmation when the invariant cannot be checked safely.',
    ),
    ArchitectureStep(
      'Reconciliation',
      'Resolves accepted asynchronous work without representing pending inventory as final.',
    ),
  ],
  'cdc-search-index-sync': [
    ArchitectureStep(
      'PostgreSQL WAL',
      'Records committed row changes in database order.',
    ),
    ArchitectureStep(
      'CDC connector',
      'Reads changes and durable offsets, with possible replay after failure.',
    ),
    ArchitectureStep(
      'Durable event stream',
      'Buffers change events and exposes consumer lag.',
    ),
    ArchitectureStep(
      'Version-aware indexer',
      'Applies events idempotently and prevents old updates from replacing newer ones.',
    ),
  ],
  'distributed-trace-latency-spike': [
    ArchitectureStep(
      'Trace context',
      'Carries a trace ID and parent span across service boundaries.',
    ),
    ArchitectureStep(
      'Instrumented services',
      'Record timed spans around meaningful work and dependency calls.',
    ),
    ArchitectureStep(
      'Collector and trace store',
      'Samples, exports, and assembles spans into a request waterfall.',
    ),
    ArchitectureStep(
      'Correlated diagnosis',
      'Combines the slow segment with metrics, logs, database traces, or profiling.',
    ),
  ],
  'payment-gateway-circuit-breaker': [
    ArchitectureStep(
      'Payment request',
      'Carries a stable operation reference and a strict end-to-end deadline.',
    ),
    ArchitectureStep(
      'Bulkhead and breaker',
      'Bounds concurrent work and fails fast when recent dependency calls are unhealthy.',
    ),
    ArchitectureStep(
      'Payment provider',
      'May complete, fail, or leave an ambiguous outcome after a timeout.',
    ),
    ArchitectureStep(
      'Reconciliation path',
      'Checks unknown outcomes before retrying or changing providers.',
    ),
  ],
  'queue-backpressure-flood': [
    ArchitectureStep(
      'Producer admission control',
      'Slows or rejects new work when downstream capacity remains saturated.',
    ),
    ArchitectureStep(
      'Durable queue',
      'Absorbs finite bursts and exposes message age, lag, and retry pressure.',
    ),
    ArchitectureStep(
      'Bounded consumer fleet',
      'Scales within partition count and downstream connection limits.',
    ),
    ArchitectureStep(
      'Downstream service',
      'Defines the sustainable service rate and must be protected from consumer overload.',
    ),
  ],
  'webhook-exactly-once-illusion': [
    ArchitectureStep(
      'Webhook provider',
      'Retries when acknowledgement is missing or according to its delivery policy.',
    ),
    ArchitectureStep(
      'Idempotent handler',
      'Validates the event and atomically claims its stable event ID.',
    ),
    ArchitectureStep(
      'Local transaction and outbox',
      'Commits local state and pending external effects in one database transaction.',
    ),
    ArchitectureStep(
      'Idempotent effect worker',
      'Delivers external effects with retry and provider-specific idempotency where available.',
    ),
  ],
  'push-notification-fanout-storm': [
    ArchitectureStep(
      'Notification event',
      'Creates one logical campaign with stable identity and targeting rules.',
    ),
    ArchitectureStep(
      'Audience partitioner',
      'Splits recipients into durable, independently retryable delivery jobs.',
    ),
    ArchitectureStep(
      'Provider-specific workers',
      'Use adaptive concurrency and each provider supported token, batch, or topic interface.',
    ),
    ArchitectureStep(
      'APNs or FCM',
      'Accepts valid requests but does not guarantee immediate delivery to every device.',
    ),
  ],
  'two-phase-commit-vs-saga': [
    ArchitectureStep(
      'Saga coordinator or events',
      'Tracks a multi-service workflow without one shared transaction manager.',
    ),
    ArchitectureStep(
      'Service-local transactions',
      'Commit each service state change in an independent transaction.',
    ),
    ArchitectureStep(
      'Durable step events',
      'Advance the workflow with retry and idempotent handling.',
    ),
    ArchitectureStep(
      'Compensation or recovery',
      'Runs semantic compensations when possible and escalates irreversible failures.',
    ),
  ],
  'split-brain-leader-election': [
    ArchitectureStep(
      'Old leader partition',
      'May still believe it leads but cannot safely commit without a majority.',
    ),
    ArchitectureStep(
      'Majority partition',
      'Elects a candidate for a newer term using majority votes.',
    ),
    ArchitectureStep(
      'Commit quorum',
      'Commits only entries that satisfy the consensus commitment rules.',
    ),
    ArchitectureStep(
      'Term reconciliation',
      'Forces the old leader to step down after it observes a higher term.',
    ),
  ],
  'gossip-protocol-membership': [
    ArchitectureStep(
      'Local endpoint state',
      'Stores known members with generation and version metadata.',
    ),
    ArchitectureStep(
      'Selected peers',
      'Exchange only a bounded subset of membership updates each round.',
    ),
    ArchitectureStep(
      'Version merge',
      'Rejects stale endpoint state and spreads newer state epidemically.',
    ),
    ArchitectureStep(
      'Local failure detector',
      'Makes a local liveness judgment rather than a consensus decision.',
    ),
  ],
  'service-discovery-deploy-failure': [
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
  'service-mesh-sidecar-latency': [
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
  'clock-skew-lock-ttl': [
    ArchitectureStep(
      'Lease service',
      'Grants a time-bounded lease with a monotonically increasing fencing token.',
    ),
    ArchitectureStep(
      'Paused old holder',
      'May resume after its lease expired because of delay, suspension, or drift.',
    ),
    ArchitectureStep(
      'New holder',
      'Receives a newer lease and a higher fencing token.',
    ),
    ArchitectureStep(
      'Protected resource',
      'Rejects every operation carrying a token older than the latest accepted token.',
    ),
  ],
  'chaos-engineering-spof': [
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
  'blue-green-schema-break': [
    ArchitectureStep(
      'Expand schema',
      'Adds backward-compatible fields or tables before either application version needs them.',
    ),
    ArchitectureStep(
      'Blue and green versions',
      'Both operate safely against the expanded schema during overlap.',
    ),
    ArchitectureStep(
      'Backfill and validate',
      'Migrates historical data and proves it is complete before switching reads.',
    ),
    ArchitectureStep(
      'Contract later',
      'Removes old fields only after consumers and rollback targets have aged out.',
    ),
  ],
  'canary-release-regression': [
    ArchitectureStep(
      'Traffic router',
      'Sends a small but representative cohort to the candidate release.',
    ),
    ArchitectureStep(
      'Baseline and canary',
      'Run under comparable infrastructure and input conditions.',
    ),
    ArchitectureStep(
      'Guardrail analysis',
      'Compares enough samples across errors, latency, saturation, and business outcomes.',
    ),
    ArchitectureStep(
      'Promote or rollback',
      'Advances only when explicit acceptance criteria are satisfied.',
    ),
  ],
  'feature-flag-inconsistent-ux': [
    ArchitectureStep(
      'Canonical user context',
      'Uses the same account key and attributes on every platform.',
    ),
    ArchitectureStep(
      'Versioned flag rules',
      'Evaluates a stable key, salt, rule set, and configuration version.',
    ),
    ArchitectureStep(
      'SDK cache and updates',
      'Receives rules by streaming or polling and may briefly use stale configuration.',
    ),
    ArchitectureStep(
      'Evaluation telemetry',
      'Logs the context, version, matched rule, and reason for diagnosis.',
    ),
  ],
  'api-versioning-mobile-break': [
    ArchitectureStep(
      'Versioned mobile client',
      'Identifies its API version or capabilities on each request.',
    ),
    ArchitectureStep(
      'Compatibility layer',
      'Serves a response shape the client can parse safely.',
    ),
    ArchitectureStep(
      'Evolving service model',
      'Adds compatible fields or uses an adapter for breaking changes.',
    ),
    ArchitectureStep(
      'Version telemetry and sunset',
      'Measures remaining clients and enforces a communicated support policy.',
    ),
  ],
  'graphql-n-plus-one-scale': [
    ArchitectureStep(
      'GraphQL request',
      'Selects nested fields that may trigger many resolver calls.',
    ),
    ArchitectureStep(
      'Request-scoped loader',
      'Collects compatible keys without leaking cached data across requests.',
    ),
    ArchitectureStep(
      'Batched data query',
      'Fetches many records together and preserves key-to-result ordering.',
    ),
    ArchitectureStep(
      'Cost budget',
      'Bounds total resolver work even after batching removes N+1 calls.',
    ),
  ],
  'grpc-vs-rest-internal': [
    ArchitectureStep(
      'Typed client stub',
      'Applies a versioned Protobuf contract and request deadline.',
    ),
    ArchitectureStep(
      'HTTP/2 RPC transport',
      'Multiplexes calls and supports streaming where the workload needs it.',
    ),
    ArchitectureStep(
      'gRPC service',
      'Decodes compact messages and exposes typed RPC methods.',
    ),
    ArchitectureStep(
      'Compatibility policy',
      'Allows additive field evolution while preventing unsafe schema reuse.',
    ),
  ],
  'mtls-rotation-outage': [
    ArchitectureStep(
      'Certificate authority',
      'Issues workload identities through a managed root and intermediate chain.',
    ),
    ArchitectureStep(
      'Overlapping trust bundles',
      'Distribute new trust before old certificates or intermediates expire.',
    ),
    ArchitectureStep(
      'Sidecar certificate delivery',
      'Refreshes workload certificates and presents the valid chain to the proxy.',
    ),
    ArchitectureStep(
      'Peer verification',
      'Accepts both trust generations during rotation, then removes the old one.',
    ),
  ],
  'connection-pool-exhaustion-spike': [
    ArchitectureStep(
      'Request admission',
      'Bounds incoming database work before it creates an unbounded acquisition queue.',
    ),
    ArchitectureStep(
      'Application pool',
      'Reuses a fleet-wide connection budget and measures acquisition wait.',
    ),
    ArchitectureStep(
      'Database sessions',
      'Run short transactions and expose query time, hold time, and leaks.',
    ),
    ArchitectureStep(
      'Optional pooler',
      'Reduces idle client sessions or setup overhead without creating query capacity.',
    ),
  ],
  'thundering-herd-restart-storm': [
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
  'cold-start-serverless-latency': [
    ArchitectureStep(
      'Request burst',
      'Uses warm capacity first and may spill beyond provisioned environments.',
    ),
    ArchitectureStep(
      'Environment initialization',
      'Loads the runtime, package, extensions, and user initialization code.',
    ),
    ArchitectureStep(
      'Function execution',
      'Handles the request after initialization and may be reused later.',
    ),
    ArchitectureStep(
      'Provisioned capacity',
      'Reduces cold starts within its allocation but adds continuous cost.',
    ),
  ],
  'oom-pod-eviction-storm': [
    ArchitectureStep(
      'Scheduled pods',
      'Receive placement based partly on requested memory, not future peak usage.',
    ),
    ArchitectureStep(
      'Node memory pressure',
      'Crosses a kubelet eviction threshold as workloads and system processes consume memory.',
    ),
    ArchitectureStep(
      'Eviction ranking',
      'Considers request overage, Pod Priority, and relative overage for eligible pods.',
    ),
    ArchitectureStep(
      'Capacity controls',
      'Combine realistic requests, limits, reservations, priorities, and monitored headroom.',
    ),
  ],
  'multi-region-conflict-resolution': [
    ArchitectureStep(
      'Regional writers',
      'Accept concurrent updates while regions cannot communicate.',
    ),
    ArchitectureStep(
      'Versioned replication log',
      'Carries updates and their causal or logical metadata between regions.',
    ),
    ArchitectureStep(
      'Conflict detector',
      'Recognizes concurrent versions rather than silently assuming one happened later.',
    ),
    ArchitectureStep(
      'Domain merge policy',
      'Applies a deterministic merge, exposes a conflict, or routes to manual resolution.',
    ),
  ],
  'uber-dispatch-matching': [
    ArchitectureStep(
      'Location ingestion',
      'Maintains a recent, coarse view of available drivers by geographic area.',
    ),
    ArchitectureStep(
      'Candidate search',
      'Expands nearby cells until it finds a bounded set of eligible drivers.',
    ),
    ArchitectureStep(
      'Match scorer',
      'Ranks candidates using pickup time and marketplace constraints, not distance alone.',
    ),
    ArchitectureStep(
      'Offer and reservation',
      'Temporarily reserves a candidate and retries safely after rejection or timeout.',
    ),
  ],
  'netflix-recommendation-serving': [
    ArchitectureStep(
      'Offline feature pipeline',
      'Builds reusable user, item, and context features from historical events.',
    ),
    ArchitectureStep(
      'Candidate generation',
      'Retrieves a bounded set of plausible items using one or more models.',
    ),
    ArchitectureStep(
      'Online ranker',
      'Scores candidates with recent context under a strict latency budget.',
    ),
    ArchitectureStep(
      'Fallback and cache',
      'Serves safe popular or precomputed results when online dependencies fail.',
    ),
  ],
  'dropbox-sync-conflict': [
    ArchitectureStep(
      'Local change journals',
      'Record edits independently on offline devices.',
    ),
    ArchitectureStep(
      'Versioned metadata service',
      'Compares each upload against the base revision the device edited.',
    ),
    ArchitectureStep(
      'Conflict detector',
      'Recognizes concurrent edits instead of overwriting one silently.',
    ),
    ArchitectureStep(
      'Merge or conflict copy',
      'Merges compatible changes or preserves both versions for user resolution.',
    ),
  ],
  'mobile-game-leaderboard-scale': [
    ArchitectureStep(
      'Score submission',
      'Authenticates the player and validates that the result is plausible.',
    ),
    ArchitectureStep(
      'Partitioned ranking store',
      'Maintains ordered scores by season, region, or tournament.',
    ),
    ArchitectureStep(
      'Top-k materialization',
      'Caches popular leaderboard windows instead of sorting every read.',
    ),
    ArchitectureStep(
      'Rank query',
      'Returns global, nearby, or friend-relative rank with explicit freshness.',
    ),
  ],
  'distributed-cron-exactly-once-illusion': [
    ArchitectureStep(
      'Schedule store',
      'Persists due times and stable job identities.',
    ),
    ArchitectureStep(
      'Lease or claim',
      'Lets one worker own an attempt for a bounded period.',
    ),
    ArchitectureStep(
      'Idempotent executor',
      'Makes repeated attempts safe at the business side-effect boundary.',
    ),
    ArchitectureStep(
      'Attempt history',
      'Records completion, retries, expiry, and manual recovery state.',
    ),
  ],
  'payment-ledger-reconciliation-mismatch': [
    ArchitectureStep(
      'Immutable ledger',
      'Records balanced internal entries with stable transaction references.',
    ),
    ArchitectureStep(
      'Provider settlement feed',
      'Supplies independent external records and settlement status.',
    ),
    ArchitectureStep(
      'Reconciliation matcher',
      'Matches by stable keys, amount, currency, and expected timing.',
    ),
    ArchitectureStep(
      'Exception workflow',
      'Classifies discrepancies and routes safe repair or human investigation.',
    ),
  ],
  'ad-auction-latency-budget': [
    ArchitectureStep(
      'Ad opportunity',
      'Creates a request with a strict end-to-end auction deadline.',
    ),
    ArchitectureStep(
      'Parallel bidder calls',
      'Requests bounded bids concurrently with shorter per-bidder timeouts.',
    ),
    ArchitectureStep(
      'Eligibility and auction',
      'Filters invalid bids and selects a winner under policy and pricing rules.',
    ),
    ArchitectureStep(
      'Fallback response',
      'Returns a house ad or no ad rather than exceeding the page latency budget.',
    ),
  ],
  'content-moderation-upload-pipeline': [
    ArchitectureStep(
      'Upload quarantine',
      'Stores new media without making high-risk content immediately public.',
    ),
    ArchitectureStep(
      'Fast safety checks',
      'Runs known-hash, malware, and lightweight policy checks.',
    ),
    ArchitectureStep(
      'Async classifiers and review',
      'Applies deeper models and human review according to confidence and impact.',
    ),
    ArchitectureStep(
      'Policy decision and appeal',
      'Publishes, limits, or blocks content with an auditable appeal path.',
    ),
  ],
  'metrics-ingestion-downsampling': [
    ArchitectureStep(
      'Metric producers',
      'Emit bounded-cardinality samples with timestamps and labels.',
    ),
    ArchitectureStep(
      'Ingestion and partitioning',
      'Validates, batches, and routes time series by a stable key.',
    ),
    ArchitectureStep(
      'Recent raw store',
      'Keeps high-resolution data for short-term diagnosis.',
    ),
    ArchitectureStep(
      'Rollups and retention tiers',
      'Stores longer-term aggregates while expiring expensive raw samples.',
    ),
  ],
  'multiplayer-state-reconciliation': [
    ArchitectureStep(
      'Local prediction',
      'Applies player input immediately to hide network delay.',
    ),
    ArchitectureStep(
      'Input stream',
      'Sends sequenced commands to the authoritative server.',
    ),
    ArchitectureStep(
      'Authoritative simulation',
      'Validates input and advances the official game state.',
    ),
    ArchitectureStep(
      'Reconciliation',
      'Rewinds to server state and reapplies unacknowledged local inputs.',
    ),
  ],
  'ab-test-experiment-store': [
    ArchitectureStep(
      'Canonical subject key',
      'Identifies the same user or device consistently across requests.',
    ),
    ArchitectureStep(
      'Deterministic assignment',
      'Hashes the subject with an experiment salt into a stable allocation bucket.',
    ),
    ArchitectureStep(
      'Exposure logging',
      'Records when the subject actually encountered the variant.',
    ),
    ArchitectureStep(
      'Outcome analysis',
      'Joins exposures to metrics while checking sample ratio and guardrails.',
    ),
  ],
  'image-thumbnail-pipeline-scale': [
    ArchitectureStep(
      'Original upload',
      'Stores the source image durably and emits one versioned processing event.',
    ),
    ArchitectureStep(
      'Idempotent work queue',
      'Buffers variant jobs and retries transient failures safely.',
    ),
    ArchitectureStep(
      'Image workers',
      'Generate bounded derivative sizes under CPU and memory limits.',
    ),
    ArchitectureStep(
      'Object store and CDN',
      'Publishes immutable variants under cache-friendly keys.',
    ),
  ],
  'log-aggregation-at-scale': [
    ArchitectureStep(
      'Structured log producers',
      'Emit redacted events with stable fields and correlation identifiers.',
    ),
    ArchitectureStep(
      'Local agent and buffer',
      'Batches logs and survives short collector or network failures.',
    ),
    ArchitectureStep(
      'Ingestion pipeline',
      'Applies parsing, sampling, routing, and backpressure.',
    ),
    ArchitectureStep(
      'Indexed and archive tiers',
      'Keeps searchable recent data and cheaper long-term storage with retention controls.',
    ),
  ],
  'click-analytics-write-heavy-ingestion': [
    ArchitectureStep(
      'Click collector',
      'Accepts compact, validated events under a strict latency budget.',
    ),
    ArchitectureStep(
      'Durable event stream',
      'Partitions events for parallel processing and finite burst absorption.',
    ),
    ArchitectureStep(
      'Stream aggregation',
      'Builds time-windowed counters and handles late or duplicate events explicitly.',
    ),
    ArchitectureStep(
      'Analytics stores',
      'Separates raw event retention from fast aggregate queries.',
    ),
  ],
  'flash-sale-inventory-oversell': [
    ArchitectureStep(
      'Purchase request',
      'Carries a stable order identity through retries.',
    ),
    ArchitectureStep(
      'Atomic inventory boundary',
      'Transitions available stock only when quantity remains positive.',
    ),
    ArchitectureStep(
      'Reservation or order record',
      'Records ownership and expiry in the same correctness boundary.',
    ),
    ArchitectureStep(
      'Partitioned hot-path design',
      'Reduces single-row contention only while preserving the total inventory invariant.',
    ),
  ],
  'chat-read-receipts-at-scale': [
    ArchitectureStep(
      'Client viewport',
      'Tracks the highest contiguous message sequence the user has actually viewed.',
    ),
    ArchitectureStep(
      'Debounced cursor update',
      'Coalesces many viewed messages into one monotonic update.',
    ),
    ArchitectureStep(
      'Participant cursor store',
      'Persists one last-read position per user and conversation.',
    ),
    ArchitectureStep(
      'Seen-by query or cache',
      'Compares cursors with one message sequence and materializes hot lists when needed.',
    ),
  ],
  'surge-pricing-live-calculation': [
    ArchitectureStep(
      'Marketplace events',
      'Provide recent demand and available-supply signals with quality checks.',
    ),
    ArchitectureStep(
      'Geographic aggregation',
      'Groups signals into adaptive areas and rolling time windows.',
    ),
    ArchitectureStep(
      'Pricing policy',
      'Maps imbalance to a multiplier with smoothing, limits, and abuse controls.',
    ),
    ArchitectureStep(
      'Short-lived quote',
      'Presents a price with a defined expiry so confirmation behavior is predictable.',
    ),
  ],
  'notification-digest-batching': [
    ArchitectureStep(
      'Notification events',
      'Carry recipient, event type, actor, and a stable identity.',
    ),
    ArchitectureStep(
      'Per-recipient buffer',
      'Groups compatible events inside a short debounce window or count threshold.',
    ),
    ArchitectureStep(
      'Digest formatter',
      'Builds one meaningful summary while preserving urgent exceptions.',
    ),
    ArchitectureStep(
      'Push delivery',
      'Sends one idempotent digest and advances the aggregation window.',
    ),
  ],
};
