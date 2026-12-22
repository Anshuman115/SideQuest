import '../concepts/distributed_systems.dart';
import '../concepts/interview_fundamentals.dart';
import '../side_quest.dart';

const multiRegionConflictResolution = SideQuest(
  id: 'multi-region-conflict-resolution',
  topic: 'DISTRIBUTED SYSTEMS',
  minutes: 5,
  title: 'Two regions accept conflicting writes. Which one is allowed to win?',
  hook:
      'A user in Mumbai edits a document.\n\nA user in Virginia edits the same paragraph one second later.\n\nBoth regions accept the write.\n\nWhich version is correct when replication catches up?',
  question:
      'In a multi-region active-active architecture, how do you resolve two regions that both accepted a conflicting write to the same record?',
  options: [
    QuestOption(
      id: 'synchronous-cross-region',
      label:
          'Prevent it entirely by requiring every write to synchronously reach both regions before either accepts it.',
      feedback:
          'Synchronous cross-region coordination can preserve stronger consistency, but it gives up local-only write latency and may reject writes during a partition. That is a valid design with different requirements, not a conflict-resolution rule for the asynchronous design in this question.',
    ),
    QuestOption(
      id: 'accept-and-merge',
      label:
          'Accept that asynchronous multi-region writes can conflict, then apply a domain-specific rule such as last-write-wins, a CRDT merge, or explicit conflict surfacing.',
      isCorrect: true,
      feedback:
          'Correct. The merge rule must match the data. Last-write-wins may discard a valid edit, CRDTs work only when operations have safe merge semantics, and some conflicts need a user or business workflow to decide.',
    ),
    QuestOption(
      id: 'bigger-region-wins',
      label:
          'Whichever region has more total users wins every conflict, globally.',
      feedback:
          "This is not a coherent conflict-resolution rule for a specific record-level write; it has nothing to do with which write actually happened when or what either user intended, and would produce confusing, unpredictable behavior from the affected users' point of view.",
    ),
  ],
  answer:
      'The premise is an asynchronously replicated multi-writer design, not every active-active design. During a network partition, the system cannot keep accepting independent writes in both regions and also preserve linearizable consistency. If availability and local writes win, choose conflict semantics per data type: last-write-wins when losing a concurrent update is acceptable, a CRDT when operations have a valid deterministic merge, or explicit conflict surfacing when business intent cannot be merged safely.',
  eli5:
      "Two people editing the same shared to-do list from paper copies in different cities, mailing changes to each other. If the merge rule is simply 'combine every addition, and once something is crossed off it stays crossed off no matter which copy you're looking at,' both lists always end up matching, no matter which change happened to arrive first.",
  engineering:
      'DynamoDB Global Tables in multi-Region eventual consistency (MREC) mode replicate asynchronously and reconcile concurrent item updates with an internal last-writer-wins rule. DynamoDB also supports multi-Region strong consistency (MRSC), which makes a different latency, topology, and availability tradeoff, so not every Global Table should be described as LWW. Riak data types illustrate the CRDT approach: an observed-remove set tracks operations so replicas converge without choosing whichever update arrived last. CRDT convergence does not guarantee a semantically correct business outcome, so financial or ambiguous document edits may still require coordination or explicit review.',
  architecture: [
    ArchitectureStep(
      'Regional writers',
      'Accept concurrent updates while regions cannot communicate.',
    ),
    ArchitectureStep(
      'Versioned replication log',
      'Carries updates and their causal or logical metadata between regions.',
    ),
    ArchitectureStep(
      'Conflict detector',
      'Recognizes concurrent versions rather than silently assuming one happened later.',
    ),
    ArchitectureStep(
      'Domain merge policy',
      'Applies a deterministic merge, exposes a conflict, or routes to manual resolution.',
    ),
  ],
  concepts: [
    multiRegionActiveActive,
    crdtConflictResolution,
    capTheorem,
    consistencyModels,
  ],
  scaleTwist:
      "The document being edited has rich structure (nested comments, ordered lists, formatting) where a naive last-write-wins would silently discard entire sections of one user's edit. How does an operational-transform or CRDT-based collaborative editor (like the algorithms behind Figma or Google Docs) handle this more gracefully than field-level last-write-wins?",
  tradeoff:
      'Asynchronous multi-writer replication gives local write latency and partition availability, but accepts conflicts. Synchronous coordination can provide stronger consistency, but adds cross-region latency and may reject writes during a partition.',
  interviewFollowup:
      'How would you decide, for a specific data type in your system, whether last-write-wins is an acceptable resolution strategy or whether you need a CRDT or explicit user-facing conflict resolution?',
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'Amazon DynamoDB Global Tables consistency modes',
      'https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/GlobalTables.html',
    ),
    Source(
      'Riak documentation, "Data Types"',
      'https://docs.riak.com/riak/kv/latest/developing/data-types/',
    ),
  ],
);
