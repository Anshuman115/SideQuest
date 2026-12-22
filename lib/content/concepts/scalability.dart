import '../concept.dart';

const horizontalScaling = Concept(
  id: 'horizontal-scaling',
  name: 'Horizontal scaling',
  summary:
      'Handle more load by adding more machines instead of making one machine bigger.',
  how:
      'Several copies of a web server sit behind a load balancer. If one serves 500 requests a second, four might serve close to 2,000. This works best when any copy can handle any request, so session data lives in a shared store.',
  avoid:
      'It does not help if every copy waits on the same database or lock. For small steady load, one bigger machine can be simpler.',
);

const loadBalancing = Concept(
  id: 'load-balancing',
  name: 'Load balancing',
  summary:
      'Spread incoming requests across several servers, and stop sending them to servers that are unhealthy.',
  how:
      'Clients connect to one address. The balancer picks a server for each connection or request, for example in turn or the one with the fewest open connections. If one of three fails its health check, the other two take the traffic.',
  avoid:
      'It adds no capacity to the database behind the servers. The balancer itself must not be a single point of failure.',
);

const consistentHashing = Concept(
  id: 'consistent-hashing',
  name: 'Consistent hashing',
  summary:
      'A way to assign keys to servers so that adding or removing one server moves only a small share of keys.',
  how:
      'Servers and keys are hashed onto a circle. A key belongs to the next server clockwise. Going from four to five evenly loaded servers moves about 20% of keys. Plain hash modulo server count would move about 80%.',
  avoid:
      'It does not fix one very busy key. Each server needs many points on the circle for an even spread.',
);

const rateLimiting = Concept(
  id: 'rate-limiting',
  name: 'Rate limiting',
  summary:
      'Cap how many requests one caller can make in a given time, and refuse or delay the rest.',
  how:
      'With a token bucket, each caller has a bucket holding 20 tokens, refilled at 5 per second. A request spends one. A quick burst of 20 passes, then the caller gets about 5 a second. An empty bucket means a refusal.',
  avoid:
      'It does not stop a flood large enough to fill your network. One limit for cheap and costly requests protects poorly.',
);

const hotPartition = Concept(
  id: 'hot-partition',
  name: 'Hot partition',
  summary:
      'One shard or key gets far more traffic than the others and overloads, while the rest sit mostly idle.',
  how:
      'Scores are split across ten partitions by match ID. During a final, nine in ten requests ask about that one match, so one partition struggles. Options include caching it, adding read copies or splitting its writes across several keys.',
  avoid:
      'Adding shards does not split a single busy key. Splitting a key makes reads and ordering more complex, so measure which key is hot first.',
);
