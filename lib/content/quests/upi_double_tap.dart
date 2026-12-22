import '../concepts/messaging.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['App', 'Server', 'Bank'];
const _firstTry = [
  Signal(0, 1, 'Pay ₹1,200'),
  Signal(1, 2, 'Charge ₹1,200'),
  Signal(2, 1, 'Paid'),
  Signal.lost(1, 0, 'Paid'),
];

const upiDoubleTap = Quest(
  title: 'One payment, two taps',
  domain: Domain.payments,
  level: 1,
  concept: idempotency,
  related: [retriesAndBackoff, atLeastOnceDelivery],
  scene: Scene(
    id: 'upi-double-tap',
    story:
        'A customer pays ₹1,200 for groceries. The bank takes the money, but the reply never reaches the phone. The app says "Something went wrong". The customer taps Pay again.',
    facts: [
      'You can change the app and the server. You cannot change the bank.',
      'Some customers buy the same basket twice on purpose.',
      'People try again after a few seconds, or after a few minutes.',
    ],
    question: 'What stops a second charge?',
    choices: [
      Choice(
        'button-disabled',
        'The app disables Pay after the first tap.',
        verdict: Verdict.breaks,
        result: 'Two charges. ₹2,400 taken.',
        because:
            'The error screen brought the button back. The second tap went through as a new payment.',
        picture: Messages(
          'The button comes back with the error',
          actors: _actors,
          signals: [
            ..._firstTry,
            Signal(0, 1, 'Pay ₹1,200 again'),
            Signal(1, 2, 'Second charge', tone: Tone.bad),
            Signal(2, 1, 'Paid again', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'gateway-ignores-taps',
        'The server refuses the same amount twice within a minute.',
        verdict: Verdict.breaks,
        result: 'A second charge after one minute.',
        because:
            'By then the rule has ended. Inside the minute it does stop the second charge, but it also blocks someone who wants the same basket twice.',
        onlyIf: 'the customer waits longer than a minute',
        picture: Messages(
          'If the customer waits 90 seconds',
          actors: _actors,
          signals: [
            ..._firstTry,
            Signal(0, 1, 'Pay ₹1,200, 90 s later'),
            Signal(1, 2, 'Second charge', tone: Tone.bad),
            Signal(2, 1, 'Paid again', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'idempotency-key',
        'The app repeats the same key, and the server charges once per key.',
        verdict: Verdict.fits,
        result: 'One charge. ₹1,200 taken.',
        because:
            'The server had already finished key K1. It returned the first result and did not call the bank.',
        picture: Messages(
          'Both taps carry key K1',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Pay ₹1,200, key K1'),
            Signal(1, 2, 'Charge ₹1,200'),
            Signal(2, 1, 'Paid'),
            Signal.lost(1, 0, 'Paid'),
            Signal(0, 1, 'Pay ₹1,200, key K1'),
            Signal.note(1, 'K1 is already paid', tone: Tone.good),
            Signal(1, 0, 'Paid, no new charge', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Give every retry the same key, and charge once per key, however often the request arrives.',
  limit:
      'A new key on each tap, or a key the server has already forgotten, makes the repeat a new payment.',
  alternative:
      'If you cannot change the app, let the server use the order ID as the key.',
  why: [
    Explanation(
      'Why did the first tap look like a failure?',
      'The payment worked and only the reply was lost. From the phone, a lost reply and a failed payment look exactly the same.',
    ),
    Explanation(
      'Where does the key come from?',
      'The app creates one when the customer opens the payment screen, and sends it with every try. The server saves the key together with the result.',
    ),
    Explanation(
      'How long should the server keep it?',
      'Longer than anyone keeps trying. Stripe can remove keys once they are at least 24 hours old. After that, a repeat counts as a new payment.',
    ),
    Explanation(
      'What does it cost?',
      'The server stores one more row for each payment. The app has to keep the key if it closes and reopens.',
    ),
  ],
  twist: Scene(
    id: 'both-taps-at-once',
    story:
        'The network is slow. Both taps arrive at the same moment, on two different servers. Both look for key K1, and neither finds it.',
    question: 'How do you still charge once?',
    choices: [
      Choice(
        'look-then-save',
        'Look for the key first, and save it if it is missing.',
        verdict: Verdict.breaks,
        result: 'Both servers call the bank.',
        because:
            'There is a gap between looking and saving. With other timing it works, which is why tests can miss it.',
        onlyIf: 'both look before either one saves',
        picture: Messages(
          'Both look before either one saves',
          actors: ['Server A', 'Keys', 'Server B'],
          signals: [
            Signal(0, 1, 'Is K1 here? No'),
            Signal(2, 1, 'Is K1 here? No'),
            Signal(0, 1, 'Save K1'),
            Signal(2, 1, 'Save K1'),
            Signal.note(0, 'Charges the bank', tone: Tone.bad),
            Signal.note(2, 'Charges the bank', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'one-row-per-key',
        'Let the database accept one row per key, and only that server may charge.',
        verdict: Verdict.fits,
        result: 'One charge. The second server waits.',
        because:
            'The database refuses the second row. That server does not call the bank. It waits for the first result and returns it.',
        picture: Messages(
          'The database settles the race',
          actors: ['Server A', 'Keys', 'Server B'],
          signals: [
            Signal(0, 1, 'Save K1'),
            Signal(2, 1, 'Save K1'),
            Signal(1, 0, 'Saved', tone: Tone.good),
            Signal(1, 2, 'Already there'),
            Signal.note(0, 'Charges the bank', tone: Tone.good),
            Signal.note(2, 'Waits for the result'),
          ],
        ),
      ),
      Choice(
        'same-server',
        'Always send one customer to the same server.',
        verdict: Verdict.costs,
        result: 'It holds until that server restarts.',
        because:
            'Traffic then moves to another server that knows nothing about K1. Two requests on one server can also still race.',
        onlyIf: 'the server restarts or traffic moves',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'points-added-twice',
      story:
          'An order gives a customer 500 points. A worker adds the points, then crashes before it tells the queue it is done. The queue sends the same order again.',
      facts: ['Two real orders can arrive within the same minute.'],
      question: 'What stops the customer getting 1,000 points?',
      choices: [
        Choice(
          'tell-queue-first',
          'Tell the queue it is done before adding the points.',
          verdict: Verdict.breaks,
          result: 'The customer gets no points.',
          because:
              'The queue has already dropped the order, so nobody will try again.',
          onlyIf: 'the worker crashes between the two steps',
        ),
        Choice(
          'save-order-id-with-points',
          'Save the order ID and the points together, and skip saved orders.',
          verdict: Verdict.fits,
          result: '500 points, once.',
          because:
              'Both are saved in one transaction. When the order comes back, its ID is already there and the worker skips it.',
        ),
        Choice(
          'skip-recent-change',
          'Skip the order if the points changed in the last minute.',
          verdict: Verdict.breaks,
          result: 'A real order loses its points.',
          because:
              'The rule cannot tell a repeat from a second order. It also lets the repeat through once the minute is over.',
          onlyIf: 'the customer places two orders in one minute',
        ),
      ],
    ),
    Scene(
      id: 'printer-timeout',
      story:
          'A warehouse app asks a printer service for a shipping label. The request times out, so the app asks again. Some parcels now have two labels and two courier bookings.',
      facts: [
        'Each parcel needs exactly one label.',
        'A timeout does not say if the first request worked.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'longer-timeout',
          'Wait 60 seconds before giving up, not 10.',
          verdict: Verdict.breaks,
          result: 'Fewer double bookings, but not zero.',
          because:
              'A reply can be lost however long you wait. Staff also stand at the desk for a minute each time.',
          onlyIf: 'a reply is lost or takes over a minute',
        ),
        Choice(
          'never-retry',
          'Never ask twice. Show an error and let staff decide.',
          verdict: Verdict.costs,
          result: 'Staff have to check every timeout by hand.',
          because:
              'Nothing books twice on its own, but the app has handed its question to a person who knows even less.',
        ),
        Choice(
          'send-parcel-id',
          'Send the parcel ID, and book only once per parcel.',
          verdict: Verdict.fits,
          result: 'One label, one booking.',
          because:
              'The second request names the same parcel, so the service returns the label it already made.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Stripe API: idempotent requests',
      'https://docs.stripe.com/api/idempotent_requests',
    ),
    Source(
      'PostgreSQL: unique index checks',
      'https://www.postgresql.org/docs/current/index-unique-checks.html',
    ),
  ],
);
