import '../concepts/architecture.dart';
import '../concepts/releases.dart';
import '../picture.dart';
import '../quest.dart';

const newEngineNobodySees = Quest(
  title: 'Eleven people, wrong pay',
  domain: Domain.releases,
  level: 3,
  concept: shadowTraffic,
  related: [canaryRelease, experimentAssignmentService],
  scene: Scene(
    id: 'new-engine-nobody-sees',
    story:
        'A payroll bureau rewrites its pay calculation. The new code passes all 600 tests. In its first trial, for 1 client in 50, eleven people are paid the wrong amount. The bureau goes back to the old code.',
    facts: [
      'The old rules were never written down.',
      'The bureau keeps the amounts it paid. It deletes the timesheets after each run.',
      'It makes 40,000 payslips a month, and nobody else may be paid wrongly.',
    ],
    question: 'How do you find the mistakes that are left?',
    choices: [
      Choice(
        'smaller-trial',
        'Try the new code again, with 1 client in 500.',
        verdict: Verdict.breaks,
        result: 'Fewer people are paid the wrong amount.',
        because:
            'The trial finds a mistake by making it on somebody\'s payslip. A smaller group also has fewer odd cases, so more mistakes wait for the full release.',
        onlyIf: 'one of those clients needs a rule the new code lacks',
      ),
      Choice(
        'both-on-every-payslip',
        'Run both on every payslip, send the old one, list the differences.',
        verdict: Verdict.fits,
        result: 'The old amount is paid. Each difference is listed.',
        because:
            'Every client\'s real hours go through the new code. It takes over only when the list has stayed empty for a while.',
        picture: Messages(
          'One payslip where the two disagree',
          actors: ['Payroll', 'Old code', 'New code'],
          signals: [
            Signal(0, 1, 'Ana, 46 hours'),
            Signal(0, 2, 'Ana, 46 hours'),
            Signal(1, 0, '€1,840'),
            Signal(2, 0, '€1,790', tone: Tone.bad),
            Signal.note(0, 'Sends €1,840', tone: Tone.good),
            Signal.note(0, 'Lists a €50 gap', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'tests-from-last-year',
        'Turn last year\'s paid amounts into thousands of new tests.',
        verdict: Verdict.breaks,
        result: 'The tests cannot be written.',
        because:
            'The records say Ana got €1,840. A test also needs the hours that led there, and those are gone.',
        picture: Holders('One test for Ana\'s pay', [
          Holder('The test needs', ['Hours worked', 'Amount paid']),
          Holder('The records hold', ['Amount paid: €1,840'], tone: Tone.bad),
        ]),
      ),
      Choice(
        'keep-timesheets-a-year',
        'Keep the timesheets from now on, and test on them in a year.',
        verdict: Verdict.costs,
        result: 'It finds the mistakes, a year from now.',
        because:
            'A year of real hours covers bonuses, leave and people who quit. Until then, every change in pay law has to be written into both versions.',
      ),
    ],
  ),
  takeaway:
      'Before people depend on a rewrite, run it next to the old code on real work, and use only the old answer.',
  limit:
      'It finds only what comes up while both are running. A rule for parental leave stays unproven until somebody takes leave.',
  alternative:
      'If the timesheets had been kept, running last year through both versions would find most differences in a night.',
  why: [
    Explanation(
      'What do you do with a difference?',
      'Find out which side is right. Sometimes the old code has been wrong for years. Then a person has to decide whether to copy that or correct it.',
    ),
    Explanation(
      'When do you switch over?',
      'When the list has stayed empty through the odd dates too. For pay, that means a month end, a bonus month and someone leaving halfway through a month.',
    ),
    Explanation(
      'What does it cost?',
      'Each payslip is worked out twice, so you pay to run both while it lasts. Someone also has to read the list every day.',
    ),
    Explanation(
      'Is there a tool for this?',
      'For Ruby, GitHub published one called Scientist. It runs both versions, returns the old answer and records differences. Its guide lists similar tools for PHP, .NET, Python and other languages.',
    ),
  ],
  twist: Scene(
    id: 'second-email-second-day',
    story:
        'Both versions now run on every payslip. After the first day 300 employees complain. Each got two emails about one payslip, and each lost two days of holiday for one day taken.',
    facts: [
      'The new code also sends the emails and updates the holiday count.',
      'Programmers add steps like these to the pay code every few weeks.',
    ],
    question: 'What do you change about the comparison?',
    choices: [
      Choice(
        'check-before-each-step',
        'Have the new code check a "test" mark before each email or update.',
        verdict: Verdict.breaks,
        result: 'It is quiet, until someone forgets the check.',
        because:
            'Each new step needs its own check, written by someone who knows about the comparison. One miss, and people get everything twice again.',
        onlyIf: 'a new step is added without the check',
      ),
      Choice(
        'copy-and-recorder',
        'Give the new code a data copy and a recording outbox. Block everything else.',
        verdict: Verdict.fits,
        result: 'One email, one day off, and more to compare.',
        because:
            'It has no way to reach anything real, so a step added next week is caught too. You can compare its recorded emails and holiday counts. Refresh the copy often, or old data will cause differences.',
        picture: Messages(
          'One payslip, with the new code shut in',
          actors: ['Old', 'Real data', 'New', 'Copy'],
          signals: [
            Signal(0, 1, 'One day off'),
            Signal.note(0, 'Emails Ana'),
            Signal(2, 3, 'One day off', tone: Tone.good),
            Signal.note(2, 'Records an email', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'calculation-only',
        'Run only the pay calculation of the new code until the switch.',
        verdict: Verdict.costs,
        result: 'Nothing happens twice. The other steps go live untried.',
        because:
            'Steps outside the calculation never run, so none can reach anyone. But the day you switch is the first time the new code sends an email or changes a holiday count.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'forecast-page-waits',
      story:
          'A ski resort runs a new snow forecast beside the old one on each request. Visitors see only the old one. Since this began, the page can take 9 seconds instead of 2, and some requests fail.',
      facts: [
        'The page runs the old forecast, then the new one, then replies.',
        'The new one takes 1 second on a clear day and 7 in a storm. Sometimes it crashes.',
        'The resort most wants to know how it does in a storm.',
      ],
      question: 'How do you go on comparing?',
      choices: [
        Choice(
          'stop-after-two-seconds',
          'Stop the new forecast if it takes longer than 2 seconds.',
          verdict: Verdict.breaks,
          result: 'Clear days are compared. Storms never are.',
          because:
              'In a storm it needs 7 seconds, so it is always cut off. The list of differences looks short because the hard cases are missing.',
        ),
        Choice(
          'one-request-in-ten',
          'Run the new forecast on 1 request in 10.',
          verdict: Verdict.costs,
          result: 'Nine visitors in ten are fast again.',
          because:
              'The tenth still waits up to 9 seconds, or gets an error, for a forecast that is never shown.',
        ),
        Choice(
          'reply-first',
          'Reply with the old forecast, then run the new one elsewhere.',
          verdict: Verdict.fits,
          result: 'The page takes 2 seconds, crash or no crash.',
          because:
              'The visitor has the answer before the new forecast starts. It runs on another server, with the same weather data, and may take as long as it likes.',
        ),
      ],
    ),
    Scene(
      id: 'six-in-ten-differ',
      story:
          'A museum\'s audio guide suggests which painting to see next. For two weeks a new version has run beside the old one, shown to nobody. It picks a different painting six times in ten. The museum asks if it is better.',
      facts: [
        'Better means that more visitors finish the tour.',
        'A poor suggestion costs a visitor a minute or two.',
      ],
      question: 'How do you find out?',
      choices: [
        Choice(
          'two-more-months',
          'Run them side by side for two more months.',
          verdict: Verdict.breaks,
          result: 'You learn more exactly how often they differ.',
          because:
              'Nothing in the numbers says which choice was good. No visitor has walked to a painting the new one picked.',
        ),
        Choice(
          'curators-judge-pairs',
          'Have three curators choose the better painting in 200 cases.',
          verdict: Verdict.breaks,
          result: 'You learn what three curators like.',
          because:
              'They know the paintings well. They cannot tell you who gives up before the last room.',
        ),
        Choice(
          'show-to-some',
          'Show it to one visitor in ten, and compare who finishes.',
          verdict: Verdict.fits,
          result: 'You see whether more of them reach the end.',
          because:
              'Only a visitor who gets the suggestion can act on it. If it is worse, the harm is a minute or two for a tenth of visitors.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'GitHub blog: Scientist, measure twice, cut once',
      'https://github.blog/developer-skills/application-development/scientist/',
    ),
    Source(
      'Scientist: the library and its guide',
      'https://github.com/github/scientist',
    ),
  ],
);
