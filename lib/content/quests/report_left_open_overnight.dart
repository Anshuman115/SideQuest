import '../concepts/databases.dart';
import '../picture.dart';
import '../quest.dart';

const reportLeftOpenOvernight = Quest(
  title: '2.5 gigabytes by breakfast',
  domain: Domain.data,
  level: 3,
  concept: longTransactions,
  related: [acidTransactions, databaseReplication],
  scene: Scene(
    id: 'report-left-open-overnight',
    story:
        'A recycling plant keeps the fill level of its 500 bins in one PostgreSQL table. This morning that table takes 2.5 GB, and the screen that lists the bins needs 30 seconds. Yesterday it opened at once.',
    facts: [
      'Each bin is updated once a second. An update writes a new copy of the row, about 100 bytes.',
      'Cleanup of old copies ran every minute all night. It removed none.',
      'At 18:00 an analyst\'s tool opened a transaction, to report on that exact moment.',
      'The report took four minutes. The analyst closed the tool at 8:00.',
    ],
    question: 'What stops this happening again?',
    choices: [
      Choice(
        'clean-more-often',
        'Run the cleanup every ten seconds, with more workers.',
        verdict: Verdict.breaks,
        result: 'More runs, and still nothing removed.',
        because:
            'The open transaction could still ask for any bin as it was at 18:00. While it can, PostgreSQL keeps the copies that were replaced since then.',
        picture: Messages(
          'Any minute between 18:00 and 8:00',
          actors: ['Cleanup', 'Bins', 'Report'],
          signals: [
            Signal.note(2, 'Open since 18:00'),
            Signal(0, 1, 'Any old copies?'),
            Signal(1, 0, 'Millions'),
            Signal.note(0, 'Report is still open'),
            Signal.note(0, 'Removes none', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'compact-each-morning',
        'Write the table into a new, compact file every morning.',
        verdict: Verdict.breaks,
        result: 'Small at eight. 2.5 GB again the next day.',
        because:
            'It clears up after the night and leaves the cause alone. The copies pile up again from the moment the next report starts.',
        onlyIf: 'the analyst leaves the tool open again',
      ),
      Choice(
        'end-idle-sessions',
        'End a session that does nothing for ten minutes with a transaction open.',
        verdict: Verdict.fits,
        result: 'It ends at 18:14. The table stays small.',
        because:
            'The report was done at 18:04, so nothing is lost. By 18:14 about 42 MB of old copies have built up. The next cleanup frees that space for new rows.',
        picture: Bars(
          'Old copies kept, by when the transaction ends',
          unit: 'MB',
          bars: [
            Bar.amount('At 8:00', 2520, tone: Tone.bad),
            Bar.amount('At 18:14', 42, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'reports-on-a-standby',
        'Run reports on a second server that follows the main one.',
        verdict: Verdict.breaks,
        result: 'The table stays small. The report is cancelled halfway.',
        because:
            'The main server passes on every cleanup, once a minute. By default the second server waits at most 30 seconds, then cancels a report that still needs the old copies.',
      ),
    ],
  ),
  takeaway:
      'End each transaction once its work is done. While one stays open, old row copies can pile up in any table.',
  limit:
      'The limit sees only sessions that do nothing. A report that keeps working for nine hours holds up cleanup for nine hours.',
  alternative:
      'If only this one tool leaves transactions open, change the tool. A limit for everyone can also cut off a job that pauses for a good reason.',
  why: [
    Explanation(
      'Why keep old copies at all?',
      'So that readers and writers do not wait for each other. The report sees the bins as they were at 18:00 while the sensors carry on. The price is that old copies have to be kept, and cleaned up later.',
    ),
    Explanation(
      'What if the report never reads the bins?',
      'The table swells all the same. Cleanup cannot know what an open transaction will ask for next. It finds the oldest view of the data still in use, and keeps every copy replaced since then. Most of the 25 million copies were too new for the report to see, and they were kept too.',
    ),
    Explanation(
      'Does every open transaction do this?',
      'No. By default, a PostgreSQL transaction that only reads takes a new view for each query, and lets it go afterwards. This report asked for one fixed moment, so it held its view for 14 hours.',
    ),
    Explanation(
      'Does the table shrink now?',
      'Mostly not. Cleanup makes the space free for new rows, and the file keeps its size. VACUUM FULL writes a compact file but locks the table while it does. PostgreSQL 19 adds REPACK CONCURRENTLY, which locks it only for the final swap.',
    ),
  ],
  twist: Scene(
    id: 'six-hour-report-cancelled',
    story:
        'Another report really does work for six hours. You run it at night on a standby, a second server that follows the main one. Each time it is cancelled after a few minutes: "conflict with recovery".',
    facts: [
      'The standby repeats every change made on the main server, cleanup included.',
      'All figures in the report must come from the same moment.',
      'Only this report uses the standby. Another one is ready in case the main server fails.',
    ],
    question: 'How does the report get to finish?',
    choices: [
      Choice(
        'start-it-again',
        'Start the report again whenever it is cancelled.',
        verdict: Verdict.breaks,
        result: 'It is cancelled again, night after night.',
        because:
            'The bins change 500 times a second, so cleanup reaches the standby all night. By default the standby waits at most 30 seconds, then cancels a query that is in the way.',
      ),
      Choice(
        'tell-the-main-server',
        'Have the standby tell the main server which copies it still needs.',
        verdict: Verdict.costs,
        result: 'It finishes. The bins table grows by 1 GB.',
        because:
            'The main server now keeps every old copy for six hours: 10.8 million of 100 bytes. That is the first morning\'s problem again, at a bit less than half the size.',
      ),
      Choice(
        'standby-falls-behind',
        'Let the standby hold back new changes for up to seven hours.',
        verdict: Verdict.fits,
        result: 'It finishes. The standby is hours behind until morning.',
        because:
            'The cleanup waits in line on the standby, so the old copies stay on that server alone. Nobody else reads this server, and afterwards it catches up.',
        picture: Holders('Six hours into the report', [
          Holder('Main server', [
            'Cleanup runs every minute',
            'Bins table is small',
          ], tone: Tone.good),
          Holder('Report\'s standby', [
            'Still shows the starting moment',
            'Six hours of changes wait',
          ]),
          Holder('Other standby', ['Up to date, ready to take over']),
        ]),
      ),
      Choice(
        'split-into-short-reports',
        'Split it into thousands of parts that take a few seconds each.',
        verdict: Verdict.breaks,
        result: 'It finishes with figures from thousands of moments.',
        because:
            'Each part sees the data as it is when that part starts. Anything moved in between can be counted twice, or not at all.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'slow-queue-on-import-night',
      story:
          'A translation agency keeps waiting jobs in a small PostgreSQL table. Taking the next job needs 2 ms. While last year\'s files are imported it needs three seconds, though the import never touches that table.',
      facts: [
        'Jobs come and go at 200 a second. About 50 are waiting at any time.',
        'The import adds 40 million rows in one transaction. It is busy for seven hours.',
        'Half an import does no harm. A later run can add the rest.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'idle-limit-for-import',
          'End any session that sits idle in a transaction for ten minutes.',
          verdict: Verdict.breaks,
          result: 'Nothing changes. The import is never idle.',
          because:
              'It adds rows for seven hours without a pause, so the limit does not touch it.',
        ),
        Choice(
          'clean-jobs-table',
          'Clean the jobs table every few seconds while the import runs.',
          verdict: Verdict.breaks,
          result: 'By morning, five million finished jobs are still there.',
          because:
              'Cleanup keeps every row removed since the import began, even rows the import could never see. 200 a second for seven hours is about five million.',
        ),
        Choice(
          'import-in-steps',
          'Save the import after every 10,000 rows.',
          verdict: Verdict.fits,
          result: 'Taking a job stays at about 2 ms.',
          because:
              'Each step is over in about six seconds, and then cleanup can remove finished jobs. If the import stops, the saved steps stay, and a later run adds the rest.',
        ),
        Choice(
          'jobs-on-own-server',
          'Move the jobs table to a database server of its own.',
          verdict: Verdict.costs,
          result: 'Quick again, with a second server to look after.',
          because:
              'The import cannot hold up cleanup on another server. But saving a customer\'s file and queueing its job now takes two databases.',
        ),
      ],
    ),
    Scene(
      id: 'club-ranking-cut-off',
      story:
          'A cycling club\'s database now ends sessions that sit idle in a transaction for five minutes. Since then the nightly ranking fails. The job reads all rides, calculates for 25 minutes in its own memory, then saves the ranking.',
      facts: [
        'All of it is one transaction, which sees the data as it was at the start.',
        'The ranking counts rides up to yesterday. Those can no longer be changed.',
        'Before the limit, tables swelled every night.',
      ],
      question: 'How do you get the ranking back?',
      choices: [
        Choice(
          'raise-the-limit',
          'Raise the limit to 40 minutes.',
          verdict: Verdict.costs,
          result: 'The ranking is back. So is some of the swelling.',
          because:
              'Old copies pile up for the 25 minutes of calculating. And any session someone forgets may now sit there for 40 minutes, instead of five.',
        ),
        Choice(
          'start-over',
          'Let the job start over whenever it is cut off.',
          verdict: Verdict.breaks,
          result: 'It is cut off every time.',
          because:
              'The calculation always takes 25 minutes, and the limit always comes after five.',
        ),
        Choice(
          'calculate-outside',
          'Read, and end the transaction. Calculate. Save in a new transaction.',
          verdict: Verdict.fits,
          result: 'The ranking is saved, and nothing stays open.',
          because:
              'The database has no open transaction while the job calculates. The rides it read cannot change in the meantime, so the ranking is still right.',
        ),
        Choice(
          'tiny-query-each-minute',
          'Have the job send a tiny query each minute while it calculates.',
          verdict: Verdict.costs,
          result: 'The job is never idle. Old copies pile up.',
          because:
              'It gets past the limit without solving what the limit is for. The transaction stays open for 25 minutes every night.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL 19: REPACK',
      'https://www.postgresql.org/docs/19/sql-repack.html',
    ),
    Source(
      'PostgreSQL: routine vacuuming',
      'https://www.postgresql.org/docs/current/routine-vacuuming.html',
    ),
    Source(
      'PostgreSQL: query conflicts on a standby',
      'https://www.postgresql.org/docs/current/hot-standby.html',
    ),
    Source(
      'PostgreSQL: time limits for idle transactions',
      'https://www.postgresql.org/docs/current/runtime-config-client.html',
    ),
  ],
);
