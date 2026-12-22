import '../concepts/databases.dart';
import '../concepts/scalability.dart';
import '../side_quest.dart';

const cacheClusterResize = SideQuest(
  id: 'cache-cluster-resize',
  topic: 'CACHING',
  minutes: 4,
  title: "You add a cache server. Why doesn't every key miss at once?",
  hook:
      'You add one cache server.\n\nA naive hash moves almost every key.\n\nThe database gets hit by a wall of misses.\n\nHow do you scale the cache without creating the outage?',
  question: 'How do you add a cache node without a miss storm?',
  options: [
    QuestOption(
      id: 'modulo-hashing-cold',
      label:
          'Modulo hashing (key hash mod N servers) is used, and the cache is expected to briefly go cold.',
      feedback:
          'Changing from three to four servers moves roughly three quarters of uniformly hashed keys, causing a large avoidable cold-cache event.',
    ),
    QuestOption(
      id: 'consistent-hashing-ring',
      label: 'Use virtual nodes so only some keys move.',
      isCorrect: true,
      feedback:
          'Correct. Balanced virtual nodes limit ownership changes, although moved keys still need migration or warming.',
    ),
    QuestOption(
      id: 're-cache-all-keys',
      label:
          'All keys are re-cached from the database immediately after any server change.',
      feedback:
          'That is an expensive workaround for a problem consistent hashing avoids in the first place, and does not prevent the initial stampede of misses.',
    ),
  ],
  answer:
      'Consistent hashing maps cache ownership onto a ring. With balanced virtual nodes, adding a fourth equal-capacity server changes ownership of roughly one quarter of keys. Those keys must be migrated or will miss; the remaining keys keep their existing owner.',
  eli5:
      'Imagine each server owning several small slices of a clock. Adding a server transfers only its new slices instead of reshuffling the whole clock.',
  engineering:
      'Each physical cache server owns many virtual-node positions to smooth the distribution, so a new server takes several small arcs rather than one large arc. Clients or proxies compute routing locally, but they still need a consistent, versioned view of membership. Deployments may migrate, replicate, or lazily warm the keys whose owner changes.',
  architecture: [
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
  concepts: [consistentHashing, databaseSharding, loadBalancing],
  scaleTwist:
      'One key (a globally popular product ID) gets far more traffic than any other key on the ring. Does consistent hashing help with that on its own?',
  tradeoff:
      'Consistent hashing minimizes ownership changes but cannot divide one hot key. Hot values may need replication, local caches, request coalescing, or application-specific key splitting.',
  interviewFollowup:
      'Why do most consistent-hashing implementations use many virtual nodes per physical server instead of just one?',
  status: VerificationStatus.engineeringInference,
  sources: [
    Source(
      'Amazon Dynamo paper: consistent hashing for partitioning',
      'https://www.allthingsdistributed.com/files/amazon-dynamo-sosp2007.pdf',
    ),
  ],
);
