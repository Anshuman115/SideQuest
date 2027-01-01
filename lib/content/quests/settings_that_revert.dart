import '../concepts/caching.dart';
import '../concepts/databases.dart';
import '../picture.dart';
import '../quest.dart';

const settingsThatRevert = Quest(
  title: 'The pool is closed, bookings continue',
  domain: Domain.caching,
  level: 2,
  concept: writeThroughCache,
  related: [cacheAside, cacheStampede, optimisticConcurrencyControl],
  scene: Scene(
    id: 'settings-that-revert',
    story:
        'A hotel closes its pool for repairs. Ingrid, who runs the booking site, unticks "pool open" and presses Save. Her screen shows it closed. Guests go on booking swims for most of an hour.',
    facts: [
      'Every page load reads one cached entry with the settings of all the hotels. It is kept for an hour.',
      'There are 3,000 page loads a second.',
      'Building that entry from the database takes 2 seconds, and the database cannot run thousands of builds at once.',
      'Only Ingrid edits settings.',
    ],
    question: 'What should happen when she presses Save?',
    choices: [
      Choice(
        'save-then-delete-entry',
        'Save to the database, then delete the cached entry.',
        verdict: Verdict.breaks,
        result: 'About 6,000 page loads rebuild the entry together.',
        because:
            'For the next 2 seconds, every visitor finds nothing cached and starts the same slow read. Letting only one of them through would still leave the rest waiting 2 seconds.',
        picture: Messages(
          'The two seconds after she saves',
          actors: ['Ingrid', 'Database', 'Cache', 'Visitors'],
          signals: [
            Signal(0, 1, 'Pool closed'),
            Signal(0, 2, 'Delete the entry'),
            Signal(3, 2, 'Settings?'),
            Signal.note(2, 'Nothing here'),
            Signal(3, 1, '6,000 slow reads', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'one-minute-entry',
        'Save to the database, and cache the entry for a minute at a time.',
        verdict: Verdict.breaks,
        result: 'Guests can still book swims for a minute.',
        because:
            'The entry now also expires 60 times as often. Each time, 2 seconds of visitors start the slow read together.',
      ),
      Choice(
        'write-over-the-entry',
        'Save to the database, build the new entry once, and write it over the old.',
        verdict: Verdict.fits,
        result: 'The pool shows as closed after about 2 seconds.',
        because:
            'Her save does the only slow read. Until it is done, visitors get the old entry, and then the new one. At no point do they find nothing.',
        picture: Messages(
          'The same save, writing the entry',
          actors: ['Ingrid', 'Database', 'Cache', 'Visitors'],
          signals: [
            Signal(0, 1, 'Pool closed'),
            Signal(1, 0, 'All settings, after 2 s'),
            Signal(0, 2, 'Write over the old entry', tone: Tone.good),
            Signal(3, 2, 'Settings?'),
            Signal(2, 3, 'Pool closed', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'cache-now-database-later',
        'Write the new settings to the cache now, and to the database every ten minutes.',
        verdict: Verdict.breaks,
        result: 'The pool opens again by itself.',
        because:
            'For up to ten minutes, the cache holds the only copy of her change. A restart loses it, and the next read brings back "pool open".',
        onlyIf: 'the cache restarts before the next database write',
      ),
    ],
  ),
  takeaway:
      'When too many readers would rush to rebuild an entry, let the save put the new value in the cache itself.',
  limit:
      'If the save dies between the two writes, the cache keeps the old value. Here, guests could go on booking a closed pool for up to an hour.',
  alternative:
      'If the entry is quick to build, delete it and let the next reader fill it. The save then has less to do.',
  why: [
    Explanation(
      'Why write to the database first?',
      'If the cache went first and the database then refused the change, guests would see a setting that was never saved. In this order, the worst case is an old setting on the page for a while.',
    ),
    Explanation(
      'What happens between the two writes?',
      'For about 2 seconds the database says closed and the cache says open. A booking page loaded in that moment is wrong. So the code that takes the booking should check the database once more before it accepts.',
    ),
    Explanation(
      'What if the cache restarts?',
      'With saves alone, it would stay empty until the next one, and that may be days away. So page loads must also be able to fill it from the database. The AWS guide to caching suggests doing both for this reason.',
    ),
  ],
  twist: Scene(
    id: 'sauna-opens-again',
    story:
        'Bram now edits settings too. Ingrid closes the pool, and a moment later he closes the sauna. The database has both closed. The site shows the sauna closed for a second, and then open again.',
    facts: [
      'Each save changes one setting. The database replies with all settings and a number that goes up by one.',
      'The two saves run on different servers. Each server then writes its reply into the cache.',
    ],
    question: 'How do you keep the cache in line with the database?',
    choices: [
      Choice(
        'read-back-and-fix',
        'After writing, read the entry back, and write again if it is different.',
        verdict: Verdict.breaks,
        result: 'The sauna can still open again.',
        because:
            "Bram's server checks, finds its own entry and stops. Then Ingrid's older one lands. Her server checks too, finds its own entry, and is happy.",
        onlyIf: "Ingrid's write lands after Bram's server has checked",
        picture: Messages(
          "If Ingrid's server is slow for a moment",
          actors: ['Ingrid', 'Cache', 'Bram'],
          signals: [
            Signal.note(0, 'Has 41: pool closed'),
            Signal.note(2, 'Has 42: both closed'),
            Signal(2, 1, 'Write 42'),
            Signal(2, 1, 'Check: still 42'),
            Signal(0, 1, 'Write 41', tone: Tone.bad),
            Signal(0, 1, 'Check: still 41'),
            Signal.note(1, 'Sauna open again', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'one-save-at-a-time',
        'Make every save wait for one shared lock, held until both writes are done.',
        verdict: Verdict.costs,
        result: 'The writes stop crossing. One stuck save blocks everyone.',
        because:
            "If Ingrid's server stalls, Bram has to wait for it. If the lock runs out before her server wakes up, her late write can still land on top of his.",
      ),
      Choice(
        'replace-only-if-newer',
        'Write to the cache only if the entry there has a lower number.',
        verdict: Verdict.fits,
        result: 'The sauna stays closed.',
        because:
            "Ingrid's entry is number 41 and Bram's is 42. The cache compares and writes in one step, so a late 41 is turned away. Nothing is lost, because 42 already includes her change.",
        picture: Messages(
          'The same late write, with numbers',
          actors: ['Ingrid', 'Cache', 'Bram'],
          signals: [
            Signal.note(0, 'Has 41: pool closed'),
            Signal.note(2, 'Has 42: both closed'),
            Signal(2, 1, 'Write 42'),
            Signal(0, 1, 'Write 41'),
            Signal(1, 0, 'Refused, 42 is newer', tone: Tone.good),
            Signal.note(1, 'Pool and sauna closed', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'word-history-nobody-opens',
      story:
          'A dictionary app starts saving every word you look up, so that you can open your history. Each save goes to the database and the cache. Since then, definitions of common words load slowly.',
      facts: [
        'People look up 40 million words a day. About 1 user in 200 ever opens the history.',
        'The cache is full. The database is not busy.',
        'Reading a history from the database takes 0.3 seconds.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'room-for-both',
          'Add enough cache memory for all the histories and the definitions.',
          verdict: Verdict.costs,
          result: 'Fast again. You pay to store unread histories.',
          because:
              '199 of every 200 histories sit in memory and are never opened. The bill grows with every word anyone looks up.',
        ),
        Choice(
          'history-to-database-only',
          'Save history to the database alone, and read it there when someone opens it.',
          verdict: Verdict.fits,
          result: 'Definitions are fast. A history opens in 0.3 seconds.',
          because:
              'The histories were pushing definitions out of the full cache. Now they take up no room there, and few people ever open one.',
        ),
        Choice(
          'history-to-cache-only',
          'Save history to the cache alone, and copy it to the database at night.',
          verdict: Verdict.breaks,
          result: "Some of the day's words are lost.",
          because:
              'The cache is full, so it has to throw entries out. Until the nightly copy, the entry it throws out is the only one there is.',
          onlyIf: 'a history is thrown out before the nightly copy',
        ),
      ],
    ),
    Scene(
      id: 'lily-still-safe-for-cats',
      story:
          'A plant catalogue corrects its page on lilies from "safe for cats" to "toxic to cats". Staff see the new label in their tool. The website says "safe" until the next day.',
      facts: [
        'A save writes to the database, then to the cache. The cache keeps plants for 24 hours.',
        'The log shows that the cache was unreachable for two minutes, right after the database write.',
        'A wrong safety label must be gone within ten minutes.',
        'The database could answer every page view without the cache.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'three-quick-tries',
          'Try the cache write three more times, one second apart, then move on.',
          verdict: Verdict.breaks,
          result: 'The site still says "safe" for a day.',
          because:
              'The cache was gone for two minutes. The tries are used up in 3 seconds, and after that nothing remembers the missing write.',
        ),
        Choice(
          'undo-the-save',
          'If the cache write fails, undo the database write and show an error.',
          verdict: Verdict.breaks,
          result: 'Now both places say "safe".',
          because:
              'The two copies agree, and both are wrong until someone comes back to try again.',
          onlyIf: 'nobody saves the lily again within ten minutes',
        ),
        Choice(
          'note-with-the-plant',
          'Save a "cache not updated" note with the plant, and retry until it works.',
          verdict: Verdict.costs,
          result: 'Right once the cache returns. One more job to run.',
          because:
              'It repairs this fault. But someone has to build the job and notice when it stops. A label changed by hand in the database leaves no note at all.',
        ),
        Choice(
          'five-minute-plants',
          'Keep each plant in the cache for five minutes instead of a day.',
          verdict: Verdict.fits,
          result: 'The label is right within five minutes.',
          because:
              'However the write got lost, the old copy now lasts five minutes at most. The database has room for the extra reads, and there is nothing new to build.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Amazon ElastiCache: caching strategies (write-through)',
      'https://docs.aws.amazon.com/AmazonElastiCache/latest/dg/Strategies.html',
    ),
    Source(
      'Redis: scripts that compare and write in one step',
      'https://redis.io/docs/latest/develop/programmability/eval-intro/',
    ),
  ],
);
