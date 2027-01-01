import '../concepts/messaging.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const slowChainTimeouts = Quest(
  title: 'Work nobody is waiting for',
  domain: Domain.reliability,
  level: 2,
  concept: deadlinePropagation,
  related: [circuitBreaker, backpressure, tailLatency],
  scene: Scene(
    id: 'slow-chain-timeouts',
    story:
        'A travel app gives up on a search after 5 seconds. One busy evening, the seat service is flat out, and most of its work is for people who saw an error long ago.',
    facts: [
      'The app calls search, search calls fares, and fares calls seats.',
      'Each service waits up to 30 seconds for the next one.',
      'A seat check is many small database queries in a row.',
    ],
    question: 'How do you stop the work nobody is waiting for?',
    choices: [
      Choice(
        'five-seconds-each',
        'Give every service a 5 second timeout instead of 30.',
        verdict: Verdict.breaks,
        result: 'Some work still runs after the user left.',
        because:
            'Each 5 seconds starts when that call starts. A call made 4 seconds in is still allowed to run until second 9.',
        onlyIf: 'the services before it have already used some time',
        picture: Bars(
          'If search calls on at second 1, and fares at second 4',
          unit: 's',
          bars: [
            Bar('App waits', 0, 5),
            Bar('Search waits', 1, 6, tone: Tone.bad),
            Bar('Fares waits', 4, 9, tone: Tone.bad),
            Bar('Seats may work', 4, 9, tone: Tone.bad),
          ],
          limit: Limit('User gives up', 5),
        ),
      ),
      Choice(
        'more-seat-servers',
        'Add more seat servers to get through the backlog.',
        verdict: Verdict.breaks,
        result: 'More machines work for people who left.',
        because:
            'Searches may go faster, and you pay for it, but abandoned ones still run to the end.',
      ),
      Choice(
        'pass-time-left',
        'All services share one 5 second limit and stop when it ends.',
        verdict: Verdict.fits,
        result: 'All work on a search ends by second 5.',
        because:
            'Every service knows when the search is dead. Seats checks between queries and drops it.',
        picture: Bars(
          'The same slow search with one shared limit',
          unit: 's',
          bars: [
            Bar('App waits', 0, 5),
            Bar('Search waits', 1, 5, tone: Tone.good),
            Bar('Fares waits', 4, 5, tone: Tone.good),
            Bar('Seats may work', 4, 5, tone: Tone.good),
          ],
          limit: Limit('User gives up', 5),
        ),
      ),
    ],
  ),
  takeaway:
      'Give the whole request one time limit, and stop working when it is gone.',
  limit:
      'A limit does not stop code that never looks at it. A single long query must itself be cut off when the limit ends.',
  alternative:
      'Work that must finish once started, such as a payment already sent to a bank, should not be dropped. Finish it and record the result.',
  why: [
    Explanation(
      'Why does a 30 second timeout hurt here?',
      'It was chosen for each call alone. Nothing tells seats that the person gave up at second 5, so it can carry on for 25 seconds or more.',
    ),
    Explanation(
      'Does the framework do this for me?',
      'Some do part of it. gRPC can pass a deadline to outgoing calls, on by default in Java and Go. Your own code still has to stop its work.',
    ),
    Explanation(
      'Where does the limit come from?',
      'From the person waiting. This app shows an error after 5 seconds, so the limit is 5 seconds from the moment the search arrives. Anything longer only pays for work nobody will see.',
    ),
  ],
  twist: Scene(
    id: 'clocks-that-disagree',
    story:
        'You are adding the limit to each call. Then you find that your servers\' clocks are not in step. Fares has 2 seconds left when it calls seats.',
    facts: [
      'The servers\' clocks can differ by 3 seconds.',
      'A call between two servers takes a few milliseconds.',
    ],
    question: 'What should fares send to seats?',
    choices: [
      Choice(
        'send-clock-time',
        'Send the clock time to give up at, such as 18:00:05.',
        verdict: Verdict.breaks,
        result: 'Seats rejects live searches or works too long.',
        because:
            'Seats compares that time with its own clock. A clock 3 seconds ahead thinks a 2 second allowance is already over.',
        onlyIf: 'the two clocks disagree',
        picture: Messages(
          'The seats clock runs 3 seconds ahead',
          actors: ['Fares', 'Seats'],
          signals: [
            Signal.note(0, 'Clock says 18:00:03'),
            Signal(0, 1, 'Give up at 18:00:05'),
            Signal.note(1, 'Clock says 18:00:06'),
            Signal(1, 0, 'Too late', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'send-remaining',
        'Send the time left, such as 2 seconds.',
        verdict: Verdict.fits,
        result: 'Seats gets 2 seconds, whatever its clock says.',
        because:
            'Seats counts down on its own clock. Only the few milliseconds spent travelling are not counted.',
        picture: Messages(
          'The same call with a duration',
          actors: ['Fares', 'Seats'],
          signals: [
            Signal(0, 1, '2 seconds left'),
            Signal.note(1, 'Starts a 2 second timer'),
            Signal(1, 0, 'Seats found', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'send-original-five',
        'Send seats the original 5 seconds, unchanged.',
        verdict: Verdict.breaks,
        result: 'Seats may run 3 seconds too long.',
        because: 'Fares has only 2 seconds left, but seats believes it has 5.',
        onlyIf: 'the seat check needs more than the 2 seconds left',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'kiosk-insurance-check',
      story:
          'A clinic kiosk gives up on check in after 8 seconds. The server behind it keeps trying three insurers, one after another, long after the patient has gone to the desk.',
      facts: [
        'The server waits 10 seconds for each insurer.',
        'Insurers are tried in turn until one recognises the patient.',
        'A check in that the kiosk gave up on is thrown away.',
      ],
      question: 'What should the server do?',
      choices: [
        Choice(
          'three-seconds-each',
          'Wait 3 seconds for each insurer instead of 10.',
          verdict: Verdict.breaks,
          result: 'It can still run past 8 seconds.',
          because:
              'Three waits of 3 seconds make 9, and the kiosk gives up at 8.',
          onlyIf: 'the insurers are slow',
        ),
        Choice(
          'time-left-per-insurer',
          'Track the 8 seconds, giving each insurer call only what remains.',
          verdict: Verdict.fits,
          result: 'The server stops when the kiosk does.',
          because:
              'No call outlasts the patient\'s wait, and none starts after it. A slow first insurer can still use it all, so cap each call as well.',
        ),
        Choice(
          'kiosk-waits-longer',
          'Make the kiosk wait 35 seconds so every insurer can answer.',
          verdict: Verdict.costs,
          result: 'More check ins finish, while patients stand waiting.',
          because:
              'Each patient may now hold the kiosk for over half a minute, and a queue forms behind them.',
        ),
      ],
    ),
    Scene(
      id: 'stale-quote-jobs',
      story:
          'An insurance site shows a quote or gives up after 10 seconds. In a rush, workers are still pricing queued requests from minutes ago while new visitors wait behind them.',
      facts: [
        'A rush brings twenty times the normal visitors, for a few minutes.',
        'A quote finished after the visitor\'s 10 seconds is never shown.',
        'All machines\' clocks agree to within a few milliseconds.',
      ],
      question: 'What should change?',
      choices: [
        Choice(
          'web-waits-less',
          'Have the website give up after 5 seconds instead.',
          verdict: Verdict.breaks,
          result: 'Visitors leave sooner. The old jobs remain.',
          because:
              'The queue does not know anyone has gone, and workers still price every job in it.',
        ),
        Choice(
          'more-workers',
          'Add enough workers to keep the queue short in any rush.',
          verdict: Verdict.costs,
          result: 'It works while you pay for spare workers.',
          because:
              'You buy machines for the worst rush, and after any slowdown the old jobs are still priced first.',
        ),
        Choice(
          'expiry-in-job',
          'Give each job a deadline, and skip jobs that cannot make it.',
          verdict: Verdict.fits,
          result: 'Workers spend their time on visitors still waiting.',
          because:
              'A job that cannot make it is dropped in an instant. A clock time is safe here because the clocks agree.',
        ),
      ],
    ),
  ],
  sources: [
    Source('gRPC guide: deadlines', 'https://grpc.io/docs/guides/deadlines/'),
  ],
);
