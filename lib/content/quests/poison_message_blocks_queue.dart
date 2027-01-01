import '../concepts/messaging.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const poisonMessageBlocksQueue = Quest(
  title: 'One order stops the bakery',
  domain: Domain.queues,
  level: 1,
  concept: deadLetterQueue,
  related: [messageQueue, retriesAndBackoff, messageOrdering],
  scene: Scene(
    id: 'poison-message-blocks-queue',
    story:
        'Bakery shops send their orders to a central kitchen through a queue. One worker takes them, oldest first. Since 4 am the kitchen has received nothing. The log shows the worker starting order 318 again and again.',
    facts: [
      'The queue keeps an order until the worker says it is done.',
      'Each order can be handled on its own.',
      'Someone is on call by phone, but nobody reads the logs unprompted.',
      'Vans are loaded with bread at 6 am.',
    ],
    question: 'How should the worker treat an order that keeps failing?',
    choices: [
      Choice(
        'restart-worker',
        'Restart the worker whenever it gets stuck on an order.',
        verdict: Verdict.breaks,
        result: 'It starts order 318 and fails again.',
        because:
            'The order was never marked done, so the queue hands it over first. A fresh worker runs the same code on the same order.',
        picture: Messages(
          'The same order comes straight back',
          actors: ['Queue', 'Worker'],
          signals: [
            Signal(0, 1, 'Order 318'),
            Signal.note(1, 'Fails, restarts', tone: Tone.bad),
            Signal(0, 1, 'Order 318'),
            Signal.note(1, 'Fails, restarts', tone: Tone.bad),
            Signal.note(0, 'Order 319 still waiting', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'wait-longer',
        'Have the worker pause longer each time, then try the same order again.',
        verdict: Verdict.breaks,
        result: 'Fewer attempts. The other orders still wait.',
        because:
            'Waiting helps when trouble passes by itself. This order fails the same way an hour later, and it still holds the front of the line.',
      ),
      Choice(
        'log-and-drop',
        'Log the error, mark the order done and take the next one.',
        verdict: Verdict.breaks,
        result: 'The line moves. One shop gets no bread.',
        because:
            'The queue deletes order 318. The only trace is a line in a log, so nobody phones the shop or fixes the order before 6.',
      ),
      Choice(
        'set-aside-and-call',
        'After five failures, move it to a separate queue and phone someone.',
        verdict: Verdict.fits,
        result: 'Other orders flow. Order 318 is kept.',
        because:
            'The broken order stops blocking after five tries. It is not lost, and a person hears about it while there is still time to act.',
        picture: Messages(
          'Five tries, then out of the way',
          actors: ['Queue', 'Worker', 'On call'],
          signals: [
            Signal(0, 1, 'Order 318, fifth try'),
            Signal.note(1, 'Fails again', tone: Tone.bad),
            Signal.note(1, 'Moves 318 aside'),
            Signal(1, 2, '318 is set aside', tone: Tone.good),
            Signal(0, 1, 'Order 319', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Limit the tries. Put a message that keeps failing where someone will see it, and let the rest through.',
  limit:
      'If later messages build on the failed one, letting them pass can leave wrong data behind.',
  alternative:
      'If a failed message can be thrown away, such as one page view, log it and move on. A second queue would only need looking after.',
  why: [
    Explanation(
      'What could make one order fail every time?',
      'Something in it the code never expected, such as a quantity of minus one or a product that was deleted. The same input goes into the same code, so it fails the same way.',
    ),
    Explanation(
      'Why five tries and not one?',
      'A first failure can be a network blip, and a few tries get past it. Amazon SQS lets you set this number, and warns that a very low one moves messages aside too easily.',
    ),
    Explanation(
      'What happens to the order that was set aside?',
      'A person finds the cause, fixes it and sends the order again. The usual name for this place is a dead-letter queue. If nobody watches it, orders are lost there, only more slowly.',
    ),
  ],
  twist: Scene(
    id: 'flour-count-set-aside',
    story:
        'The same worker applies stock changes in order. For flour it gets "count is 40 sacks", then "add 10", then "use 5". The first message fails every time.',
    facts: [
      'Changes for one ingredient must be applied in order.',
      'Different ingredients do not affect each other.',
    ],
    question: 'What should happen after five failures?',
    choices: [
      Choice(
        'set-aside-one',
        'Set aside that one message and apply everything behind it.',
        verdict: Verdict.breaks,
        result: 'The flour count is wrong.',
        because:
            'The 10 and the 5 are applied to the old number instead of 40. Nothing crashes, so the wrong count looks like any other.',
      ),
      Choice(
        'stop-the-queue',
        'Stop the whole queue until someone fixes the message.',
        verdict: Verdict.costs,
        result: 'Counts stay right. Every ingredient stops updating.',
        because:
            'Sugar, salt and yeast had nothing wrong with them, yet they go stale until the flour message is fixed.',
      ),
      Choice(
        'hold-that-ingredient',
        'Set it aside, hold later flour changes, and apply the rest.',
        verdict: Verdict.fits,
        result: 'Flour waits. Everything else stays current.',
        because:
            'Order matters only within one ingredient. The worker notes that flour is on hold, and applies all three changes in order after the fix.',
        picture: Holders('Only flour waits', [
          Holder('Held for a person', [
            'Flour: count is 40',
            'Flour: add 10',
            'Flour: use 5',
          ], tone: Tone.bad),
          Holder('Applied as usual', ['Sugar, salt, yeast'], tone: Tone.good),
        ]),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'damaged-photo-crashes-workers',
      story:
          'A wedding site makes small copies of each uploaded photo. Four workers share one queue. All night, workers have been crashing and restarting. Every crash log names the same file.',
      facts: [
        'The crash kills the whole worker, so none of its error handling runs.',
        'The queue counts how often it has handed out each file.',
      ],
      question: 'How do you stop it?',
      choices: [
        Choice(
          'count-in-worker',
          'Catch the error in each worker, and skip a file after three failures.',
          verdict: Verdict.breaks,
          result: 'The crashes carry on.',
          because:
              'The worker dies before the error can be caught, so no failure is ever counted and the file is never skipped.',
        ),
        Choice(
          'more-workers',
          'Run twelve workers, so some are always free for other photos.',
          verdict: Verdict.breaks,
          result: 'The file now crashes twelve workers in turn.',
          because:
              'Other photos may get through sooner, but the file is still handed out again after every crash, for ever.',
        ),
        Choice(
          'queue-moves-it',
          'Let the queue move a file aside after three deliveries.',
          verdict: Verdict.fits,
          result: 'Three crashes, then quiet. The file is kept.',
          because:
              'The queue\'s count survives the crash. After the third time it puts the file in a separate queue for a person to inspect.',
        ),
      ],
    ),
    Scene(
      id: 'good-addresses-set-aside',
      story:
          'A courier app checks each new address with a map service. After three quick failures a worker moves the address to a side queue. Today 4,000 perfectly good addresses are sitting there.',
      facts: [
        'The map service was down for ten minutes this morning.',
        'A bad address gets the reply "not found". An outage gets no reply.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'more-quick-tries',
          'Allow 20 quick tries before an address is moved aside.',
          verdict: Verdict.breaks,
          result: 'Good addresses are still moved aside.',
          because:
              'Twenty quick tries are over in seconds and the outage lasted ten minutes. The map service also gets many more calls while it is down.',
        ),
        Choice(
          'no-side-queue',
          'Remove the side queue and retry every address until it works.',
          verdict: Verdict.breaks,
          result: 'Bad addresses are retried for ever.',
          because:
              'The outage is handled, but an address that does not exist never succeeds. It takes up a worker again and again.',
        ),
        Choice(
          'wait-out-outages',
          'Move aside only "not found". With no reply, wait and try again.',
          verdict: Verdict.fits,
          result: 'Only bad addresses are moved aside.',
          because:
              'The two failures mean different things. One is wrong for good, the other passes, so only the first should count against the message.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Amazon SQS: using dead-letter queues',
      'https://docs.aws.amazon.com/AWSSimpleQueueService/latest/SQSDeveloperGuide/sqs-dead-letter-queues.html',
    ),
  ],
);
