import '../concepts/architecture.dart';
import '../concepts/databases.dart';
import '../concepts/scalability.dart';
import '../side_quest.dart';

const flashSaleInventoryOversell = SideQuest(
  id: 'flash-sale-inventory-oversell',
  topic: 'DATABASES',
  minutes: 3,
  title: '100 units, 50,000 buyers. How do you stop the 101st sale?',
  hook:
      'A flash sale has 100 units.\n\n50,000 buyers press Buy Now.\n\nThe database is healthy. The stock counter is the bottleneck.\n\nHow do you guarantee that the 101st reservation never becomes real?',
  question:
      'How do you prevent overselling limited inventory when tens of thousands of concurrent requests are competing for a small, fixed number of units?',
  options: [
    QuestOption(
      id: 'read-then-write-race',
      label:
          "Read the current stock count, check if it's greater than zero, and if so decrement it in a separate write.",
      feedback:
          'This read-then-write pattern has a race window: thousands of requests can all read the same stock count as positive before any of them writes the decrement, allowing far more than 100 sales to succeed.',
    ),
    QuestOption(
      id: 'atomic-conditional-decrement',
      label:
          'Atomically create an idempotent reservation and decrement available stock in one transaction, then confirm after payment or release it on expiry.',
      isCorrect: true,
      feedback:
          'Correct. The transaction guarantees at most the available number of active reservations. The idempotency key handles ambiguous retries, and expiry returns abandoned stock for another buyer.',
    ),
    QuestOption(
      id: 'random-delay-spread',
      label:
          'Add a random delay before each purchase request to spread out the load over a longer time window.',
      feedback:
          "Reduces the rate of concurrent requests hitting the database but doesn't eliminate the underlying race condition; it just makes overselling less likely, not impossible.",
    ),
  ],
  answer:
      'Create a reservation and conditionally decrement available stock in one transaction, keyed by an order or idempotency ID. The database can guarantee at most N successful reservations, not exactly N completed purchases. Payment confirms the reservation; cancellation or TTL expiry releases it. A client timeout can occur after commit, so retrying the same idempotency ID must return the original reservation instead of consuming another unit.',
  eli5:
      "A raffle drum with exactly 100 tickets inside; reaching in and pulling one out is a single motion; there's no way to peek in, see a ticket, and have someone else grab the exact same one before your hand closes around it.",
  engineering:
      'Within one transaction, insert a unique reservation(order_id, product_id, expires_at) and run UPDATE inventory SET available = available - 1 WHERE product_id = ? AND available > 0. Commit both or neither and inspect the affected-row count. A reaper releases expired pending reservations transactionally. At extreme load, pre-issued inventory tokens or sharded counters can spread contention, but their fixed allocations may strand stock on quiet shards. Do not call an in-memory counter and an asynchronously updated database co-authoritative. Pick one reservation authority and preserve issued tokens through its durability and failover model.',
  architecture: [
    ArchitectureStep(
      'Purchase request',
      'Carries a stable order identity through retries.',
    ),
    ArchitectureStep(
      'Atomic inventory boundary',
      'Transitions available stock only when quantity remains positive.',
    ),
    ArchitectureStep(
      'Reservation or order record',
      'Records ownership and expiry in the same correctness boundary.',
    ),
    ArchitectureStep(
      'Partitioned hot-path design',
      'Reduces single-row contention only while preserving the total inventory invariant.',
    ),
  ],
  concepts: [
    optimisticConcurrencyControl,
    reservationHoldPattern,
    hotPartition,
    acidTransactions,
  ],
  scaleTwist:
      'The inventory row is saturated. If you split 100 inventory tokens across ten shards, how do you reclaim stranded tokens from quiet shards without ever issuing token 101?',
  tradeoff:
      'One transactional counter gives simple correctness but serializes a hot product. Sharded token pools raise throughput but can strand capacity and require safe rebalancing. Reservation holds prevent oversell but temporarily reduce available stock when buyers abandon checkout.',
  interviewFollowup:
      'How would you design reservation expiry and a waitlist so abandoned holds return to buyers without overselling during retries?',
  status: VerificationStatus.engineeringInference,
  sources: [],
);
