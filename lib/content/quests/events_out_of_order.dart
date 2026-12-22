import '../concepts/architecture.dart';
import '../concepts/messaging.dart';
import '../picture.dart';
import '../quest.dart';

const _workers = ['Queue', 'Worker 1', 'Worker 2'];

const eventsOutOfOrder = Quest(
  title: 'Cancelled, then cooked anyway',
  domain: Domain.queues,
  level: 2,
  concept: messageOrdering,
  related: [messageQueue, eventDrivenArchitecture],
  scene: Scene(
    id: 'events-out-of-order',
    story:
        'A customer orders a pizza and cancels two seconds later. The app confirms the cancellation. The kitchen cooks the pizza anyway.',
    facts: [
      'The app sends "order placed", then "cancel", into one queue.',
      'Two workers each take whatever message is next.',
      'At dinner time one worker alone cannot keep up.',
    ],
    question: 'How do you stop cancelled pizzas being cooked?',
    choices: [
      Choice(
        'delay-cancels',
        'Hold each cancel for five seconds before any worker may take it.',
        verdict: Verdict.breaks,
        result: 'A slow order is still overtaken.',
        because:
            'Five seconds covers a quiet day. When saving an order takes longer, the cancel is still handled first and finds nothing to cancel.',
        onlyIf: 'the order takes over seven seconds to be saved',
        picture: Bars(
          'If saving the order takes nine seconds',
          unit: 's',
          bars: [
            Bar('Cancel held back', 2, 7),
            Bar('Worker 1 saving the order', 0, 9, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'one-worker',
        'Run a single worker, so it handles one message after another.',
        verdict: Verdict.costs,
        result: 'Right order. Dinner orders pile up.',
        because:
            'The order is saved before the cancel is even started. But one worker cannot keep up at the busiest time of the day.',
      ),
      Choice(
        'one-at-a-time-per-order',
        'Handle each order\'s messages one at a time, and different orders together.',
        verdict: Verdict.fits,
        result: 'The order is cancelled. Nothing is cooked.',
        because:
            'The queue holds back the cancel until the order is saved. The second worker carries on with other customers\' orders in the meantime.',
        picture: Messages(
          'The cancel waits for its own order',
          actors: _workers,
          signals: [
            Signal(0, 1, 'Order 52 placed'),
            Signal.note(0, 'Holds cancel 52', tone: Tone.good),
            Signal(0, 2, 'Order 53 placed'),
            Signal(1, 0, 'Order 52 saved'),
            Signal(0, 2, 'Cancel 52'),
            Signal.note(2, 'Cancels it', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Keep order only where it matters: one order\'s messages in turn, different orders side by side.',
  limit:
      'This keeps the order in which messages were sent. Two different senders writing about one order can still arrive either way round.',
  alternative:
      'If one worker can keep up with the busiest hour, run one. It is the simplest way to keep messages in order.',
  why: [
    Explanation(
      'The queue hands out messages in order. What went wrong?',
      'Handing out in order is not finishing in order. Two workers ran side by side, and the shorter job finished first.',
    ),
    Explanation(
      'How does the queue know which messages belong together?',
      'The sender labels each one, here with the order number. Amazon SQS FIFO queues call this a message group ID, and never work on two messages of one group at once.',
    ),
    Explanation(
      'What does it cost?',
      'A stuck message holds back every later message for the same order. And one order with a huge number of messages cannot be shared between workers.',
    ),
  ],
  twist: Scene(
    id: 'cancel-from-the-call-centre',
    story:
        'Phone cancellations now arrive from a call centre system through its own queue. One evening a phone cancellation is handled before the app\'s order for that pizza has been saved.',
    facts: [
      'You cannot change the call centre system.',
      'Every message carries the order number.',
      'The kitchen starts a new order as soon as it is saved.',
    ],
    question: 'What should a worker do with a cancel for an unknown order?',
    choices: [
      Choice(
        'ignore-unknown',
        'Drop the cancel, because there is no such order.',
        verdict: Verdict.breaks,
        result: 'The pizza is cooked.',
        because:
            'The order arrives moments later with nothing to say it was cancelled. The customer was told it was.',
      ),
      Choice(
        'remember-the-cancel',
        'Save the order number as cancelled, and check it when the order arrives.',
        verdict: Verdict.fits,
        result: 'The order arrives already cancelled.',
        because:
            'Now either message can come first. Checking for the mark and saving the order must happen as one step, so nothing slips between.',
        picture: Messages(
          'The cancel is remembered',
          actors: ['Call centre', 'Worker', 'Database'],
          signals: [
            Signal(0, 1, 'Cancel order 52'),
            Signal(1, 2, '52 is cancelled'),
            Signal.note(1, 'Order 52 arrives'),
            Signal(1, 2, 'Is 52 cancelled?'),
            Signal(2, 1, 'Yes, do not cook', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'try-again-later',
        'Put the cancel back in the queue and try again later.',
        verdict: Verdict.breaks,
        result: 'The pizza is cooked before the cancel returns.',
        because:
            'The cancel can only succeed once the order is saved, and by then cooking has started. A cancel with a mistyped order number would keep coming back for ever.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'door-left-unlocked',
      story:
          'An office app locks and unlocks doors. One guard taps Unlock to let a cleaner out, and a second later another guard taps Lock. Now and then the door stays unlocked. A group of workers takes the commands from one queue.',
      facts: [
        'Any guard can lock or unlock any door.',
        'There are thousands of doors. One worker cannot keep up.',
        'Sometimes a door is slow to answer, and one command takes ten seconds.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'two-second-gap',
          'Make the server wait two seconds between commands to a door.',
          verdict: Verdict.breaks,
          result: 'A slow Unlock still finishes last.',
          because:
              'The Lock arrives two seconds after the Unlock, while the Unlock is still waiting for the door to answer.',
          onlyIf: 'the Unlock takes longer than two seconds',
        ),
        Choice(
          'one-at-a-time-per-guard',
          'Run each guard\'s commands one at a time, in the order sent.',
          verdict: Verdict.breaks,
          result: 'A slow Unlock still finishes last.',
          because:
              'The two taps come from two guards, so nothing makes the Lock wait. Another worker runs it while the Unlock is still going.',
          onlyIf: 'the Unlock takes longer than a second',
        ),
        Choice(
          'one-at-a-time-per-door',
          'Run each door\'s commands one at a time, in the order sent.',
          verdict: Verdict.fits,
          result: 'The door ends up locked.',
          because:
              'Lock cannot start until Unlock has finished. Other doors are unaffected, so the workers stay busy.',
        ),
        Choice(
          'single-worker',
          'Give each floor one worker, which takes that floor\'s commands in order.',
          verdict: Verdict.costs,
          result: 'Order is kept. One slow door stalls its floor.',
          because:
              'The other doors on that floor wait behind it, although nothing is wrong with them.',
        ),
      ],
    ),
    Scene(
      id: 'delivered-then-out-for-delivery',
      story:
          'A shop shows parcel status from updates the courier sends. A customer sees "Delivered", and an hour later "Out for delivery". The courier sends failed updates again, hours late.',
      facts: [
        'You cannot change when or how the courier sends.',
        'Each update carries a step number, 1 for packed up to 5 for delivered.',
        'A parcel never goes back a step.',
      ],
      question: 'How do you show the right status?',
      choices: [
        Choice(
          'one-update-at-a-time',
          'Process the courier\'s updates one at a time, as they arrive.',
          verdict: Verdict.breaks,
          result: 'The old update still lands last.',
          because:
              'The updates are already in the wrong order when they reach you. Taking them one by one keeps that wrong order.',
        ),
        Choice(
          'keep-the-higher-step',
          'Save an update only if its step number is higher.',
          verdict: Verdict.fits,
          result: 'It stays "Delivered".',
          because:
              'The late update is step 4, lower than the saved 5, so it is ignored. The order of arrival stops mattering.',
        ),
        Choice(
          'newest-arrival-wins',
          'Stamp each update on arrival, and show the latest stamp.',
          verdict: Verdict.breaks,
          result: 'It shows "Out for delivery".',
          because:
              'The update that was sent again gets the latest stamp, although it describes an earlier moment.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Amazon SQS: the message group ID in FIFO queues',
      'https://docs.aws.amazon.com/AWSSimpleQueueService/latest/SQSDeveloperGuide/using-messagegroupid-property.html',
    ),
  ],
);
