import '../concept.dart';

const databaseReplication = Concept(
  id: 'database-replication',
  name: 'Database replication',
  category: ConceptCategory.databases,
  definition:
      'Copying data from a primary database to one or more replicas to improve read capacity and durability.',
  eli5Definition:
      'Keeping a photocopy of an important ledger in another room, so if the original office burns down or gets busy, the copy can help.',
  technicalDefinition:
      'Replication can be synchronous (replica acknowledges before commit, stronger durability, higher write latency) or asynchronous (primary commits immediately, replica may lag), and physical (WAL shipping) or logical (row-level changes). Read replicas offload read traffic; failover promotes a replica to primary when the original fails.',
  whyItExists: [
    'A single database node is a single point of failure',
    'Read-heavy workloads need more read capacity than one primary can serve',
    'Geographic replicas reduce read latency for distant users',
  ],
  examples: [
    'Postgres streaming replication with a hot standby',
    "Amazon Aurora's storage-layer replication across availability zones",
  ],
  whenNotToUse:
      'Do not treat replicas as backups or as a substitute for recovery testing. Replication can copy corruption and accidental deletes immediately.',
  tools: ['Aurora read replicas', 'DynamoDB Global Tables'],
  color: 0xFF69E3C5,
);

const databaseSharding = Concept(
  id: 'database-sharding',
  name: 'Database sharding',
  category: ConceptCategory.databases,
  definition:
      "Splitting a database's data across multiple independent nodes, each holding a subset of the rows.",
  eli5Definition:
      'Instead of one giant filing cabinet, you use ten smaller cabinets, each holding files for a different range of last names.',
  technicalDefinition:
      'Sharding partitions data by a shard key (hash-based, range-based, or directory-based) so each shard is a self-contained database handling only its slice; cross-shard joins and transactions become expensive or impossible, pushing applications toward denormalization or a scatter-gather query layer.',
  whyItExists: [
    'A single database instance has finite CPU, memory, and disk I/O',
    'Sharding lets write throughput scale roughly linearly with shard count',
    "Isolates tenants or regions so one shard's load doesn't affect another",
  ],
  examples: [
    'Instagram sharding Postgres by user ID range',
    "MongoDB's built-in sharded clusters with a config server",
  ],
  whenNotToUse:
      "Avoid sharding before you've exhausted vertical scaling and read replicas; it permanently complicates queries, joins, and migrations.",
  tools: ['DynamoDB partition keys', 'Vitess'],
  color: 0xFFFFD166,
);

const databaseIndexing = Concept(
  id: 'database-indexing',
  name: 'Database indexing',
  category: ConceptCategory.databases,
  definition:
      'A separate data structure that lets a database find rows matching a query without scanning the whole table.',
  eli5Definition:
      'Like the index at the back of a textbook; you look up a term once instead of reading every page.',
  technicalDefinition:
      'A B-tree index (the default in Postgres/MySQL) keeps keys sorted so lookups, range scans, and ordering are O(log n); a hash index gives O(1) equality lookups but no range scans; a GIN/inverted index supports full-text or array containment search. Every index speeds reads but adds write overhead and storage.',
  whyItExists: [
    'Full table scans are O(n) and unusable at scale',
    'Composite indexes support common multi-column WHERE/ORDER BY patterns',
    "Specialized indexes enable search features SQL can't do natively",
  ],
  examples: [
    'A B-tree index on users.email for login lookups',
    "Elasticsearch's inverted index powering autocomplete and full-text search",
  ],
  whenNotToUse:
      'Indexing every column slows down writes and bloats storage; index only columns actually used in WHERE, JOIN, or ORDER BY clauses.',
  tools: ['PostgreSQL indexes', 'OpenSearch indexes'],
  color: 0xFFEF6461,
);

const acidTransactions = Concept(
  id: 'acid-transactions',
  name: 'ACID transactions',
  category: ConceptCategory.databases,
  definition:
      "A set of guarantees (atomicity, consistency, isolation, durability) that a database transaction either fully happens or fully doesn't, and looks consistent to concurrent readers.",
  eli5Definition:
      'Transferring money between two bank accounts either moves the full amount to both sides or does not happen at all; never half-done.',
  technicalDefinition:
      'Atomicity uses write-ahead logging or MVCC to roll back partial writes; isolation levels (read committed, repeatable read, serializable) trade consistency guarantees for concurrency using locks or multi-version snapshots; durability requires the WAL to be fsynced before commit acknowledgement.',
  whyItExists: [
    'Financial and inventory systems cannot tolerate partial writes',
    "Concurrent transactions need isolation guarantees to avoid corrupting each other's reads",
    'Durability guarantees survive a crash right after commit',
  ],
  examples: [
    'Postgres wrapping a fund transfer in BEGIN/COMMIT with serializable isolation',
    "MySQL InnoDB's row-level locking for concurrent order processing",
  ],
  whenNotToUse:
      'Cross-service distributed transactions rarely use true ACID (2PC) because it blocks under partition; sagas or eventual consistency are preferred at scale.',
  tools: ['Aurora PostgreSQL', 'DynamoDB transactions'],
  color: 0xFF8AC6D1,
);

const readReplicaLag = Concept(
  id: 'read-replica-lag',
  name: 'Read replica lag',
  category: ConceptCategory.databases,
  definition:
      'The delay between a write committing on the primary database and that write becoming visible on a read replica.',
  eli5Definition:
      "Like a newspaper printed centrally but taking a few minutes to reach every newsstand; reading the newsstand copy right after the presses ran can show yesterday's version.",
  technicalDefinition:
      'Asynchronous replication means replicas apply the WAL/binlog stream after the primary commits, so replicas can lag by milliseconds to minutes under load; applications reading their own writes from a replica can see stale or missing data unless they read from the primary immediately after writing.',
  whyItExists: [
    'Asynchronous replication trades consistency for lower write latency',
    'Read replicas can fall behind under heavy write load or network issues',
    'User-visible bugs often trace to replica lag, not data loss',
  ],
  examples: [
    "A user posting a comment and refreshing to a replica that hasn't caught up yet",
    'Monitoring replication lag in seconds as a key database health metric',
  ],
  whenNotToUse:
      'Do not route read-after-write flows to an asynchronous replica unless stale results are acceptable or the client can pin those reads to the writer.',
  tools: ['Aurora reader endpoint', 'RDS read replicas'],
  color: 0xFFB8B8FF,
);

const geospatialIndexing = Concept(
  id: 'geospatial-indexing',
  name: 'Geospatial indexing',
  category: ConceptCategory.databases,
  definition:
      'A data structure that groups nearby locations so "find things near me" queries avoid scanning every record on Earth.',
  eli5Definition:
      'Like organizing a map into labeled grid squares so you only search the squares near you, not the whole atlas.',
  technicalDefinition:
      'Geospatial indexes encode 2D coordinates into a form that preserves locality for fast range queries, commonly via geohashing (interleaving lat/lng bits into a string prefix), quadtrees (recursive spatial subdivision), or S2 cells (spherical hierarchical cells used by Google and Uber). A nearest-neighbor query expands outward from the querying cell rather than scanning the full dataset.',
  whyItExists: [
    'Naive distance calculation against every row does not scale past a small dataset',
    'Location data updates constantly (moving drivers, riders), so the index must support fast writes too',
    'Ride-hailing and delivery matching need sub-second proximity search over millions of moving points',
  ],
  examples: [
    "Uber's H3 hexagonal grid system for driver-rider matching",
    'MongoDB geospatial 2dsphere indexes for "restaurants near me" queries',
  ],
  whenNotToUse:
      'Do not use one fixed cell size for every query. Dense cities and sparse regions often need different resolution or adaptive search expansion.',

  color: 0xFF9DD8FF,
);

const optimisticConcurrencyControl = Concept(
  id: 'optimistic-concurrency-control',
  name: 'Optimistic concurrency control',
  category: ConceptCategory.databases,
  definition:
      'Letting concurrent operations proceed without locking, then checking a version number at commit time and rejecting the loser.',
  eli5Definition:
      'Two people editing the same wiki page grab a "version number" when they start; whoever saves second gets told "this changed, please retry" instead of silently overwriting.',
  technicalDefinition:
      'Optimistic concurrency control (OCC) attaches a version column or ETag to a row; a write includes a WHERE version = expected clause (compare-and-swap), and if zero rows match, the transaction aborts and the caller retries with fresh data. It avoids the throughput cost of pessimistic row locks under low contention but requires the caller to implement retry logic and can starve under high contention.',
  whyItExists: [
    'Pessimistic locks serialize access and hurt throughput when conflicts are actually rare',
    'Inventory and booking systems need a cheap way to detect "someone else got there first"',
    'Version-based CAS pushes conflict handling to the application layer where retry policy fits the business logic',
  ],
  examples: [
    'DynamoDB conditional writes using a version attribute',
    'Postgres SELECT ... FOR UPDATE alternatives using a version column and UPDATE ... WHERE version = \$1',
  ],
  whenNotToUse:
      'Poor fit under heavy write contention on the same row, where most transactions would repeatedly abort and retry, starving throughput.',
  tools: ['Aurora version columns', 'DynamoDB condition expressions'],
  color: 0xFFC6F66A,
);

const bloomFilter = Concept(
  id: 'bloom-filter',
  name: 'Bloom filter',
  category: ConceptCategory.databases,
  definition:
      'A compact probabilistic structure that can say "definitely not present" or "maybe present" for a key, without storing the key itself.',
  eli5Definition:
      'A bouncer with a rough mental list of banned names; if the name is not on it, they are sure, but if it seems familiar, they double-check the real list.',
  technicalDefinition:
      'A Bloom filter is a bit array set by k independent hash functions per inserted key; a lookup checks all k positions and returns "possibly present" if all are set, or "definitely absent" if any is unset, with a tunable false-positive rate and zero false negatives. LSM-tree databases like Cassandra and RocksDB attach a Bloom filter per SSTable to skip disk reads for keys that certainly are not in that file.',
  whyItExists: [
    'Checking every on-disk file for a key would waste I/O on files that never contained it',
    'A full index of every key is far larger than a compact probabilistic bit array',
    'A small false-positive rate is an acceptable tradeoff for a large reduction in wasted lookups',
  ],
  examples: [
    "Cassandra's per-SSTable Bloom filters skipping reads for absent keys",
    "Chrome's Safe Browsing using a Bloom filter to check URLs against a malware list locally",
  ],
  whenNotToUse:
      'Not useful when you need to enumerate members or guarantee zero false positives, such as validating unique usernames at signup.',

  color: 0xFFBBA6FF,
);

const approximateCounting = Concept(
  id: 'approximate-counting',
  name: 'Approximate counting',
  category: ConceptCategory.databases,
  definition:
      'Trading a small, bounded amount of accuracy for a huge reduction in storage and compute when counting very large or very high-cardinality sets.',
  eli5Definition:
      'A stadium usher who estimates the crowd by counting a few sections and multiplying, instead of counting every single seat.',
  technicalDefinition:
      'Structures like HyperLogLog estimate the cardinality of a set (e.g. unique visitors) using a small fixed amount of memory and a well-understood error bound (typically under 2%), by tracking the maximum number of leading zeros seen across hashed inputs bucketed into registers. This scales to billions of counted items with kilobytes of memory, versus a naive set that would need one entry per unique item.',
  whyItExists: [
    'Exact unique counts over billions of events require memory proportional to the number of distinct items',
    'Most analytics use cases (unique visitors, unique clickers) tolerate small, bounded error',
    'Mergeable approximate structures let counts be computed per shard and combined without re-scanning raw data',
  ],
  examples: [
    'Redis PFCOUNT/PFADD implementing HyperLogLog for unique visitor counts',
    "Google BigQuery's APPROX_COUNT_DISTINCT for fast cardinality estimates over huge tables",
  ],
  whenNotToUse:
      'Wrong choice when the count feeds a legal, financial, or billing decision where exact figures are required.',
  tools: ['HyperLogLog', 'BigQuery approximate aggregates'],
  color: 0xFF69E3C5,
);
