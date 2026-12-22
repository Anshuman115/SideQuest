import '../concepts/messaging.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const orderSavedEventLost = Quest(
  title: 'The order nobody heard about',
  domain: Domain.queues,
  level: 3,
  concept: transactionalOutbox,
  related: [messageQueue, atLeastOnceDelivery, idempotency],
  scene: Scene(
    id: 'order-saved-event-lost',
    story:
        'A furniture shop takes an order for a sofa. The order is saved, but no email goes out and the sofa still shows as in stock. This happens a few times a week, always while servers are being updated.',
    facts: [
      'The server saves the order, then puts a message on a queue.',
      'Email and stock only act on that message.',
      'One database transaction can save several rows, but cannot include the queue.',
      'Many sofas are one of a kind.',
    ],
    question: 'How do you get every saved order announced?',
    choices: [
      Choice(
        'retry-the-send',
        'Retry the send up to ten times if the queue does not answer.',
        verdict: Verdict.breaks,
        result: 'A stopped server retries nothing.',
        because:
            'The retries live in the server\'s memory. When it stops, the order is saved and nothing anywhere says a message is still owed.',
        picture: Messages(
          'The server stops between the two steps',
          actors: ['Server', 'Database', 'Queue'],
          signals: [
            Signal(0, 1, 'Save order'),
            Signal(1, 0, 'Saved'),
            Signal.note(0, 'Stops here', tone: Tone.bad),
            Signal.note(2, 'Hears nothing', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'send-first',
        'Send the message first, and save the order after that.',
        verdict: Verdict.breaks,
        result: 'An email for an order that does not exist.',
        because:
            'The gap is still there, turned around. The queue hears about a sofa sale that the database never recorded.',
        onlyIf: 'the server stops, or the save fails, after the send',
      ),
      Choice(
        'save-message-with-order',
        'Save the message with the order, and let a separate process send it.',
        verdict: Verdict.fits,
        result: 'Every saved order is announced, even after restarts.',
        because:
            'Order and message are saved in one transaction, or neither is. The sender picks up whatever is still unsent, so a restart only delays it.',
        picture: Messages(
          'The message waits in the database',
          actors: ['Server', 'Database', 'Sender', 'Queue'],
          signals: [
            Signal(0, 1, 'Order + message'),
            Signal.note(0, 'Stops', tone: Tone.bad),
            Signal(2, 1, 'Anything unsent?'),
            Signal(1, 2, 'Sofa order'),
            Signal(2, 3, 'Sofa order', tone: Tone.good),
            Signal(2, 1, 'Mark as sent'),
          ],
        ),
      ),
      Choice(
        'nightly-check',
        'Each night, find orders with no email and send their messages again.',
        verdict: Verdict.costs,
        result: 'All found, up to a day late.',
        because:
            'Nothing is lost for good. But until the night run the sofa shows in stock, so someone else can buy the same one.',
      ),
    ],
  ),
  takeaway:
      'Save what must be sent in the same transaction as the change, and send it from there.',
  limit:
      'The sender can send a message twice, so whatever receives it has to cope with repeats.',
  alternative:
      'If losing a message now and then does no harm, such as a page view count, send it straight from the server and skip the extra table.',
  why: [
    Explanation(
      'Why does it happen during updates?',
      'An update stops old servers. One that stops after the save and before the send leaves an order and no message. A crash does the same. Updates only make it frequent.',
    ),
    Explanation(
      'How does the sender know what to send?',
      'It reads rows not yet marked as sent, oldest first, every second or so. The table of waiting messages is called an outbox, and the design a transactional outbox.',
    ),
    Explanation(
      'What does it cost?',
      'One more row for each order, one more process to run and watch, and a short delay before the email. Old sent rows need deleting.',
    ),
  ],
  twist: Scene(
    id: 'one-sofa-counted-twice',
    story:
        'The sender puts a sofa order on the queue, then crashes before marking the row as sent. After restarting it sends the order again. The stock count has now dropped by two.',
    facts: [
      'Every message carries the order number.',
      'The stock service has its own database.',
    ],
    question: 'How do you keep the count right?',
    choices: [
      Choice(
        'mark-before-send',
        'Mark the row as sent before sending the message.',
        verdict: Verdict.breaks,
        result: 'The stock service never hears of it.',
        because: 'The row says sent, but the message never left.',
        onlyIf: 'the sender crashes between the two steps',
      ),
      Choice(
        'remember-order-number',
        'Have stock save each order number with its count change.',
        verdict: Verdict.fits,
        result: 'One sofa taken, however often it arrives.',
        because:
            'The number and the new count are saved together. A repeat finds its order number already there and changes nothing.',
        picture: Messages(
          'The second copy is recognised',
          actors: ['Sender', 'Stock', 'Stock data'],
          signals: [
            Signal(0, 1, 'Sofa, order 81'),
            Signal(1, 2, 'Take 1, save 81'),
            Signal(0, 1, 'Sofa, order 81 again'),
            Signal(1, 2, 'Is 81 saved?'),
            Signal(2, 1, 'Yes, change nothing', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'ignore-recent-repeat',
        'Skip a sofa sale to the same customer within one hour.',
        verdict: Verdict.breaks,
        result: 'A real second sofa goes uncounted.',
        because:
            'The rule cannot tell a repeat from a customer who wants two. A repeat that comes after an hour also gets through.',
        onlyIf: 'someone buys two, or the repeat is late',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'fee-paid-no-bus-pass',
      story:
          'A school app records a bus fee as paid, then messages the transport service to issue a pass. Every few weeks a paid pupil has no pass. Each time, a server had restarted just after the payment.',
      facts: ['The school database and the queue cannot share a transaction.'],
      question: 'What do you change?',
      choices: [
        Choice(
          'send-before-commit',
          'Send the message inside the payment transaction, just before saving finishes.',
          verdict: Verdict.breaks,
          result: 'A pass can go out for an unsaved fee.',
          because:
              'The database rolls back, but it cannot call back a message that has left.',
          onlyIf: 'the save fails after the send',
        ),
        Choice(
          'sturdier-queue',
          'Move to a queue that keeps every message on three machines.',
          verdict: Verdict.breaks,
          result: 'Pupils still miss their passes.',
          because:
              'The missing messages never reached any queue. The server stopped while they were still its own job.',
        ),
        Choice(
          'save-pass-request',
          'Save a pass request with the payment, and send from that.',
          verdict: Verdict.fits,
          result: 'Every paid pupil gets a pass.',
          because:
              'The request is saved exactly when the payment is. A sender reads requests that are still open, so a restart cannot lose one.',
        ),
      ],
    ),
    Scene(
      id: 'food-cooked-no-rider',
      story:
          'A food delivery app stores each order as one document, then tells the rider service. Now and then a server dies in between. The food gets cooked and no rider comes.',
      facts: [
        'The database saves one document completely or not at all.',
        'It cannot save two documents as one step.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'second-document',
          'Save a "call a rider" note as a second document after the order.',
          verdict: Verdict.breaks,
          result: 'Some orders still get no rider.',
          because:
              'It is the same gap as before. The order is safe, but nothing says it needs a rider.',
          onlyIf: 'the server dies between the two saves',
        ),
        Choice(
          'note-inside-order',
          'Put a "rider not called" mark in the order, and send from that.',
          verdict: Verdict.fits,
          result: 'Every saved order gets a rider request.',
          because:
              'One save covers both. A sender finds marked orders, tells the rider service, then removes the mark.',
        ),
        Choice(
          'rider-first',
          'Tell the rider service first, and save the order after that.',
          verdict: Verdict.breaks,
          result: 'Riders arrive for orders that do not exist.',
          because: 'The rider is on the way, and the kitchen has no order.',
          onlyIf: 'the server dies or the save fails in between',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'microservices.io: transactional outbox',
      'https://microservices.io/patterns/data/transactional-outbox.html',
    ),
  ],
);
