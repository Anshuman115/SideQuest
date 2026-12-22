import '../concept.dart';

const messageQueue = Concept(
  id: 'message-queue',
  name: 'Message queue',
  category: ConceptCategory.messaging,
  definition:
      'A durable buffer that decouples producers from consumers by holding messages until they are processed.',
  eli5Definition:
      'A ticket dispenser at a deli counter; customers take a number and the person behind the counter serves them one at a time, at their own pace.',
  technicalDefinition:
      'Queues (e.g. SQS, RabbitMQ) typically support point-to-point delivery with at-least-once semantics, visibility timeouts for retry, and dead-letter queues for poison messages; once a message is consumed and acknowledged it is usually removed, so queues do not naturally support replay to multiple independent consumer groups.',
  whyItExists: [
    'Decouples producer and consumer availability and throughput',
    'Buffers bursts so consumers process at their own sustainable rate',
    'Enables async processing off the request/response critical path',
  ],
  examples: [
    'Amazon SQS queuing order-processing jobs for a worker fleet',
    'RabbitMQ routing tasks to background workers in a Celery-based app',
  ],
  whenNotToUse:
      'Do not use a queue when the caller requires an immediate result and the operation cannot be made asynchronous. A queue changes both latency and failure semantics.',
  tools: ['Amazon SQS', 'RabbitMQ'],
  color: 0xFFBBA6FF,
);

const kafka = Concept(
  id: 'kafka',
  name: 'Kafka',
  category: ConceptCategory.messaging,
  definition:
      'A distributed, partitioned, durable log that lets many independent consumer groups read the same stream of events at their own pace.',
  eli5Definition:
      'A shared diary that many different readers can read from any page, each keeping their own bookmark, without erasing what others have not read yet.',
  technicalDefinition:
      'Kafka topics are split into partitions, each an append-only, replicated log ordered by offset; producers pick a partition (often by key hash) and consumers within a group each own a subset of partitions, tracking their own offset. This log-based model enables replay and high throughput via sequential disk I/O and batching, at the cost of only per-partition ordering.',
  whyItExists: [
    'Point-to-point queues cannot let multiple independent consumers replay the same stream',
    'Sequential log writes enable far higher throughput than random-access messaging',
    'Retaining a log enables replay for backfills and new consumers',
  ],
  examples: [
    "LinkedIn's original use case: activity stream and metrics aggregation",
    "Uber's trip event pipeline feeding pricing, fraud, and analytics consumers independently",
  ],
  whenNotToUse:
      'Overkill for simple task queues with one producer and one consumer type; a managed queue like SQS is operationally simpler.',
  tools: ['Amazon MSK', 'Apache Kafka'],
  color: 0xFF69E3C5,
);

const atLeastOnceDelivery = Concept(
  id: 'at-least-once-delivery',
  name: 'At-least-once delivery',
  category: ConceptCategory.messaging,
  definition:
      'A delivery guarantee that a message will be delivered one or more times, never zero, but possibly duplicated.',
  eli5Definition:
      'A courier who keeps redelivering a package until you sign for it; if the signature confirmation gets lost, you might get two identical packages.',
  technicalDefinition:
      'At-least-once is the default in most distributed messaging systems because acknowledging a message and processing it are two separate steps that can fail independently; a crash between processing and ack causes redelivery. It requires consumers to be idempotent to avoid duplicate side effects.',
  whyItExists: [
    'Guaranteeing zero message loss without heavy coordination requires tolerating duplicates',
    'Network partitions and consumer crashes make exactly-once acknowledgment hard to guarantee cheaply',
    'Most real systems accept duplicates and push deduplication to the consumer',
  ],
  examples: [
    'SQS redelivering a message if it is not deleted within the visibility timeout',
    'Kafka consumers reprocessing a batch after a rebalance mid-commit',
  ],
  whenNotToUse:
      'Do not choose at-least-once processing for non-idempotent effects unless duplicates can be detected or compensated at the business boundary.',
  tools: ['SQS visibility timeout', 'Kafka consumer offsets'],
  color: 0xFFFFD166,
);

const exactlyOnceSemantics = Concept(
  id: 'exactly-once-semantics',
  name: 'Exactly-once semantics',
  category: ConceptCategory.messaging,
  definition:
      'A delivery and processing guarantee that each message affects the system as if it were processed exactly one time, even under retries.',
  eli5Definition:
      'A vending machine that somehow always gives you exactly one snack no matter how many times the button gets pressed during a power flicker.',
  technicalDefinition:
      'True exactly-once delivery across a network is provably impossible in general, so real systems achieve exactly-once effect by combining at-least-once delivery with idempotent processing; e.g. Kafka transactional producers with idempotent producer IDs and offset commits in the same transaction, or a database unique constraint on a business key.',
  whyItExists: [
    'Financial and inventory operations must never double-apply a message',
    'Combining at-least-once delivery with idempotent writes is cheaper than true distributed exactly-once coordination',
    "Kafka's transactional API lets producers atomically write to multiple partitions and commit offsets together",
  ],
  examples: [
    "Kafka Streams' exactly-once processing guarantee via transactional writes",
    "A payments consumer using the event's unique ID as a database upsert key",
  ],
  whenNotToUse:
      'Do not assume an exactly-once guarantee extends beyond the system and transaction boundary that explicitly documents it.',

  color: 0xFFEF6461,
);

const deadLetterQueue = Concept(
  id: 'dead-letter-queue',
  name: 'Dead-letter queue',
  category: ConceptCategory.messaging,
  definition:
      'A separate queue where messages that repeatedly fail processing are routed instead of being retried forever or silently dropped.',
  eli5Definition:
      'A lost-and-found box at a mailroom; after a package fails delivery a few times, it is set aside for a human to look at instead of endlessly circling the truck.',
  technicalDefinition:
      'Consumers or brokers move a message to a DLQ after exceeding a max receive/retry count, preserving it for inspection, alerting, and manual replay rather than blocking the main queue or losing data silently.',
  whyItExists: [
    'A single malformed message can otherwise block or endlessly retry, stalling the whole queue',
    'Preserves failed messages for debugging instead of silently dropping them',
    'Separates failures that need a human from transient ones handled by normal retry',
  ],
  examples: [
    'SQS redriving messages to a DLQ after maxReceiveCount is exceeded',
    'Kafka Connect routing deserialization failures to an error topic',
  ],
  whenNotToUse:
      'Do not use a dead-letter queue as permanent storage. Messages need ownership, alerts, diagnosis, replay rules, and a retention limit.',
  tools: ['SQS DLQ', 'Kafka dead-letter topic'],
  color: 0xFF8AC6D1,
);

const batchWindowAggregation = Concept(
  id: 'batch-window-aggregation',
  name: 'Batch window aggregation',
  category: ConceptCategory.messaging,
  definition:
      'Collecting multiple individual events over a time window and delivering one combined summary instead of one notification per event.',
  eli5Definition:
      'Instead of your phone buzzing for every single "like," it waits and tells you once: "12 people liked your photo."',
  technicalDefinition:
      'Batch window aggregation buffers events per recipient in a store (Redis sorted set, or a durable queue) keyed by user and event type, then a scheduled job or debounce timer flushes an aggregated digest after a fixed window or once a count threshold is hit, resetting the buffer. This trades immediate per-event delivery for lower notification volume and requires careful ordering so late-arriving events do not get dropped from the batch.',
  whyItExists: [
    'Sending one push per event causes notification fatigue and higher opt-out rates',
    'Users care about the summary ("5 new comments") far more than each individual event',
    'Batching reduces load on push notification infrastructure during viral spikes',
  ],
  examples: [
    "Facebook's daily/weekly digest emails aggregating unseen activity",
    "Slack's notification batching that groups multiple mentions into one push during high-traffic channels",
  ],
  whenNotToUse:
      'Do not batch urgent or individually actionable events merely to save writes. The batching window must fit the product latency requirement.',

  color: 0xFFFFBF69,
);

const readReceiptFanOut = Concept(
  id: 'read-receipt-fan-out',
  name: 'Read receipt fan-out',
  category: ConceptCategory.messaging,
  definition:
      'Propagating a "message seen" event to every other participant in a conversation without generating a storm of writes per message per person.',
  eli5Definition:
      'In a group chat, instead of stamping "seen by Alice" on every single message Alice scrolls past, the app just moves one marker: "Alice has seen up to message #482."',
  technicalDefinition:
      'Rather than writing a per-message-per-reader row, scalable read receipts store a single high-water-mark pointer per (user, conversation) pair updated on scroll/view events, batched and debounced client-side before syncing. Fan-out to other participants happens over the existing real-time channel (WebSocket or long-poll) as a lightweight cursor update rather than per-message acknowledgment writes.',
  whyItExists: [
    'Per-message read tracking in a 200-person group multiplies writes by both message count and participant count',
    'A single high-water-mark cursor conveys the same "seen up to here" information at a fraction of the storage cost',
    'Debouncing client-side scroll events avoids syncing a cursor update on every frame',
  ],
  examples: [
    "WhatsApp's double-check-mark model implemented as per-recipient delivery and read cursors, not per-message rows",
    "Slack's 'last read' timestamp per channel per user instead of per-message read state",
  ],
  whenNotToUse:
      'Do not store one row per reader and message when a monotonic conversation cursor can answer the product question.',
  tools: ['DynamoDB cursors', 'Kafka compacted topics'],
  color: 0xFFFFBF69,
);
