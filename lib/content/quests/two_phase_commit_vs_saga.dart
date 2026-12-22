import '../concepts/distributed_systems.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Your app', 'Airline', 'Hotel', 'Cars'];

const twoPhaseCommitVsSaga = Quest(
  title: 'Flight booked, no car',
  domain: Domain.payments,
  level: 3,
  concept: sagaPattern,
  related: [twoPhaseCommit, idempotency],
  scene: Scene(
    id: 'two-phase-commit-vs-saga',
    story:
        'A travel site sells a flight, a room and a car as one trip, booked in that order. When there is no car, some customers are left with a flight and room they paid for.',
    facts: [
      'Each company has its own database. Its API offers "book" and "cancel", nothing else.',
      'Cancelling is free for 24 hours.',
      'Your server can restart halfway through a booking.',
    ],
    question: 'How do you avoid leaving half a trip behind?',
    choices: [
      Choice(
        'all-get-ready',
        'Ask all three to get ready, and book only if all agree.',
        verdict: Verdict.breaks,
        result: 'The companies cannot "get ready".',
        because:
            'There is no such call. A booking is made as soon as they accept it, so you cannot hold three open and decide later.',
      ),
      Choice(
        'retry-the-car',
        'Keep retrying the car booking until the company says yes.',
        verdict: Verdict.breaks,
        result: 'The trip waits for a car that does not exist.',
        because:
            'Retries help with a dropped connection. "No cars" is an answer, and asking again gets the same one while the flight and room stay paid.',
      ),
      Choice(
        'cancel-in-request',
        'If a booking fails, cancel the earlier ones in the same request.',
        verdict: Verdict.breaks,
        result: 'A flight nobody remembers stays booked.',
        because:
            'Only that request knows what it booked. A restart wipes that, and a cancel that times out is never tried again.',
        onlyIf: 'the server restarts or a cancel fails',
        picture: Messages(
          'The server restarts after two bookings',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Book flight'),
            Signal(1, 0, 'Booked'),
            Signal(0, 2, 'Book room'),
            Signal(2, 0, 'Booked'),
            Signal.note(0, 'Restarts', tone: Tone.bad),
            Signal.note(1, 'Still booked', tone: Tone.bad),
            Signal.note(2, 'Still booked', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'record-and-undo',
        'Save each step before you take it, and cancel finished ones from that record.',
        verdict: Verdict.fits,
        result: 'No car, so flight and room are cancelled.',
        because:
            'The record survives a restart. A worker reads it, sees what was booked and keeps asking each company to cancel until it confirms.',
        picture: Messages(
          'The car is refused',
          actors: _actors,
          signals: [
            Signal.note(0, 'Saves the plan'),
            Signal(0, 1, 'Book flight'),
            Signal(0, 2, 'Book room'),
            Signal(0, 3, 'Book car'),
            Signal(3, 0, 'No cars', tone: Tone.bad),
            Signal.note(0, 'Saves: no car'),
            Signal.note(0, 'Restarts', tone: Tone.bad),
            Signal(0, 2, 'Cancel room', tone: Tone.good),
            Signal(0, 1, 'Cancel flight', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'When one transaction cannot cover every step, save your progress and undo finished steps after a failure.',
  limit:
      'A cancel is a new action, not a rewind. Until it runs, the booking is real. If a cancel keeps failing, the free 24 hours can run out.',
  alternative:
      'If every step writes to one database, one ordinary transaction does all of this, and there is nothing to undo.',
  why: [
    Explanation(
      'Do databases not offer a "get ready" step?',
      'Some do. It is called two-phase commit, and PostgreSQL has it. Every side must support it, and each keeps its locks while it waits for the final word. A travel API gives you neither.',
    ),
    Explanation(
      'What if a restart hits before the answer is saved?',
      'The record says you asked, not what happened. If the company lets you send your own reference, save it before the call and use it to cancel. If not, someone has to check with the company.',
    ),
    Explanation(
      'What if a cancel never succeeds?',
      'The record still says it is owed. After a few tries, raise it to a person, while the free 24 hours are still running.',
    ),
    Explanation(
      'Does the customer see a half-booked trip?',
      'They can. Show it as "booking in progress" until every step has an answer, so nobody plans around a flight that may be cancelled.',
    ),
  ],
  twist: Scene(
    id: 'trip-with-theatre-tickets',
    story:
        'Trips now include theatre tickets. Once bought, they cannot be returned. Shows often sell out, and so do rooms and cars.',
    facts: [
      'Flights, rooms and cars are still free to cancel for 24 hours.',
      'Buying a ticket takes one call, which succeeds or says "sold out".',
    ],
    question: 'When do you buy the tickets?',
    choices: [
      Choice(
        'tickets-first',
        'First, so you know there are seats before booking anything else.',
        verdict: Verdict.breaks,
        result: 'You own tickets for a trip that failed.',
        because:
            'The tickets cannot be undone, so every later failure costs their full price.',
        onlyIf: 'a later booking fails',
      ),
      Choice(
        'tickets-last',
        'Last, after the flight, room and car are booked.',
        verdict: Verdict.fits,
        result: 'A failed trip never leaves tickets behind.',
        because:
            'If anything earlier fails, nothing has been bought that you cannot undo. If the show is sold out, the rest can still be cancelled.',
        picture: Messages(
          'The show is sold out',
          actors: ['Your app', 'Bookings', 'Theatre'],
          signals: [
            Signal(0, 1, 'Flight, room, car'),
            Signal(1, 0, 'All booked'),
            Signal(0, 2, 'Buy tickets'),
            Signal(2, 0, 'Sold out', tone: Tone.bad),
            Signal(0, 1, 'Cancel all three', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'all-at-once',
        'At the same moment as the other three, to finish sooner.',
        verdict: Verdict.breaks,
        result: 'Tickets are bought while something else fails.',
        because:
            'You buy the tickets before you know whether the rest will be booked.',
        onlyIf: 'the tickets succeed and another booking fails',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'refund-call-times-out',
      story:
          'A gym sign-up charges ₹3,000, then orders a ₹500 welcome kit. The kit is out of stock, so the server asks for ₹500 back. That call times out.',
      facts: [
        'A timeout does not say whether the refund happened.',
        'The payment company refunds once per key, however often you ask.',
      ],
      question: 'What should happen to the refund?',
      choices: [
        Choice(
          'log-and-move-on',
          'Log the error and finish the sign-up.',
          verdict: Verdict.breaks,
          result: 'No kit, and no ₹500 back.',
          because:
              'Nothing will ask again. The sign-up looks finished, so nobody looks until the member complains.',
          onlyIf: 'the refund did not happen',
        ),
        Choice(
          'save-refund-as-owed',
          'Save "refund owed" and retry with the same key until confirmed.',
          verdict: Verdict.fits,
          result: 'One refund, however often you ask.',
          because:
              'The saved note survives restarts, and the key makes asking again safe. The note is cleared only when the refund is confirmed.',
        ),
        Choice(
          'retry-with-new-key',
          'Try again with a new key until a call succeeds.',
          verdict: Verdict.breaks,
          result: 'The member can get ₹500 back twice.',
          because:
              'A new key tells the payment company this is a different refund, so it pays again.',
          onlyIf: 'the first call did go through',
        ),
      ],
    ),
    Scene(
      id: 'points-rewound-too-far',
      story:
          'A bakery order adds 100 loyalty points, then books delivery. Delivery fails ten minutes later. The customer has meanwhile earned 40 points in the shop.',
      facts: [
        'The balance was 500 before the order.',
        'Customers can earn and spend points while an order is in progress.',
      ],
      question: 'How do you undo the order\'s points?',
      choices: [
        Choice(
          'restore-old-balance',
          'Set the balance back to the 500 saved before the order.',
          verdict: Verdict.breaks,
          result: 'The 40 points from the shop vanish.',
          because:
              'Putting back an old value also throws away everything that happened after it was saved.',
        ),
        Choice(
          'subtract-what-was-added',
          'Subtract 100, as a new entry that names the order.',
          verdict: Verdict.fits,
          result: '540 points, which is right.',
          because:
              'It reverses only what this order did. The 40 from the shop stays, and the history shows both the 100 and its return.',
        ),
        Choice(
          'freeze-balance',
          'Block point changes until delivery, and put back the old balance if it fails.',
          verdict: Verdict.costs,
          result: 'Customers cannot use points for hours.',
          because:
              'Putting back the old number is then safe, but a shopper at the counter is refused while a delivery is out.',
          onlyIf: 'a delivery takes hours',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Microsoft: saga design pattern',
      'https://learn.microsoft.com/en-us/azure/architecture/patterns/saga',
    ),
    Source(
      'PostgreSQL: PREPARE TRANSACTION',
      'https://www.postgresql.org/docs/current/sql-prepare-transaction.html',
    ),
  ],
);
