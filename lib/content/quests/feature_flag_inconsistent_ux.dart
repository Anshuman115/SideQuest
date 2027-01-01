import '../concepts/architecture.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Browser', 'Server 2', 'Server 5'];

const featureFlagInconsistentUx = Quest(
  title: 'The checkout that kept changing',
  domain: Domain.releases,
  level: 1,
  concept: featureFlags,
  related: [canaryRelease],
  scene: Scene(
    id: 'feature-flag-inconsistent-ux',
    story:
        'A grocery site turns on a new checkout for a tenth of customers. Meera reloads and gets the new one. She reloads again and gets the old one, with her delivery note gone.',
    facts: [
      'Any of eight servers may answer the next page load.',
      'Customers are signed in. Many start on a phone and pay on a laptop.',
      'The database is already the slowest part of checkout.',
    ],
    question: 'How do you give each person one checkout?',
    choices: [
      Choice(
        'server-remembers-draw',
        'Each server picks at random once per customer and remembers it.',
        verdict: Verdict.breaks,
        result: 'She still flips between the two.',
        because:
            'Each server has its own memory. The next load may reach one that picked differently for her, or has never seen her.',
        onlyIf: 'two servers that answer her pick differently',
        picture: Messages(
          'If two servers pick differently',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Load checkout'),
            Signal(1, 0, 'New checkout'),
            Signal(0, 2, 'Reload'),
            Signal.note(2, 'Picks again: old'),
            Signal(2, 0, 'Old checkout', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'cookie-draw',
        'Pick at random on the first visit and keep it in a cookie.',
        verdict: Verdict.breaks,
        result: 'Steady on her phone, different on her laptop.',
        because:
            'The cookie stays in one browser. Her laptop has none, so it picks again.',
        onlyIf: 'the laptop picks differently from the phone',
      ),
      Choice(
        'deterministic-bucketing',
        'Turn her customer ID into a number, 0 to 99. Under 10 is new.',
        verdict: Verdict.fits,
        result: 'The same checkout on every server and device.',
        because:
            "The number comes only from her ID and the feature's name, so every server works out the same one. Nothing has to be stored.",
        picture: Messages(
          'Her ID always gives 7',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Load checkout'),
            Signal.note(1, 'Her number is 7'),
            Signal(1, 0, 'New checkout', tone: Tone.good),
            Signal(0, 2, 'Reload'),
            Signal.note(2, 'Her number is 7'),
            Signal(2, 0, 'New checkout', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'save-draw-in-database',
        'Pick at random once, save it, and read it on every load.',
        verdict: Verdict.costs,
        result: 'Steady everywhere. Every load reads the database.',
        because:
            'All servers and devices see the saved pick. You add work to the slowest part of checkout for something that could be worked out.',
      ),
    ],
  ),
  takeaway:
      'Decide from who the person is, not by chance at each visit. The same ID then gets the same answer everywhere.',
  limit:
      'The answer holds while the ID and the settings stay the same. Someone not signed in has no lasting ID, and servers with old settings can disagree.',
  alternative:
      'If staff must put particular people in or out by hand, a saved list is worth the extra read.',
  why: [
    Explanation(
      'How do eight servers agree without talking?',
      'Each does the same sum on the same ID and gets the same number. All they need to share is the setting, such as "under 10".',
    ),
    Explanation(
      "Why mix the feature's name into the sum?",
      'Without it, the same tenth of customers gets every new feature first. With it, each feature draws its own mix of people.',
    ),
    Explanation(
      'Can you switch it off again?',
      'Yes. Set the cut-off to 0, and the next page load shows everyone the old checkout. Whatever the new one saved stays, so the old one must be able to read it.',
    ),
  ],
  twist: Scene(
    id: 'guest-signs-in-mid-checkout',
    story:
        'Guests can now check out too. Halfway through, some sign in to use a saved card, and the page in front of them changes to the other checkout.',
    facts: [
      'A guest has a random browser ID. Signing in gives a customer ID.',
      "A guest's basket moves to their account at sign-in.",
      'A signed-in basket can be started on a phone and paid on a laptop.',
      'Every checkout page already reads the basket from the database.',
    ],
    question: 'What should decide which checkout someone sees?',
    choices: [
      Choice(
        'old-until-signed-in',
        'The old checkout for guests, and the customer ID after sign-in.',
        verdict: Verdict.breaks,
        result: 'About one sign-in in ten changes the page.',
        because:
            'A tenth of customer IDs fall under 10. Those people start on the old checkout and jump to the new one.',
      ),
      Choice(
        'browser-id-always',
        'The browser ID for everyone, whether signed in or not.',
        verdict: Verdict.breaks,
        result: 'Sign-in is calm. Phone and laptop show different checkouts.',
        because:
            'Each browser has its own ID, so a basket started on one device and paid on another changes checkout again.',
        onlyIf: 'the two browser IDs land on different sides',
      ),
      Choice(
        'save-on-basket',
        'Whatever was decided when checkout began, saved with the basket.',
        verdict: Verdict.fits,
        result: 'The page stays put through sign-in and devices.',
        because:
            'The decision travels with the thing being bought. New baskets get a fresh decision from the ID known then.',
        picture: Holders('One basket, from guest to paid', [
          Holder('Guest on phone', ['Starts checkout: old']),
          Holder('Basket', ['Saved: old checkout'], tone: Tone.good),
          Holder('Signed in on laptop', ['Reads basket: old']),
        ]),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'timetable-rollout-loses-students',
      story:
          'A school app has a new timetable screen. It raises the share of students who get it from 20% to 50%. Some who had it yesterday are back on the old one.',
      facts: [
        'New students have the highest ID numbers.',
        'Each stage should mix new and older students.',
      ],
      question: 'How should students have been chosen at each stage?',
      choices: [
        Choice(
          'redraw-each-time',
          'Pick the new share at random again at each stage.',
          verdict: Verdict.breaks,
          result: 'Some students lose the screen they had.',
          because:
              'A fresh pick of 50% knows nothing about the earlier 20%. Being in once does not keep anyone in.',
        ),
        Choice(
          'fixed-number-higher-cutoff',
          'Give each ID a fixed, scrambled number and raise the cut-off.',
          verdict: Verdict.fits,
          result: 'Everyone keeps it, and more join.',
          because:
              'A number under 20 is also under 50. Scrambling the ID spreads new and older students across both sides.',
        ),
        Choice(
          'lowest-ids-first',
          'Start with the lowest ID numbers and move upwards.',
          verdict: Verdict.costs,
          result: 'Nobody loses it. New students always wait.',
          because:
              'The share only grows, but each stage is the longest-enrolled students. A problem that hits new students shows up last.',
        ),
      ],
    ),
    Scene(
      id: 'front-desk-two-screens',
      story:
          'A clinic software company gives a quarter of users a new booking screen. At one front desk, two receptionists now see different screens and cannot help each other.',
      facts: [
        'Each user belongs to one clinic.',
        'Staff move between computers and cover for each other.',
      ],
      question: 'What should decide who gets the new screen?',
      choices: [
        Choice(
          'by-user',
          'The user ID, so each person always sees the same screen.',
          verdict: Verdict.breaks,
          result: 'Each person is steady. The desk stays split.',
          because:
              'Colleagues have different IDs, so one can be in the quarter while the other is not.',
          onlyIf: 'their two IDs land on different sides',
        ),
        Choice(
          'by-clinic',
          'The clinic ID, so a whole clinic changes together.',
          verdict: Verdict.fits,
          result: 'Everyone at a clinic sees one screen.',
          because:
              'The thing that must match is now the thing that decides. About a quarter of clinics get the new screen.',
        ),
        Choice(
          'by-computer',
          'The computer, so each desk keeps the screen it has.',
          verdict: Verdict.breaks,
          result: 'Changing seats changes the screen.',
          because:
              'Two computers side by side can fall on different sides, and staff move between them.',
          onlyIf: "the clinic's computers land on different sides",
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'LaunchDarkly, Percentage rollouts',
      'https://launchdarkly.com/docs/home/releases/percentage-rollouts',
    ),
    Source(
      'Unleash, Stickiness',
      'https://docs.getunleash.io/concepts/stickiness',
    ),
  ],
);
