import '../concepts/distributed_systems.dart';
import '../side_quest.dart';

const databaseLeaderCrash = SideQuest(
  id: 'database-leader-crash',
  topic: 'DISTRIBUTED SYSTEMS',
  minutes: 4,
  title: 'The primary dies at 3 a.m. How does quorum pick a new leader?',
  hook:
      'The primary dies at 3 a.m.\n\nTwo replicas still believe they can accept writes.\n\nOnly one leader can commit the next history.\n\nHow does quorum choose safely?',
  question: 'How does a cluster choose one safe leader?',
  options: [
    QuestOption(
      id: 'self-declares-leader',
      label:
          'The replica with the most recent data simply declares itself the leader.',
      feedback:
          'A node may believe it is leader while isolated, but without quorum it must not commit new entries.',
    ),
    QuestOption(
      id: 'raft-majority-vote',
      label: 'Require a majority vote before a node becomes leader.',
      isCorrect: true,
      feedback:
          'Correct. Together with one vote per node per term, a majority permits at most one elected leader in that term.',
    ),
    QuestOption(
      id: 'human-confirms-leader',
      label:
          'An external human operator must always confirm the new leader before any writes resume.',
      feedback:
          'That would mean minutes of total write downtime for every crash, which defeats the purpose of automated failover.',
    ),
  ],
  answer:
      'In Raft, a node that stops hearing from the leader after a randomized timeout can become a candidate and request votes. Each voter grants at most one vote per term, and a candidate needs a majority, so at most one leader is elected in that term. An isolated old leader may temporarily believe it remains leader, but it cannot commit without quorum.',
  eli5:
      "A classroom votes for a new note-taker the moment the current one leaves the room; but a new note-taker only counts if a majority of the class actually voted for them, so two students can't both claim the job.",
  engineering:
      'Each node tracks a monotonically increasing term. A voter rejects stale terms, votes at most once in the current term, and grants that vote only to a candidate whose log is at least as up-to-date. The leader acknowledges a write as committed only after quorum replication. Entries accepted but not committed may later be overwritten and must never have been reported to the client as committed.',
  architecture: [
    ArchitectureStep(
      'Current leader',
      'Appends a proposed command but acknowledges it only after the required commitment rule.',
    ),
    ArchitectureStep(
      'Replicated log',
      'Copies entries to followers while tracking their term and index.',
    ),
    ArchitectureStep(
      'Majority election',
      'Elects at most one new leader per term because voters grant one vote per term.',
    ),
    ArchitectureStep(
      'Committed state machine',
      'Applies only committed entries and may overwrite entries that were never committed.',
    ),
  ],
  concepts: [raftLeaderElection, consensusAlgorithms, quorumReadsWrites],
  scaleTwist:
      'The cluster splits into two network partitions of 3 nodes and 2 nodes respectively, with the old leader in the smaller partition. What happens on each side?',
  tradeoff:
      'Majority election protects committed-log safety, but writes pause during election and cannot progress without quorum. A stale isolated leader can still accept a request locally, so clients and storage nodes must respect terms and commit acknowledgements.',
  interviewFollowup:
      "Why does Raft require the candidate's log to be at least as up-to-date as the voter's before granting a vote?",
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'Raft Consensus Algorithm paper (Ongaro and Ousterhout)',
      'https://raft.github.io/raft.pdf',
    ),
    Source(
      'etcd documentation: Raft',
      'https://etcd.io/docs/v3.5/learning/why/',
    ),
  ],
);
