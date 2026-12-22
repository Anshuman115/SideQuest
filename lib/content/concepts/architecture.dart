import '../concept.dart';

const fanOutOnWrite = Concept(
  id: 'fan-out-on-write',
  name: 'Fan-out on write',
  category: ConceptCategory.architecture,
  definition:
      'Precomputing and distributing work to every recipient at write time, so reads later stay fast because the work is already done.',
  eli5Definition:
      "A newsletter printer that stuffs every subscriber's mailbox the moment an issue goes to press, instead of making each subscriber walk to the printing plant to get their copy.",
  technicalDefinition:
      'On a write event, a fan-out worker enumerates the recipient set and writes a per-recipient entry, trading write amplification (one event becomes N writes) for O(1) reads later. The alternative, fan-out on read, merges content at read time; a hybrid is common, doing fan-out-on-write for most users and fan-out-on-read for accounts with huge follower counts.',
  whyItExists: [
    'Read paths happen far more often than writes for most users',
    'Precomputing at write time keeps the hot read path a simple O(1) lookup',
    'Avoids expensive per-read merge-and-sort across thousands of followed accounts',
  ],
  examples: [
    "Twitter's original timeline fan-out to follower inboxes on tweet",
    'A chat app fan-out to a delivery queue per group member on message send',
  ],
  whenNotToUse:
      'Fan-out on write becomes prohibitively expensive for accounts with millions of followers; a hybrid or read-time merge is usually applied for those cases.',
  tools: ['SNS fan-out', 'Kafka topics'],
  color: 0xFFEF6461,
);

const eventDrivenArchitecture = Concept(
  id: 'event-driven-architecture',
  name: 'Event-driven architecture',
  category: ConceptCategory.architecture,
  definition:
      'An architectural style where services communicate by publishing and reacting to events rather than calling each other directly.',
  eli5Definition:
      'Instead of every store calling every other store to say it sold an item, each store just posts a note on a shared board, and anyone interested reads the board.',
  technicalDefinition:
      'Producers publish domain events to a broker without knowing which consumers exist; consumers subscribe independently and react, enabling loose coupling, independent scaling, and easy addition of new consumers without touching the producer. The tradeoff is harder end-to-end tracing, eventual consistency, and the need for idempotent, order-tolerant consumers.',
  whyItExists: [
    'Direct service-to-service calls create tight coupling and cascading failure risk',
    'New consumers can subscribe to existing events without any producer changes',
    'Naturally supports async workflows and audit trails of what happened, in order',
  ],
  examples: [
    'An e-commerce OrderPlaced event triggering inventory, billing, and notification services independently',
    "Uber's event-driven pipeline feeding pricing, fraud detection, and analytics off the same trip events",
  ],
  whenNotToUse:
      "Adds debugging and consistency complexity that isn't worth it for a simple, synchronous request/response workflow with one clear caller and callee.",
  tools: ['EventBridge', 'Kafka'],
  color: 0xFF8AC6D1,
);

const changeDataCapture = Concept(
  id: 'change-data-capture',
  name: 'Change data capture',
  category: ConceptCategory.architecture,
  definition:
      "Capturing row-level insert/update/delete events from a database's transaction log and streaming them to other systems in near real time.",
  eli5Definition:
      "Instead of periodically re-scanning an entire ledger for changes, someone reads over the accountant's shoulder and reports each new line the moment it is written.",
  technicalDefinition:
      "CDC tools (Debezium, AWS DMS) tail a database's WAL or binlog and emit a structured event per row change, avoiding the load and staleness of periodic batch polling; this feeds downstream search indexes, caches, data warehouses, or other services in near real time without changing the source application's write path.",
  whyItExists: [
    'Batch polling for changes is slow, resource-intensive, and easily misses rapid updates',
    'Reading the transaction log adds zero extra load or code to the source application',
    'Keeps downstream systems close to real-time consistent with the database',
  ],
  examples: [
    'Debezium streaming Postgres/MySQL row changes into Kafka topics',
    'Keeping an Elasticsearch search index in sync with a Postgres products table',
  ],
  whenNotToUse:
      'Do not use CDC as an undocumented replacement for domain events when consumers need stable business meaning rather than low-level row changes.',
  tools: ['AWS DMS CDC', 'Debezium'],
  color: 0xFFB8B8FF,
);

const microservices = Concept(
  id: 'microservices',
  name: 'Microservices',
  category: ConceptCategory.architecture,
  definition:
      'An architectural style that splits an application into small, independently deployable services, each owning its own data and responsibility.',
  eli5Definition:
      'Instead of one giant department doing everything for a company, you have separate specialized teams, each with its own budget and files, that coordinate over agreed contracts.',
  technicalDefinition:
      'Each microservice owns its data store and is deployed, scaled, and released independently, communicating over the network rather than in-process calls; this buys independent scaling and team autonomy at the cost of network latency, distributed debugging, data consistency across services, and significant operational overhead.',
  whyItExists: [
    'Lets independent teams deploy and scale their piece without coordinating a monolith release',
    "Failure and load in one service don't necessarily take down unrelated services",
    'Enables using different tech stacks or datastores suited to each service',
  ],
  examples: [
    "Amazon's service-oriented architecture behind amazon.com",
    "Netflix's hundreds of microservices behind its streaming and recommendation platform",
  ],
  whenNotToUse:
      "A young product with one small team is usually better served by a modular monolith; microservices' operational tax often outweighs its benefits before you have real scaling or team-boundary pain.",
  tools: ['Amazon ECS', 'Amazon EKS'],
  color: 0xFFC6F66A,
);

const apiGateway = Concept(
  id: 'api-gateway',
  name: 'API gateway',
  category: ConceptCategory.architecture,
  definition:
      'A single entry point that sits in front of backend services, handling routing, authentication, rate limiting, and cross-cutting concerns for API traffic.',
  eli5Definition:
      "A hotel concierge desk; guests don't wander into every department themselves; the concierge checks their ID, points them to the right department, and handles common requests centrally.",
  technicalDefinition:
      'An API gateway (Kong, AWS API Gateway, Envoy) terminates client connections and TLS, authenticates requests, applies rate limits and request/response transformation, and routes to the appropriate backend or microservice, centralizing cross-cutting concerns so individual services do not each reimplement auth and throttling.',
  whyItExists: [
    'Centralizes auth, rate limiting, and TLS termination instead of duplicating them in every microservice',
    'Gives a single stable public contract even as backend services are split, merged, or renamed',
    'Enables cross-cutting policy changes without touching every service',
  ],
  examples: [
    'Kong or Amazon API Gateway fronting a microservices fleet',
    "Netflix's Zuul routing edge traffic to the right internal service",
  ],
  whenNotToUse:
      'Do not put domain logic and every cross-service transformation in the gateway. It should not become a central monolith and deployment bottleneck.',
  tools: ['Amazon API Gateway', 'Cloudflare API Gateway'],
  color: 0xFF9DD8FF,
);

const serviceDiscovery = Concept(
  id: 'service-discovery',
  name: 'Service discovery',
  category: ConceptCategory.architecture,
  definition:
      'The mechanism by which services find the current network location of other services, since instances are added, removed, and rescheduled constantly.',
  eli5Definition:
      'Like a company directory that updates automatically when someone changes desks, so you always dial the right extension instead of memorizing it once and having it go stale.',
  technicalDefinition:
      'Client-side discovery (e.g. Netflix Eureka, Consul) has callers query a registry directly and load-balance themselves; server-side discovery (e.g. Kubernetes Services, AWS ELB) puts a proxy or DNS entry in front so callers never see individual instance addresses. Instances register on startup and are deregistered via health checks or TTL expiry, and stale entries during a deploy are a common source of failed requests.',
  whyItExists: [
    'Container orchestrators reschedule instances to different IPs constantly, so static configuration goes stale immediately',
    'Auto-scaling means the set of valid targets changes throughout the day',
    'Removes the need to hardcode or manually update downstream addresses',
  ],
  examples: [
    'Kubernetes Service objects resolving a stable DNS name to healthy pod IPs',
    'HashiCorp Consul with health-checked service catalog entries',
  ],
  whenNotToUse:
      'Do not build a custom discovery system when the deployment platform already provides a reliable registry and health-aware routing.',
  tools: ['ECS Cloud Map', 'Kubernetes Services'],
  color: 0xFFFF8FAB,
);

const serviceMesh = Concept(
  id: 'service-mesh',
  name: 'Service mesh',
  category: ConceptCategory.architecture,
  definition:
      'An infrastructure layer that handles service-to-service traffic; routing, retries, mTLS, and observability; via sidecar proxies instead of application code.',
  eli5Definition:
      'Like giving every employee a personal assistant who handles all their phone calls; routing, translating, and logging; so the employee just talks and the assistant deals with the plumbing.',
  technicalDefinition:
      'A service mesh like Istio or Linkerd injects a sidecar proxy (typically Envoy) next to every service instance; all traffic flows through the sidecar, which enforces mTLS, retries, timeouts, circuit breaking, and traffic splitting, controlled centrally by a control plane. This moves cross-cutting networking concerns out of application code, at the cost of an extra network hop and additional operational complexity.',
  whyItExists: [
    'Reimplementing retries, mTLS, and load balancing in every service language/framework is duplicated and error-prone',
    'Centralizing traffic policy (canary splits, circuit breakers) lets platform teams change behavior without redeploying services',
    'Uniform mTLS and tracing across hundreds of services needs to be enforced infrastructurally, not by convention',
  ],
  examples: [
    "Istio's Envoy sidecars enforcing mTLS between all pods in a Kubernetes cluster",
    'Linkerd providing automatic retries and golden-metric dashboards without app code changes',
  ],
  whenNotToUse:
      'Overkill for a handful of services; the added latency, resource overhead, and control-plane complexity outweigh the benefits until you have real multi-team, multi-service traffic policy needs.',
  tools: ['Istio', 'AWS App Mesh'],
  color: 0xFF69E3C5,
);

const sidecarProxy = Concept(
  id: 'sidecar-proxy',
  name: 'Sidecar proxy',
  category: ConceptCategory.architecture,
  definition:
      'A separate process deployed alongside a service instance that intercepts its network traffic to add cross-cutting behavior without touching application code.',
  eli5Definition:
      'A translator who stands next to you in every meeting, handling the actual talking so you can focus on your job; you just tell them what you want to say.',
  technicalDefinition:
      'A sidecar (e.g. Envoy in Istio, or an Envoy/linkerd2-proxy pair) runs in the same pod or host as the application and transparently intercepts inbound/outbound traffic via iptables rules or a local proxy port, applying TLS termination, retries, and metrics collection. Every hop through a sidecar adds serialization and proxy-processing latency, typically single-digit milliseconds, which is the direct cause of service mesh tax.',
  whyItExists: [
    'Lets networking logic be upgraded independently of application deploys',
    'Standardizes telemetry and security across polyglot services',
    'Keeps application code free of retry/TLS/tracing boilerplate',
  ],
  examples: [
    'Envoy proxy running as a sidecar container in every Istio-managed Kubernetes pod',
    'AWS App Mesh injecting Envoy sidecars into ECS tasks',
  ],
  whenNotToUse:
      'Do not add a sidecar to every workload without measuring memory, CPU, latency, and operational cost. A shared or node-level proxy may be sufficient.',
  tools: ['Envoy', 'Istio sidecar'],
  color: 0xFFC6F66A,
);

const blueGreenDeployment = Concept(
  id: 'blue-green-deployment',
  name: 'Blue-green deployment',
  category: ConceptCategory.architecture,
  definition:
      'A release strategy that runs two full production environments; one live, one idle; and switches all traffic over at once when the new version is ready.',
  eli5Definition:
      "Like having a stunt double fully rehearsed and in costume backstage, then swapping them in for the live actor the instant the cue is given, instead of changing the actor's costume mid-scene.",
  technicalDefinition:
      "The 'green' environment runs the new version fully provisioned and warmed up while 'blue' serves live traffic; a load balancer or DNS cutover flips all traffic to green atomically, and blue is kept running briefly for instant rollback. Database schema compatibility across both versions is the hard part; if green's schema migration is not backward compatible, blue (still receiving late in-flight requests, or serving as rollback target) breaks against the new schema.",
  whyItExists: [
    'Gives an instant, low-risk rollback path; just flip traffic back to blue',
    'Avoids the mixed-version-in-flight state that a rolling deploy has, useful when versions cannot safely coexist',
    'Lets you fully warm caches and run smoke tests on green before any real user sees it',
  ],
  examples: [
    'AWS Elastic Beanstalk blue-green environment swaps via CNAME',
    'Kubernetes blue-green via two full Deployments and a Service selector flip',
  ],
  whenNotToUse:
      'Expensive for large stateful fleets since it requires double the infrastructure running simultaneously; a rolling or canary deploy is cheaper when instant full rollback is not essential.',
  tools: ['ECS blue-green deployments', 'Argo Rollouts'],
  color: 0xFF69E3C5,
);

const canaryRelease = Concept(
  id: 'canary-release',
  name: 'Canary release',
  category: ConceptCategory.architecture,
  definition:
      'A deploy strategy that routes a small percentage of real traffic to a new version first, expanding the rollout only if key metrics stay healthy.',
  eli5Definition:
      'Named for canaries miners carried underground; if the canary showed distress from bad air, miners retreated before anyone else was harmed.',
  technicalDefinition:
      'A canary deploy sends a small slice of production traffic (often 1-5%) to the new version while the majority still hits the stable version, comparing error rates, latency, and business metrics between the two cohorts before progressively increasing the canary percentage. Automated canary analysis (e.g. Kayenta at Netflix, Spinnaker pipelines) can halt or roll back automatically if the new version regresses on defined metrics.',
  whyItExists: [
    'Limits the blast radius of a bad deploy to a small fraction of users instead of everyone at once',
    'Real production traffic surfaces issues that staging and load tests miss',
    'Gives statistically meaningful before/after comparison instead of an all-or-nothing bet',
  ],
  examples: [
    'Netflix Spinnaker pipelines running automated canary analysis before promoting a release',
    "Google's canary deployments comparing new binary error rates against a control group before global rollout",
  ],
  whenNotToUse:
      'Do not judge a canary only by aggregate error rate when the changed path serves a small segment. Choose metrics that actually exercise the release.',
  tools: ['AWS CodeDeploy canary', 'Argo Rollouts'],
  color: 0xFFC6F66A,
);

const featureFlags = Concept(
  id: 'feature-flags',
  name: 'Feature flags',
  category: ConceptCategory.architecture,
  definition:
      'A mechanism to turn a feature on or off, or roll it out to a subset of users, without deploying new code.',
  eli5Definition:
      'A light switch wired into the wall during construction, so you can decide later; without rewiring anything; whether the light is on, off, or only on in certain rooms.',
  technicalDefinition:
      'Flag values are evaluated at runtime by a client SDK against a targeting rule set (percentage rollout, user attributes, or explicit allow-lists) fetched from a flag service like LaunchDarkly or a self-hosted flag store; because different clients can fetch or cache the rule set at different times, users can transiently see different flag states than what the dashboard shows, producing an inconsistent-but-expected experience during rollout.',
  whyItExists: [
    'Decouples code deployment from feature release, so a risky feature can be dark-launched and turned on gradually',
    'Enables targeted rollouts (internal users first, then 1%, then 100%) without redeploying',
    'Provides an instant kill switch to disable a broken feature without a rollback deploy',
  ],
  examples: [
    'LaunchDarkly percentage rollout gradually exposing a new checkout flow',
    'A GitHub-style internal-dogfooding flag exposing a feature only to employees first',
  ],
  whenNotToUse:
      'Do not leave temporary flags indefinitely. Every flag needs an owner, expiry plan, safe default, and cleanup after rollout.',
  tools: ['LaunchDarkly', 'AWS AppConfig'],
  color: 0xFF9DD8FF,
);

const apiVersioning = Concept(
  id: 'api-versioning',
  name: 'API versioning',
  category: ConceptCategory.architecture,
  definition:
      'A strategy for evolving an API over time; via URL paths, headers, or content negotiation; without breaking clients that have not upgraded.',
  eli5Definition:
      'A restaurant that keeps the old menu available at the counter even after printing a new one, because some regular customers still order from memory off the old one.',
  technicalDefinition:
      'Common strategies are URI versioning (/v1/, /v2/), header-based versioning (an Accept-Version header), and additive-only schema evolution (only adding optional fields, never removing or renaming). Mobile clients are the hardest case because app store review cycles and user update laziness mean old app versions calling an old API contract can remain in the wild for years, requiring the backend to support multiple versions concurrently far longer than a web client would need.',
  whyItExists: [
    'Clients cannot all upgrade the instant a backend changes, especially mobile apps subject to app store review and user update lag',
    'Breaking changes without versioning turn a backend deploy into an outage for old clients',
    'Lets a team deprecate and sunset an old contract on a controlled timeline instead of an emergency one',
  ],
  examples: [
    "Stripe's dated API versions (e.g. 2023-10-16) pinned per account to avoid surprise breaking changes",
    'Twitter/X maintaining v1.1 and v2 REST APIs concurrently for years during migration',
  ],
  whenNotToUse:
      'Do not create a new API version for every additive change. Prefer backward-compatible evolution when old clients can safely ignore new fields.',
  tools: ['API Gateway stages', 'OpenAPI'],
  color: 0xFFFFBF69,
);

const graphqlNPlusOne = Concept(
  id: 'graphql-n-plus-one',
  name: 'GraphQL N+1 problem',
  category: ConceptCategory.architecture,
  definition:
      'A performance bug where resolving a list of N items in a GraphQL query triggers one extra database or service call per item, instead of one batched call.',
  eli5Definition:
      "Asking for a class list, then walking to each student individually to ask their grade instead of asking the school once for everyone's grades at once.",
  technicalDefinition:
      'GraphQL resolvers execute independently per field per object by default, so a query for 50 posts each resolving an `author` field triggers 50 separate author lookups unless batched. The standard fix is the Dataloader pattern: within a single request tick, individual load calls are collected and coalesced into one batched database query (e.g. one `WHERE id IN (...)`) before being distributed back to each waiting resolver, cutting 51 queries down to 2.',
  whyItExists: [
    "GraphQL's per-field resolver model, which is what gives it its flexibility, resolves each field independently by default with no built-in batching",
    'Nested, client-driven queries can silently create exponential fan-out with deep object graphs',
    'Understanding it is a baseline requirement for anyone shipping a GraphQL API at any real scale',
  ],
  examples: [
    "Facebook's Dataloader library, built specifically to solve this in their own GraphQL rollout",
    'A GitHub GraphQL API query for 100 repos each resolving contributors triggering 100 separate calls without batching',
  ],
  whenNotToUse:
      'Do not add batching blindly when requests need different authorization or consistency rules. Keys may only be combined when those boundaries match.',
  tools: ['Apollo DataLoader', 'AWS AppSync'],
  color: 0xFFBBA6FF,
);

const coldStartLatency = Concept(
  id: 'cold-start-latency',
  name: 'Cold start latency',
  category: ConceptCategory.architecture,
  definition:
      'The extra delay a serverless function or container incurs on its first invocation after being idle, while its runtime is provisioned from scratch.',
  eli5Definition:
      "Starting a car that's been sitting all winter takes longer than one that's already idling; the engine has to warm up before it can actually drive.",
  technicalDefinition:
      'A cold start involves the platform allocating a new execution environment, downloading and unpacking the deployment package, initializing the language runtime, and running any module-level initialization code before the handler executes; AWS Lambda cold starts range from tens of milliseconds (compiled languages, small packages) to several seconds (JVM with a large classpath). Lambda creates its VPC network interfaces when a function is first attached and then reuses them, so a VPC no longer means a new interface for each cold start. Provisioned concurrency (keeping a pool of pre-warmed instances) and smaller deployment packages are the standard mitigations, at the cost of paying for idle capacity.',
  whyItExists: [
    'Serverless platforms scale to zero to save cost, which means the first request after idle has no warm runtime waiting',
    'Runtime and dependency initialization (especially JVM class loading or large ML model loads) has a genuinely non-trivial fixed cost',
    'Understanding it is essential to deciding whether serverless fits a latency-sensitive workload',
  ],
  examples: [
    'AWS Lambda cold starts stretching to seconds for a large Java function',
    'Provisioned Concurrency on Lambda keeping a fixed number of pre-initialized instances to eliminate cold starts for latency-critical paths',
  ],
  whenNotToUse:
      'Poor fit for consistently latency-critical, high-throughput paths (e.g. a hot trading API) where the cost of provisioned concurrency approaches that of just running a warm server fleet.',
  tools: ['AWS Lambda Provisioned Concurrency', 'Cloud Run min instances'],
  color: 0xFFFFBF69,
);

const containerOrchestration = Concept(
  id: 'container-orchestration',
  name: 'Container orchestration',
  category: ConceptCategory.architecture,
  definition:
      'A system that automates deploying, scheduling, scaling, healing, and networking containers across a cluster of machines.',
  eli5Definition:
      'An air traffic controller who decides which runway (machine) each plane (container) lands on, reroutes planes when a runway closes, and calls in more planes when demand spikes.',
  technicalDefinition:
      'Kubernetes is the dominant orchestrator: it schedules pods onto nodes based on declared CPU/memory requests and constraints, restarts or reschedules pods on failure, and exposes declarative primitives (Deployments, Services, ConfigMaps) that reconcile actual cluster state toward desired state continuously. The kubelet on each node enforces resource limits and will evict or OOM-kill pods that exceed their memory limit, and the scheduler avoids overcommitting nodes based on requested (not necessarily used) resources.',
  whyItExists: [
    'Manually placing and restarting containers across dozens or thousands of machines does not scale operationally',
    'Automated healing (restarting crashed containers, rescheduling off failed nodes) reduces on-call burden',
    'Declarative desired-state models make deployments reproducible and auditable',
  ],
  examples: [
    'Kubernetes rescheduling pods off a node that fails its node-level health check',
    'AWS ECS with Fargate handling container placement without exposing the underlying EC2 instances at all',
  ],
  whenNotToUse:
      'Do not introduce a full orchestrator for a small, stable deployment unless its scheduling and recovery benefits justify the operational burden.',
  tools: ['Amazon EKS', 'Kubernetes'],
  color: 0xFFBBA6FF,
);

const fanOutOnRead = Concept(
  id: 'fan-out-on-read',
  name: 'Fan-out on read',
  category: ConceptCategory.architecture,
  definition:
      'Building a feed by querying and merging content from followed accounts at request time, instead of pre-computing it on write.',
  eli5Definition:
      'Instead of pre-packing a lunchbox every time a friend cooks something, you walk around and collect a plate from each friend right when you get hungry.',
  technicalDefinition:
      'Fan-out on read defers feed assembly to request time: the read path fetches recent posts from every followed author (often via a scatter-gather across shards) and merges them by recency or rank. It avoids the write amplification of fan-out on write for accounts with huge follower counts, at the cost of higher read latency and repeated computation for popular timelines.',
  whyItExists: [
    'Fan-out on write becomes prohibitively expensive when an account has millions of followers',
    'Read-time assembly lets ranking change per request without rewriting stored feeds',
    'It avoids wasting storage and write capacity on feeds nobody ever opens',
  ],
  examples: [
    "Twitter's hybrid timeline falling back to read-time fan-out for celebrity accounts",
    "A niche forum computing each user's feed on page load instead of maintaining per-user feed tables",
  ],
  whenNotToUse:
      'Poor fit for read-heavy consumer feeds with modest follower counts, where pre-computed fan-out on write keeps read latency low and predictable.',
  tools: ['DynamoDB timeline reads', 'OpenSearch queries'],
  color: 0xFFC6F66A,
);

const clientSidePrediction = Concept(
  id: 'client-side-prediction',
  name: 'Client-side prediction',
  category: ConceptCategory.architecture,
  definition:
      'The client immediately renders the likely outcome of a player action before the server confirms it, then corrects if the server disagrees.',
  eli5Definition:
      "Like assuming the light will turn green and starting to ease off the brake, then correcting quickly if you're wrong.",
  technicalDefinition:
      "Client-side prediction applies local physics/game logic to player input the instant it happens, rendering an optimistic result while the input is sent to the authoritative server over UDP. When the server's reconciled state arrives, the client rewinds to that server tick, reapplies any un-acknowledged local inputs, and smoothly interpolates the correction so the player rarely sees a visible snap.",
  whyItExists: [
    'Round-trip latency to a server would make every action feel delayed and unresponsive',
    'Players need instant visual feedback even though the server is the source of truth',
    'Cheating and physics violations must still be caught by a trusted server',
  ],
  examples: [
    'Valve Source engine client-side movement prediction with server reconciliation',
    'Overwatch\'s client-side hit detection with server-side "favor the shooter" lag compensation, as described in Blizzard\'s GDC netcode talk',
  ],
  whenNotToUse:
      'Do not let client prediction become authoritative for competitive or valuable state. The server must validate and reconcile outcomes.',
  tools: ['Authoritative game server', 'UDP transport'],
  color: 0xFFBBA6FF,
);

const writeHeavyIngestion = Concept(
  id: 'write-heavy-ingestion',
  name: 'Write-heavy ingestion pipeline',
  category: ConceptCategory.architecture,
  definition:
      'A pipeline built to absorb a very high rate of small writes (like clicks or events) without blocking on strong consistency per write.',
  eli5Definition:
      'A tollbooth that just scans your pass and waves you through, tallying the exact toll later overnight instead of computing it at the gate.',
  technicalDefinition:
      'Write-heavy ingestion systems buffer incoming events in an append-only log (e.g. Kafka) or a write-focused store (e.g. Cassandra, ClickHouse), batching them into larger flushes to amortize I/O, and defer expensive aggregation to asynchronous stream or batch jobs rather than computing it synchronously per event. This trades immediate read consistency for write throughput that can absorb bursty, high-cardinality traffic.',
  whyItExists: [
    'Synchronous per-write aggregation cannot keep up with millions of events per second',
    'Analytics consumers tolerate a few seconds to minutes of staleness in exchange for durability and throughput',
    'Batching writes amortizes disk and network overhead across many events',
  ],
  examples: [
    'Google Analytics ingesting pageview beacons through a buffered pipeline before aggregation',
    'Segment batching client-side track() calls before writing to downstream warehouses',
  ],
  whenNotToUse:
      'Do not update expensive secondary indexes synchronously for every event when the product can tolerate asynchronous aggregation or delayed visibility.',
  tools: ['Kinesis Data Streams', 'ClickHouse'],
  color: 0xFF69E3C5,
);

const reservationHoldPattern = Concept(
  id: 'reservation-hold-pattern',
  name: 'Reservation hold pattern',
  category: ConceptCategory.architecture,
  definition:
      'Temporarily marking inventory as reserved for a short window while a customer completes checkout, so two buyers cannot both claim the same unit.',
  eli5Definition:
      'Like a fitting room attendant who hangs a "held for customer" tag on an item for ten minutes while you decide, instead of letting anyone else grab it.',
  technicalDefinition:
      'A reservation hold decrements available inventory atomically (often via a conditional update or a distributed lock) when checkout begins, and sets a TTL so the hold auto-expires and releases stock if payment is not confirmed in time. A background reaper or expiring cache key (Redis EXPIRE) cleans up abandoned holds, and the final decrement to "sold" only happens on confirmed payment.',
  whyItExists: [
    'Without a hold, two shoppers can both see "in stock" and both complete checkout for the last unit',
    'Payment confirmation takes seconds to minutes, during which stock must not be double-sold',
    'Abandoned carts must release their hold automatically, not require manual cleanup',
  ],
  examples: [
    'Airline booking holding a seat for 10-15 minutes during payment entry',
    'Ticketmaster holding a seat via a short-lived Redis key during checkout',
  ],
  whenNotToUse:
      'Do not create holds without expiry, ownership, idempotency, and release handling. Abandoned holds can make available inventory appear sold out.',
  tools: ['DynamoDB conditional writes', 'Aurora transactions'],
  color: 0xFF9DD8FF,
);

const recommendationServingLayer = Concept(
  id: 'recommendation-serving-layer',
  name: 'Recommendation serving layer',
  category: ConceptCategory.architecture,
  definition:
      'The online system that takes a pre-trained recommendation model and returns ranked results within a strict latency budget at request time.',
  eli5Definition:
      'A chef pre-cooks (trains) elaborate dishes overnight, but the person at the counter (serving layer) just has to plate and hand it over in seconds.',
  technicalDefinition:
      'A serving layer separates offline model training (batch, on historical data, can take hours) from online inference (must return in tens of milliseconds), typically via a candidate generation stage (approximate nearest-neighbor lookup over embeddings, e.g. FAISS or ScaNN) followed by a lighter-weight re-ranking model applied only to the shortlisted candidates. Precomputed embeddings and cached candidate sets keep the request-time path from ever touching the full training pipeline.',
  whyItExists: [
    'Full recommendation models are too expensive to run against the entire catalog per request',
    'Candidate generation plus re-ranking narrows millions of items down to a scorable few hundred',
    'Training and serving have very different latency and freshness requirements and must be decoupled',
  ],
  examples: [
    "Netflix's offline model training feeding a low-latency online ranking service",
    "YouTube's two-stage candidate generation and ranking architecture for the home feed",
  ],
  whenNotToUse:
      'Do not compute a complex recommendation model synchronously on every request when precomputation or a simpler fallback can meet the latency budget.',
  tools: ['Amazon Personalize', 'SageMaker endpoints'],
  color: 0xFFFF8FAB,
);

const contentModerationPipeline = Concept(
  id: 'content-moderation-pipeline',
  name: 'Content moderation pipeline',
  category: ConceptCategory.architecture,
  definition:
      'An asynchronous system that screens uploaded content against automated classifiers and human review before or after it becomes visible.',
  eli5Definition:
      'A security checkpoint that lets your bag through the fast lane, but pulls it aside for a manual check if the X-ray flags something.',
  technicalDefinition:
      "Moderation pipelines typically run cheap, fast classifiers synchronously (hash matching against known-bad content via PhotoDNA, basic NSFW detection) to block the worst content immediately, then queue borderline results to slower ML classifiers and human review queues asynchronously, with the content either held-back or live-but-flagged depending on the platform's risk tolerance. Feedback from human reviewers is fed back to retrain the classifiers.",
  whyItExists: [
    'Running full ML classification synchronously on every upload would blow the upload latency budget',
    'Perceptual hash matching against known illegal content must block instantly, without waiting for a human',
    'Human review does not scale to every upload, so automated triage must prioritize the review queue',
  ],
  examples: [
    "Facebook's PhotoDNA hash-matching blocking known CSAM at upload time",
    "YouTube's Content ID and ML classifiers queuing ambiguous uploads for human review",
  ],
  whenNotToUse:
      'Do not make an automated classifier the only authority for high-impact enforcement. Confidence thresholds, appeals, and human review may be required.',
  tools: ['Amazon Rekognition', 'SageMaker async inference'],
  color: 0xFF69E3C5,
);

const sealedBidAuction = Concept(
  id: 'sealed-bid-auction',
  name: 'Sealed-bid real-time auction',
  category: ConceptCategory.architecture,
  definition:
      "An auction where every bidder submits a bid without seeing others' bids, all within a strict end-to-end latency budget measured in milliseconds.",
  eli5Definition:
      "Several people write a secret number on a slip of paper at the same time; the highest number wins, and nobody saw anyone else's number.",
  technicalDefinition:
      "Real-time bidding (RTB) in ad exchanges runs a sealed-bid auction where an exchange broadcasts a bid request to dozens of demand-side platforms in parallel and collects responses within a hard timeout (often under 100ms total). Since the industry-wide move away from second-price auctions around 2019 (Google Ad Manager's switch being the most visible), most exchanges now run a first-price auction: the highest bidder simply pays the price they bid. Any DSP that fails to respond within its allotted slice of the budget is simply excluded from that auction.",
  whyItExists: [
    'A web page cannot wait seconds for an ad to be selected without hurting user experience',
    "Sealed bids prevent bidders from colluding or reacting to each other's prices",
    'A first-price auction is simple and transparent for publishers, at the cost of requiring bidders to run their own bid-shading models to avoid overpaying, since they no longer get the truthful-bidding property of a second-price design',
  ],
  examples: [
    "Google Ad Manager's real-time bidding auctions across dozens of demand partners",
    'The OpenRTB protocol standardizing bid request/response timing across ad exchanges',
  ],
  whenNotToUse:
      'Unnecessary complexity for direct-sold ad inventory with a single fixed-price buyer and no competitive bidding.',
  tools: ['ElastiCache sorted sets', 'Kinesis'],
  color: 0xFF9DD8FF,
);

const surgePricingCalculation = Concept(
  id: 'surge-pricing-calculation',
  name: 'Surge pricing calculation',
  category: ConceptCategory.architecture,
  definition:
      'A near-real-time system that computes a price multiplier per geographic zone based on the live ratio of riders wanting a car to drivers available.',
  eli5Definition:
      'Like a farmers market where the price of umbrellas quietly rises the moment it starts raining and everyone wants one.',
  technicalDefinition:
      "Surge engines bucket the city into geo-cells (e.g. H3 hexagons), continuously compute a live supply/demand ratio per cell from streaming location and request events, and publish a smoothed multiplier that is capped and rate-limited in how fast it can change to avoid price shocks and gaming. The multiplier is locked in at request time and honored for a short window so a rider isn't charged a different price than what they were quoted.",
  whyItExists: [
    'Fixed pricing leaves too few drivers willing to work during peak demand, stranding riders',
    'Dynamic pricing pulls in more supply by making it worthwhile for more drivers to go online',
    'Smoothing and capping prevent price shocks and discourage manipulation by drivers clustering and un-clustering',
  ],
  examples: [
    "Uber's surge multiplier computed per hexagonal geo-cell in near real time",
    "Lyft's Prime Time pricing responding to live supply-demand imbalance",
  ],
  whenNotToUse:
      'Do not react directly to noisy local ratios without minimum sample sizes, smoothing, safety limits, and abuse monitoring.',
  tools: ['Kinesis', 'Flink'],
  color: 0xFFBBA6FF,
);

const experimentAssignmentService = Concept(
  id: 'experiment-assignment-service',
  name: 'Experiment assignment service',
  category: ConceptCategory.architecture,
  definition:
      'A low-latency lookup that deterministically assigns each user to a consistent A/B test variant across every service that needs to know it.',
  eli5Definition:
      'A wristband stamped at the door of a festival: whichever stage you visit, the stamp on your wrist always says the same thing, so every vendor treats you consistently.',
  technicalDefinition:
      'An experiment assignment service hashes a stable identifier (user ID plus experiment ID) into a numbered bucket and gives each variant a range of buckets, so the same user stays in the same variant without a stateful lookup while the ranges do not change, and layers targeting rules and traffic allocation percentages on top. Assignment and exposure events are logged asynchronously to a data warehouse for later statistical analysis, decoupled from the low-latency assignment read path.',
  whyItExists: [
    'Users must see a consistent experience across sessions and services for a valid experiment',
    'Centralizing assignment logic avoids every team reinventing bucketing and introducing inconsistent hashing',
    'Separating the read-path assignment from analysis-path logging keeps assignment latency low',
  ],
  examples: [
    "LinkedIn's XLNT experimentation platform assigning consistent variants across services",
    "Airbnb's ERF (Experimentation Reporting Framework) using deterministic hashing for bucket assignment",
  ],
  whenNotToUse:
      'Do not change assignment keys or allocation rules mid-experiment without accounting for users who may switch variants and contaminate results.',
  tools: ['LaunchDarkly', 'AWS AppConfig variants'],
  color: 0xFF9DD8FF,
);

const gameStateAuthority = Concept(
  id: 'game-state-authority',
  name: 'Authoritative server state',
  category: ConceptCategory.architecture,
  definition:
      "The rule that the server's copy of game state is the only one that counts, and every client is treated as an untrusted, possibly-wrong prediction.",
  eli5Definition:
      'A referee whose call is final, even if every player on the field swears they saw it differently.',
  technicalDefinition:
      'In an authoritative-server model, the server runs the canonical simulation at a fixed tick rate, accepts inputs (not raw position updates) from clients, validates them against physics and rules, and broadcasts the resulting authoritative snapshot back to all clients; any client-predicted state that disagrees with the authoritative snapshot is discarded and corrected. This prevents speed hacks, teleport cheats, and desync exploits that a client-authoritative model cannot defend against.',
  whyItExists: [
    'A client-authoritative model lets any modified client simply lie about its own state',
    'Multiplayer fairness requires one canonical, tamper-proof version of what actually happened',
    'Physics and collision rules must be enforced somewhere the player cannot bypass',
  ],
  examples: [
    "Valve's Source engine treating the server simulation as authoritative over client prediction",
    "Fortnite's server-authoritative hit registration correcting client-side prediction mismatches",
  ],
  whenNotToUse:
      'Do not trust client-reported competitive state as authoritative. Prediction can improve feel, but validation must remain server-side.',

  color: 0xFFFF8FAB,
);

const dispatchMatchingAlgorithm = Concept(
  id: 'dispatch-matching-algorithm',
  name: 'Real-time dispatch matching',
  category: ConceptCategory.architecture,
  definition:
      'The algorithm that pairs an incoming request (a rider, an order) with the best available resource (a driver, a courier) within a strict time budget.',
  eli5Definition:
      'A dispatcher at a taxi stand who has to pick one driver for a new customer in seconds, weighing distance, wait time, and fairness, not just "closest wins."',
  technicalDefinition:
      'Dispatch matching narrows a geospatial index to nearby available drivers, scores candidates on ETA, driver idle time, and acceptance likelihood, then either greedily assigns the top candidate or runs a small batched optimization (e.g. a variant of the Hungarian algorithm) over a short window of pending requests to improve global efficiency at the cost of a few hundred milliseconds of added latency. Rejected or timed-out offers cascade to the next-best candidate.',
  whyItExists: [
    'Greedy nearest-driver assignment ignores that the driver might reject or that a slightly farther driver serves the whole system better',
    'Batching a short window of requests before assigning improves total system efficiency over instant one-at-a-time matching',
    'Driver accept/reject behavior means the match must have a fast fallback path',
  ],
  examples: [
    "Uber's dispatch system batching a short window of ride requests before optimizing assignment",
    'DoorDash matching orders to available couriers factoring in ETA and existing courier batch load',
  ],
  whenNotToUse:
      'Do not focus only on nearest distance. Pickup time, driver availability, fairness, batching, cancellations, and marketplace health may matter more.',
  tools: ['Redis GEO', 'PostGIS'],
  color: 0xFF69E3C5,
);

const cronSchedulingService = Concept(
  id: 'cron-scheduling-service',
  name: 'Distributed cron scheduling',
  category: ConceptCategory.architecture,
  definition:
      'A service that triggers scheduled jobs across a fleet and keeps going when a scheduler node crashes. A crash can make a job run twice or be missed, so each job must be safe to repeat.',
  eli5Definition:
      "A single alarm clock is a single point of failure; a scheduling service is more like several people who've agreed only one of them rings the bell each morning, and if that one oversleeps, another covers it.",
  technicalDefinition:
      'A distributed scheduler persists job definitions and next-run times in a durable store, uses a leader election or distributed lock (e.g. via a database row lock or ZooKeeper/etcd) so only one scheduler instance fires a given job at its scheduled time, and marks the job as claimed before dispatch to survive scheduler crashes mid-fire. Idempotent job handlers and dedup keys handle the at-least-once delivery that results from crash recovery.',
  whyItExists: [
    'A single-box cron job is a single point of failure for business-critical scheduled work',
    'Multiple scheduler replicas running the same job clock must not all fire the same job at once',
    'Crash recovery inherently risks double-firing, so job execution must be made idempotent',
  ],
  examples: [
    "Airbnb's Chronos-style distributed job scheduler with leader-based job claiming",
    'Kubernetes CronJob, whose documentation says a job may sometimes be created twice or not at all',
  ],
  whenNotToUse:
      'Do not promise exactly-once job effects from a distributed scheduler alone. Use leases or claims plus idempotent execution at the side-effect boundary.',
  tools: ['EventBridge Scheduler', 'Kubernetes CronJob'],
  color: 0xFFC6F66A,
);
