import '../concepts/messaging.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const queueBackpressureFlood = Quest(
  title: 'Dinner for a departed train',
  domain: Domain.queues,
  level: 1,
  concept: backpressure,
  related: [messageQueue, gracefulDegradation],
  scene: Scene(
    id: 'queue-backpressure-flood',
    story:
        'A food app sells dinners to train passengers, who order 45 minutes before their train stops. Tonight is a festival. The app keeps saying "Order placed", but by 8 pm dinners reach the platform after the train has left.',
    facts: [
      'The kitchen cooks 100 meals an hour and cannot add cooks or stoves tonight.',
      'Once a stove takes an order, cooking it and getting it to the platform takes 20 minutes.',
      'Orders come in at 150 an hour from 6 pm to 10 pm.',
      'A passenger who is refused at once can still buy food elsewhere.',
    ],
    question: 'What do you change?',
    choices: [
      Choice(
        'longer-queue',
        'Give the order queue far more room, so no order is ever lost.',
        verdict: Verdict.breaks,
        result: 'Orders kept. By 10 pm, two hours behind.',
        because:
            'Room was never the problem. Each hour brings 50 more orders than the kitchen can cook, so the line grows for as long as the rush lasts.',
        picture: Bars(
          'Minutes from order to platform keep growing',
          unit: 'min',
          bars: [
            Bar.amount('Ordered at 7 pm', 50, tone: Tone.bad),
            Bar.amount('Ordered at 8 pm', 80, tone: Tone.bad),
            Bar.amount('Ordered at 9 pm', 110, tone: Tone.bad),
            Bar.amount('Ordered at 10 pm', 140, tone: Tone.bad),
          ],
          limit: Limit('Train arrives', 45),
        ),
      ),
      Choice(
        'more-order-servers',
        'Add more servers that take orders off the queue and pass them to the kitchen.',
        verdict: Verdict.breaks,
        result: 'The line moves into the kitchen. Dinners stay late.',
        because:
            'Servers only carry orders. The stoves still finish 100 meals an hour, so the extra orders wait on a kitchen screen instead.',
      ),
      Choice(
        'refuse-at-door',
        'Refuse a new order when its dinner could not reach the train in time.',
        verdict: Verdict.fits,
        result: 'Accepted dinners make the train. Others hear no.',
        because:
            'The app stops at 40 waiting orders, so a dinner takes at most 44 minutes. While the line is full, about one order in three is turned away, at once.',
        picture: Bars(
          'The line stops growing at 40 orders',
          unit: 'min',
          bars: [
            Bar.amount('Ordered at 7 pm', 44, tone: Tone.good),
            Bar.amount('Ordered at 8 pm', 44, tone: Tone.good),
            Bar.amount('Ordered at 9 pm', 44, tone: Tone.good),
            Bar.amount('Ordered at 10 pm', 44, tone: Tone.good),
          ],
          limit: Limit('Train arrives', 45),
        ),
      ),
      Choice(
        'cancel-when-picked',
        'Accept everything, and cancel an order when a cook picks it up too late.',
        verdict: Verdict.breaks,
        result: 'One passenger in three gets no dinner.',
        because:
            'No stove cooks for a missed train. But those passengers have paid and waited, and hear no only when it is too late to buy food elsewhere.',
      ),
    ],
  ),
  takeaway:
      'When work keeps arriving faster than you can do it, turn some away at the door, early enough to matter.',
  limit:
      'It works only if the sender can take no for an answer. A sender that retries at once turns every refusal into more work.',
  alternative:
      'For a short burst, such as ten busy minutes, keep every order in the queue. The kitchen catches up before any train arrives.',
  why: [
    Explanation(
      'Why did the app keep saying "Order placed"?',
      'The server only had to write the order into the queue, and that worked every time. Nothing in that step asks how long the kitchen will take.',
    ),
    Explanation(
      'Where does the number 40 come from?',
      'Cooking and carrying take 20 of the 45 minutes, so an order can wait 25. At 100 an hour, 40 orders is 24 minutes of waiting. If a stove breaks and the speed drops to 60, the limit drops to 24 orders.',
    ),
    Explanation(
      'Is turning people away not losing sales?',
      'Those sales were already lost. The kitchen cooks 100 an hour either way. The choice is between telling the others now, or taking their money and refunding it later.',
    ),
    Explanation(
      'What is this idea called?',
      'Backpressure. The slow part tells the part before it to slow down or stop, instead of quietly piling up work. Here the speed of the stoves decides what the app may promise.',
    ),
  ],
  twist: Scene(
    id: 'dinners-for-a-later-train',
    story:
        'At 8 pm, about 100 passengers want dinner for trains that stop between midnight and 1 am. The rush ends at 10 pm and the kitchen stays open. The app refuses them, because 40 orders are already waiting.',
    facts: ['After 11 pm the kitchen has nothing to cook.'],
    question: 'What should the app do with these orders?',
    choices: [
      Choice(
        'same-limit-for-all',
        'Keep refusing them. Forty waiting orders is the limit for everyone.',
        verdict: Verdict.costs,
        result: 'Early trains are safe. Late sales are lost.',
        because:
            'The stoves stand empty from 11 pm, while people who wanted dinner then were told the kitchen was full.',
      ),
      Choice(
        'join-the-line',
        'Accept them into the same line, cooked in the order they arrive.',
        verdict: Verdict.breaks,
        result: 'Midnight dinners cooked early. Other trains are missed.',
        because:
            'Each one goes ahead of later orders whose trains are 45 minutes away. The kitchen spends the rush on food nobody needs for hours.',
      ),
      Choice(
        'book-the-quiet-hour',
        'Book them into the quiet hour, up to what it can cook.',
        verdict: Verdict.fits,
        result: 'Both groups get dinner on time.',
        because:
            'The rush line stays short, and late orders use stoves that would be idle. That hour needs its own limit, about 100 meals.',
        picture: Holders('Two lines, each with its own limit', [
          Holder('Rush line', ['At most 40 waiting', 'Cooked now']),
          Holder('After 11 pm', [
            'At most 100 booked',
            'Cooked then',
          ], tone: Tone.good),
        ]),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'milk-records-fill-memory',
      story:
          'A dairy loads two million milk records from a file each night. A program reads the file and queues each row for the database. Tonight the queue ran out of memory and crashed at row 900,000.',
      facts: [
        'The program reads 20,000 rows a second. The database saves 2,000 a second.',
        'The load has eight hours, and every row must be saved.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'double-memory',
          'Move the queue to a machine with twice the memory.',
          verdict: Verdict.breaks,
          result: 'It crashes later, near row 1,800,000.',
          because:
              'Rows still arrive ten times faster than they leave. Twice the room holds twice as many rows, which is still short of the whole file.',
        ),
        Choice(
          'skip-when-full',
          'Give the queue a size limit, and skip rows while it is full.',
          verdict: Verdict.breaks,
          result: 'Most later rows are never saved.',
          because:
              'The program reads far faster than the database saves, so a full queue stays nearly full while the rest of the file goes past.',
        ),
        Choice(
          'reader-waits',
          'Give the queue a size limit, and stop reading while it is full.',
          verdict: Verdict.fits,
          result: 'Every row saved, in about 17 minutes.',
          because:
              'The file is not going anywhere. The program now reads only as fast as rows leave the queue, so memory stays flat.',
        ),
      ],
    ),
    Scene(
      id: 'bus-map-falls-behind',
      story:
          'A school app shows parents where each bus is. By 8 am the dots on the map are six minutes behind and slipping further. The server that draws the map is flat out.',
      facts: [
        '500 buses each send their position every second. The server handles 200 positions a second.',
        'Parents need only where the bus is now, at most ten seconds old.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'more-room',
          'Give the queue more room so that no position is lost.',
          verdict: Verdict.breaks,
          result: 'The map falls further behind.',
          because:
              '300 more positions pile up every second. Each is drawn in turn, long after the bus has left that spot.',
        ),
        Choice(
          'refuse-new',
          'Give the queue a size limit, and refuse new positions while it is full.',
          verdict: Verdict.breaks,
          result: 'Old positions are drawn, fresh ones thrown away.',
          because:
              'The limit protects memory, but it keeps exactly the data nobody wants and turns away the data parents are waiting for.',
        ),
        Choice(
          'latest-only',
          'Keep only the newest waiting position for each bus.',
          verdict: Verdict.fits,
          result: 'Every dot is a few seconds old at most.',
          because:
              'At most 500 positions wait, one per bus. At 200 a second the server gets round them all in two and a half seconds.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Amazon Builders\' Library: Avoiding insurmountable queue backlogs',
      'https://aws.amazon.com/builders-library/avoiding-insurmountable-queue-backlogs/',
    ),
  ],
);
