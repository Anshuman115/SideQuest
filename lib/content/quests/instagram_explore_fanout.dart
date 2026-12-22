import '../concepts/architecture.dart';
import '../concepts/caching.dart';
import '../side_quest.dart';

const instagramExploreFanout = SideQuest(
  id: 'instagram-explore-fanout',
  topic: 'ARCHITECTURE',
  minutes: 4,
  title: 'Your feed follows 400 people. How does it load before you blink?',
  hook:
      "A naive read would query 400 accounts' latest posts and merge them on demand.\n\nMany systems move part of that candidate work out of the read path.",
  question: 'Do you build the feed when a post is written or read?',
  options: [
    QuestOption(
      id: 'db-merge-fast-enough',
      label: 'The database is simply fast enough to do the merge every time.',
      feedback:
          'Merging and sorting posts from hundreds of accounts on every single read does not stay fast as user count and follow-graph size grow.',
    ),
    QuestOption(
      id: 'precomputed-at-write',
      label: 'Precompute normal feeds, then merge hot accounts at read time.',
      isCorrect: true,
      feedback:
          'Correct. A hybrid design avoids both an expensive full merge and massive write amplification for celebrity accounts.',
    ),
    QuestOption(
      id: 'local-cache-forever',
      label: 'Your phone caches the entire feed locally forever.',
      feedback:
          "Local caching helps repeat views, but doesn't explain how the first load of new content is fast, or how new posts appear at all.",
    ),
  ],
  answer:
      'A common home-feed design uses hybrid fan-out. Ordinary authors push post references into follower timeline stores, while very high-fanout authors are pulled and merged at read time. Candidate generation may be precomputed, but ranking can still happen when the feed is read.',
  eli5:
      'Ordinary newsletters are placed in your mailbox early, while a celebrity bulletin is fetched from a shared noticeboard when you open the feed.',
  engineering:
      'A post event triggers workers that append its reference to precomputed candidate lists for ordinary followers. At read time, the service combines that list with candidates from high-fanout authors, filters deleted or unfollowed content, and ranks the result. Caching and pagination keep the request bounded, but the design is not necessarily a single lookup.',
  architecture: [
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
  concepts: [fanOutOnWrite, fanOutOnRead, cacheAside],
  scaleTwist:
      'One account you follow has 50 million followers. Would fanning out their posts the same way still work?',
  tradeoff:
      'Fan-out on write makes reads cheap but multiplies write cost by follower count. A hybrid model often helps when follower counts are large and highly skewed, at the cost of a more complex read path.',
  interviewFollowup:
      'How would you handle a user un-following someone right after that person posts; does the stale fanned-out entry get cleaned up?',
  status: VerificationStatus.engineeringInference,
  sources: [
    Source(
      'Twitter Engineering Blog: Timelines at scale',
      'https://blog.x.com/engineering/en_us/a/2012/caching-with-twemcache',
    ),
  ],
);
