import '../concepts/databases.dart';
import '../concepts/interview_fundamentals.dart';
import '../side_quest.dart';

const capTheoremCheckout = SideQuest(
  id: 'cap-theorem-checkout',
  topic: 'INTERVIEW FUNDAMENTALS',
  minutes: 4,
  title: 'The region link is down. Keep selling or preserve correctness?',
  hook:
      'The region link is down.\n\nBoth regions still receive checkout requests for the same inventory.\n\nDo you keep selling, or preserve one correct answer?',
  question: 'During a partition, do you choose consistency or availability?',
  options: [
    QuestOption(
      id: 'both-consistency-availability',
      label:
          'You can keep both perfect consistency and full availability if your infrastructure is good enough.',
      feedback:
          'This is exactly what CAP theorem rules out during an actual partition; it is not an engineering-quality problem, it is a fundamental tradeoff.',
    ),
    QuestOption(
      id: 'cp-vs-ap-choice',
      label: 'Choose per operation: wait for quorum or reconcile later.',
      isCorrect: true,
      feedback:
          'Correct. CAP describes guarantees for a replicated operation during a partition, not one permanent label for the whole application.',
    ),
    QuestOption(
      id: 'cap-only-nosql',
      label:
          'CAP theorem only applies to NoSQL databases, not to application-level design decisions like this.',
      feedback:
          'CAP applies to guarantees over shared replicated state during a partition, regardless of whether the storage is SQL or NoSQL.',
    ),
  ],
  answer:
      'For a replicated operation during a partition, the system cannot guarantee both linearizable results and a successful response from every reachable side. It can reject or defer requests that cannot reach quorum, or accept independent writes and reconcile them later. The choice applies per operation and invariant, not necessarily to the entire application.',
  eli5:
      'Two bank branches lose their phone line to each other during a storm. Each branch must choose: stop serving customers until the line is back, or keep serving and risk disagreeing about balances later.',
  engineering:
      'Scarce inventory can be single-homed, protected by a reachable quorum, or preallocated as regional escrow quotas so each region can sell only its allocation. An order may remain available while inventory confirmation is pending, but the API must not represent a pending reservation as final. Unrelated or disjoint operations can continue even when this invariant cannot.',
  architecture: [
    ArchitectureStep(
      'Regional request',
      'Attempts an inventory operation while some replicas may be unreachable.',
    ),
    ArchitectureStep(
      'Consistency boundary',
      'Requires quorum, one authoritative region, or a preallocated regional quota.',
    ),
    ArchitectureStep(
      'Pending response path',
      'Defers confirmation when the invariant cannot be checked safely.',
    ),
    ArchitectureStep(
      'Reconciliation',
      'Resolves accepted asynchronous work without representing pending inventory as final.',
    ),
  ],
  concepts: [capTheorem, consistencyModels, databaseReplication],
  scaleTwist:
      'The partition resolves after ten minutes. Both regions accepted overlapping orders against the same limited-stock item. How do you reconcile without disappointing every customer equally badly?',
  tradeoff:
      'Rejecting or deferring protects a correctly enforced inventory invariant but loses immediate availability. Accepting independent writes preserves responses but may require conflict resolution, compensation, or customer-visible cancellation.',
  interviewFollowup:
      'Why is CAP theorem sometimes criticized as an oversimplification, and what does PACELC add to the picture?',
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'Gilbert and Lynch paper: Brewer’s conjecture and CAP',
      'https://www.comp.nus.edu.sg/~gilbert/pubs/BrewersConjecture-SigAct.pdf',
    ),
    Source(
      'Daniel Abadi paper: PACELC consistency and latency tradeoffs',
      'https://www.cs.umd.edu/~abadi/papers/abadi-pacelc.pdf',
    ),
  ],
);
