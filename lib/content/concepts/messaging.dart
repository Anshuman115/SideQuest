import '../concept.dart';

const messageQueue = Concept(
  id: 'message-queue',
  name: 'Message queue',
  summary: 'A place where work waits until another program is ready to do it.',
  how:
      'The sender adds a message and moves on. A worker takes it, does the job and confirms, and the queue deletes it. If the worker dies first, the message is delivered again. A clinic app can queue 2,000 reminder texts and send them steadily.',
  avoid:
      'Not for work whose result the user needs right now. A queue can deliver twice, and a growing backlog means growing delay.',
);

const kafka = Concept(
  id: 'kafka',
  name: 'Kafka',
  summary:
      'A shared log of events that many programs can read, each at its own pace, and read again later.',
  how:
      'A topic is split into partitions. New events are added at the end of one, and events with the same key normally go to the same one. Each group of readers records its own position, so billing can lag while search keeps up.',
  avoid:
      'Order holds only within a partition. Events are removed by retention rules, not by reading. For a small job queue it is more to run than you need.',
);

const atLeastOnceDelivery = Concept(
  id: 'at-least-once-delivery',
  name: 'At-least-once delivery',
  summary:
      'Every message is delivered until the receiver confirms it, so it can arrive more than once.',
  how:
      'A worker sends a receipt email, then crashes before confirming the message. The queue cannot know the email went out, so it delivers the message again. The customer gets two receipts unless the worker records which message IDs it has already handled.',
  avoid:
      'It does not prevent duplicates or keep order. Make the effect safe to repeat, especially for money. Messages can still be lost if they expire unprocessed.',
);

const exactlyOnceSemantics = Concept(
  id: 'exactly-once-semantics',
  name: 'Exactly-once semantics',
  summary:
      'Each message changes the result once, even though it may be delivered or processed again after a failure.',
  how:
      'Delivery alone cannot promise this. The usual way is to save the effect and a record of the message together. A worker adds loyalty points and stores the message ID in one database transaction. On redelivery the ID is already there, so it skips.',
  avoid:
      'Kafka transactions cover reading and writing inside Kafka. They do not stop a second email or card charge made by your code.',
);

const deadLetterQueue = Concept(
  id: 'dead-letter-queue',
  name: 'Dead-letter queue',
  summary:
      'A side queue for messages that keep failing, so they stop blocking or wasting work and someone can look at them.',
  how:
      'After a set number of failed attempts, say five, the message moves to the side queue. An order with a broken address lands there while other orders keep flowing. A person fixes the cause and sends it back.',
  avoid:
      'It fixes nothing by itself. Without an alert and an owner, messages sit there until they expire. Moving one aside can also break ordering.',
);

const batchWindowAggregation = Concept(
  id: 'batch-window-aggregation',
  name: 'Batch window aggregation',
  summary:
      'Collect events for a short time and send one summary instead of one message for each event.',
  how:
      'The first like on a photo starts a timer of five minutes. Later likes are added to the same pile. When the timer ends, the owner gets one notice saying 40 people liked the photo, instead of 40 buzzes.',
  avoid:
      'Do not batch urgent events such as a fraud alert or a one time password. Every batched event can be delayed by up to the whole window.',
);

const readReceiptFanOut = Concept(
  id: 'read-receipt-fan-out',
  name: 'Read receipt fan-out',
  summary:
      'Show others how far each person has read a chat, without recording a separate receipt for every message.',
  how:
      'Store one marker per person per chat, the ID of the last message read. Reading 30 new messages moves it once. The other members get one small update. Every message up to the marker counts as read.',
  avoid:
      'It assumes people read in order. If you must know which single messages were opened, or when each was, you need more records.',
);

const backpressure = Concept(
  id: 'backpressure',
  name: 'Backpressure',
  summary:
      'A slow part tells the faster part before it to slow down, so work does not pile up without limit.',
  how:
      'Put a limit on waiting work. When a printer service holds 100 unprinted tickets, the sender must wait, or gets a clear refusal. Without a limit, the pile grows until memory runs out or every ticket is printed too late.',
  avoid:
      'It adds no capacity. Someone upstream has to wait, drop or retry, and senders you cannot slow, such as public users, may need to be refused.',
);

const messageOrdering = Concept(
  id: 'message-ordering',
  name: 'Message ordering',
  summary:
      'Make sure related messages are handled in the order they were sent, such as ordered before cancelled.',
  how:
      'Send messages about one thing down one lane, using its ID as the key, and handle that lane one at a time. All updates for order 58 stay in sequence, while order 59 moves in another lane. Version numbers let receivers ignore old updates.',
  avoid:
      'Order across all messages limits you to one lane. A failing message can hold up its lane, and retries or parallel workers can quietly reorder.',
);

const transactionalOutbox = Concept(
  id: 'transactional-outbox',
  name: 'Transactional outbox',
  summary:
      'Save a change and the message announcing it in the same database transaction, then send the message afterwards.',
  how:
      'Saving an order also adds a row to an outbox table. Both are saved or neither is. A separate process reads new rows, publishes them and marks them sent. If it crashes, the row is still there and gets published later.',
  avoid:
      'It can publish the same message twice, so receivers must cope. Delivery is delayed, and the table needs cleaning.',
);

const schemaCompatibility = Concept(
  id: 'schema-compatibility',
  name: 'Schema compatibility',
  summary:
      'Change a message\'s shape so that old and new programs can still read what the other wrote.',
  how:
      'A hotel starts serving breakfast and adds it to its booking messages. A new reader takes a missing field as "no", which is true of older bookings. An old reader skips the field it does not know. A schema registry can check each change before anyone sends it.',
  avoid:
      'It cannot see a change of meaning. If a price goes from euros to cents under the same name, every check passes and every total is wrong.',
);

const eventTime = Concept(
  id: 'event-time',
  name: 'Event time',
  summary:
      'Group events by when they happened, even if they arrive later, and decide how long to wait for stragglers.',
  how:
      'A rain gauge measures at 10:50 and sends at 11:20. The reading belongs to the 10 o\'clock hour. A watermark is the program\'s estimate that an hour has all its readings. When it passes 11:00, the total goes out. If you allow it, later readings can correct that total until a cut-off.',
  avoid:
      'It needs clocks you can trust, and open hours take memory. To measure how busy your own server is, use the time of arrival.',
);
