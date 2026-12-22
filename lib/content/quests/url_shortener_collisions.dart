import '../concepts/databases.dart';
import '../side_quest.dart';

const urlShortenerCollisions = SideQuest(
  id: 'url-shortener-collisions',
  topic: 'DATABASES',
  minutes: 4,
  title: 'Two users get the same short code. Who just lost their link?',
  hook:
      "Millions of users are shortening links at once, from many app servers.\n\nTwo of them must never, ever land on the same six-character code and overwrite each other's link.",
  question: 'How do you create short IDs without collisions?',
  options: [
    QuestOption(
      id: 'server-local-counter',
      label:
          'Give each server a disjoint ID range and base62-encode each allocated number.',
      feedback:
          'This can guarantee unique allocation, but the resulting codes remain predictable unless another transformation is added.',
    ),
    QuestOption(
      id: 'hash-prefix',
      label: 'Hash the long URL and take the first six characters.',
      feedback:
          "Different URLs can hash to the same prefix, and this doesn't fully solve collisions without a uniqueness check against the database anyway.",
    ),
    QuestOption(
      id: 'sharded-id-generator',
      label: 'Use unique IDs with safe collision handling.',
      isCorrect: true,
      feedback:
          'Correct. Uniqueness and non-enumerability are separate requirements and may need different mechanisms.',
    ),
  ],
  answer:
      'Disjoint ID ranges or Snowflake-style IDs provide unique allocation and can be base62-encoded, but remain predictable and may exceed six characters. If codes must be non-enumerable, generate random tokens and enforce a unique database constraint with retry, or apply a keyed permutation to allocated IDs.',
  eli5:
      "Instead of everyone guessing a locker number and hoping it's free, a front desk hands out the next locker number from a numbered roll, so no two people ever get the same one.",
  engineering:
      'A range allocator can hand disjoint blocks to application servers, eliminating a coordination call per code. A six-character base62 namespace is finite, so random allocation must rely on atomic unique insertion and collision retry as occupancy grows. In a sharded store, uniqueness is guaranteed by the allocator or by routing the same code to one deterministic shard; a per-shard unique index alone is not a global guarantee.',
  architecture: [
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
  concepts: [databaseIndexing, databaseSharding, optimisticConcurrencyControl],
  scaleTwist:
      'You need to support custom, user-chosen short codes alongside auto-generated ones. How does that change your uniqueness guarantee?',
  tradeoff:
      'Allocated IDs avoid collision retries but reveal ordering unless transformed. Random codes hide order but require a unique index, collision retry, and enough namespace headroom as the table fills.',
  interviewFollowup:
      'How would you design analytics (click counts) for a short link without turning every redirect into a synchronous write?',
  status: VerificationStatus.engineeringInference,
  state: PublicationState.quarantined,
  problem:
      'Two of the choices are right. Giving each server its own range of IDs also keeps them unique.',
  sources: [],
);
