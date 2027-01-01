import '../concept.dart';

const databaseReplication = Concept(
  id: 'database-replication',
  name: 'Database replication',
  summary:
      'Keep copies of a database on other machines, so reads can be shared and a copy can take over if the main one dies.',
  how:
      'One machine, the primary, takes the writes and sends each change to the replicas. It can wait for a replica to confirm before reporting success, which is slower but safer. Or it can reply at once. Then a crash may lose the last second of orders.',
  avoid:
      'A replica is not a backup. If someone deletes a table on the primary, the replicas delete it too.',
);

const databaseSharding = Concept(
  id: 'database-sharding',
  name: 'Database sharding',
  summary:
      'Split the rows of one database across several machines, so each machine stores and serves only part of the data.',
  how:
      "A column called the shard key decides where each row lives. A shop app with four shards might place rows by customer ID. One customer's orders then come from one machine. A report across all customers has to ask all four and combine the answers.",
  avoid:
      'Try indexes, a bigger machine and read replicas first. Sharding makes joins, transactions across shards and schema changes much harder, and it is painful to undo.',
);

const databaseIndexing = Concept(
  id: 'database-indexing',
  name: 'Database indexing',
  summary:
      'A sorted lookup structure that lets a database find matching rows without reading the whole table.',
  how:
      'It works like the index at the back of a book. Most indexes are B-trees, which keep values in order. An index on phone number can find one customer among ten million in a few page reads. The same order also helps range searches and sorting.',
  avoid:
      'Each index takes disk space and slows inserts and some updates. It may not help when a query matches a large share of the table.',
);

const acidTransactions = Concept(
  id: 'acid-transactions',
  name: 'ACID transactions',
  summary:
      'A group of database changes that all happen or none happen, and that stay saved once the database says they are done.',
  how:
      'Moving ₹500 takes two writes, one to take it and one to add it. In a transaction, a crash between them undoes the first. Constraints must still hold at the end. The isolation level sets how much concurrent transactions can see and disturb each other.',
  avoid:
      'It covers only what is inside one database transaction, not an email or a bank call. Common default isolation levels still allow some races.',
);

const readReplicaLag = Concept(
  id: 'read-replica-lag',
  name: 'Read replica lag',
  summary:
      'A read copy of the database can be behind the main one, so a fresh change may seem to be missing.',
  how:
      'The primary saves a change and replies before the replica has applied it. The gap is often milliseconds but can grow to minutes under load. A patient books a slot, the next page reads from the replica, and the booking is not there yet.',
  avoid:
      'When a user must see their own change at once, do not read it from a replica that may be behind. Read from the primary.',
);

const geospatialIndexing = Concept(
  id: 'geospatial-indexing',
  name: 'Geospatial indexing',
  summary:
      'An index that keeps places close on the map easy to find together, so nearby searches skip most of the world.',
  how:
      'The map is cut into cells, using schemes such as geohash, quadtrees or S2, and each place is filed under its cell. A search for cafes near you uses the cells to skip places that are far away.',
  avoid:
      'It measures straight lines, so a place across a river can look near and be far by road.',
);

const optimisticConcurrencyControl = Concept(
  id: 'optimistic-concurrency-control',
  name: 'Optimistic concurrency control',
  summary:
      'Let people write without waiting, and refuse a write if what it depends on has changed.',
  how:
      'The write carries its own check. You read version 7 of a page, and your update says to change it only if it is still version 7. If someone saved first, no row matches, and you read again. The check can also be a plain rule, such as "only if stock is left".',
  avoid:
      "When many writers hit the same row, such as one concert's seat count, most attempts fail and retry. A lock or a single queue works better there.",
);

const bloomFilter = Concept(
  id: 'bloom-filter',
  name: 'Bloom filter',
  summary:
      'A small memory structure that answers whether a key is definitely absent or possibly present.',
  how:
      'Adding a key sets a few bits chosen by hashing it. To look up a key, check those bits. If any is zero, the key was never added. At about 10 bits per key, roughly 1 in 100 absent keys still looks present.',
  avoid:
      'It cannot confirm that a key exists or list the keys. A basic one cannot remove keys, and it fills up if you add far more than you planned.',
);

const cursorPagination = Concept(
  id: 'cursor-pagination',
  name: 'Cursor pagination',
  summary:
      'Fetch the next page by asking for items after the last one you saw, not by skipping a number of rows.',
  how:
      'The app remembers the last item, say a post from 10:42 with ID 981. It asks for the next 20 older than that pair. With a matching index, page 500 costs about the same as page 1. New posts at the top do not shift the pages.',
  avoid:
      'It cannot jump straight to page 50. The sort order needs a unique tie breaker, and items whose sort value changes can still be repeated or missed.',
);

const idGeneration = Concept(
  id: 'id-generation',
  name: 'Unique ID generation',
  summary:
      'Give every new record a unique ID, even when many machines create records at the same moment.',
  how:
      'One database can count upward. Many machines can use random UUIDs, or build IDs from time, a machine number and a counter. A Snowflake style ID has room for 4,096 IDs per millisecond on each machine, and newer IDs are roughly larger.',
  avoid:
      'Time based IDs do not give an exact order across machines, and they reveal when a record was made. A hard to guess ID is not access control.',
);

const prefixSearch = Concept(
  id: 'prefix-search',
  name: 'Prefix search',
  summary:
      'Find everything that starts with the letters typed so far, such as station names while someone is still typing.',
  how:
      'Keep the names in sorted order, in a database index or a tree of letters called a trie. All names starting with "ban" sit together, so the search jumps to the first and reads on. Popular results can be ranked and stored ahead of time.',
  avoid:
      'It does not handle typos or match words in the middle of a name. Those need fuzzy or full text search.',
);

const columnStorage = Concept(
  id: 'column-storage',
  name: 'Column storage',
  summary:
      'Store a table column by column, so a query that needs three columns does not read the other fifty.',
  how:
      'A weather archive has 40 columns and a billion rows. Asking for the average wind speed reads the wind column alone. Similar values sit side by side, so they also compress well. Databases such as ClickHouse and files such as Parquet work this way.',
  avoid:
      'Reading or changing one whole row means a visit to every column. On a small table, or when a query needs most columns, it gains little.',
);

const compositeIndex = Concept(
  id: 'composite-index',
  name: 'Composite index',
  summary:
      'One index over two or more columns, sorted by the first column, then by the next one within it.',
  how:
      'A phone book is sorted by surname, then first name. Finding Okafor, Grace is quick. Finding every Grace means reading the whole book. Put the columns you match exactly first. After them, the order can serve a sort or a range, rarely both.',
  avoid:
      'It helps little when a query leaves out the first column. Each index also slows inserts and takes disk space.',
);

const denormalization = Concept(
  id: 'denormalization',
  name: 'Denormalization',
  summary:
      'Keep a copy of a value where it is read, so common reads need fewer joins and less work.',
  how:
      "A forum keeps the author's name on each post as well as in the members table. The thread page then reads posts alone. When someone changes their name, the same transaction, or a job soon after, must update all their posts.",
  avoid:
      'Each copy is one more place that can be wrong, and every change to the original now means more writes.',
);

const softDelete = Concept(
  id: 'soft-delete',
  name: 'Soft delete',
  summary:
      'Mark a row as deleted instead of removing it, and leave marked rows out of normal use.',
  how:
      'A mail app sets a deleted date on a message. The inbox shows only messages without one, and Undo clears the date. Unique rules and counts must look only at unmarked rows.',
  avoid:
      'A marked row is still stored, and still in every backup. A query that forgets the mark shows deleted rows.',
);

const deadlock = Concept(
  id: 'deadlock',
  name: 'Deadlock',
  summary:
      'Two or more transactions each hold a lock that another one needs, so none of them can go on.',
  how:
      'One job locks invoice 5 and wants invoice 8. Another holds 8 and wants 5. The database notices the circle and cancels one of them. Taking locks in the same order, lowest number first, prevents it.',
  avoid:
      'Waiting longer does not end one, because nobody in the circle can finish. A queue behind one slow lock looks similar, but it moves again when that transaction ends.',
);

const longTransactions = Concept(
  id: 'long-transactions',
  name: 'Long transactions',
  summary:
      'A transaction left open for hours keeps its locks, and can stop the database cleaning up old row versions.',
  how:
      'PostgreSQL keeps every row copy replaced since the oldest view of the data still in use. If a console opens a transaction on Friday and stays connected, old copies can pile up until Monday. An idle limit ends sessions like that.',
  avoid:
      'An idle limit does not catch a transaction that is busy for hours. And not every open one does harm: many hold no old view of the data.',
);
