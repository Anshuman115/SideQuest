import '../concepts/architecture.dart';
import '../concepts/caching.dart';
import '../concepts/storage.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Program', 'Database', 'Reader', 'Search'];

const cdcSearchIndexSync = Quest(
  title: 'Search still shows the old price',
  domain: Domain.queues,
  level: 3,
  concept: changeDataCapture,
  related: [writeAheadLog, cacheAside],
  scene: Scene(
    id: 'cdc-search-index-sync',
    story:
        'A shop cuts a kettle from ₹1,500 to ₹1,200. The product page shows ₹1,200. Search still shows ₹1,500, and shoppers who click think the price is a trick.',
    facts: [
      'Ten programs change prices in one database. Nobody can change those programs.',
      'Shoppers filter and sort search using search\'s own copy of each price.',
      'A new price must reach search within a minute.',
      'Some programs never update a product\'s "last changed" time.',
    ],
    question: 'How should search learn about new prices?',
    choices: [
      Choice(
        'look-up-when-shown',
        'When showing search results, read each price fresh from the database.',
        verdict: Verdict.breaks,
        result: 'Right price on screen, wrong results in filters.',
        because:
            'The number shown is now correct. But "under ₹1,300" still checks the old copy, so the ₹1,200 kettle is missing from that list.',
      ),
      Choice(
        'poll-last-changed',
        'Every ten seconds, copy products with a newer "last changed" time.',
        verdict: Verdict.breaks,
        result: 'Some price cuts never reach search.',
        because:
            'A program that leaves the time alone leaves no mark. The copier asks what is new and is not told about that kettle.',
        picture: Messages(
          'A program that skips the time',
          actors: ['Program', 'Database', 'Copier', 'Search'],
          signals: [
            Signal(0, 1, 'Kettle ₹1,200'),
            Signal.note(1, 'Time unchanged', tone: Tone.bad),
            Signal(2, 1, 'What is newer?'),
            Signal(1, 2, 'Nothing'),
            Signal.note(3, 'Still ₹1,500', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'nightly-rebuild',
        'Rebuild the search copy from the whole database every night.',
        verdict: Verdict.breaks,
        result: 'Search can be a day behind.',
        because:
            'Every price arrives in the end, whichever program wrote it, but a change made this morning waits until tonight.',
      ),
      Choice(
        'read-the-database-log',
        'Follow the database\'s own log of changes, and update search from it.',
        verdict: Verdict.fits,
        result: 'Search shows ₹1,200, whoever changed it.',
        because:
            'The database records every change in its log, whichever program made it. A reader follows that log and copies prices across. No program is edited.',
        picture: Messages(
          'The database reports its own changes',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Kettle ₹1,200'),
            Signal.note(1, 'Writes its log'),
            Signal(1, 2, 'Kettle now ₹1,200'),
            Signal(2, 3, 'Kettle now ₹1,200', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'When you cannot make every writer announce its changes, read them from the database\'s own log.',
  limit:
      'By default, PostgreSQL keeps its log until the reader has taken it. A reader that stays down can fill the disk.',
  alternative:
      'If you own the only program that writes, let it save a message with each change. That can say why something changed, not just what.',
  why: [
    Explanation(
      'Why not add a database trigger?',
      'That can work. A trigger runs inside the database for every program and can note each change. It adds work to every write, while reading the log happens after the write.',
    ),
    Explanation(
      'Is reading the log a supported feature?',
      'In PostgreSQL it is called logical decoding. You turn it on and create a replication slot, which holds the reader\'s place. The general idea is called change data capture.',
    ),
    Explanation(
      'Can the same change arrive twice?',
      'Yes, after a crash PostgreSQL can send recent changes again. Writing "the kettle is ₹1,200" twice does no harm. Applying "₹300 cheaper" twice would.',
    ),
  ],
  twist: Scene(
    id: 'price-log-fills-the-disk',
    story:
        'The reader breaks on Friday night. By 8 am Saturday the database disk is 80% full, gaining 10% every 12 hours. The fix will be ready on Monday.',
    facts: [
      'The disk is filling with log that the database keeps for the reader.',
      'If the disk fills, the shop can take no orders.',
      'The disk cannot be made bigger before Monday.',
      'Copying every price into search takes two hours.',
    ],
    question: 'What do you do on Saturday?',
    choices: [
      Choice(
        'wait-for-the-fix',
        'Leave everything, so that no price change is missed.',
        verdict: Verdict.breaks,
        result: 'The disk is full on Sunday morning.',
        because:
            'There is 20% left and 10% goes every 12 hours. That is one day, and the fix is two days away.',
        picture: Bars(
          'The disk if nothing changes',
          unit: '% full',
          bars: [
            Bar.amount('Saturday 8 am', 80),
            Bar.amount('Saturday 8 pm', 90),
            Bar.amount('Sunday 8 am', 100, tone: Tone.bad),
          ],
          limit: Limit('Disk full', 100),
        ),
      ),
      Choice(
        'restart-the-database',
        'Restart the database to clear out the old log.',
        verdict: Verdict.breaks,
        result: 'The log is all still there.',
        because:
            'The reader\'s saved place survives a restart, and the database keeps every log file from that place onwards.',
      ),
      Choice(
        'drop-and-copy-again',
        'Delete the reader\'s saved place, and copy all prices again later.',
        verdict: Verdict.fits,
        result: 'The shop stays open. Search lags meanwhile.',
        because:
            'The database can now clear old log. Once fixed, save a new place, copy all prices, then start the reader from that place.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'returned-book-nobody-told',
      story:
          'A library\'s old lending program deletes a loan row when a book comes back. A new app should text the next reader in line. Nobody has the old program\'s source code.',
      facts: ['The next reader should hear within a minute.'],
      question: 'How does the new app learn of a return?',
      choices: [
        Choice(
          'ask-for-changed-rows',
          'Every ten seconds, ask for loan rows changed since last time.',
          verdict: Verdict.breaks,
          result: 'No return is ever seen.',
          because:
              'A return removes the row. A query can only give back rows that are still there.',
        ),
        Choice(
          'compare-every-hour',
          'Every hour, compare all the loans with last hour\'s copy.',
          verdict: Verdict.breaks,
          result: 'Texts go out up to an hour late.',
          because:
              'Missing rows do show up this way, but far too slowly for the next reader, who was to hear within a minute.',
        ),
        Choice(
          'follow-changes-in-log',
          'Follow the database\'s change log and act on each loan added or edited.',
          verdict: Verdict.breaks,
          result: 'No return is ever seen.',
          because: 'A return deletes the row. It does not add or edit one.',
        ),
        Choice(
          'follow-deletes-in-log',
          'Follow the database\'s change log and act on each deleted loan.',
          verdict: Verdict.fits,
          result: 'The next reader is texted within seconds.',
          because:
              'A delete is written to the log like any other change. The old program carries on, unaware that anyone is listening.',
        ),
      ],
    ),
    Scene(
      id: 'warehouse-edits-old-stock',
      story:
          'A hardware shop keeps stock counts in a cache. The website clears a count when it sells something. Warehouse scripts also change the database, and then the website shows old counts.',
      facts: [
        'You cannot change the warehouse scripts.',
        'Counts may be a few seconds old, not minutes.',
        'Without the cache, the database cannot carry the page views.',
      ],
      question: 'How do you keep the counts fresh?',
      choices: [
        Choice(
          'ten-minute-expiry',
          'Let every cached count expire after ten minutes.',
          verdict: Verdict.breaks,
          result: 'Counts can be ten minutes old.',
          because:
              'It limits how stale a count can get, but the limit is far beyond the few seconds allowed.',
        ),
        Choice(
          'drop-the-cache',
          'Read every count straight from the database.',
          verdict: Verdict.breaks,
          result: 'The database is swamped by page views.',
          because:
              'The counts are always right while it answers, but the facts say it cannot carry that traffic.',
        ),
        Choice(
          'hourly-log-job',
          'Once an hour, read the database\'s change log and clear each changed count.',
          verdict: Verdict.breaks,
          result: 'Counts can be an hour old.',
          because:
              'The log does hold every edit, but each one sits there until the next run.',
        ),
        Choice(
          'clear-from-the-log',
          'Watch the database\'s change log and clear each changed count.',
          verdict: Verdict.fits,
          result: 'Counts are fresh within seconds.',
          because:
              'Every edit shows up in the log, from the website, a script or a person. The cached copy is removed and read again.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL: logical decoding concepts',
      'https://www.postgresql.org/docs/current/logicaldecoding-explanation.html',
    ),
  ],
);
