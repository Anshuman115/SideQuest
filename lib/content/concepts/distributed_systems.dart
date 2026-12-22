import '../concept.dart';

const consensusAlgorithms = Concept(
  id: 'consensus-algorithms',
  name: 'Consensus algorithms',
  category: ConceptCategory.distributedSystems,
  definition:
      'Protocols that let a group of distributed nodes agree on a single value or sequence of operations even if some nodes fail or messages are delayed.',
  eli5Definition:
      "A group of friends deciding on a restaurant by a formal vote, where even if a few friends' phones die mid-vote, the rest can still reach a decision everyone will honor.",
  technicalDefinition:
      'Algorithms like Paxos and Raft achieve consensus by requiring a majority (quorum) of nodes to agree before a value is considered committed, tolerating up to floor((n-1)/2) node failures; they underpin leader election, distributed logs, and configuration stores where every node must see the same sequence of events.',
  whyItExists: [
    "Distributed nodes can't just trust each other's local state without message delays and failures corrupting it",
    'A majority quorum tolerates minority failures while guaranteeing no two conflicting values are both committed',
    'Needed anywhere multiple nodes must agree on one truth: a leader, a log entry, a lock owner',
  ],
  examples: [
    'etcd using Raft to replicate Kubernetes cluster state',
    "Zookeeper's Zab protocol for coordinating distributed locks and configuration",
  ],
  whenNotToUse:
      'Unnecessary overhead for a single-node system or one with a natural single source of truth; reach for it only when multiple nodes must agree under failure.',
  tools: ['etcd', 'Consul'],
  color: 0xFFB8B8FF,
);

const raftLeaderElection = Concept(
  id: 'raft-leader-election',
  name: 'Raft leader election',
  category: ConceptCategory.distributedSystems,
  definition:
      'A consensus protocol where nodes elect a single leader via majority vote to serialize all writes, re-electing if the leader fails.',
  eli5Definition:
      'A classroom picking one student to write notes on the board; if that student steps out, the class quickly votes for a replacement so note-taking never stops for long.',
  technicalDefinition:
      "Raft nodes are in one of three states (follower, candidate, leader); a follower that doesn't hear a heartbeat within a randomized election timeout becomes a candidate and requests votes, winning with a majority. The elected leader alone accepts writes and replicates them to followers via an append-only log.",
  whyItExists: [
    'A single leader avoids write conflicts that would arise from multiple nodes accepting writes concurrently',
    'Randomized timeouts prevent split-vote deadlocks between competing candidates',
    'Automatic re-election gives the cluster self-healing availability after a leader crash',
  ],
  examples: [
    'etcd and Consul both implementing Raft for leader election and log replication',
    'CockroachDB using Raft per data range to elect a range leader',
  ],
  whenNotToUse:
      'Do not implement Raft yourself for ordinary application coordination. Prefer a proven system such as etcd or Consul unless consensus is the product you are building.',
  tools: ['etcd', 'Consul sessions'],
  color: 0xFFC6F66A,
);

const distributedLock = Concept(
  id: 'distributed-lock',
  name: 'Distributed lock',
  category: ConceptCategory.distributedSystems,
  definition:
      "A lock held across multiple processes or machines so only one holder can perform a critical action at a time, even though they don't share memory.",
  eli5Definition:
      'A single physical key to a shared storage unit; whoever holds the key can go in, and everyone else has to wait for it to come back.',
  technicalDefinition:
      'Distributed locks are commonly implemented with Redis SETNX plus a TTL (or the Redlock algorithm across multiple Redis nodes), or with Zookeeper/etcd ephemeral nodes backed by consensus. The hard part is handling the holder crashing without releasing it, hence lease TTLs and fencing tokens to prevent a stale holder from acting after its lease expired.',
  whyItExists: [
    'Multiple app instances need mutual exclusion over a shared resource neither owns exclusively',
    'A crashed lock holder must not block the resource forever, hence lease-based expiry',
    'Prevents double-processing of the same job or double-booking of the same resource',
  ],
  examples: [
    'Redis-based locks preventing two workers from processing the same scheduled job',
    'Zookeeper ephemeral znodes coordinating leader-only writers in a cluster',
  ],
  whenNotToUse:
      'If work can be made idempotent or naturally partitioned, avoid a lock entirely; locks add latency and a new failure mode.',
  tools: ['DynamoDB conditional writes', 'Redis leases'],
  color: 0xFF9DD8FF,
);

const vectorClocks = Concept(
  id: 'vector-clocks',
  name: 'Vector clocks',
  category: ConceptCategory.distributedSystems,
  definition:
      'A mechanism for tracking causality between events in a distributed system without relying on synchronized wall-clock time.',
  eli5Definition:
      "Instead of trusting everyone's wristwatch, each person keeps a tally of how many messages they've seen from every other person, so you can tell one event happened before another from the tallies alone.",
  technicalDefinition:
      "A vector clock is a vector of per-node counters attached to each event; comparing two vectors tells you whether one event causally preceded another, happened after, or is concurrent, which physical timestamps can't reliably express under clock skew. Used to detect and resolve conflicting concurrent writes in leaderless systems.",
  whyItExists: [
    'Physical clocks drift across machines, so timestamp ordering alone is unreliable for causality',
    'Leaderless replicated systems need a way to detect concurrent conflicting writes',
    'Enables merge-based conflict resolution with actual causal information',
  ],
  examples: [
    "Amazon Dynamo's original use of vector clocks to detect conflicting writes",
    "Riak's vector clocks flagging sibling values for application-level conflict resolution",
  ],
  whenNotToUse:
      'Adds real complexity; most systems prefer a single leader or CRDTs over vector clocks unless building a leaderless store.',

  color: 0xFFFFBF69,
);

const quorumReadsWrites = Concept(
  id: 'quorum-reads-writes',
  name: 'Quorum reads and writes',
  category: ConceptCategory.distributedSystems,
  definition:
      'Requiring a minimum number (quorum) of replicas to acknowledge a read or write before it is considered successful, balancing consistency and availability.',
  eli5Definition:
      'A committee decision only counts once a majority of members have signed off, so no single absent member can block or silently override the decision.',
  technicalDefinition:
      'In an N-replica system, writes acknowledged by W replicas and reads confirmed by R replicas share at least one replica when W + R > N. So a read reaches a replica that has the last completed write, and versions tell it which value is newest. This alone is not strong consistency: writes at the same moment, failed writes and clock-based versions can still cause surprises. Tuning W and R trades latency and availability against consistency.',
  whyItExists: [
    'Waiting for all N replicas hurts availability; trusting just one risks stale or lost data',
    'Overlap lets a read reach the last completed write without asking every replica',
    'Lets operators tune the consistency/latency/availability tradeoff per query',
  ],
  examples: [
    "Cassandra's QUORUM consistency level requiring majority acks on read and write",
    "DynamoDB's quorum-based replication across three availability zones",
  ],
  whenNotToUse:
      'Do not pay quorum latency when stale reads are harmless and availability matters more. Quorums also do not automatically resolve concurrent writes.',
  tools: ['Cassandra quorum', 'DynamoDB consistency modes'],
  color: 0xFFFF8FAB,
);

const twoPhaseCommit = Concept(
  id: 'two-phase-commit',
  name: 'Two-phase commit',
  category: ConceptCategory.distributedSystems,
  definition:
      'A protocol where a coordinator asks all participants to prepare a transaction, then only commits it everywhere if every participant agrees.',
  eli5Definition:
      'Like a wedding officiant asking everyone "does anyone object?" before pronouncing the marriage; if even one person objects, the whole thing is called off.',
  technicalDefinition:
      'In the prepare phase, a coordinator asks every participant to lock resources and confirm it can commit; if all vote yes, the coordinator sends a commit message in the second phase, otherwise it sends abort. It guarantees atomicity across nodes but blocks all participants; holding locks; while waiting on the coordinator, and if the coordinator crashes after prepare but before commit, participants are stuck in an uncertain state.',
  whyItExists: [
    'Some operations (e.g. moving money across two separate databases) must succeed or fail everywhere, never partially',
    'Distributed transactions need a way to reach agreement without a single shared lock manager',
    'Legacy XA-compliant systems (many relational databases, JMS brokers) standardized on this protocol',
  ],
  examples: [
    'XA transactions coordinating a JMS message send with a database commit',
    'Distributed SQL engines like Google Spanner using a 2PC-like commit for cross-shard transactions',
  ],
  whenNotToUse:
      'Avoid for high-throughput services; the blocking locks and coordinator dependency make it a latency and availability liability; prefer sagas or eventual consistency when participants can tolerate compensating actions.',
  tools: ['XA transactions', 'Atomikos'],
  color: 0xFFC6F66A,
);

const sagaPattern = Concept(
  id: 'saga-pattern',
  name: 'Saga pattern',
  category: ConceptCategory.distributedSystems,
  definition:
      'A way to manage a multi-step distributed transaction as a sequence of local transactions, each with a compensating action to undo it if a later step fails.',
  eli5Definition:
      'Booking a flight, a hotel, and a rental car separately; if the car booking fails, you cancel the flight and hotel instead of never having booked anything atomically in the first place.',
  technicalDefinition:
      'A saga executes a chain of local transactions across services, either orchestrated by a central coordinator that explicitly calls each step and its compensator, or choreographed via events where each service reacts to the previous step and emits its own event. Unlike two-phase commit, no distributed lock is held across steps; failures are handled after the fact by running compensating transactions, which trades strict atomicity for availability.',
  whyItExists: [
    'Microservices each own their own database, so no shared transaction manager can span them',
    'Holding cross-service locks (as 2PC would) is unacceptable for latency and availability at scale',
    'Business processes like order fulfillment are naturally a sequence of reversible steps',
  ],
  examples: [
    "Uber's trip-and-payment saga: reserve driver, charge card, on failure release driver and refund",
    'E-commerce order sagas that reserve inventory, charge payment, and ship, with compensations for each',
  ],
  whenNotToUse:
      "Don't use sagas where partial completion is unacceptable even briefly, such as regulatory double-entry ledger postings; those need real atomicity, not eventual compensation.",
  tools: ['AWS Step Functions', 'Temporal'],
  color: 0xFF9DD8FF,
);

const splitBrain = Concept(
  id: 'split-brain',
  name: 'Split-brain',
  category: ConceptCategory.distributedSystems,
  definition:
      'A cluster partition where two nodes each believe they are the leader and both accept writes, producing conflicting data.',
  eli5Definition:
      "Two people each think they're the only manager on shift and both approve conflicting schedule changes because they can't see what the other approved.",
  technicalDefinition:
      'Split-brain occurs when a network partition isolates a leader from the rest of a cluster, and the majority side elects a new leader while the old leader; unaware it lost quorum; keeps serving writes. Consensus protocols (Raft, Paxos) prevent this by requiring a leader to hold a majority quorum to commit, and fencing tokens or lease-based leadership with short TTLs limit how long a stale leader can act before yielding.',
  whyItExists: [
    'Network partitions are unavoidable at scale, and each side of a partition still has healthy nodes that want to make progress',
    'Without a strict quorum rule, both sides of a partition will try to keep serving traffic',
    'Naming and understanding split-brain is prerequisite to designing correct leader election',
  ],
  examples: [
    'A Redis Sentinel deployment with a network partition promoting two masters simultaneously',
    'An Elasticsearch cluster before minimum_master_nodes was enforced, electing two masters during a network split',
  ],
  whenNotToUse:
      'Do not solve split brain only with time-based leases when clocks, pauses, or delayed messages can let an old leader continue writing.',

  color: 0xFFFFBF69,
);

const gossipProtocol = Concept(
  id: 'gossip-protocol',
  name: 'Gossip protocol',
  category: ConceptCategory.distributedSystems,
  definition:
      'A decentralized way for nodes to spread membership and state information by periodically exchanging what they know with a few random peers.',
  eli5Definition:
      "Office gossip: you don't need a company-wide memo for news to spread; everyone just tells a couple of coworkers, and within a few rounds, everyone knows.",
  technicalDefinition:
      "Each node periodically picks a small random subset of peers and exchanges membership/state digests (e.g. via SWIM or Cassandra's gossip protocol), merging in anything new. This gives eventually-consistent membership views with O(log n) rounds to converge and no central coordinator, but it means every node can briefly disagree about who is alive during a rapid change.",
  whyItExists: [
    'A central membership registry becomes a single point of failure and a bottleneck at cluster scale',
    'Gossip scales membership dissemination without any node needing global knowledge upfront',
    'Failure detection needs to work even when the node doing the detecting is not directly connected to the failing node',
  ],
  examples: [
    "Cassandra's gossip protocol for ring membership and node health",
    'Serf and Consul using the SWIM protocol for cluster membership',
  ],
  whenNotToUse:
      'Not ideal when you need strongly consistent, immediately accurate membership (e.g. for quorum decisions); gossip trades immediacy for scalability.',
  tools: ['Cassandra gossip', 'HashiCorp memberlist'],
  color: 0xFFBBA6FF,
);

const clockSkew = Concept(
  id: 'clock-skew',
  name: 'Clock skew',
  category: ConceptCategory.distributedSystems,
  definition:
      'The difference between the system clocks of two machines in a distributed system, which breaks any logic that assumes clocks are perfectly synchronized.',
  eli5Definition:
      "Two people's watches are each a few minutes off in different directions; if they both trust their own watch to decide who arrived first, they can disagree about the order of events that actually happened in a clear sequence.",
  technicalDefinition:
      "Even with NTP, commodity server clocks typically drift by tens of milliseconds and can jump seconds during resync; any protocol using wall-clock timestamps for ordering (lock TTL expiry, last-write-wins conflict resolution, JWT expiry) is only as correct as the assumed clock bound. Google's Spanner addresses this with TrueTime, which exposes an explicit uncertainty interval instead of pretending clocks are exact.",
  whyItExists: [
    'NTP synchronization is best-effort, not a hard guarantee; VM migrations and NTP outages cause real skew',
    'Distributed locks, leader leases, and last-write-wins conflict resolution all implicitly assume bounded clock drift',
    'Explains a whole class of subtle bugs: expired-too-early tokens, locks released too soon, wrong "latest" writes',
  ],
  examples: [
    "A Kubernetes node with a stalled NTP daemon causing its pods' TLS certs to appear invalid",
    "Cassandra's last-write-wins conflict resolution silently discarding a newer write from a node with a lagging clock",
  ],
  whenNotToUse:
      'Do not use wall-clock timestamps alone to order distributed events or enforce correctness across machines.',

  color: 0xFFFFBF69,
);

const multiRegionActiveActive = Concept(
  id: 'multi-region-active-active',
  name: 'Multi-region active-active',
  category: ConceptCategory.distributedSystems,
  definition:
      'An architecture where multiple geographic regions all accept live writes simultaneously, rather than one region being primary and others standby.',
  eli5Definition:
      "Two bank branches on opposite sides of a city, both able to update the same customer's balance at the same time, instead of one branch having to fax the other before making any change.",
  technicalDefinition:
      'Active-active requires either partitioning writes by key so each key has one owning region (avoiding conflicts by construction), or accepting concurrent writes to the same key in different regions and resolving conflicts after the fact via last-write-wins, CRDTs, or application-level merge logic; replication between regions is often asynchronous, because waiting for another region makes every write slower. Regions can then disagree for a short time. Some systems wait for another region and stay consistent, at the cost of slower writes and fewer available writes when regions cannot reach each other.',
  whyItExists: [
    'Users on opposite sides of the globe get poor latency if every write must round-trip to one primary region',
    'A single active region is a large blast radius; losing that region means losing all writes globally',
    'Regulatory data residency requirements sometimes require writes to be accepted locally in-region',
  ],
  examples: [
    'Amazon DynamoDB Global Tables, which use last-writer-wins by default and also offer a strongly consistent mode',
    'Cassandra multi-datacenter clusters accepting writes in every datacenter with tunable consistency',
  ],
  whenNotToUse:
      'Do not choose active-active writes when the product cannot define deterministic conflict rules or justify the consistency and operational complexity.',
  tools: ['DynamoDB Global Tables', 'Route 53 latency routing'],
  color: 0xFF69E3C5,
);

const crdtConflictResolution = Concept(
  id: 'crdt-conflict-resolution',
  name: 'CRDT conflict resolution',
  category: ConceptCategory.distributedSystems,
  definition:
      'Data structures designed so that concurrent, independent updates from different replicas can always be merged into the same final result without coordination.',
  eli5Definition:
      "Two people editing the same shared shopping list on paper copies, then merging them later: if the merge rule is simply 'union of all items added, never re-added once removed,' both copies always converge to the same list no matter what order the merges happen in.",
  technicalDefinition:
      'A CRDT (Conflict-free Replicated Data Type) defines update operations that are commutative, associative, and idempotent, so replicas that receive the same set of updates in any order converge to the same state; a G-Counter only increments, an OR-Set tracks add/remove with unique tags to resolve concurrent add/remove races. This lets active-active or offline-first systems merge divergent replicas automatically, without a conflict resolution UI or a coordinator, at the cost of being limited to data types where such a merge rule can actually be defined.',
  whyItExists: [
    'Multi-region active-active and offline-first apps need writes to merge correctly without round-tripping through a coordinator',
    'Manual, ad hoc conflict resolution logic is a common source of silent data corruption bugs',
    'Provides a mathematically provable convergence guarantee instead of a best-effort merge heuristic',
  ],
  examples: [
    "Riak's built-in CRDT data types (counters, sets, maps) for conflict-free multi-datacenter replication",
    "Figma's multiplayer editing engine using CRDT-like operational transforms to merge concurrent edits",
  ],
  whenNotToUse:
      "Not a fit when the correct 'merge' genuinely requires business judgment (e.g. two concurrent edits to the same invoice line item); CRDTs merge mechanically, not semantically.",
  tools: ['Automerge', 'Yjs'],
  color: 0xFFC6F66A,
);

const vectorClocksConflictResolution = Concept(
  id: 'vector-clocks-conflict-resolution',
  name: 'Conflict-free merge (CRDT-style)',
  category: ConceptCategory.distributedSystems,
  definition:
      'A way to combine two divergent copies of the same data into one result automatically, without a human picking a winner.',
  eli5Definition:
      'Two people editing the same shopping list offline; when they reconnect, the app merges both lists into one instead of throwing one away.',
  technicalDefinition:
      'Conflict-free replicated data types (CRDTs) define merge functions that are commutative, associative, and idempotent, so applying updates in any order (or more than once) converges to the same state without coordination. Operational transformation (OT), used by Google Docs, achieves a similar convergent result through a different mechanism; transforming each incoming operation against concurrent operations already applied, typically relying on a central server to sequence operations consistently. Both are alternatives to last-writer-wins or vector-clock-based causality tracking, which are used when a full CRDT or OT system is overkill.',
  whyItExists: [
    'Offline-first clients inevitably produce concurrent edits to the same object',
    'Asking users to manually resolve every conflict destroys the product experience',
    'Multi-region systems need writes to converge without a single coordinator',
  ],
  examples: [
    "Figma's multiplayer canvas using a custom CRDT-inspired sync protocol to merge concurrent shape edits",
    'Riak and Redis Enterprise CRDT counters merging concurrent increments across regions',
  ],
  whenNotToUse:
      'Not worth the complexity for data where conflicts are rare and a simple last-writer-wins with a visible warning is acceptable to users.',

  color: 0xFFFFBF69,
);

const syncConflictDetection = Concept(
  id: 'sync-conflict-detection',
  name: 'Sync conflict detection',
  category: ConceptCategory.distributedSystems,
  definition:
      'Detecting that two offline clients modified the same file since their last known-good sync point, before deciding how to merge or resolve it.',
  eli5Definition:
      'A librarian who checks the due-date stamp before re-shelving a returned book, to notice if someone else already returned a different edited copy while it was out.',
  technicalDefinition:
      'Sync clients track a version vector or a last-synced revision hash per file; on reconnect, the client compares its local revision against the server\'s current revision, and if they diverge from a common ancestor, flags a conflict rather than blindly overwriting. Systems like Dropbox resolve simple conflicts automatically via content hashing (identical content is a no-op) and fall back to creating a "conflicted copy" file for true divergence.',
  whyItExists: [
    'Offline edits from multiple devices can silently overwrite each other without detection',
    'Content-hash comparison lets identical concurrent edits be recognized as a non-conflict',
    'True divergent edits need a visible, recoverable resolution rather than silent data loss',
  ],
  examples: [
    "Dropbox's conflicted copy file naming when the same file is edited from two devices offline",
    "Google Drive's desktop sync client creating a conflicted copy for a non-collaborative file (e.g. a PDF or spreadsheet export) edited offline on two devices; unlike native Google Docs, which merges concurrent keystrokes live via operational transformation and rarely surfaces a conflict at all",
  ],
  whenNotToUse:
      'Do not resolve every conflict with last-write-wins when concurrent edits can destroy meaningful user work.',
  tools: ['Dropbox-style revision IDs', 'CRDT libraries'],
  color: 0xFFBBA6FF,
);
