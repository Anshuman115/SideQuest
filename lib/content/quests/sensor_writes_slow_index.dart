import '../concepts/databases.dart';
import '../concepts/storage.dart';
import '../picture.dart';
import '../quest.dart';

const sensorWritesSlowIndex = Quest(
  title: 'The sensors are outrunning us',
  domain: Domain.data,
  level: 3,
  concept: lsmTree,
  related: [databaseIndexing, writeAheadLog, bloomFilter],
  scene: Scene(
    id: 'sensor-writes-slow-index',
    story:
        'A farm company saves readings from soil sensors. For months, saving kept up. Now new readings wait in a queue that grows all day.',
    facts: [
      '10,000 readings arrive each second, and old ones are never changed.',
      'Farmers search them in five ways, so there are five indexes, all needed.',
      'The indexes are now far bigger than memory and grow every day.',
      'The disk is fast at big writes in a row, slow at small scattered ones.',
    ],
    question: 'What change lets saving keep up?',
    choices: [
      Choice(
        'add-replicas',
        'Add two copies of the database to share the load.',
        verdict: Verdict.breaks,
        result: 'The queue keeps growing.',
        because:
            'Copies can share reading. Each one must still save all 10,000 readings a second, in the same scattered way.',
        picture: Holders('Saves each second, after adding copies', [
          Holder('Main database', [
            '10,000 readings, 5 indexes',
          ], tone: Tone.bad),
          Holder('First copy', ['The same 10,000, 5 indexes']),
          Holder('Second copy', ['The same 10,000, 5 indexes']),
        ]),
      ),
      Choice(
        'more-memory',
        'Add memory to the server until the indexes fit again.',
        verdict: Verdict.costs,
        result: 'Saving recovers, until the indexes outgrow it again.',
        because:
            'It can be the quickest relief. But the indexes grow every day, so you are buying the same fix again and again.',
      ),
      Choice(
        'sorted-files',
        'Move to a database that collects writes in memory, then saves sorted files.',
        verdict: Verdict.fits,
        result: 'The queue drains. Some searches get slower.',
        because:
            'Readings and index entries reach disk as big files, written front to back. A search may check several files. Check it can do all five searches, as not every such database can.',
        picture: Holders('Where new readings wait and land', [
          Holder('Memory', ['Newest readings, kept sorted']),
          Holder('Log on disk', ['Each reading added at the end']),
          Holder('Sorted files', [
            'Written in one go when memory fills',
            'Merged later in the background',
          ], tone: Tone.good),
        ]),
      ),
      Choice(
        'rebuild-indexes',
        'Rebuild all five indexes so they are compact again.',
        verdict: Verdict.breaks,
        result: 'A short rest, then the queue returns.',
        because:
            'Compact indexes are smaller, but still far bigger than memory. New readings keep landing all over them.',
      ),
    ],
  ),
  takeaway:
      'For a flood of small writes, gather them in memory and write big sorted files. Reads pay some of the price.',
  limit:
      'Searches may check several files, and merging them uses the disk too. If merging falls behind, reads slow and writes get held back.',
  alternative:
      'If reads are most of the work, or the indexes can stay in memory, keep an ordinary database. Splitting the table by day can help the indexes stay in memory.',
  why: [
    Explanation(
      'Why did saving keep up for months?',
      'The indexes fitted in memory, so changing them was quick. Once they did not, each reading could mean fetching pages from disk and writing them back.',
    ),
    Explanation(
      'Why is writing sorted files so much cheaper?',
      'Thousands of readings are sorted in memory and written together, in one pass. The disk does not jump around to update each one in place.',
    ),
    Explanation(
      'Is anything lost if the machine stops before memory is written?',
      'No, if each reading is also added to a log on disk and you wait for that. On restart, the database rebuilds memory from the log.',
    ),
    Explanation(
      'How do searches avoid opening every file?',
      'Each file notes the range of keys and times it holds, so a search skips files that cannot match. A small filter can also say that one exact key is not there. It cannot help a search over a range of keys, which may read several files.',
    ),
  ],
  twist: Scene(
    id: 'merging-old-readings',
    story:
        'Months later, saving is fine but the disk is busy all day merging files. Readings from spring are still being rewritten in autumn.',
    facts: [
      'Readings arrive in time order and are never changed.',
      'Each one is deleted after a year.',
      'Charts usually show one sensor on one day.',
    ],
    question: 'How should files be merged?',
    choices: [
      Choice(
        'bigger-and-bigger',
        'Keep merging similar files into ever bigger ones, old and new together.',
        verdict: Verdict.breaks,
        result: 'Nothing changes. The disk stays busy.',
        because:
            'Old readings are copied again each time their file joins a bigger one, although they never change. Deleting year-old ones means rewriting big files.',
      ),
      Choice(
        'never-merge',
        'Turn merging off and keep every small file.',
        verdict: Verdict.breaks,
        result: 'Charts read many small files.',
        because:
            'One day\'s readings stay split across every small file written that day. Files also pile up without end, so each search has more to rule out.',
      ),
      Choice(
        'merge-by-day',
        'Group files by fortnight, merge each group once it ends, then leave it.',
        verdict: Verdict.fits,
        result: 'The disk calms down. Old files stay put.',
        because:
            'A finished fortnight is never rewritten, a chart for one day reads one file, and a year-old file can be thrown away whole.',
        picture: Holders('Files after merging by fortnight', [
          Holder('1 to 14 March', ['One file, finished'], tone: Tone.good),
          Holder('15 to 28 March', ['One file, finished'], tone: Tone.good),
          Holder('This fortnight', ['A few small files, still merging']),
        ]),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'library-catalogue-engine',
      story:
          'A developer wants to move a library catalogue to a database that saves sorted files, because it "writes much faster".',
      facts: [
        'Readers search the catalogue thousands of times a minute.',
        'Staff change a few hundred books a day.',
        'The catalogue\'s indexes fit in memory.',
      ],
      question: 'What do you advise?',
      choices: [
        Choice(
          'move-to-sorted-files',
          'Move, so that changes to books are saved faster.',
          verdict: Verdict.costs,
          result: 'It works, and searches gain nothing.',
          because:
              'A few hundred changes a day were never a problem. Searches may now check several files instead of one index.',
        ),
        Choice(
          'stay-ordinary',
          'Stay on the ordinary indexed database.',
          verdict: Verdict.fits,
          result: 'Searches stay fast. Nothing to migrate.',
          because:
              'The work is nearly all reading, and an index in memory is good at that. Faster writes would solve no problem here.',
        ),
        Choice(
          'run-both',
          'Keep both, writing each book change to the two of them.',
          verdict: Verdict.breaks,
          result: 'The two catalogues drift apart.',
          because:
              'Twice the machines to run, and a change that reaches one database but not the other leaves them disagreeing.',
          onlyIf: 'one of the two writes fails',
        ),
      ],
    ),
    Scene(
      id: 'phone-number-misses',
      story:
          'A phone company saves call records as sorted files, merged later. Looking up a number with no calls is its slowest search.',
      facts: [
        'Each machine has about 30 files.',
        'Most searches are for numbers that have no calls.',
        'Each file is searched on disk, one after another.',
      ],
      question: 'What makes these empty searches fast?',
      choices: [
        Choice(
          'filter-per-file',
          'Keep a small filter in memory for each file, and ask it first.',
          verdict: Verdict.fits,
          result: 'Empty searches skip nearly every file.',
          because:
              'The filter can say a number is certainly not in its file. Now and then it says "maybe" wrongly, which costs one extra read.',
        ),
        Choice(
          'merge-to-one-hourly',
          'Merge all files into one every hour.',
          verdict: Verdict.costs,
          result: 'Faster searches, but the disk rewrites old calls all day.',
          because:
              'Fewer files means fewer places to look. The price is copying every old record again each hour.',
        ),
        Choice(
          'newest-file-only',
          'Stop after the newest file if the number is not in it.',
          verdict: Verdict.breaks,
          result: 'Real calls go missing from results.',
          because:
              'A number that called last month is only in an older file. Not being in the newest proves nothing.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Apache Cassandra: storage engine',
      'https://cassandra.apache.org/doc/latest/cassandra/architecture/storage-engine.html',
    ),
    Source(
      'Apache Cassandra: time window compaction',
      'https://cassandra.apache.org/doc/latest/cassandra/managing/operating/compaction/twcs.html',
    ),
  ],
);
