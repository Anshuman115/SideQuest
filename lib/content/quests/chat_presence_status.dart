import '../concepts/distributed_systems.dart';
import '../concepts/networking.dart';
import '../concepts/observability.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Phone', 'Server', 'Nurse'];

const chatPresenceStatus = Quest(
  title: 'Green dot, no signal',
  domain: Domain.realTime,
  level: 1,
  concept: websocketProtocol,
  related: [healthChecks, distributedLock],
  scene: Scene(
    id: 'chat-presence-status',
    story:
        'Dr. Meera is reading the hospital chat as she walks into a lift, and her phone loses signal. Twenty minutes later the chat still shows a green dot by her name. A nurse is still waiting for her to answer.',
    facts: [
      'While it is on screen, the app keeps one connection to the server open.',
      'A phone with no signal cannot send anything, not even a goodbye.',
      'The dot should turn grey within a minute of the signal dropping.',
    ],
    question: 'How should the server decide she has gone?',
    choices: [
      Choice(
        'grey-on-close',
        'Turn the dot grey as soon as the server sees her connection close.',
        verdict: Verdict.breaks,
        result: 'Still green after a minute.',
        because:
            'No goodbye arrived, and the connection raises no error within a minute. To the server, a dead connection and a quiet one look the same.',
        picture: Messages(
          'The signal drops and no goodbye gets out',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Connect'),
            Signal(1, 2, 'Meera is online'),
            Signal.note(0, 'Enters the lift'),
            Signal.lost(0, 1, 'Goodbye'),
            Signal.note(1, 'Connection looks open', tone: Tone.bad),
            Signal.note(2, 'Still waiting', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'ping-and-expire',
        'The app pings every 20 seconds. After 45 silent seconds, turn it grey.',
        verdict: Verdict.fits,
        result: 'Grey within 45 seconds.',
        because:
            'The server no longer waits for bad news. It expects good news, and notices when that stops. One lost ping is forgiven, because the next arrives before the 45 seconds end.',
        picture: Messages(
          'The pings stop and the server notices',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Ping'),
            Signal.note(0, 'Enters the lift'),
            Signal.lost(0, 1, 'Ping at 20 s'),
            Signal.lost(0, 1, 'Ping at 40 s'),
            Signal.note(1, '45 s of silence', tone: Tone.good),
            Signal(1, 2, 'Meera is offline', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'grey-after-no-messages',
        'Turn the dot grey when she has sent no message for five minutes.',
        verdict: Verdict.breaks,
        result: 'Still green after a minute.',
        because:
            'The dot now measures typing, not reach. It can stay green five minutes after the signal drops, and a doctor who is only reading turns grey.',
        onlyIf: 'she sent a message just before the lift',
        picture: Bars(
          'If she sent a message just before the lift',
          unit: 's',
          bars: [Bar('Dot stays green', 0, 300, tone: Tone.bad)],
          limit: Limit('Should be grey by', 60),
        ),
      ),
    ],
  ),
  takeaway:
      'A lost device sends no goodbye. Treat "online" as something that expires unless the device keeps renewing it.',
  limit:
      'Grey only means no ping lately. Phones can pause apps in the background, so a doctor with good signal may still look offline.',
  alternative:
      'If nobody needs a live answer, show "last active 20 minutes ago" from her last request. That needs no pings at all.',
  why: [
    Explanation(
      'Why does the server not notice by itself?',
      'A network connection mostly finds out it is broken when it sends something and gets no reply. With nothing to send, it can look open for a very long time.',
    ),
    Explanation(
      'Is there a ready-made ping?',
      'WebSocket, a common way to keep this connection open, has ping and pong messages built in. Libraries often run the timer for you. Socket.IO by default has the server ping every 25 seconds and wait 20 for the reply.',
    ),
    Explanation(
      'Why not ping every second?',
      'You would notice sooner, but every phone would wake its radio every second and the server would handle twenty times more pings. If you cut the timeout to match, short signal drops would make the dot flicker.',
    ),
  ],
  twist: Scene(
    id: 'presence-server-dies',
    story:
        'Meera\'s phone battery dies. At that moment the server holding her connection loses power too, and her timer goes with it. The shared database still says "online", and her dot stays green all evening.',
    facts: [
      'Other servers keep running. Every 10 seconds they read the database and update open screens.',
      'The dead server may not come back.',
      'The dot should still turn grey within a minute.',
    ],
    question: 'How do you make sure the dot still turns grey?',
    choices: [
      Choice(
        'offline-on-shutdown',
        'Each server marks its users offline in the database while shutting down.',
        verdict: Verdict.breaks,
        result: 'Meera stays green.',
        because:
            'A server that loses power runs no shutdown code. This covers planned restarts and nothing else.',
      ),
      Choice(
        'entry-that-expires',
        'The database entry expires on its own after 45 seconds without a ping.',
        verdict: Verdict.fits,
        result: 'Grey within a minute.',
        because:
            'Nobody has to clean up. The renewals stop, whether the phone or the server failed, and the entry runs out. A running server sees that on its next check. A phone that reconnects elsewhere renews the entry there.',
        picture: Holders('45 seconds after the server dies', [
          Holder('Dead server', ['Its timers are gone'], tone: Tone.bad),
          Holder('Database', [
            'Meera: entry expired',
            'Shown as offline',
          ], tone: Tone.good),
        ]),
      ),
      Choice(
        'clear-on-restart',
        'When a server starts again, it clears the "online" entries it wrote before.',
        verdict: Verdict.breaks,
        result: 'Green for as long as it is down.',
        because:
            'The cleanup waits for the one machine that failed. If it is never replaced under the same name, those dots stay green for good.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'kitchen-tablet-offline',
      story:
          'A restaurant\'s Wi-Fi dies during lunch. The food app keeps taking orders for it, and the kitchen tablet never gets them. Customers wait an hour.',
      facts: [
        'A healthy kitchen may not touch the tablet for half an hour.',
        'Orders should stop within two minutes of losing the tablet.',
      ],
      question: 'How does the app know when to stop taking orders?',
      choices: [
        Choice(
          'close-on-logout',
          'Every 30 seconds, check whether staff have closed the app or logged out.',
          verdict: Verdict.breaks,
          result: 'Orders keep arriving.',
          because:
              'Nobody logged out. The Wi-Fi died, and a tablet with no network cannot report anything.',
        ),
        Choice(
          'tablet-check-in',
          'The tablet checks in every 30 seconds. Stop after 90 silent seconds.',
          verdict: Verdict.fits,
          result: 'Orders stop within 90 seconds.',
          because:
              'The check-ins stop with the Wi-Fi. A quiet but healthy kitchen keeps checking in, because the tablet does it without anyone touching it.',
        ),
        Choice(
          'close-on-ignored-orders',
          'Stop when no order has been accepted for thirty minutes.',
          verdict: Verdict.breaks,
          result: 'Still taking orders after two minutes.',
          because:
              'It can take thirty minutes to react. In a quiet half hour it also shuts a kitchen that is fine.',
          onlyIf: 'an order was accepted just before the Wi-Fi died',
        ),
      ],
    ),
    Scene(
      id: 'encoding-job-stuck',
      story:
          'A machine takes a video to convert and marks it "in progress". The machine loses power. Three days later the video is still "in progress" and no other machine will touch it.',
      facts: [
        'Converting takes anywhere from one minute to three hours.',
        'A stuck video should be picked up within a few minutes.',
        'Converting the same video twice wastes hours of paid machine time.',
      ],
      question: 'When may another machine take the video?',
      choices: [
        Choice(
          'fixed-ten-minutes',
          'Ten minutes after it was taken, if it is not finished.',
          verdict: Verdict.breaks,
          result: 'Long videos get converted twice.',
          because:
              'A healthy machine on a three-hour video loses it after ten minutes. The clock says nothing about whether that machine is alive.',
          onlyIf: 'a video takes more than ten minutes',
        ),
        Choice(
          'renewed-claim',
          'Each machine renews its claim every 30 seconds. Take it after 90 silent seconds.',
          verdict: Verdict.fits,
          result: 'Picked up within minutes.',
          because:
              'A working machine keeps renewing for three hours if it needs to. A dead one stops at once, and its claim runs out.',
        ),
        Choice(
          'mark-failed-on-error',
          'When a check every 30 seconds finds that the machine reported a failure.',
          verdict: Verdict.breaks,
          result: 'The video stays stuck.',
          because:
              'A machine without power reports nothing. This handles bad video files, not dead machines.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'RFC 6455: WebSocket ping and pong',
      'https://www.rfc-editor.org/rfc/rfc6455.html#section-5.5.2',
    ),
    Source(
      'Socket.IO: how it works',
      'https://socket.io/docs/v4/how-it-works/',
    ),
  ],
);
