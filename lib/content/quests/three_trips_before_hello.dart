import '../concepts/interview_fundamentals.dart';
import '../concepts/networking.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const threeTripsBeforeHello = Quest(
  title: '820 milliseconds to Amsterdam',
  domain: Domain.networking,
  level: 2,
  concept: tlsHandshake,
  related: [idleTimeouts, latencyVsThroughput, idempotency],
  scene: Scene(
    id: 'three-trips-before-hello',
    story:
        'A call centre in Manila answers the phone for a Dutch airline. Looking up a booking on the server in Amsterdam takes 820 ms, and callers hear the pause. Staff in Amsterdam never notice one.',
    facts: [
      'A round trip between the cities takes 200 ms.',
      'The server spends 20 ms on a lookup.',
      'For each lookup, the program opens an HTTPS connection with TLS 1.2, asks, and closes it.',
    ],
    question: 'How do you get a lookup under 300 ms?',
    choices: [
      Choice(
        'newer-tls-version',
        'Move from TLS 1.2 to TLS 1.3, and change nothing else.',
        verdict: Verdict.breaks,
        result: '620 ms. One round trip is gone.',
        because:
            'TLS 1.3 sets up encryption in one trip instead of two. Opening the connection and asking still take a trip each.',
        picture: Bars(
          'One lookup with TLS 1.3',
          unit: 'ms',
          bars: [
            Bar('Open TCP', 0, 200),
            Bar('Set up TLS 1.3', 200, 400),
            Bar('Ask and answer', 400, 620, tone: Tone.bad),
          ],
          limit: Limit('Target', 300),
        ),
      ),
      Choice(
        'one-connection-per-shift',
        'Open one connection when a shift starts, and send every lookup over it.',
        verdict: Verdict.fits,
        result: '220 ms for each lookup.',
        because:
            'Three of the four trips only opened the connection. A small ping every 30 seconds stops it being closed as quiet, so a lookup is one trip plus 20 ms.',
        picture: Bars(
          'One lookup before and after',
          unit: 'ms',
          bars: [
            Bar('Before: open TCP', 0, 200),
            Bar('Before: set up TLS 1.2', 200, 600),
            Bar('Before: ask and answer', 600, 820),
            Bar('After: ask and answer', 0, 220, tone: Tone.good),
          ],
          limit: Limit('Target', 300),
        ),
      ),
      Choice(
        'faster-booking-server',
        'Move the booking database to a machine that answers twice as fast.',
        verdict: Verdict.breaks,
        result: '810 ms.',
        because:
            'The server was busy for 20 of the 820 ms. The other 800 are four round trips.',
      ),
      Choice(
        'bookings-copy-in-manila',
        'Run a second booking server in Manila, with its own copy of the database.',
        verdict: Verdict.costs,
        result: 'Quick lookups, and a second database to look after.',
        because:
            "Lookups no longer leave the city. In return, every passenger's details sit in a second country, and somebody must keep the two in step.",
      ),
    ],
  ),
  takeaway:
      'Far away, count round trips. A new secure connection over TCP costs two or three before you have asked anything.',
  limit:
      'A kept connection still breaks when the server restarts or the link drops. The next lookup then fails or pays for the setup again.',
  alternative:
      'Someone who asks once and leaves has nothing to reuse. What helps them is a server close by, which makes every trip shorter.',
  why: [
    Explanation(
      'How do you get to 820?',
      'TCP takes one round trip to open. A full TLS 1.2 handshake takes two. The lookup itself is the fourth. Four trips of 200 ms, plus 20 ms of work, is 820.',
    ),
    Explanation(
      'What happens during the TLS trips?',
      'Both sides agree on keys, and the server proves who it is with a certificate. In TLS 1.3 the client sends its half of the key exchange in the first message, which saves a trip.',
    ),
    Explanation(
      'Would HTTP/3 help?',
      'For a new connection, yes. It opens the connection and agrees on keys in the same trip, so a first lookup would take 420 ms. A connection that is already open still wins at 220.',
    ),
  ],
  twist: Scene(
    id: 'refund-in-first-message',
    story:
        'Agents now work from home, and their laptops sleep between calls. Each call needs a new connection. TLS 1.3 lets a returning laptop put a request inside its opening message, which saves 200 ms.',
    facts: [
      'Agents look up bookings and send refunds.',
      'Someone on the network could copy an opening message and send it again.',
      'Six servers accept connections. None knows which openings the others have seen.',
    ],
    question: 'Which requests may go in the opening message?',
    choices: [
      Choice(
        'all-because-encrypted',
        'All of them. They are encrypted, so nobody can read or change one.',
        verdict: Verdict.breaks,
        result: 'One refund is paid twice.',
        because:
            'The copy works without being read or changed. Whichever server gets it takes it for a new refund.',
        onlyIf: 'someone copies a refund and sends it again',
        picture: Messages(
          'Someone on the network repeats the opening',
          actors: ['Laptop', 'Copier', 'Servers'],
          signals: [
            Signal(0, 2, 'Hello, refund €90'),
            Signal.note(1, 'Keeps a copy'),
            Signal.note(2, 'Server 1 pays €90'),
            Signal(1, 2, 'Hello, refund €90'),
            Signal.note(2, 'Server 2 pays €90', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'refuse-repeated-openings',
        'All of them, if each server refuses an opening it has seen before.',
        verdict: Verdict.breaks,
        result: 'A copy sent to another server still pays.',
        because:
            'Each server remembers only its own openings. Checking all six before every answer would take back some of the time you saved.',
        onlyIf: 'the copy reaches a server that has not seen it',
      ),
      Choice(
        'lookups-only',
        'Lookups only. A refund waits until the connection is open.',
        verdict: Verdict.fits,
        result: 'Lookups start 200 ms sooner. A copied refund fails.',
        because:
            'A repeated lookup changes nothing, and its answer is encrypted for the laptop. A refund sent later uses keys made for that one connection, so a copy is useless.',
      ),
      Choice(
        'wait-for-everything',
        'None of them. Every request waits until the connection is open.',
        verdict: Verdict.costs,
        result: 'Safe, with 200 ms more on every call.',
        because:
            'No copied message works. Most calls begin with a lookup, though, and a lookup never needed that protection.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'telescope-preview-pictures',
      story:
          'Each evening a telescope team in Hawaii downloads 3,000 small preview pictures from an archive in Spain. It takes 30 minutes. The link between them is fast and almost empty.',
      facts: [
        'A round trip takes 200 ms. On an open connection, a picture needs one.',
        'For each picture, the script opens a connection with TLS 1.3, asks, and closes it.',
        'The team can give it five minutes.',
      ],
      question: 'How should the script fetch the pictures?',
      choices: [
        Choice(
          'one-kept-connection',
          'Over one connection that stays open, asking for the next when one arrives.',
          verdict: Verdict.breaks,
          result: '10 minutes. Twice what they have.',
          because:
              'The script no longer spends two trips opening each connection. But 3,000 trips of 200 ms, one after another, are still 600 seconds.',
        ),
        Choice(
          'twenty-kept-connections',
          'Over 20 connections that stay open, with 150 pictures on each.',
          verdict: Verdict.fits,
          result: 'About 30 seconds.',
          because:
              'Each connection makes 150 trips of 200 ms, and all 20 work side by side. Opening them adds less than a second.',
        ),
        Choice(
          'twenty-new-at-a-time',
          'Twenty pictures at a time, each over a connection of its own.',
          verdict: Verdict.costs,
          result: 'About 90 seconds, and 3,000 handshakes.',
          because:
              'It meets the five minutes. Two trips in three still go on opening connections, and the archive agrees on new keys 3,000 times a night.',
        ),
        Choice(
          'ten-times-the-bandwidth',
          'Over a link that carries ten times as much.',
          verdict: Verdict.breaks,
          result: 'Still 30 minutes.',
          because:
              'The pictures are small and the link is almost empty. The time goes on waiting for replies.',
        ),
      ],
    ),
    Scene(
      id: 'lighthouse-battery-reports',
      story:
          'A sensor on a lighthouse wakes every hour and sends one wave height by satellite. The harbour uses it to decide if ships may enter. The battery dies after five months, and changing it takes a boat trip.',
      facts: [
        'The radio must stay on for the whole exchange, 2.4 seconds with TLS 1.2.',
        'A round trip takes 600 ms.',
        'The link forgets a connection after five quiet minutes.',
        'Every reading carries its time, and the server ignores a second copy.',
      ],
      question: 'How do you shorten the time the radio is on?',
      choices: [
        Choice(
          'keep-link-awake',
          'Keep one connection open with a tiny message every four minutes.',
          verdict: Verdict.breaks,
          result: 'The radio wakes 15 times an hour.',
          because:
              'Each message needs a round trip. Fifteen of them are 9 seconds of radio an hour, up from 2.4.',
        ),
        Choice(
          'reading-in-opening-message',
          'Move to TLS 1.3, and put the reading in its opening message.',
          verdict: Verdict.fits,
          result: '1.2 seconds. Half the radio time.',
          because:
              'With a key saved from the last report, one trip opens TCP and the next carries the hello, the reading and the reply. The server ignores any copy.',
        ),
        Choice(
          'reading-after-handshake',
          'Move to TLS 1.3, and send the reading once the handshake is done.',
          verdict: Verdict.costs,
          result: '1.8 seconds. A quarter saved.',
          because:
              'It needs three trips where four were needed before. The extra trip guards against copies, which do no harm here.',
        ),
        Choice(
          'no-encryption-for-waves',
          'Send the reading without encryption, since wave heights are public.',
          verdict: Verdict.breaks,
          result: '1.2 seconds, and the harbour trusts a false reading.',
          because:
              'The numbers are no secret, but ships are let in because of them. Without TLS, nobody can tell that a reading was changed on the way.',
          onlyIf: 'someone on the way changes a reading',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'RFC 8446: TLS 1.3, handshake and early data',
      'https://www.rfc-editor.org/rfc/rfc8446.html',
    ),
    Source(
      'RFC 9112: keeping connections open',
      'https://www.rfc-editor.org/rfc/rfc9112.html',
    ),
    Source(
      'RFC 8470: which requests may use early data',
      'https://www.rfc-editor.org/rfc/rfc8470.html',
    ),
  ],
);
