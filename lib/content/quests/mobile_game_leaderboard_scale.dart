import '../concepts/caching.dart';
import '../concepts/databases.dart';
import '../concepts/scalability.dart';
import '../side_quest.dart';

const mobileGameLeaderboardScale = SideQuest(
  id: 'mobile-game-leaderboard-scale',
  topic: 'DATABASES',
  minutes: 3,
  title:
      'Ten million players\' scores update constantly. "Show me rank #4,213,000" needs to return instantly. How?',
  hook:
      'Ten million players update their scores continuously.\n\nShow rank 4,213,000 must still return instantly.\n\nDo you sort ten million rows every time someone opens the leaderboard?',
  question:
      'How do you serve real-time leaderboard rank and nearby-players queries for tens of millions of players without every query becoming a full table scan?',
  options: [
    QuestOption(
      id: 'sql-offset-scan',
      label:
          'Store scores in a relational table and run ORDER BY score DESC LIMIT/OFFSET for every rank query.',
      feedback:
          'OFFSET-based pagination on a huge sorted set degrades linearly with offset size; ranking someone at position 4 million means the database effectively has to walk through 4 million rows first.',
    ),
    QuestOption(
      id: 'sorted-set-structure',
      label:
          'Use a sorted-set structure such as Redis ZSET for one leaderboard, with explicit tie rules and a scaling plan for a hot global key.',
      isCorrect: true,
      feedback:
          'Correct. A sorted set maintains score order as updates arrive, so rank and nearby-player queries avoid a deep relational OFFSET scan. Exact tie semantics and hot-key capacity still need an explicit design.',
    ),
    QuestOption(
      id: 'daily-batch-stale',
      label:
          'Recompute the full leaderboard ranking once per day in a batch job and serve that stale snapshot.',
      feedback:
          "Fails the requirement that scores update constantly and players expect their rank to reflect a recent match, not yesterday's.",
    ),
  ],
  answer:
      'A sorted set maintains players in score order as scores change. Redis ZSET provides logarithmic score updates and rank lookup, plus range queries proportional to the returned window, avoiding a deep OFFSET walk. Define how equal scores rank, for example by a deterministic secondary key or competition-rank rules, because the product answer for ties is not automatic.',
  eli5:
      'A tournament bracket board where every player\'s name tag is already slotted into position by score; finding "who\'s ranked #4,213,000" means walking a short ladder of signposts, not counting every single name on the board.',
  engineering:
      'ZADD updates a player score, ZRANK or ZREVRANK returns position, and ZRANGE returns a nearby window. One Redis ZSET is one key and Redis Cluster does not split that key automatically, so a global leaderboard can become a memory and write-throughput hotspot. Sharding by game mode, season, or region creates separate leaderboard semantics rather than transparently sharding one exact global rank. A truly global design must either provision one authoritative sorted set, partition by score ranges with careful rebalancing, or maintain hierarchical partial rankings and accept extra merge complexity.',
  architecture: [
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
  concepts: [databaseIndexing, cacheAside, horizontalScaling],
  scaleTwist:
      'The game adds a "friends leaderboard" showing your rank among just your 50 friends, computed on the fly. Does the global sorted-set structure help here, or do you need a fundamentally different per-user data structure?',
  tradeoff:
      'A single sorted set gives simple exact ranks but concentrates memory and writes on one key. Partitioning raises capacity but makes exact global ranks, tie handling, and rebalancing harder. Durable score events or a backing store are still needed for recovery.',
  interviewFollowup:
      'For 50 friends, would one batched score lookup followed by an in-memory sort be enough? At what friend count or query rate would you materialize per-user results?',
  status: VerificationStatus.engineeringInference,
  sources: [
    Source(
      'Redis documentation, sorted sets and ZRANK',
      'https://redis.io/docs/latest/commands/zrank/',
    ),
  ],
);
