import '../concepts/messaging.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Payments', 'Server', 'Database'];

const webhookExactlyOnceIllusion = Quest(
  title: 'One payment, sixty days',
  domain: Domain.payments,
  level: 1,
  concept: atLeastOnceDelivery,
  related: [idempotency, transactionalOutbox, exactlyOnceSemantics],
  scene: Scene(
    id: 'webhook-exactly-once-illusion',
    story:
        'A climbing gym sells 30-day passes. The payment company sends your server a "paid" notice, and the server adds the days. One member paid once and now has 60 days. The logs show the same notice arriving twice, ten minutes apart.',
    facts: [
      'Until the company hears "got it", it sends the notice again, for up to three days.',
      'A resent notice keeps the same notice ID.',
      'Releases restart your servers, sometimes in the middle of a request.',
    ],
    question: 'How do you give each payment 30 days, once?',
    choices: [
      Choice(
        'reply-first',
        'Reply "got it" as soon as the notice arrives, then add the days.',
        verdict: Verdict.breaks,
        result: 'A member pays and gets no days.',
        because:
            'The company heard "got it", so it never sends that notice again. Repeats can still happen too, because that quick reply can be lost on the way.',
        onlyIf: 'the server restarts after replying and before saving',
        picture: Messages(
          'The server restarts just after replying',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Paid, notice N7'),
            Signal(1, 0, 'Got it'),
            Signal.note(1, 'Restarts', tone: Tone.bad),
            Signal.note(2, 'Days never added', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'ids-in-memory',
        'Keep the handled notice IDs in the server\'s memory, and skip those.',
        verdict: Verdict.breaks,
        result: 'The pass grows to 60 days again.',
        because:
            'A restart empties the list, and a second server never had it. A resend can arrive days after the first copy.',
        onlyIf: 'the resend reaches a restarted or different server',
        picture: Messages(
          'A release happens between the two copies',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Paid, notice N7'),
            Signal(1, 2, 'Add 30 days'),
            Signal.lost(1, 0, 'Got it'),
            Signal.note(1, 'Restarts, forgets N7', tone: Tone.bad),
            Signal(0, 1, 'Paid, notice N7'),
            Signal(1, 2, 'Add 30 days again', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'id-and-days-together',
        'Save the days and notice ID together, unless that ID is already saved. Then reply.',
        verdict: Verdict.fits,
        result: '30 days, however often the notice arrives.',
        because:
            'The ID and the days are saved together or not at all. A resend finds the ID, changes nothing and gets the "got it" the company was waiting for.',
        picture: Messages(
          'The first "got it" is lost',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Paid, notice N7'),
            Signal(1, 2, 'Save N7 and 30 days'),
            Signal.lost(1, 0, 'Got it'),
            Signal(0, 1, 'Paid, notice N7'),
            Signal(1, 2, 'Is N7 saved?'),
            Signal(2, 1, 'Yes'),
            Signal(1, 0, 'Got it', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Expect every notice to arrive again. Save its ID with its effect, so a repeat changes nothing.',
  limit:
      'This protects only what lives in that database. An email, a text or a call to another company cannot join the transaction.',
  alternative:
      'If a notice only sets a value, such as "order 12 is paid", and an older notice can never arrive after a newer one, applying it twice is already harmless.',
  why: [
    Explanation(
      'Why would the company send it twice?',
      'It only knows what it hears. A slow or lost reply looks the same as a server that never got the notice. Sending again is the safe choice, because staying quiet could mean you never learn about a payment.',
    ),
    Explanation(
      'What if both copies arrive at the same moment?',
      'Give the notice ID a unique rule in the database. Both transactions try to insert it, only one can, and the other one adds no days.',
    ),
    Explanation(
      'What if saving fails halfway?',
      'Nothing is saved, neither the ID nor the days. Your server replies with an error, and the next resend starts from a clean slate.',
    ),
    Explanation(
      'Can the server reply before doing the work?',
      'Yes, if it first saves the notice somewhere that survives a restart, such as a queue on disk. Stripe advises this. The worker behind the queue can still see a notice twice, so it checks the ID the same way.',
    ),
  ],
  twist: Scene(
    id: 'door-code-after-paying',
    story:
        'The days now come out right. Each new pass also needs a door code from a lock company, asked for over the internet. Servers still restart in the middle of requests.',
    facts: [
      'The lock company makes one code per reference number, however often you ask.',
      'Its service is sometimes down for an hour.',
      'A member who pays at the desk wants the days right away.',
    ],
    question: 'How does every paid member get a code?',
    choices: [
      Choice(
        'call-inside-transaction',
        'Ask for the code inside the transaction that saves the days.',
        verdict: Verdict.costs,
        result: 'While the lock service is down, no days appear.',
        because:
            'The transaction cannot finish until the call does. Resends finish the job later, but a member who has paid stands at the desk with no pass.',
        onlyIf: 'the lock service is slow or down',
      ),
      Choice(
        'call-after-saving',
        'Save the days and notice ID first, then ask for the code, then reply.',
        verdict: Verdict.breaks,
        result: 'A paid member never gets a code.',
        because:
            'The resend finds the notice ID already saved and skips the whole job, including the code.',
        onlyIf: 'the call fails or the server restarts after saving',
        picture: Messages(
          'The server restarts after saving',
          actors: ['Server', 'Database', 'Locks'],
          signals: [
            Signal(0, 1, 'Save N7 and 30 days'),
            Signal.note(0, 'Restarts', tone: Tone.bad),
            Signal.note(0, 'Resend: N7 saved, skip'),
            Signal.note(2, 'Never asked', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'code-to-do-row',
        'Save a "needs code" row with the days. A worker asks until done.',
        verdict: Verdict.fits,
        result: 'Days at once. The code follows.',
        because:
            'The row is saved with the days or not at all, so no member is forgotten. The worker may ask twice, but the same reference gives the same code.',
        picture: Messages(
          'The lock service is down at first',
          actors: ['Database', 'Worker', 'Locks'],
          signals: [
            Signal.note(0, 'Days + "needs code"'),
            Signal(0, 1, 'N7 needs a code'),
            Signal.lost(1, 2, 'Code for N7?'),
            Signal(1, 2, 'Code for N7? Again'),
            Signal(2, 1, 'Code 4821', tone: Tone.good),
            Signal(1, 0, 'Save code 4821', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'greenhouse-overheats',
      story:
          'A greenhouse app sends "2° warmer" to a heater controller over a weak mobile link. It repeats the message until the controller answers. One tap last night took the house from 22° to 30°.',
      facts: [
        'Only this app controls the heater, one change at a time.',
        'Messages can be lost, but never overtake each other.',
        'The controller loses power now and then.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'send-once',
          'Send each change once and never repeat it.',
          verdict: Verdict.breaks,
          result: 'Some taps do nothing.',
          because:
              'Nothing sends it again. On a frosty night the heater stays where it was.',
          onlyIf: 'a message is lost',
        ),
        Choice(
          'send-target',
          'Send "set to 24°" instead of "2° warmer".',
          verdict: Verdict.fits,
          result: '24°, however often it arrives.',
          because:
              'Setting the same value again changes nothing. The controller needs no memory of past messages, so a power cut cannot confuse it.',
        ),
        Choice(
          'ignore-quick-repeats',
          'Ignore a change that comes within 5 seconds of another.',
          verdict: Verdict.breaks,
          result: 'The house can still overheat.',
          because:
              'That late copy is counted again. A grower who taps twice quickly also loses the second tap.',
          onlyIf: 'a repeat arrives more than 5 seconds later',
        ),
      ],
    ),
    Scene(
      id: 'two-parcels-one-payment',
      story:
          'A bookshop posts a parcel when a "paid" notice arrives, and already skips notice IDs it has seen. One customer got two parcels for one payment. The two notices had different IDs.',
      facts: [
        'Both notices name the same payment, PAY-81.',
        'The payment company says it sometimes makes two notices for one event.',
        'Some customers buy the same book twice.',
      ],
      question: 'What should the shop check before posting?',
      choices: [
        Choice(
          'customer-and-book',
          'Whether this customer got this book in the last day.',
          verdict: Verdict.breaks,
          result: 'A real second order is never posted.',
          because:
              'The rule cannot tell a second purchase from a second notice.',
          onlyIf: 'someone buys the same book twice in a day',
        ),
        Choice(
          'keep-ids-longer',
          'Whether this notice ID is on a list kept for a year.',
          verdict: Verdict.breaks,
          result: 'Still two parcels.',
          because:
              'The two notices never shared an ID, so keeping IDs longer changes nothing.',
        ),
        Choice(
          'payment-and-type',
          'Whether this payment has already had its parcel.',
          verdict: Verdict.fits,
          result: 'One parcel per payment.',
          because:
              'Both notices say PAY-81 was paid, and the second finds its parcel already sent. A real second purchase has its own payment ID.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Stripe: receive events on your webhook endpoint',
      'https://docs.stripe.com/webhooks',
    ),
  ],
);
