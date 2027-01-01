import '../concepts/caching.dart';
import '../picture.dart';
import '../quest.dart';

const sameTimetableDownloadedAgain = Quest(
  title: 'Forty seconds for nothing new',
  domain: Domain.caching,
  level: 1,
  concept: conditionalRequests,
  related: [cdn, cacheAside],
  scene: Scene(
    id: 'same-timetable-downloaded-again',
    story:
        "A sailing app downloads the harbour's tide table each time you open it. Out in the bay, on a weak signal, that takes 40 seconds. Nearly always it is the table the phone already had.",
    facts: [
      'The file is 3 MB. Its address never changes, and forty harbour websites link to it.',
      'The harbour corrects it two or three times a month, on no fixed day.',
      'A skipper must see a correction the next time the app opens.',
      'A tiny request and its reply take 1 second out there.',
    ],
    question: 'How do you stop the repeat downloads?',
    choices: [
      Choice(
        'keep-for-a-week',
        'Keep the file for a week before asking the server for it again.',
        verdict: Verdict.breaks,
        result: 'A skipper can sail on an old table.',
        because:
            'Within the week, the phone has no reason to contact the server, so it does not hear about a correction.',
        onlyIf: 'a correction comes out during that week',
        picture: Bars(
          'If the correction comes out on day 2',
          unit: 'days',
          bars: [
            Bar('Phone keeps its copy', 0, 7),
            Bar('That copy is wrong', 2, 7, tone: Tone.bad),
          ],
          limit: Limit('Correction comes out', 2),
        ),
      ),
      Choice(
        'compress-the-file',
        'Compress the file, so that it is 1 MB instead of 3.',
        verdict: Verdict.breaks,
        result: 'The same download, now in 13 seconds.',
        because:
            'It is shorter, and worth doing as well. But the phone still spends it on a table that it already has.',
      ),
      Choice(
        'ask-with-version',
        'Tell the server which version the phone has, and fetch only a different one.',
        verdict: Verdict.fits,
        result: 'About 1 second on most days.',
        because:
            'The server compares the versions, and "not changed" fits in a tiny reply. After a correction, it sends the new file.',
        picture: Messages(
          'Before and after a correction',
          actors: ['Phone', 'Server'],
          signals: [
            Signal(0, 1, 'Tide table? I have version 7'),
            Signal(1, 0, 'Not changed', tone: Tone.good),
            Signal.note(0, 'Shows its own copy'),
            Signal.note(1, 'Correction: version 8'),
            Signal(0, 1, 'Tide table? I have version 7'),
            Signal(1, 0, 'Version 8, 3 MB', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'new-address-per-correction',
        'Publish each correction at a new address, and keep every file for a year.',
        verdict: Verdict.costs,
        result: 'It works, once everyone knows the new address.',
        because:
            'The app has to find out the new address before it can fetch the file. And forty websites have to change their link two or three times a month.',
      ),
    ],
  ),
  takeaway:
      'If your copy must be up to date, ask whether it still is, and download only when it is not.',
  limit:
      'With no signal at all, nobody can answer the question. Show the saved table with its date, so the skipper can see how old it is.',
  alternative:
      'If a copy that is an hour old is good enough, keep it for an hour and ask only after that. If the app is opened again within that hour, it sends nothing.',
  why: [
    Explanation(
      'What should the skipper see while the app asks?',
      'The saved table, with a line that says it is being checked. After a second the line goes away, or the corrected table takes its place. If no answer comes, the line stays, so the skipper knows that this copy may be old.',
    ),
    Explanation(
      'Would the date of the file work too?',
      'Yes. The server sends Last-Modified, and the phone asks with If-Modified-Since. Those dates count in whole seconds. If a file changes twice within one second, a phone can miss the second change.',
    ),
    Explanation(
      'Do browsers do this by themselves?',
      'Yes, once a copy is past its lifetime, if the server gave it a version label or a date. With Cache-Control: no-cache, they ask every time. In spite of the name, the browser may keep a copy.',
    ),
  ],
  twist: Scene(
    id: 'thirty-charts-one-by-one',
    story:
        'The app also holds 30 sea charts. When it opens, it asks about each of them in turn, and hears "not changed" 30 times. On a weak signal, that takes 30 seconds.',
    facts: [
      'A chart is redrawn about once a year, and must then show at the next opening.',
      'Each opening already fetches a short list with the address of every chart.',
    ],
    question: 'How do you get rid of the wait?',
    choices: [
      Choice(
        'ask-once-a-day',
        'Ask about each chart at most once a day.',
        verdict: Verdict.breaks,
        result: 'A redrawn chart can show up a day late.',
        because:
            'It cuts most of the waiting. But a skipper who has already asked this morning sails with the old chart this afternoon.',
        onlyIf: 'the chart is redrawn after the question of that day',
      ),
      Choice(
        'ask-all-at-once',
        'Send all 30 questions at the same moment.',
        verdict: Verdict.costs,
        result: 'A shorter wait, for 30 answers you could predict.',
        because:
            'It takes about a second if all 30 leave together. Many clients send only a few at a time, and one lost reply holds up the rest. Nearly every answer is "not changed".',
      ),
      Choice(
        'one-file-of-charts',
        'Put the 30 charts in one file, and ask about that file.',
        verdict: Verdict.costs,
        result: 'One question. One redrawn chart means downloading all 30.',
        because:
            'About 30 times a year, some chart in the file changes. Each time the phone fetches the other 29 again.',
      ),
      Choice(
        'new-address-when-redrawn',
        'Give a redrawn chart a new address, and never ask about a saved one.',
        verdict: Verdict.fits,
        result: 'No questions. Only the redrawn chart is downloaded.',
        because:
            'The list the app already fetches names the new address. The phone has nothing saved under it, so it downloads that one chart.',
        picture: Messages(
          'The opening after chart 4 is redrawn',
          actors: ['Phone', 'Server'],
          signals: [
            Signal(0, 1, 'List of charts?'),
            Signal(1, 0, 'chart-3-v1, chart-4-v2 ...'),
            Signal.note(0, 'Has chart-3-v1', tone: Tone.good),
            Signal.note(0, 'Has no chart-4-v2'),
            Signal(0, 1, 'chart-4-v2?'),
            Signal(1, 0, 'The new chart', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'word-list-from-four-servers',
      story:
          'A dictionary app has a 20 MB word list that changes once a month. It tells the server which version it has. Even so, 3 times out of 4 it downloads the whole list again.',
      facts: [
        'Four servers take requests at random. All four hold the same list.',
        'Each server names its version after the time the file was copied to it.',
        'A new list must reach people on the day it comes out.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'date-as-well',
          "Have the app send the file's date along with the version.",
          verdict: Verdict.breaks,
          result: 'Still 3 full downloads out of 4.',
          because:
              'When a request carries both, the server goes by the version and ignores the date. The versions still differ from server to server.',
        ),
        Choice(
          'same-server-each-time',
          'Send each phone to the same server every time.',
          verdict: Verdict.costs,
          result: 'It works until that server is replaced.',
          because:
              'The new machine copies the file again, at a new time. Every phone that used the old one then downloads 20 MB for nothing.',
        ),
        Choice(
          'version-from-contents',
          'Work out the version from what is inside the file.',
          verdict: Verdict.fits,
          result: 'All four servers give the same version.',
          because:
              'The same bytes give the same result on every machine. It changes when the list changes, and at no other time.',
        ),
        Choice(
          'month-without-asking',
          'Let the app keep the list for a month without asking.',
          verdict: Verdict.breaks,
          result: 'A new list arrives up to a month late.',
          because:
              'The downloads stop. But a phone that fetched the list the day before a new one comes out keeps it for the whole month.',
        ),
      ],
    ),
    Scene(
      id: 'rate-board-three-files',
      story:
          'The wall board in a currency desk downloads three files every 5 seconds: the rates, the fee booklet and the logo. The line is slow. Someone suggests asking "has it changed?" before each download.',
      facts: [
        'The rates are 1 KB, and new every 2 seconds.',
        'The fee booklet is 8 MB, at a fixed address, and is corrected a few times a month.',
        'The logo gets a new address whenever it changes.',
      ],
      question: 'For which file is that question worth asking?',
      choices: [
        Choice(
          'ask-about-rates',
          'The rates.',
          verdict: Verdict.breaks,
          result: 'The answer is "yes" every time.',
          because:
              'They change more often than the board asks, so it downloads them anyway. The 8 MB booklet still blocks the line.',
        ),
        Choice(
          'ask-about-booklet',
          'The fee booklet.',
          verdict: Verdict.fits,
          result: '8 MB a few times a month.',
          because:
              'The answer is nearly always "no", and each one saves 8 MB. The board still notices a correction within 5 seconds.',
        ),
        Choice(
          'ask-about-logo',
          'The logo.',
          verdict: Verdict.breaks,
          result: 'The answer is "no" every time.',
          because:
              'A file at that address never changes, so the board can keep it and stay silent. The 8 MB booklet still blocks the line.',
        ),
        Choice(
          'ask-about-all-three',
          'All three.',
          verdict: Verdict.costs,
          result: 'The booklet stops. Two questions are wasted.',
          because:
              'The rates are new each time, so asking never saves a download. The logo could be kept without asking at all.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'MDN: HTTP conditional requests',
      'https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/Conditional_requests',
    ),
    Source(
      'MDN: HTTP caching (validation, no-cache, cache busting)',
      'https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/Caching',
    ),
    Source(
      'RFC 9110, HTTP: versions, dates and which one wins',
      'https://www.rfc-editor.org/rfc/rfc9110',
    ),
  ],
);
