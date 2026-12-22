import '../concept.dart';

const consensusAlgorithms = Concept(
  id: 'consensus-algorithms',
  name: 'Consensus algorithms',
  summary:
      'Rules that let several machines agree on the same decisions, in the same order, even if some of them stop.',
  how:
      'A decision counts once a majority has accepted it. With five machines, three must agree, so the group keeps working after two stop. Two halves of a split network cannot both have a majority. Raft and Paxos are well known examples, used to keep configuration and lock records consistent.',
  avoid:
      'Each decision waits for network round trips. Without a majority, nothing new is decided. Raft and Paxos do not protect against machines that lie.',
);

const raftLeaderElection = Concept(
  id: 'raft-leader-election',
  name: 'Raft leader election',
  summary:
      'The machines vote for one leader to order all writes, and vote again if it goes silent.',
  how:
      'The leader sends regular heartbeats. A machine that hears none for a random short time, such as 150 to 300 ms, starts a new term and asks for votes. A majority makes it leader. Voters refuse a candidate whose log is behind their own, so committed writes are kept.',
  avoid:
      'Writes pause during an election, and nothing commits without a majority. Do not write your own. Use a tested system such as etcd.',
);

const distributedLock = Concept(
  id: 'distributed-lock',
  name: 'Distributed lock',
  summary:
      'A shared record that lets only one machine at a time do a particular job.',
  how:
      'Workers try to create the key report-lock in Redis with a 30 second expiry. Only one succeeds. The expiry frees the lock if that worker dies. If the worker only froze and wakes later, it may still write. The storage should reject its older lock number, called a fencing token.',
  avoid:
      'An expiring lock cannot alone promise only one actor. Prefer a database constraint or a safely repeatable job when that solves the problem.',
);

const vectorClocks = Concept(
  id: 'vector-clocks',
  name: 'Vector clocks',
  summary:
      'Counters kept per machine that show whether one change knew about another, or both happened independently.',
  how:
      "A version carries a count for each writer, such as A:2, B:1. Version A:3, B:1 is newer because no count is lower. A:2, B:2 compared with A:3, B:1 is a conflict, since each has something the other lacks. This works without trusting anyone's wall clock.",
  avoid:
      'They detect conflicts but do not resolve them. The counters grow with the number of writers. With a single leader ordering writes, you rarely need them.',
);

const quorumReadsWrites = Concept(
  id: 'quorum-reads-writes',
  name: 'Quorum reads and writes',
  summary:
      'Require enough copies to answer each read and write that the two groups share at least one copy.',
  how:
      'With 3 copies, a write waits for 2 and a read asks 2. Any 2 and any 2 overlap, so a read reaches a copy that has the last successful write. Version numbers show which answer is newest. One dead copy does not stop reads or writes.',
  avoid:
      'The overlap alone is not strong consistency. Simultaneous writes, failed writes, clock based versions and stand-in copies can still give surprising reads.',
);

const twoPhaseCommit = Concept(
  id: 'two-phase-commit',
  name: 'Two-phase commit',
  summary:
      'A coordinator asks every participant if it can commit, and tells them to commit only if all say yes.',
  how:
      'To move stock between two databases, the coordinator first asks both to prepare. Each saves the change, locks the rows and votes. If both vote yes, it records the decision and tells them to commit. Otherwise both abort. A participant that voted yes must keep its locks until it hears the decision.',
  avoid:
      'If the coordinator dies at the wrong moment, participants wait with rows locked. It is slow across regions, and outside services such as card networks cannot join.',
);

const sagaPattern = Concept(
  id: 'saga-pattern',
  name: 'Saga pattern',
  summary:
      'Split a long task into local transactions, and if a later step fails, undo earlier ones with new actions.',
  how:
      "A trip booking takes a flight, then a hotel, then payment. If payment fails, the saga cancels the hotel and then the flight. One coordinator can drive the steps, or each service can react to the previous step's event. Every step and undo may be retried, so each must be safe to repeat.",
  avoid:
      'Others can see the half finished state. Some actions cannot be undone, such as a sent email. Use one database transaction when the data lives together.',
);

const splitBrain = Concept(
  id: 'split-brain',
  name: 'Split-brain',
  summary:
      'A network break leaves two machines both acting as leader and accepting different writes.',
  how:
      'Two database servers lose contact with each other. The standby assumes the leader is dead and takes over, but the old leader is still serving some users. Both now sell the last ticket. Requiring a majority vote to lead, and rejecting writes from an older leader, prevents this.',
  avoid:
      'A timeout cannot tell a dead machine from an unreachable or frozen one. Do not rely on time limits alone to stop an old leader writing.',
);

const gossipProtocol = Concept(
  id: 'gossip-protocol',
  name: 'Gossip protocol',
  summary:
      'Each machine regularly swaps what it knows with a few random others, until the news reaches everyone.',
  how:
      'Every second, a node picks a peer and they compare lists of who is alive. One node learns that another has joined, tells a few, and they tell a few more. In a cluster of 1,000 machines, news can spread in seconds with no central server. Cassandra shares cluster state this way.',
  avoid:
      'Machines can disagree for a while, and a slow one may be wrongly suspected. Do not use it alone where everyone must agree, such as choosing a leader.',
);

const clockSkew = Concept(
  id: 'clock-skew',
  name: 'Clock skew',
  summary:
      'The clocks of two machines show different times, even when both look correct on their own.',
  how:
      'Server A is 200 ms ahead of server B. A user saves on A, then saves again 50 ms later on B. The second save has the earlier timestamp, so a rule that keeps the latest time throws it away. NTP reduces the gap but does not remove it.',
  avoid:
      'Do not order events from different machines by wall clock alone. Use versions or sequence numbers, and measure durations with a clock that never jumps back.',
);

const multiRegionActiveActive = Concept(
  id: 'multi-region-active-active',
  name: 'Multi-region active-active',
  summary:
      'Two or more regions serve live writes at the same time, instead of one working and the others waiting.',
  how:
      'Users in Mumbai write to Mumbai and users in Frankfurt write to Frankfurt. Each record can have one home region, or both can accept changes to it and merge them later. If copies are sent after replying, writes are fast but regions can disagree for a while, or lose recent writes in a failure.',
  avoid:
      'Do not choose it without a rule for two regions changing the same record. Waiting for another region before replying makes every such write slower.',
);

const crdtConflictResolution = Concept(
  id: 'crdt-conflict-resolution',
  name: 'CRDT conflict resolution',
  summary:
      'Data types built so that copies edited separately always merge to the same result, with no coordinator.',
  how:
      'In a counter of page likes, each server only raises its own number. Merging takes the highest number seen for each server, then adds them up. Mumbai with 5 and London with 3 gives 8, in any merge order, even if a message arrives twice.',
  avoid:
      'The merge follows fixed rules, not what people meant. It cannot keep rules such as never sell below zero stock. Extra bookkeeping takes space.',
);

const syncConflictDetection = Concept(
  id: 'sync-conflict-detection',
  name: 'Sync conflict detection',
  summary:
      'Before overwriting, check whether both sides changed a file since they last matched.',
  how:
      'A laptop last synced version 7 of notes.txt. It goes offline and edits it. Meanwhile a phone saves version 8. When the laptop reconnects and says its edit is based on 7, the server sees that 8 exists and keeps both, or asks for a merge.',
  avoid:
      'Detection does not merge anything. Do not rely on file modification times, since device clocks can be wrong.',
);
