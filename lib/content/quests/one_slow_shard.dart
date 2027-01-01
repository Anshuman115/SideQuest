import '../concepts/reliability.dart';
import '../concepts/scalability.dart';
import '../picture.dart';
import '../quest.dart';

const oneSlowShard = Quest(
  title: 'Fast machines, slow search',
  domain: Domain.reliability,
  level: 2,
  concept: tailLatency,
  related: [horizontalScaling],
  scene: Scene(
    id: 'one-slow-shard',
    story:
        "A shop's search asks 50 machines at once and shows results when all have answered. About 4 searches in 10 take over a second.",
    facts: [
      'Each part of the catalogue has two copies, on two machines that share its searches.',
      'A machine answers in 10 ms, but 1 time in 100 it pauses for 1 second.',
      'Pauses strike any machine at random, however little work it has.',
      'The machines can take only 10% more requests. Every search needs all 50 parts.',
    ],
    question: 'How do you make slow searches rare?',
    choices: [
      Choice(
        'faster-answers',
        'Tune every machine so that it answers in 5 ms, not 10.',
        verdict: Verdict.breaks,
        result: '4 searches in 10 still take over a second.',
        because:
            'Most answers were never the problem. The pauses are as common and as long as before.',
      ),
      Choice(
        'more-parts',
        'Split the catalogue over 100 machines, so each does half the work.',
        verdict: Verdict.breaks,
        result: 'Slow searches rise to over 6 in 10.',
        because:
            'Each search now waits for 100 machines, and each still pauses 1 time in 100. There are twice as many chances to hit one.',
        picture: Bars(
          'Searches in 100 that hit at least one pause',
          unit: 'in 100',
          bars: [
            Bar.amount('Asking 50 machines', 39),
            Bar.amount('Asking 100 machines', 63, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'ask-both-always',
        'Ask both copies of every part, and use whichever answers first.',
        verdict: Verdict.breaks,
        result: 'The machines are swamped.',
        because:
            'Pauses would hardly matter, but every machine gets twice the requests, and there is room for only 10% more.',
      ),
      Choice(
        'ask-copy-when-late',
        'If a part has not answered in 20 ms, ask its copy too.',
        verdict: Verdict.fits,
        result: 'About 1 search in 200 is slow.',
        because:
            'Now a part is slow only if both copies pause at once, which is rare. Only about 1 request in 100 is sent twice.',
        picture: Messages(
          'The machine holding part 7 pauses',
          actors: ['Search', 'Part 7', 'Its copy'],
          signals: [
            Signal(0, 1, 'Find "kettle"'),
            Signal.note(1, 'Pauses 1 s', tone: Tone.bad),
            Signal.note(0, '20 ms, no answer'),
            Signal(0, 2, 'Find "kettle"'),
            Signal(2, 0, 'Results at 30 ms', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Waiting on many machines makes rare delays common. When one lags, ask its copy and use whichever answers first.',
  limit:
      'This suits reads, and delays that hit one copy at a time. A request that changes data must be safe to run twice.',
  alternative:
      'If the machines were nearly idle, asking both copies every time would be simpler, and faster still.',
  why: [
    Explanation(
      'Where does 4 in 10 come from?',
      'A search is fast only if all 50 machines answer quickly. That is 0.99 multiplied by itself 50 times, about 0.61. The other 39 in 100 hit at least one pause.',
    ),
    Explanation(
      'Why wait 20 ms before asking the copy?',
      'A healthy machine answers in 10 ms, so by 20 ms it is probably paused. Asking sooner would send many needless second requests.',
    ),
    Explanation(
      'Do large companies do this?',
      'Google calls it a hedged request. In one test, each read fetched 1,000 values from 100 servers. The slowest 1 read in 1,000 fell from 1,800 ms to 74 ms, for 2% more requests.',
    ),
  ],
  twist: Scene(
    id: 'every-machine-busy',
    story:
        'On sale day every machine is busy and most answers take 40 ms. Now 9 requests in 10 are also sent to a copy, and the machines fall further behind.',
    facts: [
      'Single machines still pause at random, even on busy days.',
      'Some sale days are slower still, with most answers over 100 ms.',
    ],
    question: 'How do you stop the flood and still rescue paused parts?',
    choices: [
      Choice(
        'longer-wait',
        'Ask the copy only after 100 ms instead of 20 ms.',
        verdict: Verdict.breaks,
        result: 'The flood stops today, and returns on a slower day.',
        because:
            'A fixed wait only suits one speed. When most answers take over 100 ms, the flood is back.',
      ),
      Choice(
        'cap-second-requests',
        'Ask the copy only when a part is slower than 98 in 100 recent answers.',
        verdict: Verdict.fits,
        result: 'Only 2 in 100 are sent twice. Rescue still works.',
        because:
            'The wait grows when every machine slows down. A 1 second pause still stands out, and the extra load fits the room to spare.',
        picture: Bars(
          'Extra requests on sale day',
          unit: 'in 100',
          bars: [
            Bar.amount('Wait 20 ms', 90, tone: Tone.bad),
            Bar.amount('Wait that adjusts', 2, tone: Tone.good),
          ],
          limit: Limit('Room to spare', 10),
        ),
      ),
      Choice(
        'third-copy',
        'Keep the 20 ms wait, but send at most 2 second requests per 100.',
        verdict: Verdict.breaks,
        result: 'The flood stops, but slow searches come back.',
        because:
            'About 90 parts in 100 pass 20 ms, and only 2 can get help. Ordinary slow answers use up the limit before most paused parts get a turn.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'thirty-airlines',
      story:
          'A travel app asks 30 airlines for fares and shows the page when all have replied. Most replies take half a second, but most searches take 6 seconds or more.',
      facts: [
        'On most searches at least one airline is very slow.',
        'A page with most of the fares is still useful.',
        'There is only one place to ask for each airline.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'bigger-page-server',
          'Move the travel app to faster machines with more memory.',
          verdict: Verdict.breaks,
          result: 'Searches still take 6 seconds.',
          because: 'The time goes in waiting for airlines, not in your code.',
        ),
        Choice(
          'show-what-arrived',
          'After 1 second, show the fares so far, and add late ones.',
          verdict: Verdict.fits,
          result: 'A useful page after 1 second.',
          because:
              'No single airline can hold the page back. Its fares still appear when it answers.',
          picture: Bars(
            'One search',
            unit: 's',
            bars: [
              Bar.amount('Most airlines', 0.5),
              Bar.amount('Page appears', 1, tone: Tone.good),
              Bar.amount('Slowest airline', 6, tone: Tone.bad),
            ],
          ),
        ),
        Choice(
          'drop-slow-airlines',
          'Remove the airlines that are often slow.',
          verdict: Verdict.costs,
          result: 'Faster pages, with fewer fares.',
          because:
              'Customers lose those flights for good, even on searches where the airline would have answered quickly.',
        ),
      ],
    ),
    Scene(
      id: 'twenty-services-one-target',
      story:
          "A hotel app's room page calls 20 services at once and needs them all. Each meets its target of 99 replies in 100 under 100 ms. Yet 18 pages in 100 are slower.",
      facts: [
        'The services are slow at random, each on its own.',
        'The team wants 99 pages in 100 under 100 ms.',
      ],
      question: 'What target should each service have?',
      choices: [
        Choice(
          'same-target-faster-average',
          'Require 999 replies in 1,000 to be under 100 ms.',
          verdict: Verdict.breaks,
          result: 'About 2 pages in 100 are slow.',
          because:
              'Over 20 services, 1 slow reply in 1,000 each adds up to about 2 pages in 100. The team wants 1.',
        ),
        Choice(
          'much-stricter-target',
          'Require 1,999 replies in 2,000 to be under 100 ms.',
          verdict: Verdict.fits,
          result: 'About 1 page in 100 is slow.',
          because:
              'Each service is now slow 1 time in 2,000. Over 20 services that comes to about 1 time in 100.',
        ),
        Choice(
          'fix-the-worst-service',
          'Keep 99 in 100, and fix the slowest service first.',
          verdict: Verdict.breaks,
          result: 'Most of the slow pages remain.',
          because:
              'The other 19 services still have 1 chance in 100 each, which is 17 slow pages in 100.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Dean and Barroso: The Tail at Scale',
      'https://www.barroso.org/publications/TheTailAtScale.pdf',
    ),
  ],
);
