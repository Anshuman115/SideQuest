import '../concepts/interview_fundamentals.dart';
import '../concepts/networking.dart';
import '../picture.dart';
import '../quest.dart';

const oneLostPacketStopsFortyFiles = Quest(
  title: 'Forty tiles freeze together',
  domain: Domain.networking,
  level: 3,
  concept: headOfLineBlocking,
  related: [tcpVsUdp, websocketProtocol, latencyVsThroughput],
  scene: Scene(
    id: 'one-lost-packet-stops-forty-files',
    story:
        'A surveyor opens an aerial photo on her phone at a building site. The page draws it from 40 tiles. All of them stop at once, sit still for a moment, then several pop in together. In the office this never happens.',
    facts: [
      'The page loads all 40 tiles at the same time, over one HTTP/2 connection.',
      'The link at the site loses about 1 packet in 100. A repeat takes 300 ms.',
      'A tile is drawn once all of it is there.',
    ],
    question: 'How do you stop the whole photo from freezing?',
    choices: [
      Choice(
        'middle-tiles-first',
        'Stay on HTTP/2, and ask for the tiles in the middle first.',
        verdict: Verdict.breaks,
        result: 'The middle starts sooner, then everything freezes.',
        because:
            'The order is better, but all tiles still share one TCP connection. A missing packet holds up everything sent after it.',
        picture: Holders('A packet with part of tile 3 is lost, on HTTP/2', [
          Holder('Tile 3', [
            'One packet missing',
            'Waits 300 ms for the repeat',
          ]),
          Holder('Sent after the loss', [
            'Already on the phone',
            'TCP holds it back for 300 ms',
          ], tone: Tone.bad),
        ]),
      ),
      Choice(
        'halve-the-tiles',
        'Stay on HTTP/2, and compress every tile to half its size.',
        verdict: Verdict.breaks,
        result: 'About half the freezes. Each still stops all tiles.',
        because:
            'Half the packets means about half the losses. She also gets less detail.',
      ),
      Choice(
        'six-old-connections',
        'Go back to HTTP/1.1, where the browser opens six connections.',
        verdict: Verdict.costs,
        result: 'One loss stalls one connection. The other five carry on.',
        because:
            'Each connection carries one tile at a time, so six load while 34 queue behind them. The phone also has to open all six.',
      ),
      Choice(
        'http-three',
        'Move to HTTP/3, and keep loading all 40 tiles at the same time.',
        verdict: Verdict.fits,
        result: 'One tile waits. The others keep appearing.',
        because:
            'HTTP/3 runs over QUIC instead of TCP, and QUIC keeps a separate order for each tile. A lost packet holds up only the tiles that had data in it.',
        picture: Holders('A packet with part of tile 3 is lost, on HTTP/3', [
          Holder('Tile 3', [
            'One packet missing',
            'Waits 300 ms for the repeat',
          ]),
          Holder('The other 39 tiles', [
            'Each has its own order',
            'Drawn as they complete',
          ], tone: Tone.good),
        ]),
      ),
    ],
  ),
  takeaway:
      'In one ordered line, a single delay stops everyone behind it. Give work that is independent its own line.',
  limit:
      'One packet can carry parts of three tiles, and losing it holds up all three. HTTP/3 also needs UDP, which some networks block.',
  alternative:
      'If your server cannot speak HTTP/3 yet, six HTTP/1.1 connections are a fair second choice on this link. Each loss then stalls one of them.',
  why: [
    Explanation(
      'Why hold back data that is already on the phone?',
      'HTTP/2 mixes pieces of all 40 tiles into one stream of bytes. TCP promises to deliver those bytes in order and knows nothing about tiles. When some are missing, it keeps everything after them until the repeat comes.',
    ),
    Explanation(
      'Does HTTP/2 not know which tile is which?',
      'It does, but it sits on top of TCP, and TCP is the one that waits. It sees a row of bytes with a gap in it. The HTTP/2 standard itself says that this delay remains.',
    ),
    Explanation(
      'What if a network blocks UDP?',
      'QUIC runs over UDP, so HTTP/3 cannot connect there. The standard tells clients to try HTTP over TCP in that case. The page still loads there, but the freezes are back.',
    ),
  ],
  twist: Scene(
    id: 'one-huge-aerial-photo',
    story:
        'The tiles now appear one by one. But on each visit the surveyor also downloads the photo of the whole site as a single file, over the same link and HTTP/3. She waits 15 minutes, often in the rain.',
    facts: [
      'The file is 900 MB. The link carries 1 MB a second and is full all that time.',
      'She checks one corner per visit, about a tenth of the photo, down to the last crack.',
      'Half of her visits are added during the day.',
    ],
    question: 'How does she get what she needs sooner?',
    choices: [
      Choice(
        'forty-streams',
        'Split the file into 40 parts, each on its own HTTP/3 stream.',
        verdict: Verdict.breaks,
        result: 'Still 15 minutes.',
        because:
            'Separate streams help when something waits behind a gap. Here the link is the limit, and 40 streams share the same 1 MB a second.',
        picture: Bars(
          'Time to download at 1 MB a second',
          unit: 'minutes',
          bars: [
            Bar.amount('One stream, 900 MB', 15),
            Bar.amount('40 streams, 900 MB', 15, tone: Tone.bad),
            Bar.amount('Her corner, 90 MB', 1.5, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'download-before-leaving',
        'Have her download the file on the office network before she drives out.',
        verdict: Verdict.costs,
        result: 'No wait, on half of her visits.',
        because:
            'The office link is quick, and nothing has to be built. For the visits added later, she still stands there for 15 minutes.',
      ),
      Choice(
        'mark-the-corner',
        'Let her mark an area on the photo, and send only that.',
        verdict: Verdict.fits,
        result: '90 MB in a minute and a half.',
        because:
            'A full link gets no faster, so the way out is to send less. Her corner arrives with every crack in it.',
      ),
      Choice(
        'third-of-the-detail',
        'Send the whole site with a third of the detail.',
        verdict: Verdict.breaks,
        result: 'Five minutes, and the cracks are gone.',
        because:
            'It sends less, but takes it away from the part she needs. She has to download the full photo after all.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'safety-tap-behind-video',
      story:
          'A lift technician uploads a video from the shaft, then taps "I am safe". The control room gets the tap 38 seconds later. By then it has sent someone to look for her.',
      facts: [
        'The app sends everything over one WebSocket.',
        'The video is one 40 MB message. The link carries 1 MB a second and loses nothing.',
        'A tap must arrive within two seconds.',
        'The office wants to see the fault while she is still beside it.',
      ],
      question: 'How do you get the tap through in time?',
      choices: [
        Choice(
          'websocket-over-quic',
          'Carry the same WebSocket over HTTP/3 instead of TCP.',
          verdict: Verdict.breaks,
          result: 'Still 38 seconds.',
          because:
              'HTTP/3 keeps separate streams apart, and a WebSocket is one stream. The tap stays behind the video.',
        ),
        Choice(
          'video-to-a-quarter',
          'Shrink the video to a quarter of its size before sending.',
          verdict: Verdict.breaks,
          result: 'A tap can still wait up to 10 seconds.',
          because:
              '10 MB at 1 MB a second takes 10 seconds. The line is shorter, and the tap still has to join the end of it.',
        ),
        Choice(
          'tap-between-pieces',
          'Send the video as many 100 KB messages, and let taps go between them.',
          verdict: Verdict.fits,
          result: 'The tap waits a few tenths of a second.',
          because:
              'One piece takes 0.1 seconds. Send only a few before the server confirms them, because anything already queued goes first. A second connection for videos would work too.',
        ),
        Choice(
          'videos-after-the-shift',
          'Keep videos on the phone, and send them when her shift ends.',
          verdict: Verdict.costs,
          result: 'Taps go at once. Videos arrive in the evening.',
          because:
              'Nothing large is on the line while she works. But when the office sees the fault, she has gone home.',
        ),
      ],
    ),
    Scene(
      id: 'five-answers-in-asking-order',
      story:
          'When a guest calls a hotel, the receptionist looks at an empty screen for six seconds. Her desktop program asks the server five questions. Four of the answers are ready after 50 ms.',
      facts: [
        'All five go out one after another, without waiting, on one HTTP/1.1 connection.',
        'The first asks for the history of the guest, which takes six seconds to work out.',
        'On busy days, any of the five can take seconds.',
        'The hotel network loses almost no packets. Its firewall blocks UDP.',
      ],
      question: 'How do the four quick answers get to the screen?',
      choices: [
        Choice(
          'http-three-and-firewall',
          'Move to HTTP/3, and have the firewall opened for UDP.',
          verdict: Verdict.costs,
          result: 'Four quick answers, once the firewall is changed.',
          because:
              'HTTP/3 lets answers overtake each other. So does HTTP/2, which gets through this firewall today. What HTTP/3 adds here only helps when packets are lost.',
        ),
        Choice(
          'faster-history',
          'Work on the history query until it takes three seconds.',
          verdict: Verdict.breaks,
          result: 'An empty screen for three seconds.',
          because:
              'The other four answers still wait for it. They were ready in 50 ms.',
        ),
        Choice(
          'history-asked-last',
          'Ask the four quick questions first, and the history last.',
          verdict: Verdict.breaks,
          result: 'On busy days, quick answers are stuck again.',
          because:
              'The history no longer blocks anyone. Whichever other question is slow that day still holds up those behind it.',
          onlyIf: 'one of the first four is slow too',
        ),
        Choice(
          'http-two-in-hotel',
          'Move the connection from HTTP/1.1 to HTTP/2.',
          verdict: Verdict.fits,
          result: 'Four answers at once, the history six seconds later.',
          because:
              'HTTP/1.1 must answer in the order it was asked. HTTP/2 labels each answer and sends whichever is ready. With hardly any losses, sharing one TCP connection does no harm.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'RFC 9114: why HTTP/3 left TCP',
      'https://www.rfc-editor.org/rfc/rfc9114.html',
    ),
    Source(
      'RFC 9000: a lost packet blocks only its own streams',
      'https://www.rfc-editor.org/rfc/rfc9000.html#section-13',
    ),
    Source(
      'RFC 9113: what HTTP/2 does not fix',
      'https://www.rfc-editor.org/rfc/rfc9113.html',
    ),
  ],
);
