import '../concept.dart';

const objectStorage = Concept(
  id: 'object-storage',
  name: 'Object storage',
  summary:
      'A service that stores whole files under names, built to hold very large numbers of them.',
  how:
      'You upload an object with a key such as photos/1234.jpg and fetch it later over HTTP. There are no real folders, only keys. It suits photos, videos and backups. The database keeps the key and facts about the file.',
  avoid:
      'It is not a database or a normal disk. Changing part of a file usually means writing a new object, and searching inside files needs other tools.',
);

const writeAheadLog = Concept(
  id: 'write-ahead-log',
  name: 'Write-ahead log',
  summary:
      'Write down each change in a log on disk before changing the main data, so a crash can be recovered from.',
  how:
      'A database adds the change to the end of the log and flushes it to disk, then confirms the commit. Table files are updated later. After a power cut, it replays the log from the last checkpoint and recovers the confirmed changes.',
  avoid:
      'It does not survive losing the disk that holds it. If flushing is delayed to gain speed, the last confirmed writes can be lost.',
);

const lsmTree = Concept(
  id: 'lsm-tree',
  name: 'LSM tree',
  summary:
      'A storage design that gathers writes in memory and saves them to disk as sorted files, merging files later.',
  how:
      'New writes go to a log for safety and a sorted table in memory. When the table is full, it becomes a file that is never edited. Background compaction merges files and drops old values. A read may check memory and several files.',
  avoid:
      'Compaction rewrites data and uses disk and processor time. For read heavy work, a B-tree database may serve better.',
);

const appendOnlyLog = Concept(
  id: 'append-only-log',
  name: 'Append-only log',
  summary:
      'A record where new entries are only added at the end and old ones are not edited.',
  how:
      'An account keeps entries of plus ₹500, then minus ₹200. The balance is ₹300, worked out from the entries. A mistake is fixed by adding a correcting entry, so the history remains. Database recovery logs and Kafka partitions append this way.',
  avoid:
      'It grows without limit unless old data is removed, compacted or archived. It is a poor fit for looking up current values without an index or summary.',
);

const timeSeriesDownsampling = Concept(
  id: 'time-series-downsampling',
  name: 'Time-series downsampling',
  summary:
      'Keep detailed measurements for a short time, then keep only summaries of older ones.',
  how:
      'A sensor reports every 15 seconds. After a week, store one summary per 5 minutes with count, sum, minimum and maximum, then delete the raw points. That replaces 20 readings with one row. For percentiles, keep histogram buckets.',
  avoid:
      'Lost detail cannot be recovered. Averaging averages or percentiles gives wrong answers. Keeping raw data as well as summaries saves no space.',
);

const derivedThumbnailGeneration = Concept(
  id: 'derived-thumbnail-generation',
  name: 'Derived asset generation',
  summary:
      'Make the smaller or converted versions of an upload once, in the background, and serve those copies.',
  how:
      'A seller uploads a 6 MB photo. The original is saved, and a queued worker makes sizes such as 200 and 800 pixels wide. The listing page loads the small one. If the sizes change, they can be rebuilt from the original.',
  avoid:
      'Copies are not ready the moment the upload finishes. Making every size in advance wastes storage if most are never viewed.',
);

const liveDataMigration = Concept(
  id: 'live-data-migration',
  name: 'Live data migration',
  summary:
      'Move data from one store to another while people keep reading and changing it.',
  how:
      'A game moves its player profiles. First it saves every change to both stores. Then a job copies the older profiles across. The team compares the two stores, and players are sent to the new one only when both match.',
  avoid:
      'It is careful work that can take weeks, and all that time the code has to serve two stores. Weigh that against what a closure would cost.',
);

const pointInTimeRecovery = Concept(
  id: 'point-in-time-recovery',
  name: 'Point-in-time recovery',
  summary:
      'Rebuild a database as it was at a chosen moment, from an older full backup and a log of every change since.',
  how:
      'A shop takes a full backup each Sunday and keeps every change after it. On Thursday at 10:32 a bug sets all prices to zero. The team loads Sunday\'s backup on another machine and replays the changes up to 10:31.',
  avoid:
      'Replaying a long log can take hours. Use it to undo a mistake. When a machine breaks, a standby takes over much sooner.',
);
