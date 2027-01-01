import '../concepts/caching.dart';
import '../picture.dart';
import '../quest.dart';

const nightExportEmptiesTheCache = Quest(
  title: 'Slow until ten, every morning',
  domain: Domain.caching,
  level: 2,
  concept: cacheEviction,
  related: [cacheAside, cacheWarming],
  scene: Scene(
    id: 'night-export-empties-the-cache',
    story:
        'On a property portal, a home opens in 0.2 seconds. Early each morning, most homes take 3 seconds. By ten the site is fast again. Few people visit at night, and nobody releases anything then.',
    facts: [
      'The cache has room for 100,000 homes. When it is full, it drops the one unused for longest.',
      'About 60,000 homes get nearly all the visits.',
      'At 4:00 a nightly export reads all 2 million homes, using the same code as the website.',
    ],
    question: 'How do you keep the mornings fast?',
    choices: [
      Choice(
        'double-the-cache',
        'Double the cache, so that it has room for 200,000 homes.',
        verdict: Verdict.breaks,
        result: 'The mornings are as slow as before.',
        because:
            'The export reads 2 million homes. By the end, the cache holds the last 200,000 of those, and very little of what visitors had opened the day before.',
        picture: Bars(
          'The export next to a cache of twice the size',
          unit: 'homes',
          bars: [
            Bar.amount('Read by the export', 2000000, tone: Tone.bad),
            Bar.amount('Opened by most visitors', 60000),
          ],
          limit: Limit('Room in the cache', 200000),
        ),
      ),
      Choice(
        'export-at-midnight',
        'Run the export at midnight, so that the cache has time to recover.',
        verdict: Verdict.breaks,
        result: 'It does not recover before people arrive.',
        because:
            'A home returns to the cache when somebody opens it. At night few people do, so the first visitors of the morning still wait.',
      ),
      Choice(
        'drop-least-opened',
        'Count every time a home is opened, and drop the one with the lowest count.',
        verdict: Verdict.costs,
        result: 'Popular homes stay. New homes get dropped.',
        because:
            'The export adds one visit to each home, so popular ones win. But a home listed this morning also has few visits, and it is among the first to go.',
      ),
      Choice(
        'export-skips-the-cache',
        'Let the export read from the database, and store nothing in the cache.',
        verdict: Verdict.fits,
        result: 'At six, the 60,000 popular homes are still there.',
        because:
            'Nothing pushes them out overnight. The export gains nothing from the cache anyway. At most 1 in 20 of the homes it reads could be in there.',
        picture: Holders('At 6:00, after both kinds of export', [
          Holder('Export uses cache', [
            '100,000 homes from the export',
            'Few of the popular ones',
          ], tone: Tone.bad),
          Holder('Export skips cache', [
            '60,000 popular homes',
            '40,000 others people opened',
          ], tone: Tone.good),
        ]),
      ),
    ],
  ),
  takeaway:
      'A cache that drops what is unused longest keeps whatever was read last. Do not let an export fill it.',
  limit:
      'You have to know which reads are bulk reads. A program that copies your site and pretends to be a browser looks like a visitor, and fills the cache the same way.',
  alternative:
      'If you cannot change the export, a rule that counts visits can protect the popular homes, as long as the counts last the night.',
  why: [
    Explanation(
      'Why does it take until ten to recover?',
      'Each home is slow for one visitor, who brings it back into the cache. With 60,000 popular homes, that is 60,000 slow visits before the morning feels normal.',
    ),
    Explanation(
      'Do databases have this problem too?',
      'Yes, with their own memory. InnoDB, the storage engine in MySQL, puts a newly read page in the middle of its list instead of at the front. Pages that a big scan reads once then drop out before the popular ones do.',
    ),
    Explanation(
      'Does Redis count visits like that?',
      'It has a rule that counts, but by default it lowers the counts as minutes pass, so that old favourites can leave. A home that nobody has opened since midnight may look unpopular by four.',
    ),
  ],
  twist: Scene(
    id: 'comparison-site-opens-every-home',
    story:
        'The mornings are fast. Then a price comparison site starts opening all 2 million homes between noon and three. It sends you buyers, so you want it there. Now the afternoons are slow.',
    facts: [
      'Its visits come from 10,000 addresses and look like ordinary browsers.',
      'It opens each home once.',
      'A popular home is opened about every 15 minutes.',
    ],
    question: 'How do you keep popular homes in the cache?',
    choices: [
      Choice(
        'limit-per-address',
        'Refuse any address that opens more than 500 homes in a day.',
        verdict: Verdict.breaks,
        result: 'Nobody is refused. The afternoons stay slow.',
        because:
            '2 million homes over 10,000 addresses is 200 each. A limit low enough to stop it would also cost you the buyers it sends.',
      ),
      Choice(
        'store-on-second-visit',
        'Put a home in the cache only when it is opened twice within an hour.',
        verdict: Verdict.fits,
        result: 'The comparison site puts almost nothing in the cache.',
        because:
            'It opens each home once, so it no longer refills the whole cache every nine minutes. A popular home is opened four times an hour. A list of opened IDs takes far less room than the homes.',
        picture: Messages(
          'One home from each kind of visit',
          actors: ['Compare site', 'Cache', 'Buyers'],
          signals: [
            Signal(0, 1, 'Home 901'),
            Signal.note(1, '901 seen once. Not kept', tone: Tone.good),
            Signal(2, 1, 'Home 12'),
            Signal.note(1, '12 seen once'),
            Signal(2, 1, 'Home 12, 15 min later'),
            Signal.note(1, '12 seen twice. Kept', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'pin-yesterdays-favourites',
        "Mark yesterday's 60,000 most opened homes as never to be dropped.",
        verdict: Verdict.costs,
        result: "Yesterday's favourites stay fast. Today's new homes do not.",
        because:
            'A home that becomes popular this morning is not on the list until tomorrow. It has to survive in the part of the cache that the comparison site is filling.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'season-table-forty-seconds',
      story:
          'A hockey site keeps live scores and season tables in one cache. On match days, opening a season table often takes 40 seconds. On other days it opens at once.',
      facts: [
        'A season table takes 40 seconds to work out. Each is opened a few times an hour.',
        'Live scores expire after five minutes. On match days they need 15 GB, and the cache has 10 GB.',
        'All the season tables together need 0.1 GB.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'drop-least-opened-entry',
          'When the cache is full, drop the entry that was opened least often.',
          verdict: Verdict.breaks,
          result: 'The season tables are dropped first.',
          because:
              'A few times an hour is far less than a live score during a match. The count does not know that a table takes 40 seconds to rebuild.',
        ),
        Choice(
          'room-for-tables-only',
          'Move the season tables into a small second cache of their own.',
          verdict: Verdict.fits,
          result: 'The tables stay in the cache on match days.',
          because:
              'Live scores can now only push out other live scores. The second cache needs to hold 0.1 GB, so it can be the smallest one you can get.',
        ),
        Choice(
          'twenty-gigabyte-cache',
          'Move to a cache with 20 GB, so that everything fits on a match day.',
          verdict: Verdict.costs,
          result: 'It works. The extra 10 GB protects 0.1 GB.',
          because:
              'Scores and tables now fit together. You pay for twice the memory all week, and most of it is empty when nobody is playing.',
        ),
      ],
    ),
    Scene(
      id: 'job-drafts-gone-after-lunch',
      story:
          'A job board keeps half-written applications and cached job pages in one Redis. On busy Mondays, people come back from lunch and their text is gone.',
      facts: [
        'Redis is full, and drops whatever has been unused for longest.',
        'Job pages can be rebuilt, and expire after an hour. Applications have no expiry.',
        'A half-written application is stored nowhere else.',
      ],
      question: 'How do you stop losing people\'s text?',
      choices: [
        Choice(
          'text-in-the-database',
          'Keep the applications in the database, and only job pages in Redis.',
          verdict: Verdict.fits,
          result: 'No text is lost, however full Redis gets.',
          because:
              'Redis may now drop anything it holds, because all of it can be rebuilt. Saving a paragraph takes a little longer.',
        ),
        Choice(
          'drop-only-expiring',
          'Set Redis to drop only the entries that have an expiry time.',
          verdict: Verdict.costs,
          result: 'The text stays, until it fills Redis.',
          because:
              'Only job pages are dropped now. But abandoned applications pile up. When no entry with an expiry is left, Redis answers new saves with an error.',
        ),
        Choice(
          'refuse-when-full',
          'Set Redis to drop nothing, and to refuse new entries when it is full.',
          verdict: Verdict.breaks,
          result: 'People cannot save new text.',
          because:
              'Old applications are safe. A new one is refused until enough job pages expire, and the person loses what they just wrote.',
          onlyIf: 'Redis is still full when they press Save',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Redis: key eviction policies',
      'https://redis.io/docs/latest/develop/reference/eviction/',
    ),
    Source(
      'MySQL: making the buffer pool scan resistant',
      'https://dev.mysql.com/doc/refman/8.4/en/innodb-performance-midpoint_insertion.html',
    ),
  ],
);
