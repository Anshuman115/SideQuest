import '../concepts/data_handling.dart';
import '../concepts/databases.dart';
import '../concepts/messaging.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const exportThatFillsTheMemory = Quest(
  title: 'Twenty breeders, one crashed server',
  domain: Domain.data,
  level: 1,
  concept: streamingResults,
  related: [memoryPressureEviction, backpressure, cursorPagination],
  scene: Scene(
    id: 'export-that-fills-the-memory',
    story:
        'A kennel club lets breeders download its whole dog register. On show weekends the web server dies several times a day and restarts. Everyone who was downloading has to begin again.',
    facts: [
      'The server reads all 4 million dogs, builds a 1.2 GB file in memory, then sends it.',
      'It has 4 GB of memory.',
      'On show weekends 20 breeders download at once.',
      'Dogs are registered all day, and breeders look for them.',
    ],
    question: 'How should the server make the file?',
    choices: [
      Choice(
        'sixteen-gigabytes',
        'The same way, on a server with 16 GB of memory.',
        verdict: Verdict.breaks,
        result: 'It dies by the fourteenth breeder.',
        because:
            'Thirteen files of 1.2 GB take 15.6 GB. Twenty would take 24 GB.',
        picture: Bars(
          'Memory with every file built whole',
          unit: 'GB',
          bars: [
            Bar.amount('3 breeders', 3.6),
            Bar.amount('13 breeders', 15.6),
            Bar.amount('20 breeders', 24, tone: Tone.bad),
          ],
          limit: Limit('New server', 16),
        ),
      ),
      Choice(
        'compress-first',
        'Build it, compress it to a tenth, and send that.',
        verdict: Verdict.breaks,
        result: 'Shorter downloads. The server still dies.',
        because:
            'The full 1.2 GB is in memory before compressing starts. Four breeders who begin together need 4.8 GB.',
        onlyIf: 'four or more files are being built at once',
      ),
      Choice(
        'thousand-at-a-time',
        'Read 1,000 dogs, send them, forget them, and go on to the end.',
        verdict: Verdict.fits,
        result: 'Twenty downloads fit in a few megabytes.',
        because:
            '1,000 dogs are about 300 KB. Twenty breeders need about 6 MB, however long the register gets.',
        picture: Messages(
          'One download, 1,000 dogs at a time',
          actors: ['Database', 'Server', 'Breeder'],
          signals: [
            Signal(0, 1, 'Dogs 1 to 1,000'),
            Signal(1, 2, 'Dogs 1 to 1,000'),
            Signal.note(1, 'Forgets them', tone: Tone.good),
            Signal(0, 1, 'Dogs 1,001 to 2,000'),
            Signal(1, 2, 'Dogs 1,001 to 2,000'),
            Signal.note(1, 'Forgets them', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'nightly-file',
        'Once a night, onto disk. Everyone downloads that copy.',
        verdict: Verdict.costs,
        result: 'No crash. Today\'s dogs are missing.',
        because:
            'The file is built once, when nobody is waiting, and sent from disk. A dog registered this morning appears tomorrow.',
      ),
    ],
  ),
  takeaway:
      'Send a big file as you read it. Hold one small part in memory, then let it go.',
  limit:
      'A slow phone can keep its download open for an hour, and with it a database connection. Limit how many run at once.',
  alternative:
      'If yesterday\'s data is good enough, build the file once a night. The database is then read once, however many people download it.',
  why: [
    Explanation(
      'Why only on show weekends?',
      'One 1.2 GB file fits in 4 GB of memory, and so do three. On most days that is enough. On a show weekend, twenty breeders ask at once.',
    ),
    Explanation(
      'What if the breeder\'s connection is slow?',
      'The server must read at the breeder\'s pace. If it reads on while the network is stuck, unsent rows pile up in memory and you are back where you began. Many web frameworks do the waiting for you if you use their own streaming.',
    ),
    Explanation(
      'Does the browser still show a progress bar?',
      'It shows the amount so far, without a percentage. The total size is not known when the first dog is sent.',
    ),
  ],
  twist: Scene(
    id: 'register-stops-at-letter-m',
    story:
        'The server now sends as it reads. One Saturday the database restarts halfway through. The code logs the error and ends the download as usual. A breeder gets a tidy file that stops at the letter M.',
    facts: [
      'A full read takes four minutes.',
      'A breeder who sees nothing arrive clicks again, which starts another read.',
    ],
    question: 'What should happen when reading fails halfway?',
    choices: [
      Choice(
        'change-to-500',
        'Change the status to 500, so the browser knows.',
        verdict: Verdict.breaks,
        result: 'The breeder still has half a register.',
        because:
            'The 200 status went out with the first dog, minutes ago. Nothing sent now can change it.',
      ),
      Choice(
        'error-row',
        'Add a last row that says the file is incomplete.',
        verdict: Verdict.breaks,
        result: 'The browser says the download is complete.',
        because:
            'The breeder has to scroll past two million dogs to see it. A program reading the file takes it for one more dog.',
      ),
      Choice(
        'cut-the-connection',
        'Break the connection, without the marker that ends a reply.',
        verdict: Verdict.fits,
        result: 'The browser reports a failed download.',
        because:
            'In HTTP/1.1, a reply sent in parts ends with an empty part. Without it the reply counts as incomplete. Check any proxy in between: one that speaks HTTP/1.0 to your server can hide the cut.',
        picture: Messages(
          'The database restarts halfway',
          actors: ['Database', 'Server', 'Browser'],
          signals: [
            Signal(1, 2, '200 OK'),
            Signal(0, 1, 'Dogs, A to M'),
            Signal(1, 2, 'Dogs, A to M'),
            Signal.note(0, 'Restarts', tone: Tone.bad),
            Signal.note(1, 'Cuts the connection'),
            Signal.note(2, 'No end marker: failed', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'disk-then-send',
        'Write the whole file to disk first, and send it if it is complete.',
        verdict: Verdict.costs,
        result: 'Never a short file, but four silent minutes.',
        because:
            'If reading fails, a real error page is still possible. But breeders see nothing for four minutes, and each one who clicks again adds another read and another 1.2 GB on disk.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'price-list-before-first-line',
      story:
          'A cookbook publisher\'s program writes a price list for bookshops. It takes one row, writes one line, and takes the next. It still ran out of memory last night.',
      facts: [
        'The list has a line for each title in each shop, 30 million in all.',
        'Memory climbed until the program died, before it wrote the first line.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'write-in-batches',
          'Write the lines in batches of 5,000, and clear memory after each.',
          verdict: Verdict.breaks,
          result: 'It dies before the first line again.',
          because:
              'Memory was full before the program had handled a single row. Whatever it does after writing comes too late.',
        ),
        Choice(
          'ask-in-portions',
          'Have the database hold the result, and fetch 5,000 rows at a time.',
          verdict: Verdict.fits,
          result: 'The first line comes early. Memory stays small.',
          because:
              'The database library was collecting all 30 million rows before giving the program one. Many do this unless you ask for a cursor on the server.',
        ),
        Choice(
          'query-per-letter',
          'Run one query for each first letter of the title.',
          verdict: Verdict.costs,
          result: 'It fits, if no letter is too big.',
          because:
              'Each query still arrives whole, only smaller. A price changed between A and Z is new in one part of the list and old in another.',
        ),
      ],
    ),
    Scene(
      id: 'council-total-on-line-one',
      story:
          'A night market sends the city council its sales each season. The program sends rows as it reads them, in 256 MB of memory. This year the council wants the total on line one, before the sales.',
      facts: [
        'The file is 500 MB, and the program may not use more memory.',
        'The council\'s computer rejects a file without the total on line one.',
        'The season is closed, so its sales no longer change.',
      ],
      question: 'How do you make the new file?',
      choices: [
        Choice(
          'hold-every-sale',
          'Read all the sales, add them up, then write total and sales.',
          verdict: Verdict.breaks,
          result: 'The program runs out of memory.',
          because:
              'It has to hold every sale until the total is known. That is about 500 MB, and it has 256 MB.',
        ),
        Choice(
          'ask-total-first',
          'Ask the database for the total, send it, then send the sales.',
          verdict: Verdict.fits,
          result: 'Line one is right, and memory stays flat.',
          because:
              'The database adds up the sales and returns one number. Reading them twice is safe, because a closed season does not change.',
        ),
        Choice(
          'sales-to-disk-first',
          'Write the sales to disk while adding up, then send total and sales.',
          verdict: Verdict.costs,
          result: 'Line one is right. The council waits longer.',
          because:
              'Memory stays flat. But nothing is sent until the last sale is on disk, and the program needs room for the file and has to delete it.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Psycopg: client-side and server-side cursors',
      'https://www.psycopg.org/psycopg3/docs/advanced/cursors.html',
    ),
    Source(
      'RFC 9112: incomplete HTTP messages',
      'https://www.rfc-editor.org/rfc/rfc9112.html#name-handling-incomplete-message',
    ),
  ],
);
