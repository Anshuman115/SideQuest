import '../concepts/architecture.dart';
import '../picture.dart';
import '../quest.dart';

const playerWhoIsAlwaysFirst = Quest(
  title: '90 milliseconds, forty times',
  domain: Domain.realTime,
  level: 1,
  concept: gameStateAuthority,
  related: [clientSidePrediction],
  scene: Scene(
    id: 'player-who-is-always-first',
    story:
        "Pubs play a quiz against each other on players' phones. On Thursday one table was fastest on all 40 questions. The log gives every one of their answers 90 milliseconds, sooner than anyone can read the question.",
    facts: [
      'The app marks each answer, times it, and sends the server a line such as "right, 2,140 ms".',
      'There are 400 pubs with ten tables each. Players use their own phones.',
      'The fastest right answer wins the question.',
    ],
    question: 'What stops a table claiming times like that?',
    choices: [
      Choice(
        'refuse-impossible-times',
        'The server refuses any time under half a second.',
        verdict: Verdict.breaks,
        result: 'The next claim is 510 milliseconds.',
        because:
            'The table still makes up its own time. It only has to pick one that is slow enough to pass and faster than everybody else.',
        onlyIf: 'the table works out where the line is',
      ),
      Choice(
        'sign-in-the-app',
        'The app signs each line with a secret key built into it.',
        verdict: Verdict.breaks,
        result: 'The false times arrive, correctly signed.',
        because:
            "The key sits inside the app, on the table's own phone. Whoever changed the app to say 90 milliseconds can have it sign that too.",
        picture: Messages(
          'The changed app signs its own claim',
          actors: ['Their phone', 'Server'],
          signals: [
            Signal(1, 0, 'Question 12'),
            Signal.note(0, 'Changed app writes "90 ms"', tone: Tone.bad),
            Signal(0, 1, 'Right, 90 ms, signed'),
            Signal.note(1, 'Signature matches'),
            Signal.note(1, 'They win the question', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'send-the-choice',
        'The phone sends the chosen option. The server marks and times it.',
        verdict: Verdict.fits,
        result: 'A made-up time has nowhere to go.',
        because:
            'The clock starts when the server sends the question and stops when the choice arrives. The phone can still write "90 ms" next to it. Nobody reads that.',
        picture: Messages(
          'The changed app still claims 90 ms',
          actors: ['Their phone', 'Server'],
          signals: [
            Signal(1, 0, 'Question 12, four options'),
            Signal.note(1, 'Starts the clock'),
            Signal(0, 1, 'Option B, 90 ms'),
            Signal.note(1, 'Ignores the 90 ms', tone: Tone.good),
            Signal.note(1, 'B is right, after 2.4 s', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'lend-tablets',
        'Each pub lends out locked tablets that only run the quiz.',
        verdict: Verdict.costs,
        result: 'No false times, and 4,000 tablets to buy.',
        because:
            'The app now runs on machines the players cannot change. Someone has to buy them, charge them, and get them back at closing time.',
      ),
    ],
  ),
  takeaway:
      "Let players' devices say what the player wants to do. Decide what happened on a machine the player cannot change.",
  limit:
      'The server cannot tell a quick person from a program that reads the question for them. And a pub with a slow network loses a little time on every answer.',
  alternative:
      'When the screen cannot wait for a reply, as when you steer a runner in a race, let the phone act first and the server correct it.',
  why: [
    Explanation(
      'Could the app hide its key better?',
      "Better, yes. For good, no. The app has to use the key, and the app runs on the cheat's own phone. Every phone carries the same copy, so one person who digs it out can share it with everyone.",
    ),
    Explanation(
      'What does the server check when a choice arrives?',
      'That question 12 is still open, that option B exists, and that this table has not answered already. In a card game it would check that you hold the card and that it is your turn.',
    ),
    Explanation(
      'Does waiting for the server make the app feel slow?',
      'The phone can light up the tapped button at once, because a tap is only a request. It waits for the server before it shows points.',
    ),
  ],
  twist: Scene(
    id: 'forty-out-of-forty-again',
    story:
        'The server now marks and times every answer. The same table gets all 40 right again, this time after a believable three seconds each. Two of the questions were so hard that nobody else got them.',
    facts: [
      'Phones receive the question, four options and the right one together, so they can flash green at once.',
      'A question stays open for 20 seconds.',
      'Anyone can join as a new team by typing a name.',
    ],
    question: 'When should a phone be sent the right option?',
    choices: [
      Choice(
        'hidden-with-question',
        'With the question, but scrambled. The app unscrambles it after the choice.',
        verdict: Verdict.breaks,
        result: 'Another 40 out of 40.',
        because:
            'The app needs no help from the server to unscramble it, and this table has changed its app. It can do that before the choice as easily as after.',
      ),
      Choice(
        'after-own-choice',
        "Straight after that phone's own choice has reached the server.",
        verdict: Verdict.breaks,
        result: 'The spare phone goes first.',
        because:
            'It taps anything, is told the right option, and shows it to the main phone. The table loses a second and is still right every time.',
        onlyIf: 'the table signs in a spare phone',
        picture: Messages(
          'If the table brings a spare phone',
          actors: ['Spare phone', 'Server', 'Main phone'],
          signals: [
            Signal(0, 1, 'Option A'),
            Signal(1, 0, 'Wrong, it was C', tone: Tone.bad),
            Signal(0, 2, '"It is C"', tone: Tone.bad),
            Signal(2, 1, 'Option C'),
            Signal(1, 2, 'Right'),
          ],
        ),
      ),
      Choice(
        'after-time-is-up',
        'When the 20 seconds are over, to all phones together.',
        verdict: Verdict.fits,
        result: 'No phone knows while answers still count.',
        because:
            'There is nothing on the phone to dig out, and no spare phone to ask. The green flash comes later, up to 20 seconds after the tap.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'nobody-saw-him-past-flag-eight',
      story:
          "An orienteering club runs a race past 20 flags in a forest. A phone app reports each flag a runner reaches. Saturday's winner took 31 minutes. Second place took 52. Nobody saw the winner after flag 8.",
      facts: [
        'A phone can be made to report a position it is not at.',
        "The club owns 20 battery boxes. Nothing else can write to a runner's card.",
        'Six volunteers come to every race. Finding 20 takes weeks of asking.',
      ],
      question: 'How should the club decide who reached a flag?',
      choices: [
        Choice(
          'raw-positions',
          'Phones send only positions, and the server works out the flags.',
          verdict: Verdict.breaks,
          result: 'A false route gets him every flag.',
          because:
              'The server now works out the flags, but the positions still come from his phone. It has nothing else to check them against.',
          onlyIf: 'he feeds the app a whole false route',
        ),
        Choice(
          'box-at-the-flag',
          "A box at each flag writes its number and time on the runner's card.",
          verdict: Verdict.fits,
          result: 'No mark from flag 9, no win.',
          because:
              'The mark is made by the club, in the forest. To get it, somebody had to carry the card there.',
        ),
        Choice(
          'volunteer-at-the-flag',
          'A volunteer at each flag writes down every runner who passes.',
          verdict: Verdict.costs,
          result: 'It works, with 14 more volunteers.',
          because:
              'A person who stands at flag 9 is hard to fool. The club has to find 20 of them for every race, and each sits in the woods all morning.',
        ),
        Choice(
          'too-fast-is-out',
          'Disqualify anyone who is far ahead of second place.',
          verdict: Verdict.breaks,
          result: 'Next time he claims 50 minutes.',
          because:
              'That looks normal and still wins. The rule also throws out the first honest runner who has a brilliant day.',
          onlyIf: 'he claims a time close to the others',
        ),
      ],
    ),
    Scene(
      id: 'cards-on-a-plane',
      story:
          'A fantasy card game runs every ranked match on its server, which checks each move. Now it adds matches against the computer, run the same way. Players on flights write in: those matches never start.',
      facts: [
        'Beating the computer unlocks a card design that only you can see.',
        'It has no effect on ranked matches.',
        'People want to play it on flights and in tunnels.',
      ],
      question: 'Who should run a match against the computer?',
      choices: [
        Choice(
          'server-runs-solo',
          'The server, as in ranked matches, so that no win can be faked.',
          verdict: Verdict.breaks,
          result: 'No signal, no match.',
          because:
              'Every move has to travel to the server and back. These players have no signal.',
        ),
        Choice(
          'phone-runs-solo',
          'The phone, with its wins kept apart from ranked matches.',
          verdict: Verdict.fits,
          result: 'The match starts at 10,000 metres.',
          because:
              'Someone who changes the app can give himself a card design. Nobody else loses a match or even sees it.',
        ),
        Choice(
          'replay-after-landing',
          'The phone, and the server replays every move after landing.',
          verdict: Verdict.costs,
          result: 'It works, to guard a design only you see.',
          because:
              'The server can refuse a match whose moves break the rules. The team now has to store and replay every solo match, for a prize that affects nobody else.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Gabriel Gambetta: client-server game architecture',
      'https://www.gabrielgambetta.com/client-server-game-architecture.html',
    ),
    Source(
      'Glenn Fiedler: what every programmer needs to know about game networking',
      'https://gafferongames.com/post/what_every_programmer_needs_to_know_about_game_networking/',
    ),
  ],
);
