import '../concepts/caching.dart';
import '../concepts/databases.dart';
import '../concepts/interview_fundamentals.dart';
import '../picture.dart';
import '../quest.dart';

const searchAutocompleteLatency = Quest(
  title: 'Suggestions arrive too late',
  domain: Domain.data,
  level: 2,
  concept: prefixSearch,
  related: [databaseIndexing, cacheAside, latencyVsThroughput],
  scene: Scene(
    id: 'search-autocomplete-latency',
    story:
        'A shop\'s search box suggests the 10 best-selling products whose names start with what you type. With 2 million products, typing "s" shows nothing for two seconds.',
    facts: [
      'About 200,000 product names start with "s".',
      'The database reads and sorts about 100,000 matching names a second.',
      'Sales rankings change once a night.',
      'Suggestions must arrive within 200 ms of a key press.',
    ],
    question: 'How do you make suggestions fast enough?',
    choices: [
      Choice(
        'index-then-sort',
        'Add an index on product names, then sort the matches by sales.',
        verdict: Verdict.breaks,
        result: 'Typing "s" still takes two seconds.',
        because:
            'The index finds the first "s" name at once. All 200,000 matches must still be read and sorted to pick the best ten.',
      ),
      Choice(
        'precomputed-prefix-index',
        'Each night, save the top ten for each beginning of a name.',
        verdict: Verdict.fits,
        result: 'Ten names, from one lookup.',
        because:
            'The typed letters are the key to a saved list. The sorting happened overnight, so "s" costs the same to answer as "snorkel".',
        picture: Bars(
          'Names read to answer "s"',
          unit: 'names',
          bars: [
            Bar.amount('Find every match, then sort', 200000, tone: Tone.bad),
            Bar.amount('Read the saved list', 10, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'cache-first-ask',
        'Keep each answer in a cache after the first shopper asks for it.',
        verdict: Verdict.breaks,
        result: 'The first shopper each day still waits two seconds.',
        because:
            'Rankings change nightly, so saved answers are thrown away. The first person to type "s" waits again, and so does the first for every other common beginning.',
        picture: Messages(
          'The first and second shopper to type "s"',
          actors: ['Shopper', 'Shop', 'Products'],
          signals: [
            Signal(0, 1, '"s", first time today'),
            Signal(1, 2, 'Find and sort 200,000'),
            Signal(2, 1, 'Top 10'),
            Signal(1, 0, 'Top 10, after 2 s', tone: Tone.bad),
            Signal(0, 1, '"s", second shopper'),
            Signal(1, 0, 'Saved top 10, at once', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'wait-for-pause',
        'Send the search only after the shopper stops typing for 150 ms.',
        verdict: Verdict.breaks,
        result: 'Fewer searches, and "s" still takes seconds.',
        because:
            'The pause cuts how often you ask. It does nothing to the time that one search takes.',
      ),
    ],
  ),
  takeaway:
      'An index finds the matches. To show the best ten at once, rank them before anyone types.',
  limit:
      'Saved lists take space and are up to a day old. A product added today is not suggested until the lists are rebuilt.',
  alternative:
      'If suggestions only had to be in alphabetical order, a plain index would do, because it could stop after ten names.',
  why: [
    Explanation(
      'Why is "s" so much slower than "snorkel"?',
      'Only a handful of names start with "snorkel". About 200,000 start with "s", and each one has to be checked for its sales before you know the top ten.',
    ),
    Explanation(
      'Why can the index not stop after ten names?',
      'It can stop early only if it is in the order you want. An index on names is alphabetical, so the best sellers can be anywhere among the matches.',
    ),
    Explanation(
      'Does every beginning need a saved list?',
      'No. Save lists only where many names match, say more than 1,000. Sort the rest when asked, which takes 10 ms or less.',
    ),
  ],
  twist: Scene(
    id: 'new-toy-not-suggested',
    story:
        'A toy launches at noon and sells faster than anything else. Thousands type its name, but the search box will not suggest it until tomorrow.',
    facts: [
      'The nightly job reads all past sales and takes two hours.',
      'New hits can happen at any hour, and should be suggested within ten minutes.',
    ],
    question: 'What do you build so new hits get suggested in time?',
    choices: [
      Choice(
        'run-nightly-job-often',
        'Run the full nightly job every ten minutes instead.',
        verdict: Verdict.breaks,
        result: 'The lists are still hours old.',
        because:
            'One run takes two hours, so it cannot finish every ten minutes.',
      ),
      Choice(
        'update-changed-lists',
        'Every few minutes, add new sales and update only the lists they affect.',
        verdict: Verdict.fits,
        result: 'The toy appears within minutes.',
        because:
            'Only products that just sold can climb a list. Each one touches just the lists for the beginnings of its own name.',
      ),
      Choice(
        'rank-while-typing',
        'Drop the saved lists and sort by sales while the shopper types.',
        verdict: Verdict.breaks,
        result: 'The toy appears, and "s" takes seconds again.',
        because:
            'Sorting live is fresh, but it brings back reading 200,000 names for every short search.',
      ),
      Choice(
        'pin-by-hand',
        'Give staff a screen to add a product to chosen lists by hand.',
        verdict: Verdict.costs,
        result: 'The toy appears once someone notices.',
        because:
            'It works for a launch you planned. A surprise hit at night waits until a person sees it, and someone has to tidy the lists later.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'patient-surname-box',
      story:
          'A clinic receptionist types the first letters of a surname. The list of patients takes five seconds to appear.',
      facts: [
        'There are 800,000 patients, and their details change all day.',
        'She wants the first 20 matches in alphabetical order. Typing more narrows them.',
        'The database has no index on surname.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'index-on-surname',
          'Add an index on surname and read the first 20 matches in order.',
          verdict: Verdict.fits,
          result: 'The list appears at once.',
          because:
              'The index keeps surnames in alphabetical order. It jumps to the typed letters and stops after 20, however many patients match.',
        ),
        Choice(
          'saved-surname-lists',
          'Save a list of 20 patients for every beginning of a surname.',
          verdict: Verdict.costs,
          result: 'Fast, with thousands of lists to keep correct.',
          because:
              'Every new patient or changed name means updating several lists. An ordered index gives the same answer and keeps itself up to date.',
        ),
        Choice(
          'search-inside-names',
          'Search for the typed letters anywhere inside any surname.',
          verdict: Verdict.breaks,
          result: 'Still slow, and full of wrong names.',
          because:
              'A normal index cannot jump to letters in the middle of a name, so every patient is checked. Typing "an" also finds "Khan".',
        ),
      ],
    ),
    Scene(
      id: 'station-names-on-a-train',
      story:
          'A ticket app suggests station names as you type. Passengers on trains say the suggestions hang or never appear.',
      facts: [
        'There are 8,000 stations, about 200 KB of text.',
        'The list changes a few times a year.',
        'The phone signal often drops along the line.',
      ],
      question: 'Where should the matching happen?',
      choices: [
        Choice(
          'server-saved-lists',
          'On the server, with top matches saved for every beginning.',
          verdict: Verdict.breaks,
          result: 'A fast server, and still no signal.',
          because:
              'The lookup takes almost no time, but your letters and the answer cannot cross a dead spot.',
        ),
        Choice(
          'station-list-in-app',
          'On the phone, using a station list that ships with the app and updates.',
          verdict: Verdict.fits,
          result: 'Suggestions appear with or without signal.',
          because:
              '8,000 names fit easily on a phone. Nothing is sent while typing, and the app fetches a new list now and then.',
        ),
        Choice(
          'server-with-phone-cache',
          'On the server, with the phone keeping answers it has already seen.',
          verdict: Verdict.breaks,
          result: 'New searches still hang between towns.',
          because:
              'The phone only has answers for letters typed before. A first trip to a new station needs the server.',
          onlyIf: 'the passenger types something new while the signal is gone',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL: indexes and ORDER BY',
      'https://www.postgresql.org/docs/current/indexes-ordering.html',
    ),
    Source(
      'PostgreSQL: index types and LIKE',
      'https://www.postgresql.org/docs/current/indexes-types.html',
    ),
  ],
);
