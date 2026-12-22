import '../concepts/distributed_systems.dart';
import '../side_quest.dart';

const splitBrainLeaderElection = SideQuest(
  id: 'split-brain-leader-election',
  topic: 'DISTRIBUTED SYSTEMS',
  minutes: 4,
  title:
      "A network blip splits your cluster in two. Both halves think they're in charge. What went wrong?",
  hook:
      'A brief network partition separates your five-node cluster into a group of three and a group of two.\n\nThe old leader on the minority side may still believe it is leader and append commands, but it can no longer commit or safely acknowledge them.',
  question: 'How does a cluster stop two leaders from writing?',
  options: [
    QuestOption(
      id: 'ping-speed',
      label:
          'Nodes periodically ping each other and the one that responds fastest stays leader.',
      feedback:
          'Response speed says nothing about which side has a majority of nodes; the minority side could still respond fast to each other while being completely cut off from the majority.',
    ),
    QuestOption(
      id: 'quorum-majority',
      label: 'Only a quorum-backed candidate can become leader.',
      isCorrect: true,
      feedback:
          'Exactly. A partition can leave an old leader believing it is still leader, but it cannot commit new commands without quorum. A newly elected leader must win a majority and preserve every committed entry.',
    ),
    QuestOption(
      id: 'merge-later',
      label:
          'Both leaders keep serving writes, and a background job merges the two histories later.',
      feedback:
          'This describes eventual, after-the-fact conflict resolution (closer to a CRDT or multi-region active-active design), not standard leader-election consensus; and for most workloads, silently merging two divergent write histories risks losing or corrupting data.',
    ),
  ],
  answer:
      'A partition can leave an old Raft leader temporarily believing it is still leader. Safety does not depend on that node immediately stepping down: it cannot commit new entries without a majority, while a leader for a newer term must win majority votes and contain all committed entries. When the old leader later observes a higher term, it steps down and its conflicting uncommitted suffix is replaced.',
  eli5:
      "Two people each think they're the only manager on shift because the phone lines are down between the two store locations; the rule that fixes this is 'you're only really the manager if more than half the staff, company-wide, agree you are,' which only one location can ever satisfy.",
  engineering:
      'Raft nodes track monotonically increasing terms. A follower that misses heartbeats may start an election, but it becomes leader only after majority votes and only if its log is sufficiently up to date. A leader directly commits a current-term entry after replication to a majority; earlier entries then become committed indirectly. An isolated old leader may append entries, but a correct API must not report them durable before commitment. After healing, the higher term makes it step down and log matching removes its conflicting uncommitted suffix.',
  architecture: [
    ArchitectureStep(
      'Old leader partition',
      'May still believe it leads but cannot safely commit without a majority.',
    ),
    ArchitectureStep(
      'Majority partition',
      'Elects a candidate for a newer term using majority votes.',
    ),
    ArchitectureStep(
      'Commit quorum',
      'Commits only entries that satisfy the consensus commitment rules.',
    ),
    ArchitectureStep(
      'Term reconciliation',
      'Forces the old leader to step down after it observes a higher term.',
    ),
  ],
  concepts: [
    splitBrain,
    raftLeaderElection,
    consensusAlgorithms,
    quorumReadsWrites,
  ],
  scaleTwist:
      'A client times out after an isolated leader appends but cannot commit a command. How can the client retry without duplicating the effect if that command is later committed?',
  tradeoff:
      'Majority commitment lets a cluster tolerate losing up to (N-1)/2 nodes, but the minority side cannot acknowledge new writes as committed during a partition even if clients can still reach its old leader.',
  interviewFollowup:
      'What should an isolated old leader return when it cannot commit, and how can a client safely discover and retry against the current leader?',
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'Raft consensus paper (Ongaro & Ousterhout)',
      'https://raft.github.io/raft.pdf',
    ),
    Source(
      'etcd Raft implementation documentation',
      'https://github.com/etcd-io/raft',
    ),
  ],
);
