import '../concepts/architecture.dart';
import '../concepts/releases.dart';
import '../picture.dart';
import '../quest.dart';

const oneLineEverywhereAtOnce = Quest(
  title: 'Every tour stops at 10:04',
  domain: Domain.releases,
  level: 2,
  concept: configurationRollout,
  related: [canaryRelease, featureFlags],
  scene: Scene(
    id: 'one-line-everywhere-at-once',
    story:
        'An audio guide company streams tours to museums from 20 servers. At 10:02 Marek changes one number: each server may keep 6 GB of audio in memory, up from 2. At 10:04 every tour in every museum stops.',
    facts: [
      'A changed setting reaches all 20 servers within a second.',
      'The number was allowed, and it worked on the test server.',
      'With real visitors, it fills a server\'s memory in two minutes.',
      'A code release takes an hour, server by server, and halts if one fails. Settings change several times a day.',
    ],
    question: 'What keeps the next bad number from stopping every tour?',
    choices: [
      Choice(
        'second-person',
        'A second person approves each change before it is sent.',
        verdict: Verdict.breaks,
        result: 'Two people agree, and every tour stops.',
        because:
            'The number looked reasonable to Marek and to the test server. The second person sees the same number and the same green test.',
        onlyIf: 'the second person does not see the problem either',
      ),
      Choice(
        'one-click-back',
        'Keep the last value, and add a button that restores it everywhere.',
        verdict: Verdict.breaks,
        result: 'Every tour stops, then returns some minutes later.',
        because:
            'The button is worth having. But all 20 servers are down before anyone has a reason to press it.',
        picture: Bars(
          'If someone presses the button at minute six',
          unit: 'min',
          bars: [
            Bar('Memory fills', 0, 2),
            Bar('Every tour silent', 2, 6, tone: Tone.bad),
            Bar('Servers restart', 6, 8, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'inside-a-release',
        'Move settings into the code, so that they go out with a release.',
        verdict: Verdict.costs,
        result: 'Settings get the same care. Each one takes an hour.',
        because:
            'At three minutes a server, the first one fails before the second is touched. But every small change staff now make in seconds waits an hour too.',
      ),
      Choice(
        'two-servers-first',
        'Send it to two servers, watch for ten minutes, then the rest.',
        verdict: Verdict.fits,
        result: 'Two servers fail. Eighteen never get the number.',
        because:
            'Both run out of memory at minute two, and the change goes no further. One listener in ten is cut off until those two are back.',
        picture: Messages(
          'The same number, sent to two servers first',
          actors: ['Settings', '2 servers', '18 servers'],
          signals: [
            Signal(0, 1, 'New number'),
            Signal.note(1, 'Memory full, minute 2', tone: Tone.bad),
            Signal(0, 1, 'Old number again'),
            Signal.note(2, 'Never changed', tone: Tone.good),
            Signal.note(2, 'Still playing tours', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'A setting can stop every server, just as code can. Send it to a few servers and wait before the rest.',
  limit:
      'Two servers cannot show a fault that needs twenty. A setting that adds a little work to a shared database may pass on two and sink it on all.',
  alternative:
      'With only one or two servers there is no small group to go first. Put the effort into a fast way back.',
  why: [
    Explanation(
      'Why did the test server miss it?',
      'It had one listener. Memory fills when many museums ask for different tours, and the test server never had many.',
    ),
    Explanation(
      'How long should you wait?',
      'Longer than the fault needs to show. This one took two minutes. A slow leak may take a day, so watch a memory setting longer than a change of colour.',
    ),
    Explanation(
      'Would a rule on allowed values help?',
      'It catches big typing mistakes, such as 600 GB instead of 6. It cannot know that 6 GB is too much once the museums open.',
    ),
    Explanation(
      'Is this common enough to plan for?',
      'Google\'s book on running services says that, outside emergencies, both code and settings must go out in stages. It also describes a setting pushed everywhere on a Friday that sent nearly all its public services into a crash loop.',
    ),
  ],
  twist: Scene(
    id: 'off-switch-in-the-queue',
    story:
        'Settings now go out in stages, 40 minutes from first server to last. On Saturday the live translation feature uses up every server\'s CPU, and tours stutter in all museums. One setting turns the feature off.',
    facts: [
      'Once a month, staff turn each feature off and on everywhere, as a drill.',
      'Last quarter, 9 of the 14 changes marked urgent had never been tried.',
    ],
    question: 'How should that setting travel?',
    choices: [
      Choice(
        'same-stages',
        'Through the stages, like any other setting.',
        verdict: Verdict.costs,
        result: 'The last museums stutter for 40 more minutes.',
        because:
            'It is the safest way to send something unknown. This switch was used last month on the same servers, and nothing went wrong.',
      ),
      Choice(
        'anything-urgent',
        'Straight to every server. Any change marked urgent may skip the stages.',
        verdict: Verdict.breaks,
        result: 'This fault ends. An untried number causes the next.',
        because:
            'The word urgent does not tell you whether a change was ever tried. In a bad hour, a number like Marek\'s gets marked too.',
        onlyIf: 'someone marks an untried change as urgent',
      ),
      Choice(
        'short-list-of-switches',
        'Straight to every server. Only off switches may skip the stages.',
        verdict: Verdict.fits,
        result: 'Tours recover in seconds. Other settings still wait.',
        because:
            'The drill has already shown what this switch does on all 20 servers. A new number has no such history, so it keeps going through the stages.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'designers-paid-ten-times',
      story:
          'A toy maker pays its designers a share of each sale. Lena enters a new share, tries it on 2 of 20 servers for a day, and sees no errors. It goes to all 20. At month end every designer is paid about ten times too much.',
      facts: [
        'The setting is read once a month, when payments are worked out.',
        'By contract, all designers get the new share from this month.',
      ],
      question: 'How should the next change of share be tried?',
      choices: [
        Choice(
          'two-servers-two-weeks',
          'On the same two servers, but for two weeks.',
          verdict: Verdict.breaks,
          result: 'Two quiet weeks, then the same payments.',
          because:
              'Nothing reads the setting before the payments run. Two weeks without errors shows only that nobody used it.',
          onlyIf: 'the two weeks end before the payments run',
        ),
        Choice(
          'five-designers-first',
          'On five designers this month, and on everyone next month.',
          verdict: Verdict.costs,
          result: 'At most five big mistakes. Everyone else waits a month.',
          because:
              'The contract gives everyone the new share from this month. All the others are paid the old one, and must be corrected afterwards.',
        ),
        Choice(
          'last-month-again',
          'By working out last month again with it, and comparing totals.',
          verdict: Verdict.fits,
          result: 'The mistake shows up before anyone is paid.',
          because:
              'A designer who earned €400 last month would now get about €4,000. No money has moved yet.',
        ),
      ],
    ),
    Scene(
      id: 'gauges-lose-their-address',
      story:
          'A river authority has 300 water gauges, each with its own mobile link. It sends them all a new address to report to. The address has a typing mistake. All 300 go quiet.',
      facts: [
        'A gauge gets new settings only from the address it reports to.',
        'Setting one right by hand takes a boat and half a day.',
        'You can update the program in each gauge over the same link.',
      ],
      question: 'How should the next address be sent?',
      choices: [
        Choice(
          'three-gauges-first',
          'To three gauges first, and to the others once those report.',
          verdict: Verdict.costs,
          result: 'Three quiet gauges, and three trips by boat.',
          because:
              'The other 297 are safe. But each mistake still costs a day and a half on the water.',
        ),
        Choice(
          'open-it-in-the-office',
          'To all, after a program in the office has reached the address.',
          verdict: Verdict.breaks,
          result: 'Typing mistakes are caught. All 300 can still go quiet.',
          because:
              'The office and the river use different networks. An address can answer one and be blocked on the other.',
          onlyIf: 'the mobile network cannot reach the address',
        ),
        Choice(
          'back-to-the-old-one',
          'To all, but a gauge keeps the old address until the new one answers.',
          verdict: Verdict.fits,
          result: 'Reports keep coming, even when the address is wrong.',
          because:
              'A gauge that cannot reach the new address still has one that works, so you can send it the right one. The gauges need a new program for this. Try that on three of them first.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Google SRE book: progressive rollouts',
      'https://sre.google/sre-book/service-best-practices/',
    ),
    Source(
      'Google SRE book: a change-induced emergency',
      'https://sre.google/sre-book/emergency-response/',
    ),
  ],
);
