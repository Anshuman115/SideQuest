import '../concepts/architecture.dart';
import '../concepts/databases.dart';
import '../picture.dart';
import '../quest.dart';

const concertSeatLock = Quest(
  title: 'Two fans, one seat',
  domain: Domain.payments,
  level: 1,
  concept: reservationHoldPattern,
  related: [optimisticConcurrencyControl, acidTransactions],
  scene: Scene(
    id: 'concert-seat-lock',
    story:
        'A ticket site sells numbered concert seats. Last Friday two fans both paid for seat A12. One got in. The other got an apology at the door and a refund a week later.',
    facts: [
      'Paying takes a few minutes, and many fans leave without finishing.',
      'On sale night, 2,000 fans are paying at once.',
      'The database accepts 200 connections.',
    ],
    question: 'What should happen when a fan picks seat A12?',
    choices: [
      Choice(
        'open-transaction',
        'Lock the seat row in a transaction that stays open until payment ends.',
        verdict: Verdict.breaks,
        result: 'The whole site stops on sale night.',
        because:
            'Each open transaction keeps one connection. 200 fans typing bank codes use them all, so nobody else can even look at the seat map.',
        picture: Bars(
          'Connections needed on sale night',
          unit: 'connections',
          bars: [Bar.amount('Fans paying', 2000, tone: Tone.bad)],
          limit: Limit('Database limit', 200),
        ),
      ),
      Choice(
        'first-payment-wins',
        'Let everyone pay, and sell the seat to the first payment that lands.',
        verdict: Verdict.costs,
        result: 'One fan gets in. The other is refunded.',
        because:
            'The seat is sold once if the sale checks it is unsold. But fans still enter card details for a seat that may be gone, then wait for their money.',
        onlyIf: 'two fans pay for the same seat',
        picture: Messages(
          'Both pay, one is too late',
          actors: ['Fan 1', 'Site', 'Fan 2'],
          signals: [
            Signal(0, 1, 'Pay for A12'),
            Signal(2, 1, 'Pay for A12'),
            Signal(1, 0, 'A12 is yours'),
            Signal(1, 2, 'Gone. Refund later', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'taken-until-failure',
        'Mark the seat taken when picked, and free it if payment fails.',
        verdict: Verdict.breaks,
        result: 'Empty seats show as taken.',
        because:
            'A fan who closes the tab never sends a failure. The seat stays taken while others are told the show is sold out.',
      ),
      Choice(
        'hold-with-end-time',
        'If it is free, hold it for 10 minutes, in one database write.',
        verdict: Verdict.fits,
        result: 'One fan pays. Walk-aways free the seat.',
        because:
            'The second fan hears "held" before typing a card number. If the first fan leaves, the 10 minutes run out and A12 can be picked again.',
        picture: Messages(
          'The first fan gives up',
          actors: ['Fan 1', 'Seats', 'Fan 2'],
          signals: [
            Signal(0, 1, 'Hold A12'),
            Signal(1, 0, 'Yours until 8:10', tone: Tone.good),
            Signal(2, 1, 'Hold A12'),
            Signal(1, 2, 'Held, pick another'),
            Signal.note(0, 'Closes the tab'),
            Signal.note(1, '8:10, hold ends'),
            Signal(2, 1, 'Hold A12'),
            Signal(1, 2, 'Yours until 8:21', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Before taking money, give the seat one holder and an end time, in one write that only a free seat accepts.',
  limit:
      'Scripts can hold hundreds of seats and pay for none. Limit how many seats one account can hold, and make accounts hard to create in bulk.',
  alternative:
      'If paying takes under a second, such as from a wallet balance on your own site, take money and seat in one transaction and skip the hold.',
  why: [
    Explanation(
      'Why can two fans never both get the hold?',
      'The write says: take A12 only if nobody holds it now. The database lets one write change the row first. The other then checks the condition against the new row, and fails.',
    ),
    Explanation(
      'What frees the seat when the time runs out?',
      'Nothing has to. A hold past its end time counts as free, so the next write takes it over. A cleanup job can tidy the seat map, but sales do not depend on it.',
    ),
    Explanation(
      'How long should a hold last?',
      'Measure how long real payments take. Too short, and honest payers lose seats. Too long, and fans who walked away keep them from fans who want them.',
    ),
    Explanation(
      'Can the payment page close when the hold ends?',
      'Often yes. Stripe lets you expire a Checkout session early through its API, so call that when your 10 minutes end. Its own timer cannot be set below 30 minutes.',
    ),
  ],
  twist: Scene(
    id: 'paid-after-hold-ended',
    story:
        'A bank is slow. Meera\'s payment succeeds 12 minutes after she picked A12. Her hold ended at 10 minutes, and Arjun now holds the seat and is paying.',
    facts: ['You learn about a bank payment only after it has happened.'],
    question: 'How do you handle slow payments like Meera\'s?',
    choices: [
      Choice(
        'sell-to-meera',
        'Sell A12 to Meera, because her money has arrived.',
        verdict: Verdict.breaks,
        result: 'Arjun pays for a seat that is gone.',
        because:
            'The site promised him A12 for 10 minutes and sent him to his bank. Breaking that promise brings back the two-fans problem.',
        onlyIf: 'Arjun finishes paying',
      ),
      Choice(
        'sell-only-if-unclaimed',
        'Sell to her only if A12 is unclaimed, else refund.',
        verdict: Verdict.fits,
        result: 'Arjun keeps A12. Meera\'s refund starts now.',
        because:
            'The sale checks and writes in one step, like the hold. Had nobody picked A12 after her hold ended, she would still have got it.',
        picture: Messages(
          'Meera pays after her hold ends',
          actors: ['Meera', 'Seats', 'Arjun'],
          signals: [
            Signal(0, 1, 'Hold A12'),
            Signal.note(1, 'Her 10 minutes end'),
            Signal(2, 1, 'Hold A12'),
            Signal(1, 2, 'Yours', tone: Tone.good),
            Signal(0, 1, 'Paid, confirm A12'),
            Signal(1, 0, 'Held by another, refund'),
          ],
        ),
      ),
      Choice(
        'no-end-once-paying',
        'Stop ending holds once a fan reaches the bank page.',
        verdict: Verdict.breaks,
        result: 'Abandoned seats stay held for good.',
        because:
            'The site cannot tell a slow bank from a closed tab, and many fans never finish.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'campsite-shows-full',
      story:
          'A campsite takes bookings online. On opening day every summer pitch shows as booked within an hour. Half of them were never paid for, and callers are told there is no room.',
      facts: [
        'Paying takes anything up to 15 minutes.',
        'Many people start a booking and give up.',
        'People who are told "full" book elsewhere the same day.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'book-after-payment',
          'Mark the pitch booked only after payment succeeds.',
          verdict: Verdict.breaks,
          result: 'Two families pay for pitch 7.',
          because:
              'Nothing keeps the pitch for the family that is busy paying.',
          onlyIf: 'two people pay for the same pitch',
        ),
        Choice(
          'nightly-cleanup',
          'Delete unpaid bookings with a job every night.',
          verdict: Verdict.costs,
          result: 'Dead bookings block pitches until night.',
          because:
              'The pitches come back overnight. By then, today\'s callers have booked elsewhere.',
        ),
        Choice(
          'expires-in-ten',
          'Count an unpaid booking as free once it is 10 minutes old.',
          verdict: Verdict.breaks,
          result: 'A family loses its pitch while paying.',
          because:
              'At minute 12 they are still paying, and the pitch has gone back on sale.',
          onlyIf: 'paying takes more than 10 minutes',
        ),
        Choice(
          'unpaid-expires',
          'Count an unpaid booking as free once it is 15 minutes old.',
          verdict: Verdict.fits,
          result: 'Unpaid pitches return after 15 minutes.',
          because:
              'A family still paying keeps its pitch. A family that gave up stops blocking it, without waiting for any job to run.',
        ),
      ],
    ),
    Scene(
      id: 'passport-form-timeout',
      story:
          'A passport office books visits online and holds a slot for 10 minutes while you fill in the form. Careful people lose their slot on the last page.',
      facts: [
        'Filling in the form takes 5 to 30 minutes.',
        'Someone still filling it in never stops for more than a few minutes.',
        'Each day\'s slots go within an hour.',
        'Many people leave the form in the first minute.',
      ],
      question: 'How should the hold work?',
      choices: [
        Choice(
          'forty-minutes-each',
          'Hold every slot for 40 minutes.',
          verdict: Verdict.costs,
          result: 'Slow typers finish. Abandoned slots sit idle.',
          because:
              'Someone who leaves in the first minute keeps a slot for 40 minutes of the one busy hour.',
        ),
        Choice(
          'extend-while-typing',
          'Extend the 10 minutes while they keep typing, up to 40.',
          verdict: Verdict.fits,
          result: 'Careful people keep their slot. Walk-aways lose theirs.',
          because:
              'Activity keeps the hold alive, and silence ends it. The cap stops one open page from keeping a slot all day.',
        ),
        Choice(
          'no-hold',
          'Hold nothing, and give the slot to whoever submits first.',
          verdict: Verdict.breaks,
          result: 'A finished form finds its slot gone.',
          because:
              'A careful person spends 30 minutes on a slot that a faster one takes in 5.',
          onlyIf: 'someone else submits for that slot first',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Stripe: manage limited inventory with Checkout',
      'https://docs.stripe.com/payments/checkout/managing-limited-inventory',
    ),
    Source(
      'PostgreSQL: how concurrent updates behave',
      'https://www.postgresql.org/docs/current/transaction-iso.html',
    ),
  ],
);
