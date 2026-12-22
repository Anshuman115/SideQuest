import '../concepts/architecture.dart';
import '../concepts/databases.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Migration', 'Orders table', 'Shop'];

const columnChangeLocksTable = Quest(
  title: 'One new column, no orders',
  domain: Domain.releases,
  level: 3,
  concept: onlineSchemaChange,
  related: [databaseIndexing],
  scene: Scene(
    id: 'column-change-locks-table',
    story:
        'A delivery company adds a "region" column to its orders table and fills it for all 200 million rows. Once the change starts, no order can be saved or even looked up.',
    facts: [
      'On PostgreSQL, one transaction adds the column and fills it.',
      'Filling every row takes about an hour.',
      'Orders arrive day and night.',
      'Nothing needs the region until next week.',
    ],
    question: 'How should this change be run?',
    choices: [
      Choice(
        'same-change-at-night',
        'Run the same transaction at 3 in the morning.',
        verdict: Verdict.breaks,
        result: 'Night orders stop for an hour instead.',
        because:
            'The table is locked from the first step until the last. Fewer people are ordering then, and none of them can.',
      ),
      Choice(
        'short-wait-limit',
        'Keep it as it is, with a five second limit on lock waits.',
        verdict: Verdict.breaks,
        result: 'It gets its lock and holds it for an hour.',
        because:
            'The limit covers waiting to get a lock. It says nothing about how long the lock is held afterwards.',
        onlyIf: 'it gets the lock within five seconds',
        picture: Messages(
          'The limit is met at the start',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Lock the table'),
            Signal(1, 0, 'Locked, no wait'),
            Signal(0, 1, 'Add column, fill all rows'),
            Signal(2, 1, 'New order'),
            Signal.note(2, 'Waits up to an hour', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'copy-and-swap',
        'Copy every order into a new table once, then swap their names.',
        verdict: Verdict.breaks,
        result: 'Orders placed during the copy go missing.',
        because:
            'The copy holds what existed when it was read. Orders saved after that stay in the old table, which you then swap away.',
      ),
      Choice(
        'add-then-batch',
        'Add the empty column alone, then fill it in small committed batches.',
        verdict: Verdict.fits,
        result: 'Orders keep flowing while the rows fill.',
        because:
            'Adding an empty column holds the table only for a moment. Each batch locks just its own rows, and only until it commits.',
        picture: Messages(
          'One short lock, then many small ones',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Add empty column, commit'),
            Signal(0, 1, 'Fill a batch, commit'),
            Signal(2, 1, 'New order'),
            Signal(1, 2, 'Saved', tone: Tone.good),
            Signal(0, 1, 'Next batch, commit'),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Keep the table lock brief. Change the shape in one short step, then move the data in many small ones.',
  limit:
      'Some changes rewrite every row inside the change itself, such as turning an int into a bigint. Filling in batches does not help there.',
  alternative:
      'If you may close the shop for an hour, the single transaction is far simpler and cannot be left half done.',
  why: [
    Explanation(
      'Why could orders not even be read?',
      'Adding a column takes a lock that keeps everyone else out of the table. PostgreSQL holds a lock until the transaction ends, and the hour of filling was inside it.',
    ),
    Explanation(
      'Why is adding the empty column quick?',
      "Only the table's description changes, and no existing row is rewritten. Since PostgreSQL 11, adding a column with a fixed default is quick too.",
    ),
    Explanation(
      'What about orders placed while the batches run?',
      'Once the empty column exists, release code that writes the region on every new order. Then start the batches, which have only old rows to fill.',
    ),
    Explanation(
      'How big should a batch be?',
      'Small enough to finish in about a second, because its rows stay locked until it commits. Pause between batches so database copies can keep up.',
    ),
  ],
  twist: Scene(
    id: 'instant-column-still-freezes',
    story:
        'A week later you add another empty column, a change that takes milliseconds. You run it at noon, and orders freeze for eight minutes.',
    facts: [
      'A finance report was reading the orders table at the time.',
      'Reports run up to twenty minutes, with a few minutes between them.',
      'Some long reports are scheduled overnight.',
      'The column can be added at any time today.',
    ],
    question: 'How do you add it without freezing orders?',
    choices: [
      Choice(
        'run-it-at-night',
        'Run it at 3 in the morning instead.',
        verdict: Verdict.breaks,
        result: 'Night orders freeze behind the report.',
        because:
            'The slow part is not the change. It is waiting for a report to let go of the table, at any hour.',
        onlyIf: 'a report is running at that hour',
      ),
      Choice(
        'give-up-and-retry',
        'Let it wait two seconds for its lock, and retry later.',
        verdict: Verdict.fits,
        result: 'Brief pauses, then it gets through in a gap.',
        because:
            'While it waits, new orders queue behind it. When it gives up, they go ahead. Retry every minute and one try falls between reports.',
        picture: Messages(
          'One try while a report runs',
          actors: ['Report', 'Table', 'Change', 'Shop'],
          signals: [
            Signal(0, 1, 'Still reading'),
            Signal(2, 1, 'Add column: waits'),
            Signal(3, 1, 'New order: queued'),
            Signal.note(2, 'Gives up after 2 s', tone: Tone.good),
            Signal(1, 3, 'Order saved', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'stop-report-first',
        'Stop any running report, then run the change.',
        verdict: Verdict.costs,
        result: 'It goes through. Finance loses a report.',
        because:
            'You throw away up to twenty minutes of their work to add a column that could have waited for a gap.',
        onlyIf: 'no new report starts in between',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'attendance-index-blocks-saving',
      story:
          'A school adds an index to 90 million attendance marks so a report loads faster. While it builds, teachers can open registers but cannot save them.',
      facts: [
        'On PostgreSQL, the build takes about 25 minutes.',
        'Teachers mark registers all day.',
      ],
      question: 'How should the index have been built?',
      choices: [
        Choice(
          'index-with-wait-limit',
          'As before, but with a five second limit on lock waits.',
          verdict: Verdict.breaks,
          result: 'Saving still stops for the whole build.',
          because:
              'Once the build has its lock, a limit on waiting no longer matters. It holds the lock until it is done.',
          onlyIf: 'it gets the lock within five seconds',
        ),
        Choice(
          'index-concurrently',
          'With the CONCURRENTLY option, run outside any transaction.',
          verdict: Verdict.fits,
          result: 'Registers save while the index builds.',
          because:
              'This kind of build lets writes through. It reads the table twice and waits for older transactions, so it takes longer.',
        ),
        Choice(
          'index-inside-transaction',
          'Inside a transaction, so a failed build rolls back cleanly.',
          verdict: Verdict.breaks,
          result: 'Saving still stops for the whole build.',
          because:
              'A transaction changes what happens after a failure. It does not change what the build locks.',
        ),
      ],
    ),
    Scene(
      id: 'required-column-scan-freeze',
      story:
          'A pharmacy makes "doctor_id" required on 50 million prescriptions. Every row already has one. While the change runs, the counter cannot save or open prescriptions.',
      facts: [
        'The database is PostgreSQL 16.',
        'Requiring a column reads every row while the table is locked.',
      ],
      question: 'How do you require it without the freeze?',
      choices: [
        Choice(
          'default-then-require',
          'Give the column a default value, then set NOT NULL.',
          verdict: Verdict.breaks,
          result: 'The same freeze.',
          because:
              'A default fills new rows. The database still reads every old row, with the table locked, to be sure none is empty.',
        ),
        Choice(
          'count-then-require',
          'Count the empty rows first, then set NOT NULL.',
          verdict: Verdict.breaks,
          result: 'You count zero, then get the same freeze.',
          because:
              'Your query proves nothing to the database. It reads everything again while holding the table.',
        ),
        Choice(
          'check-then-require',
          'Add a NOT VALID check, validate it, then set NOT NULL.',
          verdict: Verdict.fits,
          result: 'Prescriptions keep opening and saving.',
          because:
              'Adding the check is instant. Validating it lets reads and writes continue. NOT NULL then trusts it and skips the scan. Run each step on its own.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL, ALTER TABLE',
      'https://www.postgresql.org/docs/current/sql-altertable.html',
    ),
    Source(
      'PostgreSQL, Explicit locking',
      'https://www.postgresql.org/docs/current/explicit-locking.html',
    ),
  ],
);
