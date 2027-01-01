import '../concepts/payments.dart';
import '../picture.dart';
import '../quest.dart';

const chargedBeforeItShips = Quest(
  title: 'Charged for a leaking bottle',
  domain: Domain.payments,
  level: 2,
  concept: authorizeAndCapture,
  related: [paymentRetrySchedule],
  scene: Scene(
    id: 'charged-before-it-ships',
    story:
        'A vineyard sells old wine online and charges the card at once. Staff look at each bottle when they pack it, and about 1 order in 12 has a leaking cork. Those customers get a refund, and wait over a week to see it.',
    facts: [
      'Packing takes up to 3 days. Delivery takes up to 6 more.',
      'A bank can set money aside for 7 days. Then it lets go.',
      'The payment company keeps its 3% fee when you refund.',
    ],
    question: 'When should the vineyard take the money?',
    choices: [
      Choice(
        'refund-same-day',
        'At the order, as now, with refunds sent the day a leak is found.',
        verdict: Verdict.costs,
        result: '1 customer in 12 still waits for money.',
        because:
            'The refund leaves you today, but the bank can take a week or more to show it. You also pay the 3% fee on a sale that never happened.',
      ),
      Choice(
        'hold-until-packed',
        'Hold it at the order, and collect when the box is packed.',
        verdict: Verdict.fits,
        result: 'Nobody pays for wine that stays behind.',
        because:
            'Packing ends by day 3, and the hold lasts until day 7. If a cork leaks, you cancel the hold. There is nothing to refund and no fee to lose.',
        picture: Bars(
          'The slowest packing',
          unit: 'days',
          bars: [
            Bar('Money on hold', 0, 7),
            Bar('Packing, then collect', 0, 3, tone: Tone.good),
          ],
          limit: Limit('Hold ends', 7),
        ),
      ),
      Choice(
        'hold-until-delivered',
        'Hold it at the order, and collect when the customer has the wine.',
        verdict: Verdict.breaks,
        result: 'The wine is on the table, unpaid.',
        because:
            'Three days of packing and six on the road make nine. The bank let go of the money on day 7.',
        onlyIf: 'packing and delivery together take more than 7 days',
        picture: Bars(
          'The slowest packing and the slowest delivery',
          unit: 'days',
          bars: [
            Bar('Money on hold', 0, 7),
            Bar('Packing', 0, 3),
            Bar('On the road', 3, 9, tone: Tone.bad),
          ],
          limit: Limit('Hold ends', 7),
        ),
      ),
      Choice(
        'save-card-for-packing',
        'Save the card at the order, and charge it when the box is packed.',
        verdict: Verdict.costs,
        result: 'Some packed boxes have no payment.',
        because:
            'Nothing was set aside, so the customer could spend the money elsewhere. Staff unpack the box, or write and ask for another card.',
        onlyIf: 'the card is short of money or blocked by then',
      ),
    ],
  ),
  takeaway:
      'Hold the money while you find out what you can deliver, and collect it before the hold ends.',
  limit:
      'Not every card gives you 7 days. Read the end date that comes with each hold, and list the ones that end tomorrow.',
  alternative:
      'If nothing can go wrong after the order, as with a downloaded song, charge at once. There is nothing to wait for.',
  why: [
    Explanation(
      'What does the customer see during a hold?',
      'Often a pending amount. Some banks show it exactly like a finished payment, and people write in to complain. Say on the order page that you collect when the box is packed.',
    ),
    Explanation(
      'Can a hold last longer than 7 days?',
      'Sometimes. Stripe can extend an online card hold to as much as 30 days, for some card brands and types of business. For a card used in person, the usual time is shorter, often 2 days.',
    ),
    Explanation(
      'What if we forget to collect?',
      'The bank releases the money and the payment is cancelled. You would have to charge the card again, and it may be refused this time.',
    ),
  ],
  twist: Scene(
    id: 'third-bottle-later',
    story:
        'An order has three bottles at €90 each, so €270 is on hold. Two bottles pass the check and leave on day 2. The third is in another cellar and leaves on day 10. The customer is happy to wait.',
    facts: [
      'A hold lasts 7 days at most. You can collect from it once, and the rest is let go.',
      'The customer has agreed to later charges on this card.',
      'Nobody has checked the third bottle for leaks yet.',
    ],
    question: 'How do you take the €270?',
    choices: [
      Choice(
        'rest-from-same-hold',
        'Collect €180 on day 2, and €90 from the same hold on day 10.',
        verdict: Verdict.breaks,
        result: 'The last €90 cannot be collected.',
        because:
            'The first collection let go of the other €90. Even without that, the hold would have ended on day 7.',
      ),
      Choice(
        'second-hold-now',
        'Collect €180 on day 2, hold €90 again that day, and collect it on day 10.',
        verdict: Verdict.breaks,
        result: 'On day 10 there is nothing left to collect.',
        because:
            'The new hold starts on day 2 and ends by day 9 at the latest. The bottle leaves a day after that.',
        picture: Bars(
          'If the second hold lasts all 7 days',
          unit: 'days',
          bars: [
            Bar('First hold, €270', 0, 2),
            Bar('Second hold, €90', 2, 9),
            Bar('Third bottle waits', 0, 10, tone: Tone.bad),
          ],
          limit: Limit('Second hold ends', 9),
        ),
      ),
      Choice(
        'collect-all-day-two',
        'Collect all €270 on day 2, with the first box.',
        verdict: Verdict.costs,
        result: 'You have €90 for a bottle nobody has checked.',
        because:
            'If it leaks, you owe €90 back. The customer waits for a refund again, and you lose the fee.',
      ),
      Choice(
        'charge-ninety-later',
        'Collect €180 on day 2, and charge the card €90 on day 10.',
        verdict: Verdict.fits,
        result: '€180, then €90, each when its wine leaves.',
        because:
            'A leak in the third bottle costs nobody anything. If the card is refused on day 10, the bottle is still in your cellar.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'table-ready-hold-gone',
      story:
          'A furniture maker holds €1,800 on your card when you order a table. Eight weeks later the table is ready. The maker tries to collect the money, and gets nothing.',
      facts: [
        'A card hold usually ends within 7 days.',
        'In week one, €550 of oak is cut to your size. It fits nobody else.',
        'When asked for the full price at the order, 4 buyers in 10 walk away.',
      ],
      question: 'How should the maker take payment for the next table?',
      choices: [
        Choice(
          'renew-each-week',
          'Hold €1,800 again every week until the table is ready.',
          verdict: Verdict.breaks,
          result: 'In week five: half a table and no money.',
          because:
              'Each new hold is a new request, and the bank can refuse any of them. The oak was cut in week one.',
          onlyIf: 'the bank refuses the hold in week five',
        ),
        Choice(
          'third-then-rest',
          'Take a third at the order, and the rest before the table leaves.',
          verdict: Verdict.fits,
          result: 'The oak is paid for before anyone cuts it.',
          because:
              'A third is €600, which covers the €550 of oak. If the last payment is refused, the table is still in the workshop.',
        ),
        Choice(
          'full-price-first',
          'Take the full €1,800 at the order.',
          verdict: Verdict.costs,
          result: 'Every table is paid for, and fewer are ordered.',
          because:
              'The maker carries no risk, but 4 buyers in 10 go somewhere else.',
        ),
        Choice(
          'charge-at-the-end',
          'Save the card, and charge €1,800 when the table is ready.',
          verdict: Verdict.breaks,
          result: 'A finished table that nobody has paid for.',
          because:
              'Eight weeks is a long time for a card. The table was made to one size, so it cannot go to the next buyer.',
          onlyIf: 'the card is refused after eight weeks',
        ),
      ],
    ),
    Scene(
      id: 'borrowed-car-fuel',
      story:
          'A garage lends you a car while it repairs yours. When you bring it back, you pay for the fuel you used. Some drivers come back with an empty tank, and their card is refused.',
      facts: [
        'A full tank costs €90. Most drivers use about €20.',
        'A loan lasts one day at most.',
      ],
      question: 'What should happen when the garage hands over the keys?',
      choices: [
        Choice(
          'charge-full-tank',
          'Charge €90, and refund the fuel that is still there.',
          verdict: Verdict.costs,
          result: 'Fuel is always paid. Most drivers are owed €70.',
          because:
              'A card refund can take a week or more to show up, for people who did nothing wrong.',
        ),
        Choice(
          'hold-full-tank',
          'Have the bank hold €90, and collect only the fuel used.',
          verdict: Verdict.fits,
          result: 'Most drivers pay €20, and €70 is let go.',
          because:
              'The money was set aside before the car left, so even an empty tank is covered. A hold made in person is often short, about two days, but the car is back in one.',
        ),
        Choice(
          'one-euro-test',
          'Charge €1 to test the card, and charge the fuel on return.',
          verdict: Verdict.breaks,
          result: 'The €1 goes through. The fuel does not.',
          because:
              'One euro shows that the card is real. It says nothing about how much is left a day later.',
          onlyIf: 'the card has less than the fuel costs',
        ),
        Choice(
          'bill-by-post',
          'Copy the driving licence, and post a bill if the card fails.',
          verdict: Verdict.costs,
          result: 'Some pay. The garage chases the others.',
          because:
              'The fuel is gone, and someone at the garage now writes letters about €20.',
          onlyIf: 'a card is refused on return',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Stripe: place a hold on a payment method',
      'https://docs.stripe.com/payments/place-a-hold-on-a-payment-method',
    ),
    Source(
      'Stripe: extended holds',
      'https://docs.stripe.com/payments/extended-authorization',
    ),
    Source(
      'Stripe: refund and cancel payments',
      'https://docs.stripe.com/refunds',
    ),
  ],
);
