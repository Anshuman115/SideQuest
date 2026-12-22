import '../concept.dart';

const objectStorage = Concept(
  id: 'object-storage',
  name: 'Object storage',
  category: ConceptCategory.storage,
  definition:
      'A flat storage system that stores immutable binary blobs (objects) addressed by key, built for durability and scale rather than fine-grained edits.',
  eli5Definition:
      "A giant warehouse of sealed boxes, each labeled with a unique tag; you can fetch or replace a whole box, but you can't edit what's inside it in place.",
  technicalDefinition:
      'Object stores like S3 expose a simple key-value API over HTTP, replicate objects across multiple facilities for high durability, and scale to effectively unlimited capacity by design, unlike block or file storage which are designed for random in-place writes and POSIX semantics.',
  whyItExists: [
    'Video, images, and backups do not need in-place random writes',
    'Flat key-namespace design scales storage capacity without file-hierarchy metadata bottlenecks',
    'Multi-facility replication gives extremely high durability for cheap, cold data',
  ],
  examples: [
    'Netflix storing encoded video renditions in S3',
    'Backup and data-lake pipelines landing raw files in S3/GCS before processing',
  ],
  whenNotToUse:
      'Not suited for data needing frequent small in-place updates or low-latency random reads; use a database or block storage instead.',
  tools: ['Amazon S3', 'Cloudflare R2'],
  color: 0xFFFF8FAB,
);

const writeAheadLog = Concept(
  id: 'write-ahead-log',
  name: 'Write-ahead log',
  category: ConceptCategory.storage,
  definition:
      'A durability technique where changes are appended to a sequential log and fsynced before being applied to the main data structure.',
  eli5Definition:
      "A ship's captain writing every order in a logbook before executing it, so if the ship loses power, the crew can replay the logbook to reconstruct exactly what happened.",
  technicalDefinition:
      'A WAL appends each change as a sequential record and fsyncs it to disk before acknowledging the transaction, so a crash can be recovered by replaying the log from the last checkpoint; because appends are sequential, WAL writes are far cheaper than random writes to the primary data structure.',
  whyItExists: [
    'Sequential appends are much faster than random writes to a B-tree on disk',
    'Guarantees durability: a crash after commit can always be recovered by replaying the log',
    'Enables replication by shipping the same log to standby replicas',
  ],
  examples: [
    'Postgres WAL (pg_wal) enabling crash recovery and streaming replication',
    'SQLite WAL mode for faster concurrent writes',
  ],
  whenNotToUse:
      'Do not expose a write as durable before the required log record has reached the durability boundary promised to the caller.',

  color: 0xFFBBA6FF,
);

const lsmTree = Concept(
  id: 'lsm-tree',
  name: 'LSM tree',
  category: ConceptCategory.storage,
  definition:
      'A write-focused storage structure that buffers writes in memory and periodically flushes sorted, immutable files to disk, merging them over time.',
  eli5Definition:
      'Instead of re-filing every new document into a perfectly sorted cabinet immediately, you pile new documents in an inbox and periodically merge the inbox into the big sorted archive.',
  technicalDefinition:
      'A log-structured merge-tree buffers writes in an in-memory memtable, flushes it as an immutable sorted string table (SSTable) on disk once full, and runs background compaction to merge SSTables and discard overwritten keys; this makes writes sequential and fast at the cost of read amplification, mitigated with bloom filters.',
  whyItExists: [
    'Random-write B-trees become I/O-bound under very high write throughput',
    'Sequential memtable flushes and background compaction convert random writes into sequential disk I/O',
    'Bloom filters keep read amplification manageable despite multiple on-disk files',
  ],
  examples: [
    'Cassandra and RocksDB both built on LSM-tree storage engines',
    'LevelDB (and its descendant RocksDB) powering many embedded and distributed key-value stores',
  ],
  whenNotToUse:
      'Not ideal for read-heavy, low-write workloads with strict low-latency read requirements; a B-tree engine usually reads faster with fewer files to check.',

  color: 0xFF69E3C5,
);

const appendOnlyLog = Concept(
  id: 'append-only-log',
  name: 'Append-only log',
  category: ConceptCategory.storage,
  definition:
      'A data structure where new records are only ever added at the end, never modified or deleted in place.',
  eli5Definition:
      'A diary where you only ever add new pages; you never tear one out or scribble over an old entry, you just write a correction as a new page.',
  technicalDefinition:
      'Append-only logs give sequential write performance, a natural total order of events, and simple crash recovery, which is why they underlie write-ahead logs, Kafka partitions, and event-sourced systems; deletions and updates are modeled as new tombstone or superseding entries rather than in-place mutation.',
  whyItExists: [
    'Sequential appends avoid the seek overhead of random writes',
    'A total order of immutable events is easy to reason about, replay, and audit',
    'Crash recovery is simple: just discard any partially-written trailing record',
  ],
  examples: [
    'Kafka partitions as append-only logs consumers read at their own offset',
    'Event-sourced systems storing every state change as an immutable event',
  ],
  whenNotToUse:
      'Do not keep an append-only log forever without compaction, retention, or archival. Storage and replay time otherwise grow without bound.',

  color: 0xFFFFD166,
);

const timeSeriesDownsampling = Concept(
  id: 'time-series-downsampling',
  name: 'Time-series downsampling',
  category: ConceptCategory.storage,
  definition:
      'Storing metrics at full resolution only briefly, then rolling them up into coarser-grained aggregates as they age.',
  eli5Definition:
      "A dashcam that keeps this hour's footage frame-by-frame, but only keeps one thumbnail per minute from last month.",
  technicalDefinition:
      'A time-series system keeps raw samples at collection resolution (e.g. 15s) for a short time and builds 5-minute or 1-hour rollups for older data. Thanos and M3 can do this. Prometheus does not do it by itself. Rollups should keep count, sum, min, max and histogram buckets. Averages of averages and averages of p99 values give wrong answers. Rollups take extra space, so storage shrinks only when the raw data is deleted.',
  whyItExists: [
    'Raw per-second metrics from thousands of hosts would grow storage unboundedly',
    'Nobody needs second-level precision for a dashboard showing six months of CPU trends',
    'Downsampled rollups make long-range queries fast because there are far fewer points to scan',
  ],
  examples: [
    'Thanos building 5-minute and 1-hour versions of old Prometheus data',
    "Datadog's rollup intervals that coarsen automatically as you zoom out on a graph",
  ],
  whenNotToUse:
      'Avoid aggressive downsampling for metrics feeding real-time alerting, where losing recent-minute granularity delays incident detection.',
  tools: ['Amazon Timestream', 'Prometheus recording rules'],
  color: 0xFFFF8FAB,
);

const derivedThumbnailGeneration = Concept(
  id: 'derived-thumbnail-generation',
  name: 'Derived asset generation',
  category: ConceptCategory.storage,
  definition:
      'Producing multiple resized/transcoded versions of an uploaded original asynchronously, rather than generating them on every request.',
  eli5Definition:
      'A photo lab that prints a wallet-size, a 4x6, and a poster from your one original negative once, instead of reprinting from scratch every time someone asks for a copy.',
  technicalDefinition:
      'On upload, the original is stored immutably in object storage and a message is queued to a worker fleet that generates a fixed set of derived variants (thumbnail, medium, large; multiple encodings) in parallel, writing each to a predictable, cacheable path or key. Requests for a specific size are served directly from the pre-generated variant behind a CDN; on-demand transformation is reserved for long-tail sizes that were never pre-generated.',
  whyItExists: [
    'Resizing images on every single request wastes CPU on the same transformation repeatedly',
    'Pre-generating common sizes lets a CDN cache and serve them without touching origin compute at all',
    'Decoupling generation from the upload request keeps upload latency low even for large originals',
  ],
  examples: [
    "Instagram's image processing pipeline generating multiple resolutions per uploaded photo",
    "Cloudinary's on-upload transformation pipeline producing pre-defined derivative sizes",
  ],
  whenNotToUse:
      'Do not block the original upload on every derived image size unless those variants are required before the upload can be considered successful.',
  tools: ['S3 events and Lambda', 'CloudFront'],
  color: 0xFFC6F66A,
);
