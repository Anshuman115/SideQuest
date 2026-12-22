import '../concept.dart';

const horizontalScaling = Concept(
  id: 'horizontal-scaling',
  name: 'Horizontal scaling',
  category: ConceptCategory.scalability,
  definition:
      'Adding more machines to a system to handle more load, instead of making one machine bigger.',
  eli5Definition:
      'Instead of hiring one super-strong worker, you hire more regular workers to share the load.',
  technicalDefinition:
      'Horizontal scaling (scale-out) adds stateless or shardable nodes behind a load balancer so throughput grows roughly linearly with node count; it requires the workload to be partitionable or replicable, session state to be externalized (e.g., to Redis), and coordination for shared resources like databases. Contrast with vertical scaling (scale-up), which increases CPU/RAM on a single machine and hits a hard ceiling.',
  whyItExists: [
    'Single machines have a hard ceiling on CPU, RAM, and I/O',
    'Cloud providers bill for commodity instances, making many small nodes cheaper than one giant one',
    'Horizontal scaling enables rolling deploys and fault isolation',
  ],
  examples: [
    'Kubernetes Horizontal Pod Autoscaler scaling web pods on CPU load',
    'Netflix adding EC2 instances behind an ELB during peak viewing hours',
  ],
  whenNotToUse:
      'Not worth the coordination cost for a single-tenant internal tool with predictable, low traffic.',
  tools: ['ECS Service Auto Scaling', 'Kubernetes HPA'],
  color: 0xFFC6F66A,
);

const loadBalancing = Concept(
  id: 'load-balancing',
  name: 'Load balancing',
  category: ConceptCategory.scalability,
  definition:
      'Distributing incoming requests across multiple servers so no single server is overwhelmed.',
  eli5Definition:
      'Like a host at a restaurant sending each new customer to whichever table has room.',
  technicalDefinition:
      'Load balancers sit at L4 (TCP, e.g. AWS NLB) or L7 (HTTP-aware, e.g. Nginx, Envoy) and route requests using algorithms such as round robin, least connections, or weighted/consistent hashing; L7 balancers can also do content-based routing, TLS termination, and health-check-driven failover.',
  whyItExists: [
    'Spreads load evenly so no single node becomes a bottleneck',
    'Enables zero-downtime deploys by draining traffic from old instances',
    'Provides a single stable entry point for a fleet that scales up and down',
  ],
  examples: [
    'AWS Application Load Balancer routing /api/* to one target group',
    'Envoy sidecars doing client-side load balancing in a service mesh',
  ],
  whenNotToUse:
      'Do not add a load balancer to a single-instance system that has no immediate availability or scaling need. It adds another operational layer without removing a bottleneck.',
  tools: ['ALB / NLB', 'Route 53'],
  color: 0xFF9DD8FF,
);

const consistentHashing = Concept(
  id: 'consistent-hashing',
  name: 'Consistent hashing',
  category: ConceptCategory.scalability,
  definition:
      'A hashing scheme that maps keys to servers so adding or removing a server only reshuffles a small fraction of keys.',
  eli5Definition:
      "Imagine servers and keys placed on a clock face; each key just moves to the next server clockwise, so most keys don't move when one server is added.",
  technicalDefinition:
      'Consistent hashing places nodes and keys on a hash ring (often with virtual nodes for balance) so that only O(K/N) keys remap when a node joins or leaves, versus a full reshuffle with modulo hashing. It underlies distributed caches, sharded databases, and load balancers that need minimal disruption on scale events.',
  whyItExists: [
    'Naive modulo hashing remaps almost every key when the node count changes',
    'Caches and shards need stable ownership to avoid mass cache misses or data movement',
    'Virtual nodes smooth out uneven load across physical servers',
  ],
  examples: [
    "Amazon DynamoDB's original partitioning scheme",
    'Memcached client libraries (e.g. ketama) for consistent key-to-node mapping',
  ],
  whenNotToUse:
      'Overkill for a fixed, small number of shards that rarely change; a static lookup table is simpler.',
  tools: ['ElastiCache for Redis', 'Envoy ring hash'],
  color: 0xFFFFBF69,
);

const rateLimiting = Concept(
  id: 'rate-limiting',
  name: 'Rate limiting',
  category: ConceptCategory.scalability,
  definition:
      'Capping how many requests a client can make in a time window to protect a system from overload or abuse.',
  eli5Definition:
      'A nightclub bouncer who only lets a certain number of people in per minute, no matter how many are waiting outside.',
  technicalDefinition:
      'Common algorithms include token bucket (allows bursts up to a bucket size, refills at a fixed rate), leaky bucket (smooths bursts into a constant output rate), and sliding-window counters; distributed rate limiters coordinate counts via Redis (INCR plus TTL, or Lua scripts) so limits hold across many API gateway instances.',
  whyItExists: [
    'Protects backend capacity from traffic spikes or abusive clients',
    'Enforces fair usage and tiered pricing across API consumers',
    'Limits blast radius of retry storms and credential-stuffing attacks',
  ],
  examples: [
    'Stripe API returning 429 with Retry-After headers',
    "GitHub API's per-token hourly request quota",
  ],
  whenNotToUse:
      'Do not use one global limit for workloads with very different costs. A cheap read and an expensive export should not consume capacity as if they were equal.',
  tools: ['API Gateway usage plans', 'Redis token bucket'],
  color: 0xFFFF8FAB,
);

const hotPartition = Concept(
  id: 'hot-partition',
  name: 'Hot partition',
  category: ConceptCategory.scalability,
  definition:
      "One shard or key receives disproportionate traffic and becomes the system's bottleneck even though overall capacity is sufficient.",
  eli5Definition:
      'One checkout line at the supermarket getting all the customers while nine other lines sit empty.',
  technicalDefinition:
      "Hot partitions arise when a partition key correlates with skewed access patterns, such as a celebrity's user ID or a popular product SKU; mitigations include salting keys, request coalescing, read replicas for the hot key, or promoting the item to a separate cache tier instead of relying on uniform sharding alone.",
  whyItExists: [
    'Naive partition keys can concentrate load on one popular entity',
    'Uniform sharding assumes uniform access, which real-world traffic rarely is',
    'Left unmitigated, one hot shard degrades latency for every request routed to it',
  ],
  examples: [
    "A viral celebrity's post row in a social app's post table",
    'A single Black Friday flash-sale SKU in an e-commerce inventory shard',
  ],
  whenNotToUse:
      'Do not shard preemptively when measured traffic is balanced and the database still has ample headroom. Sharding makes queries and operations harder.',

  color: 0xFFBBA6FF,
);
