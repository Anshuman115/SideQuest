import '../concepts/databases.dart';
import '../concepts/releases.dart';
import '../picture.dart';
import '../quest.dart';

const greenOnTheThirdRun = Quest(
  title: 'Press Run again',
  domain: Domain.releases,
  level: 1,
  concept: flakyTests,
  related: [optimisticConcurrencyControl],
  scene: Scene(
    id: 'green-on-the-third-run',
    story:
        'A toy maker\'s web shop has one annoying test. Two buyers pay for the last toy at the same moment, and one of them must be refused. It fails about one run in five. People press Run again until it is green, then merge.',
    facts: [
      'The test runs the shop\'s own stock code on fresh data. It uses no clock and no network.',
      'In March two customers paid for the same last wooden train.',
    ],
    question: 'What do you do with this test?',
    choices: [
      Choice(
        'one-green-of-three',
        'Let the build run it up to three times, and accept one green.',
        verdict: Verdict.breaks,
        result: 'Nearly every build is green, with the fault inside.',
        because:
            'At one failure in five, three in a row happen about once in 125 builds. The test found something, and this rule discards it for you.',
        picture: Bars(
          'Out of 1,000 builds that can sell a toy twice',
          unit: 'builds',
          bars: [
            Bar.amount('Accepted', 992, tone: Tone.bad),
            Bar.amount('Stopped', 8, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'one-second-apart',
        'Start the second buyer one second after the first.',
        verdict: Verdict.breaks,
        result: 'The test is green every time. The shop is unchanged.',
        because:
            'With a second between them, the first sale is saved before the second buyer looks. Real customers do not wait their turn.',
      ),
      Choice(
        'five-hundred-runs',
        'Run it 500 times with every step logged, and compare the failures.',
        verdict: Verdict.fits,
        result: 'The failures all show the same order of steps.',
        because:
            'Each time, both buyers read "1 left" before either sale is saved. That is a fault in the shop, and now you know where.',
        picture: Messages(
          'What the log of a failing run shows',
          actors: ['Buyer A', 'Stock', 'Buyer B'],
          signals: [
            Signal(0, 1, 'How many left?'),
            Signal(1, 0, '1'),
            Signal(2, 1, 'How many left?'),
            Signal(1, 2, '1'),
            Signal(0, 1, 'Sold'),
            Signal(2, 1, 'Sold again', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'out-of-the-way',
        'Take it out of the merge check, and open a ticket to repair it.',
        verdict: Verdict.breaks,
        result: 'Merging is easy. The shop still sells one toy twice.',
        because:
            'The ticket asks someone to repair the test, and the test is right. Until they find that out, no build checks the last toy.',
      ),
    ],
  ),
  takeaway:
      'When a test passes and fails on the same code, find out what differed between the runs before you blame the test.',
  limit:
      'Running it 500 times works because it fails often. For one failure in 50,000, pause one buyer inside the code to force the order you suspect.',
  alternative:
      'If you know the fault is in the test, and other tests cover the same code, setting it aside for a few days is fair, with a name and a date on it.',
  why: [
    Explanation(
      'What pointed to the shop and away from the test?',
      'The test has its own data, and no clock or network. That leaves the order of the two buyers\' steps, and the stock code allows more than one.',
    ),
    Explanation(
      'How is the stock code fixed?',
      'Subtract the toy in a single database write that works only while the count is above zero. The second buyer\'s write then changes nothing, and the shop refuses the sale.',
    ),
    Explanation(
      'How common are tests like this?',
      'In 2016 Google wrote that about 1.5% of all its test runs gave an unreliable result. When a test went from green to red after a merge, an unreliable test was involved about 84% of the time.',
    ),
  ],
  twist: Scene(
    id: 'twelve-tests-cry-wolf',
    story:
        'The shop no longer sells a toy twice. Now twelve other tests fail at random, each about one run in 50. A fifth of all builds go red for nothing, and people have started to merge anyway.',
    facts: [
      'You have read all twelve. They fail when the old test tool loses its browser. The pages are fine.',
      'They cover paying and delivery.',
      'Moving one test to a newer tool takes a day, and one person is free.',
    ],
    question: 'What do you do until all twelve have moved?',
    choices: [
      Choice(
        'rerun-every-test',
        'Let the build run any failing test up to three times.',
        verdict: Verdict.costs,
        result: 'Few false alarms. The toy fault would have passed too.',
        because:
            'The rule covers every test you have, and tests you have not written yet. A new one that fails now and then for a good reason can go green on its second run.',
      ),
      Choice(
        'rerun-only-twelve',
        'Let the build run only these twelve up to three times.',
        verdict: Verdict.fits,
        result: 'A false alarm about once in 10,000 builds.',
        because:
            'You know why these fail, and it is harmless. A payment page that is always broken still fails all three runs. One that breaks now and then can slip past until its test has moved.',
      ),
      Choice(
        'twelve-set-aside',
        'Take these twelve out of the merge check until they have moved.',
        verdict: Verdict.costs,
        result: 'No false alarms. Paying goes unchecked for 12 days.',
        because:
            'Someone can break the payment page on Monday, and the build stays green. The tests that would have noticed are not running.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'red-after-seven',
      story:
          'A pottery studio in Montréal takes bookings online. One test books a session "for tomorrow" and checks the date. On winter evenings it turns red at 19:00 and stays red until midnight. The team has learnt to merge before dinner.',
      facts: [
        'All servers use UTC, which is five hours ahead of Montréal in winter.',
        'Some people who book late turn up on the wrong day.',
      ],
      question: 'What do you do about the test?',
      choices: [
        Choice(
          'one-day-either-way',
          'Let it accept a date that is one day out.',
          verdict: Verdict.breaks,
          result: 'It is green all evening, with the wrong date.',
          because:
              'The date it now accepts is the one that sends people out on the wrong day.',
        ),
        Choice(
          'test-server-in-montreal',
          'Set the clock of the test server to Montréal time.',
          verdict: Verdict.breaks,
          result: 'It is green all evening. Customers see no change.',
          because:
              'The live servers still use UTC. The test no longer runs under the conditions that customers meet.',
        ),
        Choice(
          'test-sets-the-time',
          'Let the test choose the time, and try noon and 20:00.',
          verdict: Verdict.fits,
          result: 'The 20:00 case is red, even at breakfast.',
          because:
              'At 20:00 in Montréal it is already tomorrow in UTC, so the booking lands a day late. Now it can be seen, and fixed, at any hour.',
        ),
      ],
    ),
    Scene(
      id: 'thirteen-tomatoes',
      story:
          'A seed exchange has 400 tests. One of them counts the tomato varieties on offer and expects 12. Run alone, it always passes. In the full run it finds 13 about half the time.',
      facts: [
        'The full run starts the tests in a new random order each time.',
        'All tests share one database. The program hosts many seed clubs, each with its own list.',
        'Next month tests will run side by side, to save time.',
        'Setting up a fresh database takes 10 seconds.',
      ],
      question: 'How do you make this test dependable?',
      choices: [
        Choice(
          'order-that-passes',
          'Run the tests in one fixed order, with this one first.',
          verdict: Verdict.breaks,
          result: 'It passes until next month.',
          because:
              'Side by side there is no first. Another test can add its tomato while this one is counting.',
          onlyIf: 'the two tests overlap once they run side by side',
        ),
        Choice(
          'database-per-test',
          'Set up a fresh database before each of the 400 tests.',
          verdict: Verdict.costs,
          result: 'It always finds 12. Setup takes over an hour.',
          because:
              '400 times 10 seconds is 67 minutes of setup. Running side by side shortens the wait, but the machines still do the work.',
        ),
        Choice(
          'club-per-test',
          'Let each test create a seed club of its own to work in.',
          verdict: Verdict.fits,
          result: 'It always finds 12, in any order.',
          because:
              'Another test was adding a tomato to the same club and leaving it there. In its own club, the test meets only its own 12.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Google Testing Blog: flaky tests at Google',
      'https://testing.googleblog.com/2016/05/flaky-tests-at-google-and-how-we.html',
    ),
    Source(
      'Martin Fowler: non-determinism in tests',
      'https://martinfowler.com/articles/nonDeterminism.html',
    ),
  ],
);
