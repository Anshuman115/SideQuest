import '../concepts/architecture.dart';
import '../concepts/networking.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Your screen', 'Server'];
const _threePresses = [
  Signal(0, 1, 'Press 1: step right'),
  Signal(0, 1, 'Press 2: step right'),
  Signal(0, 1, 'Press 3: step right'),
  Signal.note(0, 'Shows her at 3 m'),
  Signal(1, 0, 'At 1 m, counted up to press 1'),
];

const multiplayerStateReconciliation = Quest(
  title: 'Why she jumps backwards',
  domain: Domain.realTime,
  level: 3,
  concept: clientSidePrediction,
  related: [gameStateAuthority, tailLatency, tcpVsUdp],
  scene: Scene(
    id: 'multiplayer-state-reconciliation',
    story:
        'In your online football game, your player moves as soon as you press a key. On a slow connection she keeps snapping backwards, then forward again, while you tap the right arrow, step after step.',
    facts: [
      'The server has the final say on where everyone is.',
      'A key press takes 200 ms to reach the server and be answered.',
      'Key presses are numbered. Each server update names the last one it counted.',
    ],
    question: 'What should your screen do when an update arrives?',
    choices: [
      Choice(
        'take-server-position',
        'Move her to the position in the update, because the server is right.',
        verdict: Verdict.breaks,
        result: 'She snaps back, again and again.',
        because:
            'The update is right about the past. It was worked out before presses 2 and 3 arrived, so your screen throws away steps the server is about to count.',
        picture: Messages(
          'The update is older than the screen',
          actors: _actors,
          signals: [
            ..._threePresses,
            Signal.note(0, 'Jumps back to 1 m', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'replay-unseen-presses',
        'Start from that position, then replay your newer presses.',
        verdict: Verdict.fits,
        result: 'She stays at 3 m. No snap.',
        because:
            'The update says 1 m after press 1. Your screen adds presses 2 and 3 again and gets 3 m. If the server disagrees about the past, the sum changes and she is corrected.',
        picture: Messages(
          'Old position plus newer presses',
          actors: _actors,
          signals: [
            ..._threePresses,
            Signal.note(0, '1 m + press 2 + press 3'),
            Signal.note(0, 'Still at 3 m', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'glide-to-server',
        'Slide her gently towards that position, so there is no sudden jump.',
        verdict: Verdict.costs,
        result: 'No snap, but she drags behind your keys.',
        because:
            'She is still being pulled towards where she was 200 ms ago. While she runs, that is always behind her, so the run feels heavy and slow.',
      ),
      Choice(
        'ignore-server',
        'Ignore updates about your own player, and trust what the screen shows.',
        verdict: Verdict.breaks,
        result: 'Your screen and the match disagree.',
        because:
            'The snapping stops. But when the server says a defender blocked her, she runs on only on your screen, and shoots a ball she does not have.',
        onlyIf: 'the server ever stops her, such as in a tackle',
        picture: Holders('After a tackle your screen never accepted', [
          Holder('Your screen', ['She has the ball', 'Heading for goal']),
          Holder('Server', [
            'She was tackled',
            'Defender has the ball',
          ], tone: Tone.bad),
        ]),
      ),
    ],
  ),
  takeaway:
      'A server update shows the past. Start from it, then reapply the inputs it has not counted yet.',
  limit:
      'Your screen must move her by the same rules as the server. When something it could not know happens, such as a tackle, she still visibly jumps.',
  alternative:
      'In a turn-based card game, wait for the server. A 200 ms pause after playing a card is easy to accept, and nothing ever has to move back.',
  why: [
    Explanation(
      'Why not let your own computer decide where she is?',
      'Then a changed copy of the game can put her anywhere. The server takes key presses, not positions, and works out the result itself.',
    ),
    Explanation(
      'Why move before the server answers?',
      'Waiting would put 200 ms between every key and every step. Most of the time the server agrees with what the screen already did.',
    ),
    Explanation(
      'What does your screen have to keep?',
      'Every press the server has not counted yet. When an update names press 1, the screen can forget press 1 and keep 2 and 3.',
    ),
  ],
  twist: Scene(
    id: 'goal-that-was-saved',
    story:
        'Your shots also play at once. On your screen the ball crosses the line, the crowd roars and the score becomes 1-0. A moment later it is 0-0. The keeper had saved it.',
    facts: [
      'Your screen learns where the keeper moved later than the server does.',
      'Players want the kick to feel instant.',
    ],
    question: 'What should happen the moment you press shoot?',
    choices: [
      Choice(
        'wait-for-everything',
        'Show nothing until the server has decided the whole shot.',
        verdict: Verdict.costs,
        result: 'No false goals. Every kick feels late.',
        because:
            'Her leg does not move for at least 200 ms after the key. Players lose the one thing they asked for, an instant kick.',
      ),
      Choice(
        'kick-now-score-later',
        'Kick at once, but score and celebrate only when the server says.',
        verdict: Verdict.fits,
        result: 'Instant kick. The roar is never taken back.',
        because:
            'A kick is very likely to happen as shown. A goal depends on the keeper, and a celebration cannot be quietly undone. Show the first early and wait for the second.',
      ),
      Choice(
        'screen-calls-goals',
        'Let the shooter\'s screen decide whether it was a goal.',
        verdict: Verdict.breaks,
        result: 'Goals the keeper had already stopped.',
        because:
            'The keeper sees a save and the shooter sees a goal. It also lets a changed copy of the game score whenever it likes.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'scanner-count-flicker',
      story:
          'A warehouse scanner adds to a shelf count the moment you scan a box. On weak Wi-Fi the number climbs to 5, drops to 3, then climbs back to 5.',
      facts: [
        'Other workers add and remove boxes on the same shelf.',
        'Each server reply gives the count and your last scan it included.',
      ],
      question: 'What count should the scanner show after a reply?',
      choices: [
        Choice(
          'server-count',
          'The count in the reply, exactly as it arrives.',
          verdict: Verdict.breaks,
          result: 'The number keeps dropping back.',
          because:
              'The reply was worked out before your latest scans reached the server, so they vanish until a later reply.',
        ),
        Choice(
          'bigger-of-the-two',
          'Whichever is larger, the reply or what the screen shows.',
          verdict: Verdict.breaks,
          result: 'Removed boxes stay on screen.',
          because:
              'When a colleague takes boxes away, the true count is lower, and this rule refuses to show it.',
          onlyIf: 'someone removes boxes from the shelf',
        ),
        Choice(
          'reply-plus-unsent',
          'The reply, plus your scans that it has not included yet.',
          verdict: Verdict.fits,
          result: 'No false dips, and colleagues\' changes appear.',
          because:
              'The reply carries everyone else\'s work. Adding your newer scans on top stops it from erasing what you just did.',
        ),
      ],
    ),
    Scene(
      id: 'dimmer-slider-bounce',
      story:
          'You drag a lamp\'s brightness slider from 20 to 80 in the app. The handle keeps jumping back to 35 and 50 while your finger is still moving.',
      facts: [
        'The app numbers each change. Each message from the lamp names the last one it applied.',
        'The lamp also sends a message when someone turns its wall dial.',
      ],
      question: 'Which messages from the lamp should move the handle?',
      choices: [
        Choice(
          'every-reply',
          'All of them, since the lamp knows its real brightness.',
          verdict: Verdict.breaks,
          result: 'The handle fights your finger.',
          because:
              'Each message describes a value you have already dragged past.',
        ),
        Choice(
          'no-replies',
          'None of them, so the handle stays where you put it.',
          verdict: Verdict.breaks,
          result: 'The app shows 80. The lamp is off.',
          because:
              'The app ignores news from the wall dial, so the screen and the room disagree.',
          onlyIf: 'someone turns the wall dial to off',
        ),
        Choice(
          'only-after-your-latest',
          'Only those that name your latest change.',
          verdict: Verdict.fits,
          result: 'A smooth drag, and the dial still shows.',
          because:
              'Older messages are about values you have replaced. Once the lamp has your latest one, anything it reports is news.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Gabriel Gambetta: client-side prediction and server reconciliation',
      'https://www.gabrielgambetta.com/client-side-prediction-server-reconciliation.html',
    ),
  ],
);
