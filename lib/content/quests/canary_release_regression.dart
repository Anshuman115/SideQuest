import '../concepts/architecture.dart';
import '../concepts/observability.dart';
import '../picture.dart';
import '../quest.dart';

const canaryReleaseRegression = Quest(
  title: 'The trial looked fine',
  domain: Domain.releases,
  level: 2,
  concept: canaryRelease,
  related: [slisAndSlos],
  scene: Scene(
    id: 'canary-release-regression',
    story:
        'A cinema booking service gives a new version 5% of requests for an hour. The failure graph for the whole service stays in its usual range, so everyone gets the new version. Now one request in five fails.',
    facts: [
      'The old version fails 0.5% of requests, and up to 2% on busy nights.',
      'Old and new ran side by side during the hour.',
      'The new version fails the same share of its requests at 5% as at 100%.',
    ],
    question: 'What should you have checked before giving it to everyone?',
    choices: [
      Choice(
        'whole-service-alarm',
        'The failure rate of the whole service, with an alarm at 1%.',
        verdict: Verdict.costs,
        result: 'It catches this one, and rings on busy nights.',
        because:
            'The hour reached about 1.5%. A busy night reaches 2% with nothing wrong, so people learn to ignore the alarm. A smaller fault stays under it.',
        picture: Bars(
          'An alarm on all requests together',
          unit: '%',
          bars: [
            Bar.amount('The hour of the trial', 1.5, tone: Tone.bad),
            Bar.amount('A busy night, no fault', 2),
          ],
          limit: Limit('Alarm', 1),
        ),
      ),
      Choice(
        'new-beside-old',
        'The failure rate of the new version beside the old, same hour.',
        verdict: Verdict.fits,
        result: '20% against 0.5%. You stop at 5%.',
        because:
            'Each version is counted on its own, so the other 95% of requests cannot water the fault down.',
        picture: Bars(
          'The same hour, counted three ways',
          unit: '%',
          bars: [
            Bar.amount('Old version alone', 0.5),
            Bar.amount('New version alone', 20, tone: Tone.bad),
            Bar.amount('Whole service', 1.5),
          ],
        ),
      ),
      Choice(
        'server-health',
        'CPU, memory and restarts on the servers running the new version.',
        verdict: Verdict.breaks,
        result: 'Everything looks healthy. Customers are failing.',
        because:
            'A server can turn down a request quickly and calmly. Machine graphs do not say what the customer got back.',
        onlyIf: 'the failures neither crash nor strain the servers',
      ),
      Choice(
        'half-traffic-first',
        'The same graph, but with half of all requests on the new version.',
        verdict: Verdict.costs,
        result: 'Plain to see. One request in ten fails meanwhile.',
        because:
            'The whole service would jump to about 10%. You learn it by hurting ten times as many people as the small trial did.',
      ),
    ],
  ),
  takeaway:
      'Judge a new version against the old one over the same minutes, each counted alone. A total can hide the fault.',
  limit:
      'A comparison only sees what reaches the trial. If a rare kind of request never arrives, matching numbers prove nothing about it.',
  alternative:
      'If the risky kind of request barely arrives at all, two rates tell you little. Test those paths by hand and keep a fast way back.',
  why: [
    Explanation(
      'Why did the graph look normal?',
      'The new version had 5% of requests and failed a fifth of them. That is 1% of everything, on top of about 0.5%. The total of 1.5% sat below the usual 2%.',
    ),
    Explanation(
      'Why not compare with the same hour yesterday?',
      'Yesterday had other films, other customers and other load. The old version in the same hour shares all of that, so the new code is the main difference left.',
    ),
    Explanation(
      'Which numbers are worth comparing?',
      'Ones a customer would feel and the change could move, such as failed requests, slow replies and payments finished. A few clear ones beat a wall of graphs.',
    ),
  ],
  twist: Scene(
    id: 'trial-for-a-rare-request',
    story:
        'The next release rewrites how group bookings are priced. Your hour-long trial now compares old and new side by side. You want it to tell you if group bookings start failing.',
    facts: [
      'The service gets 10,000 requests an hour. Ten are group bookings.',
      'About 0.5% of requests fail in a normal hour.',
      'You can choose which requests go to the new version.',
      'Nothing else in this release changes.',
    ],
    question: 'How do you set up the trial?',
    choices: [
      Choice(
        'five-percent-group-only',
        'Keep 5% of all requests, and compare only the group bookings.',
        verdict: Verdict.breaks,
        result: 'The new version may see no group booking.',
        because:
            '5% of ten is half a booking an hour. There is often nothing to compare, and nothing looks like success.',
        onlyIf: 'no group booking lands in the 5% that hour',
      ),
      Choice(
        'half-of-group-bookings',
        'Send it half of the group bookings, and compare only those.',
        verdict: Verdict.fits,
        result: 'About five an hour test the new pricing.',
        because:
            'The trial is made of the requests that changed. A total break shows within the hour. A rarer fault needs a longer trial.',
        picture: Bars(
          'Group bookings reaching the new version each hour',
          unit: 'bookings',
          bars: [
            Bar.amount('5% of all requests', 0.5, tone: Tone.bad),
            Bar.amount('Half of group bookings', 5, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'half-of-everything',
        'Send it half of all requests, and compare overall failure rates.',
        verdict: Verdict.breaks,
        result: 'A total break shows only 30 failures against 25.',
        because:
            'Each half gets 5,000 requests and about 25 ordinary failures. Five broken group bookings barely show, and half the customers are exposed.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'trial-missed-dinner-rush',
      story:
          'A food delivery company tries a new dispatch version at 10 in the morning. It matches the old one on every number and goes to everyone. At dinner, orders stop being assigned.',
      facts: [
        'Dinner brings ten times as many orders as the morning.',
        'The old version handles dinner without trouble.',
        'Each new server gets as many orders as each old one.',
      ],
      question: 'What would have caught this before full release?',
      choices: [
        Choice(
          'longer-morning-trial',
          "Run the same 10 o'clock trial every day for a week.",
          verdict: Verdict.breaks,
          result: 'Seven quiet mornings, seven good results.',
          because:
              'More of the same load does not show how it behaves with ten times the orders.',
          onlyIf: 'the fault only appears under dinner load',
        ),
        Choice(
          'trial-through-dinner',
          'Keep a small share on it through a dinner rush, beside the old.',
          verdict: Verdict.fits,
          result: 'Orders stop being assigned on the new version only.',
          because:
              'Its orders grow tenfold, like everyone else\'s, and the old version shows what that hour should look like. Only the few orders sent to it are stuck.',
          onlyIf: 'the fault shows up on a single busy server',
        ),
        Choice(
          'release-at-3am',
          'Run the trial at 3 in the morning, when a mistake hurts few people.',
          verdict: Verdict.breaks,
          result: 'A calm night, a pass, then the same dinner.',
          because:
              'Few people are at risk at 3, but the load that breaks it never arrives. It then goes to everyone.',
          onlyIf: 'the fault only appears under dinner load',
        ),
      ],
    ),
    Scene(
      id: 'trial-passed-sales-fell',
      story:
          'A shoe shop tries a new checkout on a tenth of its shoppers for a week. Errors and speed match the old one, so it goes to everyone. The next week, the stockroom has far fewer parcels to pack.',
      facts: [
        'Thousands of shoppers were in the trial, each staying on one version.',
        'The only change in the release is the checkout.',
      ],
      question: 'What else should the trial have compared?',
      choices: [
        Choice(
          'slowest-requests',
          'The slowest one in a hundred requests on each version.',
          verdict: Verdict.breaks,
          result: 'Another pair of matching numbers.',
          because:
              'It is worth watching, but a page can answer quickly and without errors while shoppers give up on it.',
          onlyIf: 'the cause is not a few very slow pages',
        ),
        Choice(
          'finished-payments',
          'The share of shoppers who finish paying on each version.',
          verdict: Verdict.fits,
          result: 'A tenth of shoppers is enough to show it.',
          because:
              'This is the number the release could hurt. Both groups shop in the same week, so a gap points at the checkout.',
        ),
        Choice(
          'server-load',
          'Memory and CPU use on the servers of each version.',
          verdict: Verdict.breaks,
          result: 'The machines match. The sales do not.',
          because:
              'A confusing form costs the servers nothing extra. Nothing on a machine graph shows a shopper leaving.',
          onlyIf: 'the fault is in the checkout itself, not the machines',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Google SRE Workbook, Canarying Releases',
      'https://sre.google/workbook/canarying-releases/',
    ),
  ],
);
