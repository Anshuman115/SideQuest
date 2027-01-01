import '../concepts/data_handling.dart';
import '../concepts/databases.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const deletingLastYearTakesAllNight = Quest(
  title: 'Lockers stick on the first',
  domain: Domain.data,
  level: 2,
  concept: tablePartitioning,
  related: [databaseIndexing, idempotency],
  scene: Scene(
    id: 'deleting-last-year-takes-all-night',
    story:
        'A chain of laundry lockers logs every door that opens. On the first of each month a job deletes the oldest month. It runs for nine hours, and all that time doors take seconds to open.',
    facts: [
      'The table holds 13 months, with 60 million door events in each.',
      'A month is always removed whole.',
      'A door opens only after its event is saved.',
    ],
    question: 'How should old months be removed from now on?',
    choices: [
      Choice(
        'index-on-date',
        'Add an index on the date, so the delete finds old rows fast.',
        verdict: Verdict.breaks,
        result: '60 million rows still go one by one.',
        because:
            'Finding the rows gets quicker. Marking each one as deleted and cleaning up afterwards does not. And every door that opens now has one more index to update.',
      ),
      Choice(
        'small-batches',
        'Delete 10,000 rows a minute until the month is gone.',
        verdict: Verdict.costs,
        result: 'Doors open. The deleting takes four days.',
        because:
            '60 million rows at 10,000 a minute is 6,000 minutes, or 100 hours. That comes back every month, along with cleaning up after 60 million dead rows.',
      ),
      Choice(
        'piece-per-month',
        'Store each month as its own piece of the table, and drop the oldest.',
        verdict: Verdict.fits,
        result: 'Each old month goes in a moment.',
        because:
            'The database removes the files of that piece. It does not visit the 60 million rows, so nothing is left to clean up.',
        picture: Holders('On 1 January 2027', [
          Holder('December 2025', ['Dropped whole'], tone: Tone.good),
          Holder('January 2026', ['Not touched']),
          Holder('10 more months', ['Not touched']),
          Holder('December 2026', ['Not touched']),
        ]),
      ),
      Choice(
        'copy-the-rest',
        'Copy the months you keep to a new table, then drop the old one.',
        verdict: Verdict.costs,
        result: 'It copies 720 million rows to lose 60 million.',
        because:
            'Dropping the old table is quick. But the copy takes far longer, needs almost the same disk space again, and must catch the doors that open while it runs.',
        picture: Bars(
          'What each way has to handle',
          unit: 'million rows',
          bars: [
            Bar.amount('Delete one month', 60),
            Bar.amount('Copy the other twelve', 720, tone: Tone.bad),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'If you always remove data in the same chunks, store it in those chunks. Then removing one is a single step.',
  limit:
      'Dropping a piece needs a short lock on the whole table. While it waits for a long query, new door events wait behind it. Someone must also create next month\'s piece in time.',
  alternative:
      'If old rows trickle out a few at a time, delete them in small batches and leave the table whole. No piece would ever be ready to drop.',
  why: [
    Explanation(
      'Why does deleting rows take so long?',
      'In PostgreSQL a delete only marks a row as dead. A cleanup job called vacuum comes later and frees the space for new rows. For 60 million rows, both are a lot of reading and writing beside live traffic.',
    ),
    Explanation(
      'Can I split the table I already have?',
      'PostgreSQL cannot turn a full table into a split one. You can attach the old table as one big piece and start new months beside it. Until that piece is old enough to drop, its months still go row by row.',
    ),
    Explanation(
      'Did the disk at least get emptier?',
      'Usually not. After a big delete, PostgreSQL keeps the space inside the table for later rows. Dropping a piece deletes its files, so the disk gets the space back.',
    ),
    Explanation(
      'Do my queries have to change?',
      'You still query one table. If a query gives a date, PostgreSQL works out which pieces can match and reads only those.',
    ),
  ],
  twist: Scene(
    id: 'locker-event-sent-twice',
    story:
        'A locker that hears no reply sends the same message again, sometimes days later. A unique rule on the event ID used to refuse the repeat. PostgreSQL does not accept that rule on the split table.',
    facts: [
      'The table is split by the time the door opened.',
      'PostgreSQL wants the splitting column inside every unique rule.',
    ],
    question: 'How do you still refuse repeats?',
    choices: [
      Choice(
        'id-and-arrival',
        'Split by arrival time, with a unique rule on event ID and arrival time.',
        verdict: Verdict.breaks,
        result: 'The repeat is saved as a second event.',
        because:
            'It arrives days later, so its arrival time is different. To the rule, the two are different events.',
      ),
      Choice(
        'look-then-insert',
        'Search all pieces for the ID, and insert only if it is missing.',
        verdict: Verdict.breaks,
        result: 'Now and then a repeat gets in.',
        because:
            'Two servers can both look before either has saved. Each search also has to visit 13 pieces.',
        onlyIf: 'the event and its repeat are handled together',
      ),
      Choice(
        'id-and-opening-time',
        'Make the event ID and the opening time unique together.',
        verdict: Verdict.fits,
        result: 'The repeat is refused.',
        because:
            'The repeat has the same opening time, so it goes to the same piece. That piece has its own unique index and finds the first copy there.',
        picture: Messages(
          'A door opened on 31 March, sent again on 2 April',
          actors: ['Locker', 'Database', 'March'],
          signals: [
            Signal(0, 1, 'E7, opened 31 March'),
            Signal(1, 2, 'Insert E7'),
            Signal.lost(1, 0, 'Saved'),
            Signal(0, 1, 'E7, opened 31 March'),
            Signal(1, 2, 'Insert E7'),
            Signal.note(2, 'E7 is here', tone: Tone.good),
            Signal(1, 0, 'Already saved', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'separate-id-table',
        'Keep every event ID in a second, unsplit table with a unique rule.',
        verdict: Verdict.costs,
        result: 'Repeats are refused. The slow delete is back.',
        because:
            'The second table gains 60 million IDs a month. Someone has to delete the old ones row by row.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'circus-leaves-town',
      story:
          'A circus gives visitors wristbands that log every ride and snack. Its log is split into one piece per month. When the circus leaves a town, that town\'s data must go. Each time, the delete slows the tills for a night.',
      facts: [
        'Two troupes tour at once. One moves on every week, the other every month.',
        'A town fills about 20 million rows.',
        'Tills write to the same log.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'split-by-week',
          'Split the log by week, so each piece is smaller.',
          verdict: Verdict.breaks,
          result: 'Every piece still holds two towns.',
          because:
              'You cannot drop a week without losing part of the town where the other troupe is still playing. So the rows are still deleted one by one.',
        ),
        Choice(
          'split-by-town',
          'Split the log by town visit, and add a piece for each stop.',
          verdict: Verdict.fits,
          result: 'The town goes in one step.',
          because:
              'One piece now holds exactly what has to disappear together. The other troupe\'s rows are in another piece.',
        ),
        Choice(
          'mark-town-hidden',
          'Mark the town as closed, and hide its rows from every report.',
          verdict: Verdict.breaks,
          result: 'The tills are fast. The data is still there.',
          because:
              'The rule is that the data must go. Hidden rows are still in the table and in every backup made from now on.',
        ),
        Choice(
          'delete-over-a-week',
          'Delete the town in small batches over the following week.',
          verdict: Verdict.costs,
          result: 'Quiet tills. The job hardly ever stops.',
          because:
              'It works if the data may stay a week after the circus goes. By then the weekly troupe has left another town, and the next delete begins.',
        ),
      ],
    ),
    Scene(
      id: 'ring-lookup-thirty-pieces',
      story:
          'A bird ringing group splits its table into 30 yearly pieces, because looking up a ring took four seconds. It still takes four seconds.',
      facts: [
        'People type a ring number. They do not know the year.',
        'There are 4 million records, 2 GB in all, and none is ever deleted.',
        'The only index is on the date.',
      ],
      question: 'What do you do?',
      choices: [
        Choice(
          'split-by-month-too',
          'Split further, into 360 monthly pieces.',
          verdict: Verdict.breaks,
          result: 'Four seconds, or a little more.',
          because:
              'The ring could be in any piece, so all 360 are read. It is the same 4 million records in more parts.',
        ),
        Choice(
          'index-in-each-year',
          'Keep the 30 pieces, and index the ring number in each.',
          verdict: Verdict.costs,
          result: 'Fast, after 30 small lookups.',
          because:
              'Each index is quick, but every search visits all 30. And someone has to add a piece every January, though no year is ever dropped.',
        ),
        Choice(
          'one-table-ring-index',
          'Go back to one table, and index the ring number.',
          verdict: Verdict.fits,
          result: 'One lookup, a few milliseconds.',
          because:
              'The index leads straight to the ring. Nothing is ever removed by year or searched by year, so yearly pieces have no job to do.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL: table partitioning',
      'https://www.postgresql.org/docs/current/ddl-partitioning.html',
    ),
    Source(
      'PostgreSQL: recovering disk space',
      'https://www.postgresql.org/docs/current/routine-vacuuming.html',
    ),
  ],
);
