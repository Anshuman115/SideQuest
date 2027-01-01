import '../concepts/architecture.dart';
import '../concepts/interview_fundamentals.dart';
import '../concepts/real_time.dart';
import '../picture.dart';
import '../quest.dart';

const everyoneHearsAboutEveryone = Quest(
  title: 'Opening night in the market square',
  domain: Domain.realTime,
  level: 2,
  concept: interestManagement,
  related: [gameStateAuthority, backOfEnvelopeEstimation],
  scene: Scene(
    id: 'everyone-hears-about-everyone',
    story:
        'An online farming game opens a market town, where players walk about and trade. With 20 testers it ran smoothly. On opening night 200 people come. Everyone stutters, and some walk through walls.',
    facts: [
      "Ten times a second, the server sends every player everyone else's position, 100 bytes each.",
      "The server's link carries 100 Mbit/s.",
      "The town is large. A player's screen usually shows about 20 others.",
    ],
    question: 'How do you get the town moving again?',
    choices: [
      Choice(
        'one-big-message',
        'Pack the 199 positions for each player into one message.',
        verdict: Verdict.breaks,
        result: 'Fewer messages, and still 318 Mbit/s.',
        because:
            'Every player still gets 199 positions, ten times a second. That is three times what the link can carry, however you wrap it.',
        picture: Bars(
          'Position data leaving the server each second',
          unit: 'Mbit',
          bars: [
            Bar.amount('One by one', 318, tone: Tone.bad),
            Bar.amount('Packed together', 318, tone: Tone.bad),
          ],
          limit: Limit('The link carries', 100),
        ),
      ),
      Choice(
        'twice-a-second',
        'Send positions twice a second instead of ten times.',
        verdict: Verdict.costs,
        result: 'It fits, at 64 Mbit/s. People hop.',
        because:
            'The server sends a fifth as much, so it fits. But everyone now moves in half-second steps, even the person you are trading with.',
      ),
      Choice(
        'second-town',
        'Open a second town on another server, with 100 players in each.',
        verdict: Verdict.costs,
        result: '79 Mbit/s each. Friends lose each other.',
        because:
            'Half the players need a quarter of the messages, so each town runs. But a buyer in one cannot meet a seller in the other, and you run two servers.',
      ),
      Choice(
        'only-those-nearby',
        'Send each player only the people close to them.',
        verdict: Verdict.fits,
        result: '32 Mbit/s. Everyone walks again.',
        because:
            'Each player now gets 20 positions instead of 199. Nobody misses the rest, because they were never on the screen.',
        picture: Bars(
          'Position data leaving the server each second',
          unit: 'Mbit',
          bars: [
            Bar.amount('20 testers', 3),
            Bar.amount('200 players, all to all', 318, tone: Tone.bad),
            Bar.amount('200 players, 20 nearby', 32, tone: Tone.good),
          ],
          limit: Limit('The link carries', 100),
        ),
      ),
    ],
  ),
  takeaway:
      'When everyone hears about everyone, ten times the players means about 100 times the data. Send each one only what concerns them.',
  limit:
      "It helps while people are spread out. When all 200 crowd round one stall, everyone is on everyone's screen, and you are back at 318 Mbit/s.",
  alternative:
      'With 20 players the whole town needs 3 Mbit/s. Send everything, and save yourself the work of deciding who sees whom.',
  why: [
    Explanation(
      'Where does 318 come from?',
      '200 players each hear about 199 others. That is 39,800 positions, ten times a second, at 100 bytes: 39.8 million bytes, or 318 million bits, every second. For 20 testers the same sum gives 3 million.',
    ),
    Explanation(
      'How does the server know who is near?',
      'It can divide the town into squares, and look only in your square and the eight around it. For 200 people it can also compare everyone with everyone. That is 19,900 pairs, which is little work for a computer.',
    ),
    Explanation(
      'What happens at the edge of the screen?',
      'Start sending people a little before they reach it, and stop a little after they leave. With one sharp line, somebody who walks along it flickers in and out.',
    ),
    Explanation(
      'Does it do more than save bandwidth?',
      "It also keeps secrets. What never reaches a player's machine cannot be read there. Unity's documentation suggests the same feature for hiding things a player should not know about.",
    ),
  ],
  twist: Scene(
    id: 'two-hundred-at-the-fountain',
    story:
        "The town holds a feast. All 200 players gather at one fountain and dance, and all of them fit on each other's screens. The stutter is back.",
    facts: [
      'The link still carries 100 Mbit/s, and a position is still 100 bytes.',
      'People watch the dancers next to them. The rest are a crowd behind.',
    ],
    question: 'What should each player be sent during the feast?',
    choices: [
      Choice(
        'nearest-twenty-only',
        'The 20 nearest dancers, ten times a second.',
        verdict: Verdict.costs,
        result: '32 Mbit/s, and the crowd is gone.',
        because:
            'It runs smoothly. But each player sees 20 people at a fountain where 200 are dancing. The crowd behind them has vanished.',
      ),
      Choice(
        'everyone-twice',
        'All 199 other dancers, but only twice a second.',
        verdict: Verdict.costs,
        result: '64 Mbit/s. The dancer beside you jerks.',
        because:
            'It fits with room to spare, and the crowd is there. But people watch those next to them, and they now move in half-second steps.',
      ),
      Choice(
        'only-if-moved',
        'Only the dancers who have moved since the last time.',
        verdict: Verdict.breaks,
        result: 'They are dancing. Everyone has moved.',
        because:
            'Skipping people who stand still helps on a quiet afternoon. Tonight it skips nobody, and the total stays at 318.',
      ),
      Choice(
        'near-often-far-seldom',
        'The 20 nearest ten times a second, and the other 179 twice.',
        verdict: Verdict.fits,
        result: '89 Mbit/s, with the whole crowd dancing.',
        because:
            'That is 200 near positions and 358 far ones a second for each player. The far dancers move less smoothly, where few people look.',
        picture: Bars(
          'Position data leaving the server each second',
          unit: 'Mbit',
          bars: [
            Bar.amount('Everyone, ten times', 318, tone: Tone.bad),
            Bar.amount('Nearest 20 only', 32),
            Bar.amount('Near ten times, far twice', 89, tone: Tone.good),
          ],
          limit: Limit('The link carries', 100),
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'sixty-pointers-one-hospital',
      story:
          "Sixty engineers work on one online drawing of a hospital. Everyone's mouse pointer moves live on everyone's screen. By ten o'clock the laptops run hot, and the drawing lags behind the mouse.",
      facts: [
        'Each laptop receives 1,180 pointer moves a second, and about 12 new lines.',
        'At any time about four others are working in the same part of the drawing.',
        'Each laptop keeps the whole drawing, and prints from its own copy.',
      ],
      question: 'What should each laptop receive?',
      choices: [
        Choice(
          'all-from-this-part',
          'Pointers and lines, but only from the part it is showing.',
          verdict: Verdict.breaks,
          result: 'The printed plan has walls missing.',
          because:
              'Lines drawn in other parts never reached this laptop. A pointer move that you miss is gone a moment later anyway. A wall is not.',
        ),
        Choice(
          'pointers-here-lines-all',
          'Pointers from the part it is showing, and every new line.',
          verdict: Verdict.fits,
          result: '80 pointer moves a second, and every wall.',
          because:
              'Almost all the traffic was pointers, 20 moves a second from each of 59 people. The 12 lines were never the problem, and they have to arrive.',
        ),
        Choice(
          'pointers-twice-a-second',
          'Everything, with each pointer sent only twice a second.',
          verdict: Verdict.costs,
          result: '118 moves a second, in jerks.',
          because:
              'The laptops cool down. But when someone on the call circles a door and says "this one", the pointer hops, and nobody knows which door.',
        ),
      ],
    ),
    Scene(
      id: 'race-day-eats-the-data-plan',
      story:
          'A junior bike race shows its riders live on a map in an app. Parents follow their children. By evening a phone has used over half a gigabyte, and some parents have no data left.',
      facts: [
        "About 100 riders are out at any time. Each rider's tracker sends 200 bytes every second.",
        'Racing lasts eight hours.',
        'Most people follow one rider. Many of them watch from home.',
      ],
      question: 'What should a phone receive?',
      choices: [
        Choice(
          'riders-near-the-phone',
          'The riders within 500 metres of the phone.',
          verdict: Verdict.breaks,
          result: 'At home, the map is empty.',
          because:
              'A mother 200 kilometres away has no riders near her. How close a rider is says nothing about who cares about him.',
        ),
        Choice(
          'riders-the-owner-picked',
          'The riders its owner has chosen to follow.',
          verdict: Verdict.fits,
          result: 'About 6 megabytes for one rider, all day.',
          because:
              'The phone tells the server which riders it wants, and that can include the rivals. All 100 riders come to 576 megabytes. Six come to 35.',
        ),
        Choice(
          'all-riders-less-often',
          'All the riders, once every 20 seconds.',
          verdict: Verdict.costs,
          result: '29 megabytes. Riders leap along the road.',
          because:
              'It fits most data plans. But at 36 kilometres an hour a rider covers 200 metres in 20 seconds, so a close finish happens between two updates.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Unreal Engine: actor relevancy',
      'https://dev.epicgames.com/documentation/en-us/unreal-engine/actor-relevancy-in-unreal-engine',
    ),
    Source(
      'Unity Netcode for Entities: relevancy',
      'https://docs.unity3d.com/Packages/com.unity.netcode@1.5/manual/optimizations.html',
    ),
  ],
);
