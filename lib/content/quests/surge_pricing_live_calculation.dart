import '../concepts/architecture.dart';
import '../concepts/databases.dart';
import '../concepts/messaging.dart';
import '../picture.dart';
import '../quest.dart';

const surgePricingLiveCalculation = Quest(
  title: 'The price that keeps jumping',
  domain: Domain.realTime,
  level: 2,
  concept: surgePricingCalculation,
  related: [batchWindowAggregation, geospatialIndexing],
  scene: Scene(
    id: 'surge-pricing-live-calculation',
    story:
        'Outside a station, your ride app shows the same auto ride at 2.4×, then 1×, then 2.4× again. Riders stand on the pavement refreshing until the low price appears.',
    facts: [
      'Example rule: price is requests divided by autos coming free, from 1× to 3×.',
      'Trains arrive every five minutes. In the 10 seconds after one: 12 requests, 5 autos.',
      'From one train to the next there are about 36 requests and 30 autos.',
      'When a concert ends, the price should catch up within about ten minutes.',
    ],
    question: 'How should the app work out the price?',
    choices: [
      Choice(
        'cap-short-count',
        'Count the last 10 seconds here, but never charge above 1.5×.',
        verdict: Verdict.breaks,
        result: 'Now it jumps between 1× and 1.5×.',
        because:
            'The jumps are smaller but still there, so waiting for the low one still pays. A real rush after a concert is also stuck at 1.5×.',
        picture: Bars(
          'The same 10 second count, with a ceiling',
          unit: '× fare',
          bars: [
            Bar.amount('Just after a train', 1.5, tone: Tone.bad),
            Bar.amount('Between trains', 1),
          ],
          limit: Limit('Ceiling', 1.5),
        ),
      ),
      Choice(
        'per-cell-streaming-multiplier',
        'Count the last five minutes here, updated every 10 seconds.',
        verdict: Verdict.fits,
        result: 'About 1.2×, the same on each refresh.',
        because:
            'Every five minutes holds one train, so the rush and the lull are counted together. A concert crowd still fills the whole count within five minutes.',
        picture: Bars(
          'Short counts swing, the longer one holds',
          unit: '× fare',
          bars: [
            Bar.amount('10 s, just after a train', 2.4, tone: Tone.bad),
            Bar.amount('10 s, between trains', 1, tone: Tone.bad),
            Bar.amount('Last five minutes', 1.2, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'last-hour-count',
        'Count the last hour here, updated every 10 seconds.',
        verdict: Verdict.breaks,
        result: 'Steady, but far too slow after a concert.',
        because:
            'Ten minutes after the concert ends, 50 of the 60 minutes it counts are still from before it. The price lags far behind.',
      ),
    ],
  ),
  takeaway:
      'Count long enough to smooth out bursts, and short enough to follow a real change in time.',
  limit:
      'The right length depends on the rhythm of the place. Five minutes smooths these trains, but not a bus that comes every twenty.',
  alternative:
      'If demand arrived evenly and changed sharply, a much shorter count would follow it better without jumping.',
  why: [
    Explanation(
      'Why count only around the station?',
      'A city-wide count would hide this crowd among quiet streets, or raise prices for people far away. Uber says its surge pricing reacts to each small area on its own.',
    ),
    Explanation(
      'Is this how Uber calculates it?',
      'Uber\'s page gives no formula. The division and the 1× to 3× limits are a teaching example. Uber says prices follow local riders and drivers and update often.',
    ),
    Explanation(
      'Why work it out again every 10 seconds?',
      'The count covers five minutes, but it slides forward in small steps. A change starts to show within seconds instead of waiting for the next five minute block.',
    ),
  ],
  twist: Scene(
    id: 'price-changed-before-booking',
    story:
        'A concert ends and the price is climbing. A rider sees 1.2×, thinks for 40 seconds and taps Book. She is charged 1.4×.',
    facts: [
      'The price is worked out again every 10 seconds.',
      'Riders usually decide within two minutes.',
      'A rider can tamper with what her phone sends.',
    ],
    question: 'Which price should the booking use?',
    choices: [
      Choice(
        'price-at-booking',
        'Charge the newest price at the moment she taps Book.',
        verdict: Verdict.breaks,
        result: 'She pays 1.4× after agreeing to 1.2×.',
        because:
            'The number on her screen was never a promise. It can change between reading and tapping.',
      ),
      Choice(
        'quote-with-expiry',
        'Save each shown price with an ID, honoured for two minutes.',
        verdict: Verdict.fits,
        result: 'She pays 1.2×, as shown.',
        because:
            'The booking sends the ID, and the server looks up what it offered. After two minutes she is shown a fresh price to accept.',
        picture: Messages(
          'The server remembers what it offered',
          actors: ['Rider', 'Server'],
          signals: [
            Signal(1, 0, '1.2×, quote Q7'),
            Signal.note(1, 'Area price rises to 1.4×'),
            Signal(0, 1, 'Book with Q7'),
            Signal(1, 0, 'Booked at 1.2×', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'price-from-phone',
        'Charge whatever price her phone sends with the booking.',
        verdict: Verdict.breaks,
        result: 'Anyone can name their own price.',
        because:
            'An honest phone sends 1.2×. A changed request can send 1×, and the server has nothing to compare it with.',
        onlyIf: 'someone tampers with the request',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'charger-price-by-company',
      story:
          'A company sets one electric car charging price from how busy all 40 sites are together. The highway site has queues at the normal price. Most city sites sit empty.',
      facts: [
        'Sites are far apart, so drivers rarely switch between them.',
        'The price should move drivers to quieter times at busy sites.',
        'At the highway, cars come in bunches: many in one minute, none in the next.',
      ],
      question: 'What should each site\'s price depend on?',
      choices: [
        Choice(
          'raise-all-sites',
          'The company total, with a higher price whenever any site queues.',
          verdict: Verdict.breaks,
          result: 'Empty city sites get dearer too.',
          because:
              'The highway queue raises prices for drivers who are nowhere near it and have plenty of free chargers.',
        ),
        Choice(
          'price-per-site',
          'How busy that site has been over the last half hour.',
          verdict: Verdict.fits,
          result: 'The highway costs more. City sites keep the normal price.',
          because:
              'Each price now describes the chargers a driver can actually use. Half an hour holds many bunches, so one of them does not swing it.',
        ),
        Choice(
          'site-last-minute',
          'How busy that site has been over the last minute.',
          verdict: Verdict.breaks,
          result: 'The highway price jumps up and down.',
          because:
              'A bunch of cars fills one minute and leaves the next empty. The number follows the bunches, not how busy the site is.',
        ),
        Choice(
          'company-yesterday',
          'The company total from the same hour yesterday.',
          verdict: Verdict.breaks,
          result: 'The highway queue stays.',
          because:
              'The total still hides the one busy site among 39 others, and yesterday knows nothing about today\'s traffic.',
        ),
      ],
    ),
    Scene(
      id: 'village-square-price',
      story:
          'A courier app prices each small map square separately. In a village, one order with no rider free shows 3×. A minute later the same square shows 1×.',
      facts: [
        'A village square gets about two orders an hour.',
        'Town squares get hundreds and their prices are steady.',
        'Neighbouring villages can share riders. The town is too far for them.',
      ],
      question: 'What should change for the villages?',
      choices: [
        Choice(
          'smaller-squares',
          'Make the village squares smaller, to be more local.',
          verdict: Verdict.breaks,
          result: 'The swings get worse.',
          because:
              'Each square now sees even fewer orders, so one order or one rider changes everything.',
        ),
        Choice(
          'merge-quiet-squares',
          'Join neighbouring quiet squares until each area has enough orders.',
          verdict: Verdict.fits,
          result: 'Village prices settle. Town squares stay as they are.',
          because:
              'A price worked out from one order is mostly chance. A wider area gathers enough to mean something, and riders from those villages can serve all of it.',
        ),
        Choice(
          'one-price-everywhere',
          'Use one price for the town and villages together.',
          verdict: Verdict.breaks,
          result: 'A town rush raises village prices.',
          because:
              'It steadies the villages by drowning them in town orders, which their riders cannot serve.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Uber: how surge pricing works',
      'https://www.uber.com/us/en/marketplace/pricing/surge-pricing/',
    ),
  ],
);
