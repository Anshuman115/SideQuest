import '../concepts/databases.dart';
import '../concepts/storage.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Tablet', 'Server', 'Disk'];

const powerCutLostOrders = Quest(
  title: 'Saved, then the power failed',
  domain: Domain.data,
  level: 2,
  concept: writeAheadLog,
  related: [appendOnlyLog, acidTransactions, databaseReplication],
  scene: Scene(
    id: 'power-cut-lost-orders',
    story:
        'A bakery takes cake orders on a tablet. The screen says "Saved" and the customer leaves. The power fails. After the restart, the last few orders are gone.',
    facts: [
      'A power cut empties the server\'s memory. What is on the disk stays.',
      'Forcing one spot to disk takes 5 ms, and spots are forced one at a time.',
      'One order changes 8 spots, spread across tables and indexes.',
      'The tablet must get its answer within 20 ms.',
    ],
    question: 'When should the server answer "Saved"?',
    choices: [
      Choice(
        'memory-then-timer',
        'Once the order is in memory, writing to disk every second.',
        verdict: Verdict.breaks,
        result: 'A power cut takes orders that said "Saved".',
        because:
            'Answers are very fast, but anything from the last second exists only in memory.',
        onlyIf: 'the power fails before the next write to disk',
        picture: Messages(
          'If the power fails within that second',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Save order 57'),
            Signal.note(1, 'Keeps it in memory'),
            Signal(1, 0, 'Saved'),
            Signal.note(1, 'Power fails', tone: Tone.bad),
            Signal.note(1, 'Order 57 is gone', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'all-tables-first',
        'Once all 8 spots in the tables and indexes are on disk.',
        verdict: Verdict.breaks,
        result: 'Each save takes 40 ms. Twice the time allowed.',
        because:
            'Saved orders survive, but eight forced writes of 5 ms each miss the 20 ms limit.',
        picture: Bars(
          'Waiting for the disk, per order',
          unit: 'ms',
          bars: [
            Bar.amount('All 8 spots first', 40, tone: Tone.bad),
            Bar.amount('One log entry first', 5, tone: Tone.good),
          ],
          limit: Limit('Tablet needs an answer by', 20),
        ),
      ),
      Choice(
        'log-flushed-first',
        'Once a log entry for the change is on disk.',
        verdict: Verdict.fits,
        result: 'Saved in 5 ms, and still there after a cut.',
        because:
            'One forced write is enough. The tables are updated later, and after a crash the server redoes from the log whatever they missed.',
        picture: Messages(
          'The power fails right after the answer',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Save order 57'),
            Signal(1, 2, 'Add to log, force it'),
            Signal(2, 1, 'On disk', tone: Tone.good),
            Signal(1, 0, 'Saved'),
            Signal.note(1, 'Power fails', tone: Tone.bad),
            Signal(1, 2, 'Restart: read the log'),
            Signal(2, 1, 'Order 57 is in it'),
            Signal.note(1, 'Order 57 is back', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'handed-to-os',
        'Once the operating system has accepted the write to the file.',
        verdict: Verdict.breaks,
        result: 'A power cut can still take "Saved" orders.',
        because:
            'Accepted means the operating system holds it in memory. It reaches the disk later, unless the program forces it there.',
        onlyIf: 'the power fails before the data reaches the disk',
      ),
    ],
  ),
  takeaway:
      'Say "Saved" only after a record of the change is on disk. The tables can catch up later.',
  limit:
      'The disk itself can die, and some drives report a write as done while it still sits in their own memory.',
  alternative:
      'For data you can afford to lose a little of, such as screen tap counts, answering from memory is much faster.',
  why: [
    Explanation(
      'Why not write the tables straight away?',
      'The 8 spots are in different places. A log is added to at one end, so one forced write covers it, and often covers several orders that arrive together.',
    ),
    Explanation(
      'What if power fails halfway through updating the tables?',
      'The log already describes the whole change. On restart the server redoes it, so the order is not left half written.',
    ),
    Explanation(
      'Does my database do this already?',
      'PostgreSQL does by default: a commit waits until its log record is on disk. Setting synchronous_commit to off trades that wait for possible loss of recent commits.',
    ),
  ],
  twist: Scene(
    id: 'bakery-disk-dies',
    story:
        'Saving is safe from power cuts. Then the owner asks about the disk itself breaking. No order that said "Saved" may be lost then either.',
    facts: [
      'A second server with its own disk stands in the back room.',
      'Sending it an order and hearing "on disk" takes 8 ms.',
    ],
    question: 'When should the server answer "Saved" now?',
    choices: [
      Choice(
        'copy-each-night',
        'As now, and copy the whole database across every night.',
        verdict: Verdict.breaks,
        result: 'A dead disk loses today\'s orders.',
        because: 'The second server only has what existed last night.',
      ),
      Choice(
        'send-after-answer',
        'As now, then send each log entry to the second server.',
        verdict: Verdict.breaks,
        result: 'The newest orders can be lost with the disk.',
        because:
            'There is a gap after "Saved" when only one disk has the order. It is short, but the promise is broken inside it.',
        onlyIf: 'the disk dies before the entry has been sent',
      ),
      Choice(
        'both-disks-first',
        'Once the log entry is on disk on both servers.',
        verdict: Verdict.fits,
        result: 'Either disk can die and the order survives.',
        because:
            'Both waits fit within 20 ms: 5 plus 8 is 13. The price is that with the second server off, you cannot promise "Saved".',
        picture: Holders('When the tablet shows "Saved"', [
          Holder('First server', ['Order 57 in its log, on disk']),
          Holder('Second server', [
            'Order 57 in its log, on disk',
          ], tone: Tone.good),
        ]),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'parking-ticket-sales',
      story:
          'A parking machine prints a ticket, then a blackout hits. After the restart, its sales file is missing the last few tickets it printed.',
      facts: [
        'The program writes each sale to a file, then prints.',
        'A write first lands in the operating system\'s memory.',
      ],
      question: 'What do you add before printing?',
      choices: [
        Choice(
          'close-and-reopen',
          'Close the file and open it again.',
          verdict: Verdict.breaks,
          result: 'Sales can still go missing.',
          because:
              'Closing a file does not force it to disk. The data can stay in memory for a while afterwards.',
          onlyIf: 'the blackout comes before the data is on disk',
        ),
        Choice(
          'flush-program-buffer',
          'Flush the program\'s own write buffer.',
          verdict: Verdict.breaks,
          result: 'Sales can still go missing.',
          because:
              'That moves the data from the program to the operating system. Both live in memory.',
          onlyIf: 'the blackout comes before the data is on disk',
        ),
        Choice(
          'fsync-before-print',
          'Tell the system to force the file to disk.',
          verdict: Verdict.fits,
          result: 'Every printed ticket is in the file.',
          because:
              'The call, fsync, returns only when the data is on the disk. Printing after it means a ticket never gets ahead of its record.',
        ),
        Choice(
          'write-two-files',
          'Write the same sale to a second file.',
          verdict: Verdict.breaks,
          result: 'Both files can miss the sale.',
          because:
              'Two copies in the same memory are lost by the same blackout.',
          onlyIf: 'the blackout comes before either is on disk',
        ),
      ],
    ),
    Scene(
      id: 'cinema-taps-and-tickets',
      story:
          'A cinema\'s database saves ticket sales and every screen tap in its app. On busy nights, saving becomes slow.',
      facts: [
        'Most writes are taps. Losing a second of them is fine.',
        'No paid ticket may be lost.',
        'The time goes on waiting for the disk at each save.',
      ],
      question: 'What do you change in PostgreSQL?',
      choices: [
        Choice(
          'async-everything',
          'Turn synchronous_commit off for the whole database.',
          verdict: Verdict.breaks,
          result: 'A crash can lose paid tickets.',
          because:
              'Ticket sales now get their answer before reaching disk, the same as taps.',
          onlyIf: 'the server crashes just after a sale',
        ),
        Choice(
          'async-taps-only',
          'Turn synchronous_commit off only for the transactions that save taps.',
          verdict: Verdict.fits,
          result: 'Taps save fast. Tickets stay safe.',
          because:
              'The setting can differ per transaction. Only data you can afford to lose skips the wait.',
        ),
        Choice(
          'fsync-off',
          'Turn fsync off, so nothing waits for the disk.',
          verdict: Verdict.breaks,
          result: 'A power cut can wreck the whole database.',
          because:
              'PostgreSQL no longer makes sure its log reaches disk before the data files. After a power cut they may not match, and old rows can be damaged too.',
          onlyIf: 'the machine loses power or its system crashes',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL: write-ahead logging',
      'https://www.postgresql.org/docs/current/wal-intro.html',
    ),
    Source(
      'PostgreSQL: asynchronous commit',
      'https://www.postgresql.org/docs/current/wal-async-commit.html',
    ),
  ],
);
