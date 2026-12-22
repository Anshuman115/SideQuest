import '../concepts/architecture.dart';
import '../concepts/messaging.dart';
import '../side_quest.dart';

const whatsappGroup = SideQuest(
  id: 'whatsapp-group',
  topic: 'MESSAGING',
  minutes: 4,
  title: 'One group message, 1,024 members. Where does fan-out happen?',
  hook:
      'You send one message to 1,024 people.\n\nSome are online. Some are offline. Some reconnect three hours later.\n\nDoes the server write 1,024 copies immediately, or does delivery happen somewhere else?',
  question: 'Where does message fan-out happen?',
  options: [
    QuestOption(
      id: 'one-write',
      label: 'One, since there is only one sender and one message.',
      feedback:
          'The message body may be stored once, but delivery work and state still exist. They do not necessarily require one row per recipient per message.',
    ),
    QuestOption(
      id: 'exact-1024',
      label: 'Exactly 1,024, one per recipient, at send time.',
      feedback:
          'That is the naive version; scalable designs decouple sending the message from fanning it out.',
    ),
    QuestOption(
      id: 'depends-fanout',
      label: 'Store the message once. Fan out delivery separately.',
      isCorrect: true,
      feedback:
          'Correct. Fan-out timing decides where and when the recipient-level work happens.',
    ),
  ],
  answer:
      'Store the canonical message once. Fan-out on write may asynchronously create an inbox pointer or queue item per recipient; fan-out on read stores fewer entries and assembles each view later. Delivery and read state may be per-message or compressed with per-conversation cursors, so there is no universal write count.',
  eli5:
      "Hand a parcel and an address list to a distribution centre; you don't personally visit 1,024 homes yourself.",
  engineering:
      "The message service persists a canonical message and emits durable fan-out work. A write-time design creates recipient inbox pointers before or after acknowledging the sender. A read-time design keeps shared message history and derives a member's view when requested. A hybrid can push to ordinary groups while serving very large broadcast groups from shared history. Receipts can use individual events, aggregate counters, or ordered high-water cursors depending on product semantics.",
  architecture: [
    ArchitectureStep(
      'Sender and message API',
      'Authenticates the sender and accepts one canonical message.',
    ),
    ArchitectureStep(
      'Message store',
      'Persists message content once under a stable message ID.',
    ),
    ArchitectureStep(
      'Membership and fan-out',
      'Resolves recipients and asynchronously creates pointers or delivery work where required.',
    ),
    ArchitectureStep(
      'Recipient delivery',
      'Delivers online or offline and records compact delivery or read state.',
    ),
  ],
  concepts: [fanOutOnWrite, fanOutOnRead, readReceiptFanOut],
  scaleTwist:
      "The group has 10 million members (think a public broadcast channel). Do you still fan out to every member's inbox immediately, or switch to a hybrid model?",
  tradeoff:
      'Fan-out on write gives cheap, fast reads and rapid delivery, but causes write amplification proportional to group size. Fan-out on read shifts that cost to read time, which is cheaper to write but slower per read.',
  interviewFollowup:
      'How would delivery and read receipts change your fan-out design compared to just delivering the message body?',
  status: VerificationStatus.engineeringInference,
  sources: [],
);
