import '../concepts/distributed_systems.dart';
import '../concepts/observability.dart';
import '../concepts/scalability.dart';
import '../side_quest.dart';

const gossipProtocolMembership = SideQuest(
  id: 'gossip-protocol-membership',
  topic: 'DISTRIBUTED SYSTEMS',
  minutes: 4,
  title: '2,000 nodes, no central registry. Who knows who is alive?',
  hook:
      "A central registry that every node polls for cluster membership becomes its own bottleneck at this scale, and a single point of failure to boot.\n\nYet every node still needs a reasonably fresh view of who's up.",
  question: 'How do nodes learn who is alive without a full mesh?',
  options: [
    QuestOption(
      id: 'full-mesh-heartbeat',
      label:
          'Every node opens a persistent connection to every other node and streams heartbeats directly.',
      feedback:
          "This is O(n^2) connections; at 2,000 nodes that's roughly two million simultaneous connections, which is exactly the scaling wall gossip is designed to avoid.",
    ),
    QuestOption(
      id: 'gossip-random-peers',
      label: 'Share membership with a few random peers each round.',
      isCorrect: true,
      feedback:
          'Correct; this is gossip. Each round, a node picks a handful of random peers, and any new information propagates exponentially, reaching the whole cluster in roughly O(log n) rounds without any node needing a full connection list.',
    ),
    QuestOption(
      id: 'elected-poller',
      label:
          'A single elected node polls every other node in a round-robin and broadcasts the results.',
      feedback:
          'That single elected node becomes exactly the bottleneck and single point of failure the design was trying to avoid, just with an extra election step on top.',
    ),
  ],
  answer:
      'Each Cassandra node stores endpoint state for known cluster members but exchanges updates with only selected peers each round. Generation and version counters let receivers reject stale endpoint state. Gossip spreads metadata without a central broadcaster, while each node independently uses failure-detection evidence to decide whether a peer is reachable.',
  eli5:
      'Office gossip: nobody sends a company-wide memo when something happens; everyone just mentions it to a couple of coworkers at the coffee machine, and within a few rounds of that, the whole office knows, without anyone having had to talk to everyone.',
  engineering:
      'Every second, Cassandra updates its local heartbeat version, exchanges endpoint state with a random peer, may contact an unreachable peer, and may gossip with a seed. State uses a generation and version pair so older information can be ignored. A Phi Accrual Failure Detector interprets heartbeat history locally; UP and DOWN are local decisions rather than facts propagated by gossip. Views can therefore disagree temporarily, and routing must tolerate stale liveness information.',
  architecture: [
    ArchitectureStep(
      'Local endpoint state',
      'Stores known members with generation and version metadata.',
    ),
    ArchitectureStep(
      'Selected peers',
      'Exchange only a bounded subset of membership updates each round.',
    ),
    ArchitectureStep(
      'Version merge',
      'Rejects stale endpoint state and spreads newer state epidemically.',
    ),
    ArchitectureStep(
      'Local failure detector',
      'Makes a local liveness judgment rather than a consensus decision.',
    ),
  ],
  concepts: [gossipProtocol, consistentHashing, healthChecks],
  scaleTwist:
      'A node restarts and advertises older endpoint state. How do generation and version values distinguish its new incarnation from stale gossip about the previous process?',
  tradeoff:
      'Gossip trades immediate, fully accurate membership knowledge for horizontal scalability; every node eventually learns the truth, but during the propagation window, different nodes can legitimately disagree about who is currently alive.',
  interviewFollowup:
      'How would you tune the gossip interval and fanout to trade convergence speed against network overhead for a 10,000-node cluster?',
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'Apache Cassandra architecture documentation',
      'https://cassandra.apache.org/doc/latest/cassandra/architecture/dynamo.html',
    ),
    Source(
      'SWIM gossip protocol paper',
      'https://www.cs.cornell.edu/projects/Quicksilver/public_pdfs/SWIM.pdf',
    ),
  ],
);
