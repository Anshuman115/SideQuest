import '../concepts/observability.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const chaosEngineeringSpof = Quest(
  title: 'The server nobody drew',
  domain: Domain.reliability,
  level: 2,
  concept: chaosEngineering,
  related: [gracefulDegradation, healthChecks],
  scene: Scene(
    id: 'chaos-engineering-spof',
    story:
        'Your ticket shop runs three copies of checkout in three buildings. Last month all three failed together, because each needed one small server that nobody had drawn. A big concert goes on sale in three weeks.',
    facts: [
      'Traffic can be moved off any copy within seconds.',
      'Tuesday mornings sell very few tickets.',
    ],
    question: 'How do you find the next hidden thing like that?',
    choices: [
      Choice(
        'review-diagram',
        'Go through the diagram with every team and add a spare wherever there is only one.',
        verdict: Verdict.breaks,
        result: 'You only protect what people remember.',
        because:
            'Last month\'s server was on no diagram. A meeting can list only what somebody already knows about.',
        onlyIf: 'the next one is also unknown to everyone in the room',
      ),
      Choice(
        'switch-off-copy',
        'Switch off one whole copy and check that tickets still sell.',
        verdict: Verdict.breaks,
        result: 'The test passes. The shared thing was never touched.',
        because:
            'This shows the copies can cover for each other. Whatever all three depend on stayed up the whole time.',
        picture: Holders('One copy is off, the hidden thing is not', [
          Holder('Copy 1', ['Switched off']),
          Holder('Copy 2', ['Reaches the hidden server', 'Selling']),
          Holder('Copy 3', ['Reaches the hidden server', 'Selling']),
        ]),
      ),
      Choice(
        'cut-one-copy',
        'On a Tuesday, block what one copy connects to, one connection at a time.',
        verdict: Verdict.fits,
        result: 'What the copy needs while you watch shows up.',
        because:
            'If that copy stops selling, you have found something it cannot live without, and its twins likely need it too. They keep selling while you unblock it.',
        picture: Holders('If checkout secretly needs a fraud check', [
          Holder('Copy 1', [
            'Fraud check blocked',
            'Cannot sell',
          ], tone: Tone.bad),
          Holder('Copy 2', ['Fraud check reached', 'Selling'], tone: Tone.good),
          Holder('Copy 3', ['Fraud check reached', 'Selling'], tone: Tone.good),
        ]),
      ),
      Choice(
        'cut-all-copies',
        'On a Tuesday, block each connection for all three copies, one at a time.',
        verdict: Verdict.costs,
        result: 'You find it by stopping every sale.',
        because:
            'It answers the same question, but the moment something matters, no customer can buy. One copy would have told you.',
      ),
    ],
  ),
  takeaway:
      'To find what you secretly depend on, take it away on purpose, in a small place where you can undo it.',
  limit:
      'It only finds what is used while you watch. Restart the copy during the block as well, or things needed only at startup stay hidden.',
  alternative:
      'If no copy can be spared, or a block cannot be undone quickly, run the same test in a full practice environment first, and accept that it may differ from the real one.',
  why: [
    Explanation(
      'How do you know what to block?',
      'Record every address a copy connects to for a few days, from the network itself and not from the diagram. Then work down the list.',
    ),
    Explanation(
      'What do you watch during the test?',
      'Something customers feel, such as tickets sold and errors shown on that copy. Agree beforehand what result makes you stop.',
    ),
    Explanation(
      'Why not do this only in the practice environment?',
      'Practice setups often have different settings, addresses and helpers. The connection that hurts may exist only in the real one. Start there if you can, then check the real one.',
    ),
  ],
  twist: Scene(
    id: 'saved-exchange-rates',
    story:
        'The test finds that checkout fails without an exchange rate service. You change it to use the last saved rates when that service cannot be reached.',
    facts: [
      'Saved rates from today are fine for selling tickets.',
      'Checkout changes many times a week.',
      'One copy can be tested without customers noticing much.',
    ],
    question: 'How do you know the saved rates will save you?',
    choices: [
      Choice(
        'review-the-change',
        'Have two engineers read the new code carefully.',
        verdict: Verdict.breaks,
        result: 'A problem outside the code stays unseen.',
        because:
            'Reading cannot show that the saved file exists on each server, or that the call gives up quickly enough to use it.',
        onlyIf: 'something around the code is wrong',
      ),
      Choice(
        'block-once',
        'Block the service once, see tickets sell, and close the task.',
        verdict: Verdict.breaks,
        result: 'It works today. A later change can undo it.',
        because:
            'Nothing checks the fallback again. The next time it is needed may be months of changes later.',
        onlyIf: 'a later change breaks the fallback',
      ),
      Choice(
        'block-every-week',
        'Block the service for one copy now, then again after every release.',
        verdict: Verdict.fits,
        result: 'A broken fallback shows up as soon as it ships.',
        because:
            'The test exercises the real code, files and settings, and keeps doing so as they change.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'untried-standby',
      story:
          'A game\'s score database has a standby that should take over if the main one dies. It was set up a year ago and has never had to.',
      facts: [
        'A working takeover takes about a minute.',
        'Very few people play at 5 on a weekday morning.',
        'A failed takeover can be undone by restarting the main database.',
      ],
      question: 'How do you find out whether the takeover works?',
      choices: [
        Choice(
          'check-standby-green',
          'Check that the standby is running and receiving data.',
          verdict: Verdict.breaks,
          result: 'It looks healthy and proves too little.',
          because:
              'Receiving data does not show that it gets promoted, or that the game servers find it afterwards.',
        ),
        Choice(
          'stop-main-on-purpose',
          'Stop the main database at a quiet hour, with the team watching.',
          verdict: Verdict.fits,
          result: 'Any broken step shows while few are playing.',
          because:
              'The whole chain runs for real. If it fails, the people who can fix it are already there.',
        ),
        Choice(
          'wait-for-failure',
          'Wait for a real failure and fix whatever goes wrong then.',
          verdict: Verdict.costs,
          result: 'No planned disruption, but the first test is unplanned.',
          because:
              'The failure picks the hour. It may be the busiest evening, with nobody ready.',
        ),
      ],
    ),
    Scene(
      id: 'slow-suggestions',
      story:
          'A grocery app hides product suggestions when that service is off, and this was tested. Yesterday the service answered very slowly, and the whole home page froze.',
      facts: [
        'Suggestions are not needed to shop.',
        'Test traffic can be limited to 1 shopper in 100.',
      ],
      question: 'What test would have caught this?',
      choices: [
        Choice(
          'switch-off-at-peak',
          'Switch the suggestion service off again, for 1 shopper in 100, at the busiest hour.',
          verdict: Verdict.breaks,
          result: 'Suggestions hide as before. No freeze appears.',
          because:
              'Your earlier test showed that the off case is handled. Waiting on a slow reply is a different failure.',
        ),
        Choice(
          'load-test-home',
          'Send ten times the usual visitors to the home page.',
          verdict: Verdict.breaks,
          result: 'It tests crowds, not a slow neighbour.',
          because:
              'With suggestions answering quickly, the page never has to cope with waiting for them.',
          onlyIf: 'the suggestion service keeps up with the load',
        ),
        Choice(
          'add-delay',
          'Delay the suggestion service\'s replies by several seconds for 1 shopper in 100.',
          verdict: Verdict.fits,
          result: 'The frozen page appears, for very few people.',
          because:
              'It recreates the slow reply itself and keeps the harm small enough to study and stop.',
        ),
      ],
    ),
  ],
  sources: [
    Source('Principles of Chaos Engineering', 'https://principlesofchaos.org/'),
  ],
);
