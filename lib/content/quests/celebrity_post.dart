import '../concepts/caching.dart';
import '../concepts/scalability.dart';
import '../side_quest.dart';

const celebrityPost = SideQuest(
  id: 'celebrity-post',
  topic: 'CACHING',
  minutes: 3,
  title:
      'A celebrity posts. Ten million people open it in minutes. How do you contain the hot key?',
  hook:
      'A celebrity posts.\n\nTen million people open the app in minutes.\n\nThe post is tiny. One database row is not.\n\nWhat breaks first when one key becomes hotter than the rest of the database?',
  question: 'What breaks when one post gets millions of reads?',
  options: [
    QuestOption(
      id: 'connection-pool',
      label: 'Only increase the database connection pool.',
      feedback:
          'The pool can exhaust, but enlarging it does not remove concentrated load and may push more work into the same database shard.',
    ),
    QuestOption(
      id: 'hot-partition-stampede',
      label: 'The hot key overloads one partition and its cache path.',
      isCorrect: true,
      feedback:
          'Correct; a single hot key can overwhelm its backing shard even while the rest of the database is idle.',
    ),
    QuestOption(
      id: 'nothing-breaks',
      label: 'Nothing; databases are built to handle read traffic.',
      feedback:
          "Scale changes the shape of the problem: uniform capacity doesn't help a wildly non-uniform access pattern.",
    ),
  ],
  answer:
      'A cold or expired hot key can cause a cache stampede: many readers miss together and send concentrated traffic to the same backing shard. The exact component that saturates first depends on capacity, so the design must collapse or reject duplicate origin work rather than assume one fixed failure order.',
  eli5:
      "One wildly popular restaurant gets a line around the block. Opening more restaurants elsewhere doesn't help that one kitchen.",
  engineering:
      'Serve media through a CDN and metadata through a distributed cache. Use stale-while-revalidate, request coalescing per cache node or process, staggered expiries across keys, and origin admission control. Coalescing reduces duplicate reads within its scope; cold misses and revalidation can still reach the origin. Like events can be aggregated asynchronously instead of synchronously updating one hot counter.',
  architecture: [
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
  concepts: [cacheAside, hotPartition, cacheStampede],
  scaleTwist:
      'A cache node restarts at the exact peak of this traffic spike. How do you stop every single request from falling through to the database at once?',
  tradeoff:
      'Caching makes reads fast but introduces staleness, invalidation complexity, and the stampede failure mode itself; the fix for one problem creates a new class of problem to defend against.',
  interviewFollowup:
      'How would you change the design if likes needed to show an exact, real-time count instead of an approximate one?',
  status: VerificationStatus.engineeringInference,
  sources: [],
);
