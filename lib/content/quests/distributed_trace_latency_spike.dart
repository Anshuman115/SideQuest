import '../concepts/observability.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const distributedTraceLatencySpike = Quest(
  title: 'One order in fifty',
  domain: Domain.reliability,
  level: 2,
  concept: distributedTracing,
  related: [tailLatency, structuredLogging, slisAndSlos],
  scene: Scene(
    id: 'distributed-trace-latency-spike',
    story:
        'Checkout at a furniture shop usually takes half a second. Since Monday, about 1 order in 50 takes 4 seconds. Nobody can say where the time goes.',
    facts: [
      'An order passes through five services, which also call a bank and databases.',
      'The services\' logs share no order or request number.',
      'Thousands of orders run each hour, and server clocks disagree by seconds.',
    ],
    question: 'How do you find where a slow order spends its time?',
    choices: [
      Choice(
        'compare-typical-times',
        'Compare each service\'s typical response time with last month\'s.',
        verdict: Verdict.breaks,
        result: 'Nothing stands out.',
        because:
            'A typical time describes the order in the middle. 1 slow order in 50 does not move it.',
        picture: Bars(
          'Typical step times next to one slow order',
          unit: 's',
          bars: [
            Bar.amount('Cart, typical', 0.1),
            Bar.amount('Stock, typical', 0.1),
            Bar.amount('Payment, typical', 0.2),
            Bar.amount('A slow order, in total', 4, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'manual-timestamp-correlation',
        'Follow one slow order through all five logs by matching times.',
        verdict: Verdict.costs,
        result: 'Hours per order, and the match may be wrong.',
        because:
            'Many orders run at once and the clocks disagree, so you guess which lines belong together. Careful guessing can still find it.',
      ),
      Choice(
        'shared-trace-id-spans',
        'Pass one ID along with each order, and time every call under it.',
        verdict: Verdict.fits,
        result: 'The next slow order shows where time went.',
        because:
            'Each step records its start, its end and which step called it. Put together, they draw one order from top to bottom.',
        picture: Bars(
          'One possible slow order, step by step',
          unit: 's',
          bars: [
            Bar('Whole order', 0, 4),
            Bar('Cart', 0, 0.1),
            Bar('Stock', 0.1, 0.3),
            Bar('Payment', 0.3, 3.9, tone: Tone.bad),
            Bar('Payment calls the bank', 3.6, 3.9),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Carry one ID through every service and time each step, so a single slow request explains itself.',
  limit:
      'It shows where the time went, not why. A long step with nothing inside may be waiting on a lock, a full queue or code nobody timed.',
  alternative:
      'With one program and one log, timing lines that carry a request number answer the same question with no new machinery.',
  why: [
    Explanation(
      'How would you read that example picture?',
      'Payment takes 3.6 seconds, but its call to the bank takes only 0.3. The bank is not the problem there. Look at what payment does before it calls.',
    ),
    Explanation(
      'How does the ID travel between services?',
      'It goes in a header on each call, and inside each queued message. Common libraries such as OpenTelemetry add and read it for you.',
    ),
    Explanation(
      'Do clock differences spoil the picture?',
      'Each step\'s length is measured on one machine, so it holds. But start times from different machines can be seconds out here. Until the clocks are synced, trust which step called which, not where a bar starts.',
    ),
  ],
  twist: Scene(
    id: 'which-orders-to-keep',
    story:
        'The timings work, but storing them for every order costs too much. Then support asks why one particular customer\'s order was slow.',
    facts: [
      'About 2 orders in 100 are slow or fail.',
      'You can afford to store about 3 orders in 100.',
      'Every order finishes within 30 seconds, and can be held that long in memory.',
    ],
    question: 'How do you choose which orders to store?',
    choices: [
      Choice(
        'pick-at-start',
        'Pick 3 orders in 100 at random as they start.',
        verdict: Verdict.breaks,
        result: 'Most slow orders are never stored.',
        because:
            'At the start nobody knows which will be slow. The picks are a fair sample, but support\'s order is almost always missing.',
        picture: Bars(
          'Out of 100 slow orders, how many are stored',
          unit: 'orders',
          bars: [
            Bar.amount('Picked at the start', 3, tone: Tone.bad),
            Bar.amount('Picked at the end', 100, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'slow-steps-only',
        'Each service stores its own step only when that step takes over a second.',
        verdict: Verdict.breaks,
        result: 'You get fragments of orders.',
        because:
            'The quick steps are gone. If payment is slow but its call to the bank was quick, that call is missing, so nobody can rule out the bank.',
      ),
      Choice(
        'decide-at-end',
        'Hold each order\'s timings until it ends, then store slow and failed ones.',
        verdict: Verdict.fits,
        result: 'Every slow and failed order is stored whole.',
        because:
            'By then the outcome is known. Those are 2 in 100, leaving room to keep 1 ordinary order in 100 for comparison.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'train-journey-search',
      story:
          'A journey search asks eight rail companies for fares and takes 6 seconds. Each company says its own replies are usually under 1 second.',
      facts: [
        'You can change your search service, not theirs.',
        'The search code is old, and nobody is sure what waits for what.',
      ],
      question: 'What do you do first?',
      choices: [
        Choice(
          'average-each-company',
          'Measure each company\'s average reply time over a week.',
          verdict: Verdict.breaks,
          result: 'Eight averages, and still no picture of one slow search.',
          because:
              'Averages do not show whether calls run one after another, or which one was slow during a slow search.',
        ),
        Choice(
          'time-one-search',
          'Record when each call starts and ends within one slow search.',
          verdict: Verdict.fits,
          result: 'You see the order of calls and the waits.',
          because:
              'Calls in a staircase mean they wait in turn. One long bar means one slow company. The fix differs for each.',
        ),
        Choice(
          'cut-off-at-one-second',
          'Drop any company that has not answered within 1 second.',
          verdict: Verdict.breaks,
          result: 'Nobody is dropped, and it still takes 6 seconds.',
          because:
              'Eight calls in turn at 0.75 seconds each make 6 seconds. None of them ever reaches the 1 second cut off.',
          onlyIf: 'the calls run one after another, each in under 1 second',
        ),
      ],
    ),
    Scene(
      id: 'photo-print-delay',
      story:
          'At a photo print shop, some orders reach the printer 10 minutes late. An order goes from the website to a queue, a resize worker, another queue and a print worker.',
      facts: [
        'Each worker logs only how long its own processing took.',
        'That time is normal for late orders too.',
      ],
      question: 'How do you find the missing 10 minutes?',
      choices: [
        Choice(
          'add-resize-workers',
          'Add more resize workers, since resizing is the heaviest job.',
          verdict: Verdict.breaks,
          result: 'Orders stay late.',
          because:
              'Nothing yet says where orders sit. The second queue or the print worker may be the one falling behind.',
          onlyIf: 'resizing is not the hold up',
        ),
        Choice(
          'order-id-through-queues',
          'Send the order number in each message, and record when each stage begins.',
          verdict: Verdict.fits,
          result: 'The gap between two stages shows the wait.',
          because:
              'One late order now has a timeline, including the time it spent sitting in each queue.',
        ),
        Choice(
          'check-cpu-graphs',
          'Look for a worker whose processor is busy all the time.',
          verdict: Verdict.breaks,
          result: 'You find nothing, and orders stay late.',
          because:
              'A worker can be idle while messages wait, for example when it is stuck on a network call or reads too few at once.',
          onlyIf: 'the delay is not caused by a busy processor',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'OpenTelemetry: traces and spans',
      'https://opentelemetry.io/docs/concepts/signals/traces/',
    ),
    Source(
      'OpenTelemetry: tail sampling',
      'https://opentelemetry.io/docs/concepts/sampling/',
    ),
  ],
);
