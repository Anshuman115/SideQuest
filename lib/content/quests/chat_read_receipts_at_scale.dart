import '../concepts/messaging.dart';
import '../concepts/networking.dart';
import '../side_quest.dart';

const chatReadReceiptsAtScale = SideQuest(
  id: 'chat-read-receipts-at-scale',
  topic: 'MESSAGING',
  minutes: 3,
  title: '500-person chat, one message. Do you write 500 receipt rows?',
  hook:
      'Naively, tracking "has Alice seen this message" for every message and every participant multiplies writes by both message volume and group size.\n\nIn a busy, large group, that is an enormous number of tiny writes for information nobody actually needs at that granularity.',
  question:
      'How do you design read receipts for group chats that scale to hundreds of participants and thousands of messages, without a write explosion?',
  options: [
    QuestOption(
      id: 'per-message-per-reader-rows',
      label:
          'Write a "seen" row for every (message, reader) pair as each participant reads each message.',
      feedback:
          'In a 500-person group with thousands of messages, this multiplies writes by both dimensions, producing millions of tiny rows for information a single pointer per user could capture instead.',
    ),
    QuestOption(
      id: 'high-water-mark-cursor',
      label:
          "Store a single high-water-mark cursor per (user, conversation) indicating the last message they've seen, updated on scroll/view and debounced client-side.",
      isCorrect: true,
      feedback:
          "This captures the same practical information; 'Alice has seen up to message #482'; with one small updated value per user per conversation instead of one row per message per person.",
    ),
    QuestOption(
      id: 'disable-above-threshold',
      label:
          'Only show read receipts in chats with fewer than 10 participants, and disable the feature above that.',
      feedback:
          'Hiding detailed receipts may be a valid product choice, but it does not satisfy the stated read-receipt requirement. Delivery and read state are separate signals.',
    ),
  ],
  answer:
      "Give every conversation message a server-assigned monotonic sequence. Store one last-read sequence per user and conversation, meaning that the user has seen the contiguous prefix through N. Debounce client updates and persist only forward movement. Other clients derive whether message M was seen by comparing M with each authorized participant's cursor.",
  eli5:
      "In a group chat, instead of stamping 'seen by Alice' on every single message Alice scrolls past, the app just moves one marker forward: 'Alice has seen up to message #482'; one small update instead of hundreds.",
  engineering:
      'Use a server sequence, not a wall-clock timestamp, because timestamps can tie or arrive out of order. Persist last_read_seq = max(existing, incoming) so retries and delayed packets never move the cursor backward. This model is compact but assumes read state is a contiguous prefix; it cannot represent skipped messages. An indexed query for cursors at or beyond a message sequence can produce an exact seen-by list, with cost proportional to index work plus the returned users.',
  architecture: [
    ArchitectureStep(
      'Client viewport',
      'Tracks the highest contiguous message sequence the user has actually viewed.',
    ),
    ArchitectureStep(
      'Debounced cursor update',
      'Coalesces many viewed messages into one monotonic update.',
    ),
    ArchitectureStep(
      'Participant cursor store',
      'Persists one last-read position per user and conversation.',
    ),
    ArchitectureStep(
      'Seen-by query or cache',
      'Compares cursors with one message sequence and materializes hot lists when needed.',
    ),
  ],
  concepts: [readReceiptFanOut, websocketProtocol, batchWindowAggregation],
  scaleTwist:
      'Product wants the exact seen-by list for one message. Can you derive it from participant cursors without per-message rows, and what does that read cost?',
  tradeoff:
      'For a totally ordered conversation, cursor comparison gives exact seen status and an exact seen-by list for the contiguous-prefix definition. It cannot represent holes or out-of-order reads. Large lists still cost at least the number of returned users, so cache or materialize only when product demand justifies it.',
  interviewFollowup:
      'How would you index or materialize participant cursors so an exact seen-by list stays fast in a very large group?',
  status: VerificationStatus.engineeringInference,
  sources: [],
);
