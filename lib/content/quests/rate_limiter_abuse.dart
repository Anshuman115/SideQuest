import '../concepts/architecture.dart';
import '../concepts/scalability.dart';
import '../concepts/security.dart';
import '../side_quest.dart';

const rateLimiterAbuse = SideQuest(
  id: 'rate-limiter-abuse',
  topic: 'SCALABILITY',
  minutes: 3,
  title:
      'One client is sending 50,000 requests a second to your public API. What stops them?',
  hook:
      "Nothing about the request looks malformed; it's just relentless.\n\nEvery other tenant on the same shared cluster is starting to see slower responses.",
  question: 'Where should a shared rate limit live?',
  options: [
    QuestOption(
      id: 'local-memory-counts',
      label: 'Each API server tracks request counts in its own local memory.',
      feedback:
          'With N load-balanced instances, the client is effectively rate-limited to limit times N, since no single instance sees the full picture.',
    ),
    QuestOption(
      id: 'shared-redis-counter',
      label: 'Use shared atomic state, such as Redis.',
      isCorrect: true,
      feedback:
          'Correct. All requests for one quota must coordinate, but that does not require one central Redis call per request.',
    ),
    QuestOption(
      id: 'permanent-ip-block',
      label:
          "Just block the client's IP address permanently after the first spike.",
      feedback:
          "IPs are shared (NAT, corporate proxies) and rotate; permanent blocks punish innocent traffic and don't stop a determined attacker with new IPs.",
    ),
  ],
  answer:
      'A global quota requires coordination, but not necessarily one Redis call per request. Common designs use atomic shared state, route each tenant to one limiter shard, or lease bounded token batches to local gateways. Tenant quotas should be layered with IP, device, and edge limits so abusive unauthenticated traffic cannot overwhelm the central limiter.',
  eli5:
      'A single bouncer with a clicker counting everyone entering the club, rather than ten separate bouncers each keeping their own private count.',
  engineering:
      'One implementation uses an atomic script that calculates elapsed refill, updates the available token balance, and consumes a token in one operation. An owner-sharded design avoids global contention; token leases reduce network hops while bounding temporary overshoot. Rejected HTTP requests return 429 and may include Retry-After. The failure policy can differ by endpoint risk instead of failing every request open or closed.',
  architecture: [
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
  concepts: [rateLimiting, apiGateway, ddosProtection],
  scaleTwist:
      'Your Redis rate-limiter cluster itself starts timing out under this same load. Do you fail open (allow all traffic) or fail closed (block all traffic) while it recovers?',
  tradeoff:
      'Strict shared accounting improves global accuracy but adds latency and a critical dependency. Owner sharding or local token leases scale better, at the cost of rebalancing complexity or a bounded amount of overshoot.',
  interviewFollowup:
      'How would you rate-limit differently for a free tier versus a paying enterprise tenant sharing the same API fleet?',
  status: VerificationStatus.engineeringInference,
  sources: [
    Source(
      'Stripe Engineering Blog: Scaling your API with rate limiters',
      'https://stripe.com/blog/rate-limiters',
    ),
  ],
);
