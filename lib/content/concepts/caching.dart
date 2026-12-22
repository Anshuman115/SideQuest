import '../concept.dart';

const cacheAside = Concept(
  id: 'cache-aside',
  name: 'Cache aside',
  category: ConceptCategory.caching,
  definition:
      'An application-managed caching pattern where the app checks the cache first, falls back to the database on a miss, and then populates the cache.',
  eli5Definition:
      'Checking your fridge before going to the store; if it is not in the fridge, you buy it and put it in the fridge for next time.',
  technicalDefinition:
      'On read, the app queries the cache (e.g. Redis); on miss, it queries the database, writes the result to the cache with a TTL, and returns it. Writes typically invalidate or update the cache key directly. This is the most common caching pattern because the cache stays a pure accelerator.',
  whyItExists: [
    "Databases can't sustain the read QPS that a fast in-memory cache can",
    'The cache remains optional infrastructure; losing it degrades performance, not correctness',
    'TTLs bound how stale cached data can get',
  ],
  examples: [
    'Redis caching a user profile keyed by user_id with a 5-minute TTL',
    "Django's cache framework wrapping expensive ORM queries",
  ],
  whenNotToUse:
      'Do not add cache-aside to low-traffic or strongly consistent reads when the database already meets the latency target. Invalidation complexity may cost more than it saves.',
  tools: ['ElastiCache for Redis', 'Memcached'],
  color: 0xFFC6F66A,
);

const writeThroughCache = Concept(
  id: 'write-through-cache',
  name: 'Write-through cache',
  category: ConceptCategory.caching,
  definition:
      'A caching pattern where every write goes to the cache and the database before the client gets an answer.',
  eli5Definition:
      'Writing an entry in your notebook and handing a copy to your assistant before you do anything else.',
  technicalDefinition:
      'Write-through caching updates the cache and the backing store in the same write path before acknowledging the client. This keeps stale reads rare, but adds write latency and ties writes to the cache being up. The two updates are not one transaction. If one fails, if two writes arrive in a different order, or if something writes to the database directly, the copies can still differ.',
  whyItExists: [
    'Cache-aside alone can serve stale data briefly after a write',
    'Some workloads read a value right after writing it',
    'Keeps the cache warm with values that were just written',
  ],
  examples: [
    'A session store writing to both Redis and Postgres on login',
    'A product page cache updated in the same request that changes the price',
  ],
  whenNotToUse:
      'Adds write latency and couples cache uptime to write availability; skip it for data where brief staleness is acceptable; cache-aside is usually simpler and cheaper.',
  tools: ['DynamoDB Accelerator (DAX)', 'Redis'],
  color: 0xFF9DD8FF,
);

const cdn = Concept(
  id: 'cdn',
  name: 'Content delivery network',
  category: ConceptCategory.caching,
  definition:
      'A geographically distributed network of edge servers that cache and serve content close to the end user.',
  eli5Definition:
      'Instead of everyone driving to one central warehouse, there is a small local store in every neighborhood stocked with the popular items.',
  technicalDefinition:
      'A CDN (e.g. Cloudflare, Akamai, CloudFront) caches static and semi-static assets at edge points of presence based on cache-control headers, reducing origin load and round-trip latency; cache invalidation is done via TTLs, versioned URLs, or explicit purge APIs.',
  whyItExists: [
    'Physical distance to a single origin server dominates latency for global users',
    'Offloading static assets to edge caches drastically reduces origin bandwidth costs',
    'Edge nodes can absorb traffic spikes before they reach the origin',
  ],
  examples: [
    'CloudFront serving Netflix video segments from a nearby edge location',
    "Cloudflare caching a news site's homepage HTML with a short TTL",
  ],
  whenNotToUse:
      'Do not cache private, rapidly changing, or authorization-sensitive responses at the edge without a carefully designed cache key and invalidation policy.',
  tools: ['Amazon CloudFront', 'Cloudflare CDN'],
  color: 0xFFFFBF69,
);

const cacheStampede = Concept(
  id: 'cache-stampede',
  name: 'Cache stampede',
  category: ConceptCategory.caching,
  definition:
      'A surge of simultaneous requests all missing the cache at once and hammering the backing store, often after a popular key expires.',
  eli5Definition:
      "A shop's one popular item sells out and everyone who wanted it rushes the stockroom door at the same time.",
  technicalDefinition:
      "A thundering herd is the wider problem of many clients acting at once; a stampede is the cache version. When a hot key's TTL expires, many concurrent requests all miss the cache and query the database simultaneously, spiking load. Mitigations include request coalescing, jittered TTLs, and probabilistic early refresh.",
  whyItExists: [
    'Synchronized TTL expiry on hot keys causes correlated cache misses',
    'Without coalescing, N concurrent misses become N redundant database queries',
    'Popular items are exactly the ones most likely to trigger this failure mode',
  ],
  examples: [
    "A viral post's cache entry expiring and 50,000 requests hitting Postgres in the same second",
    'Memcached restarts causing a cold-cache stampede on a busy service',
  ],
  whenNotToUse:
      'Do not introduce locking or refresh coordination for cold keys. The coordination overhead is justified only for keys whose simultaneous misses can overload the origin.',
  tools: ['Redis request coalescing', 'CloudFront Origin Shield'],
  color: 0xFFFF8FAB,
);
