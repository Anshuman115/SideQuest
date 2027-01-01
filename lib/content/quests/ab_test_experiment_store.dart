import '../concepts/architecture.dart';
import '../picture.dart';
import '../quest.dart';

const abTestExperimentStore = Quest(
  title: 'More people, halfway through',
  domain: Domain.releases,
  level: 3,
  concept: experimentAssignmentService,
  related: [featureFlags],
  scene: Scene(
    id: 'ab-test-experiment-store',
    story:
        'A fitness app is testing a new home screen against the old one. After a week, there are too few people to tell the two apart. The team wants both groups twice as big.',
    facts: [
      "Each user's ID gives a fixed number from 0 to 99.",
      '0 to 9 get the new screen. 10 to 19 are the comparison.',
      'Everyone else sees the old screen and is not counted.',
      'There is no time to run the first week again.',
    ],
    question: 'How do you make both groups bigger?',
    choices: [
      Choice(
        'widen-in-place',
        'Widen both: new screen 0 to 19, comparison 20 to 39.',
        verdict: Verdict.breaks,
        result: 'Numbers 10 to 19 swap screens mid-test.',
        because:
            'They spent week one as the comparison and now count as new screen users. Whatever they do mixes the two.',
        picture: Holders('Week one, then week two', [
          Holder('Numbers 0 to 9', ['New screen, then new screen']),
          Holder('Numbers 10 to 19', [
            'Comparison, then new screen',
          ], tone: Tone.bad),
          Holder('Numbers 20 to 39', ['Not counted, then comparison']),
        ]),
      ),
      Choice(
        'add-from-outside',
        'Keep both, and add 20 to 29 to new, 30 to 39 to comparison.',
        verdict: Verdict.fits,
        result: 'Twice the people. Nobody swaps groups.',
        because:
            'The extra people come from outside the test, the same number to each side. Week one still means what it did.',
        picture: Holders('Week one, then week two', [
          Holder('Numbers 0 to 9', ['New screen, both weeks']),
          Holder('Numbers 10 to 19', ['Comparison, both weeks']),
          Holder('Numbers 20 to 29', [
            'Not counted, then new screen',
          ], tone: Tone.good),
          Holder('Numbers 30 to 39', [
            'Not counted, then comparison',
          ], tone: Tone.good),
        ]),
      ),
      Choice(
        'reshuffle-keep-data',
        'Mix everyone into fresh groups, and keep the first week in the report.',
        verdict: Verdict.breaks,
        result: 'Old results and new groups no longer match.',
        because:
            "Some of last week's users land in the other group. Their two weeks were spent on different screens.",
      ),
      Choice(
        'restart-from-zero',
        'Mix everyone into fresh groups, delete week one and start over.',
        verdict: Verdict.costs,
        result: 'A usable test, with a week thrown away.',
        because:
            'Both new groups are mixed the same way, so they compare well. You lose a week you were told you do not have.',
      ),
    ],
  ),
  takeaway:
      'Once a person is counted in one group, leave them there. Grow a test only with people not yet in it.',
  limit:
      'This needs people outside the test to draw on. If everyone is already counted, a bigger group can only come from the other one.',
  alternative:
      'If a wrong answer costs little, such as the colour of a button, decide on the first week and skip the bigger test.',
  why: [
    Explanation(
      'Why does it matter if a few people swap?',
      'The report asks how each screen changes what people do. Someone who used both cannot answer that. And these are not stray cases: all of 10 to 19 move at once.',
    ),
    Explanation(
      'Why add the same number to both groups?',
      'People who join in week two may behave differently from those in week one. With equal numbers joining each side, both groups carry the same blend.',
    ),
    Explanation(
      'Is a fixed number from the ID not enough?',
      'It keeps a person in place only while the ranges stay put. Move the edges and the same number now means a different screen.',
    ),
  ],
  twist: Scene(
    id: 'no-one-left-outside',
    story:
        'Another team tests a checkout on everyone: 90% old, 10% new. After a week they want half on each, so the new side fills faster.',
    facts: [
      'Numbers 0 to 89 are old now, and 90 to 99 new.',
      'Every user is already counted.',
    ],
    question: 'What gives them a fair test at half and half?',
    choices: [
      Choice(
        'move-and-carry-on',
        'Move 50 to 89 to the new checkout, and carry on counting.',
        verdict: Verdict.breaks,
        result: 'Four in ten users are counted for both.',
        because:
            'Their first week was on the old checkout and now sits with the new one. The new group looks partly like the old.',
      ),
      Choice(
        'drop-the-movers',
        'Move 50 to 89 to the new checkout, but report only people who never changed.',
        verdict: Verdict.breaks,
        result: 'Fair, and no faster than before.',
        because:
            'The new group you can use is still 90 to 99. The people you moved are exactly the ones you had to drop.',
      ),
      Choice(
        'start-new-test',
        'Start a new test with fresh numbers, counted from that day.',
        verdict: Verdict.fits,
        result: 'Half and half, after giving up one week.',
        because:
            'Fresh numbers scatter last week\'s new checkout users evenly over both groups, so neither side leans on them.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'test-renamed-midway',
      story:
          'Halfway through a test of a new cart, a developer tidies the test\'s name from "test3" to "new-cart". Next day, the clear lead of the new cart starts to fade.',
      facts: [
        "Each shopper's number is worked out from their ID and the test's name.",
      ],
      question: 'How should the developer have tidied it?',
      choices: [
        Choice(
          'rename-at-night',
          'Change the name at night, when few people are shopping.',
          verdict: Verdict.breaks,
          result: 'The same mix-up, noticed later.',
          because:
              'Shoppers get their new number whenever they next visit. The hour of the change does not protect anyone.',
        ),
        Choice(
          'change-label-only',
          'Change the label on screen, and keep "test3" in the sum.',
          verdict: Verdict.fits,
          result: 'Every shopper stays in their group.',
          because:
              'The ID and the name that go into the sum are both unchanged, so every number is too.',
        ),
        Choice(
          'rename-and-copy-split',
          'Rename it, and set the new name to the same half and half split.',
          verdict: Verdict.breaks,
          result: 'Equal groups, holding different people.',
          because:
              'The split looks right on the dashboard. A new name gives new numbers, so about half the shoppers change carts.',
        ),
      ],
    ),
    Scene(
      id: 'risky-page-slow-ramp',
      story:
          'A ticket seller wants to test a new payment page. It is risky, so it must start with 1 user in 100 and only later reach half.',
      facts: [
        'Each user has a fixed number from 0 to 99.',
        'The report counts people from the first day.',
      ],
      question: 'How should the numbers be handed out?',
      choices: [
        Choice(
          'one-line-moving-up',
          'New grows up from 0, and everyone above is the comparison.',
          verdict: Verdict.breaks,
          result: 'Each step moves people into the new page.',
          because:
              'They were counted as comparison until that step, so their history ends up on both sides.',
        ),
        Choice(
          'two-ranges-grow',
          'New grows up from 0, comparison up from 50, in equal steps.',
          verdict: Verdict.fits,
          result: 'Small at first, and nobody changes group.',
          because:
              'Each side has its own half to grow into. Day one is number 0 against number 50.',
        ),
        Choice(
          'fresh-mix-each-step',
          'Draw new groups at each step, matching the size wanted then.',
          verdict: Verdict.breaks,
          result: 'People flip between the two pages.',
          because:
              'Each draw ignores the one before, so someone who paid on the new page yesterday may get the old one today.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'LaunchDarkly, Experiment traffic assignment',
      'https://launchdarkly.com/docs/home/experimentation/traffic-assignment',
    ),
  ],
);
