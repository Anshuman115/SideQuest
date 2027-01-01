import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const slowPartnerBlocksEveryone = Quest(
  title: 'Shut gates, idle server',
  domain: Domain.reliability,
  level: 2,
  concept: bulkheadPattern,
  related: [circuitBreaker, gracefulDegradation],
  scene: Scene(
    id: 'slow-partner-blocks-everyone',
    story:
        'On Saturday morning the lift gates at a ski resort stop opening. The queue reaches the car park. One server checks passes at the gates and fetches insurance quotes for the ticket desk. Its CPU is at 10%.',
    facts: [
      'The server has 40 workers. A request keeps one until it is answered.',
      'Gate checks need about 2 workers. Quotes arrive at 5 a second.',
      'The insurer answers every quote, but today takes 20 seconds instead of half a second.',
      'A late quote is still correct, and people at the desk wait for it.',
    ],
    question: 'What keeps the gates open the next time this happens?',
    choices: [
      Choice(
        'two-second-limit',
        'Give up on any quote that takes more than 2 seconds.',
        verdict: Verdict.costs,
        result: 'Gates open. No insurance is sold all day.',
        because:
            '5 quotes a second for 2 seconds each hold 10 workers, so the gates are fine. But every answer needs 20 seconds, and you hang up on all of them.',
      ),
      Choice(
        'pause-after-failures',
        'After five failed quotes in a row, stop asking for a minute.',
        verdict: Verdict.breaks,
        result: 'The gates stay shut. The pause never starts.',
        because:
            'No quote fails. Each one comes back correct after 20 seconds, so the count of failures stays at zero while all 40 workers wait.',
        picture: Messages(
          'Every worker waits for a good answer',
          actors: ['Gate', 'Server', 'Insurer'],
          signals: [
            Signal(1, 2, 'Quote, please'),
            Signal.note(1, 'All 40 workers wait'),
            Signal(0, 1, 'Is this pass valid?'),
            Signal.note(0, 'No reply, stays shut', tone: Tone.bad),
            Signal(2, 1, 'Quote, 20 s later'),
            Signal.note(1, 'Failures so far: 0', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'second-server',
        'Add a second server with 40 more workers.',
        verdict: Verdict.breaks,
        result: 'All 80 workers wait for quotes.',
        because:
            '5 quotes a second for 20 seconds each want 100 workers. Two servers have 80, and those are gone within about 16 seconds.',
      ),
      Choice(
        'cap-quotes',
        'Let quotes hold at most 20 workers, and turn the rest away at once.',
        verdict: Verdict.fits,
        result: 'Gates open. One quote in five gets through.',
        because:
            '20 workers with 20 seconds each finish 1 quote a second, and 5 arrive. The other 20 workers are out of the insurer\'s reach, and the gates need 2.',
        picture: Slots('The slow Saturday, with the cap', [
          SlotRow('Quotes', used: 20, of: 20, tone: Tone.bad),
          SlotRow(
            'Everything else',
            used: 2,
            of: 20,
            note: 'Gates open',
            tone: Tone.good,
          ),
        ]),
      ),
    ],
  ),
  takeaway:
      'Limit how many workers one slow partner can hold, and the others stay free for everyone else.',
  limit:
      'The quotes themselves are still slow, and four in five are turned away. The ticket desk needs something to say to those people.',
  alternative:
      'If the insurer took 20 seconds and then failed, pausing all calls for a while would free even those 20 workers.',
  why: [
    Explanation(
      'Why was the CPU at 10% if the server was full?',
      'A worker that waits for the insurer does no computing. The server had run out of workers while its processor had almost nothing to do. A CPU graph does not show this. A graph of busy workers does.',
    ),
    Explanation(
      'How do I choose a number like 20?',
      'Start from a normal day. 5 quotes a second at half a second each hold 2 or 3 workers. 20 leaves room for a rush at the desk, and still leaves the gates ten times what they use.',
    ),
    Explanation(
      'What do the people without a quote hear?',
      'Sell the pass anyway and tell them that insurance can be added later. The refusal comes at once, so the desk keeps moving.',
    ),
    Explanation(
      'Do I have to build this myself?',
      'Often a library has it. In Java, resilience4j can cap the calls that run at the same time. Its semaphore bulkhead allows 25 by default and refuses the next one without waiting.',
    ),
  ],
  twist: Scene(
    id: 'three-partners-one-line',
    story:
        'The resort adds parking and ski lessons, each from its own partner and each capped at 20 workers. One morning the internet line is slow, all three partners crawl, and the gates stop again.',
    facts: [
      'The server has 40 workers, and memory for 10 more.',
      'Gate checks need 6 workers at the busiest moment.',
      'Each partner normally needs 3. At 5 pm lesson bookings open, and lessons need 18.',
    ],
    question: 'How do you keep the gates open when all three are slow?',
    choices: [
      Choice(
        'ten-each',
        'Lower the cap to 10 workers for each partner.',
        verdict: Verdict.costs,
        result: 'Gates open. Lesson bookings are refused every day at 5.',
        because:
            'Three caps of 10 leave 10 workers for the gates. But at 5 pm lessons need 18 and get 10, on days when nothing is wrong.',
      ),
      Choice(
        'cap-per-partner-need',
        'Keep 20 for lessons, and lower the other two to 10 each.',
        verdict: Verdict.breaks,
        result: 'The three fill all 40, and the gates stop.',
        because:
            '20, 10 and 10 make 40, which is every worker there is. Each cap suits its own partner, and nobody added them up.',
      ),
      Choice(
        'fifty-workers',
        'Raise the server to 50 workers and keep the caps at 20.',
        verdict: Verdict.breaks,
        result: 'All 50 fill, and the gates stop.',
        because:
            'Three caps of 20 allow 60 workers to wait. That is more than the server can have.',
      ),
      Choice(
        'shared-cap',
        'Keep 20 each, and allow all partners together at most 30.',
        verdict: Verdict.fits,
        result: 'At least 10 workers stay free for the gates.',
        because:
            'At 5 pm lessons take 18 and the other two take 6. That is 24, so nobody is refused. On a bad morning the three stop at 30.',
        picture: Bars(
          'Workers that slow partners can hold',
          unit: 'workers',
          bars: [
            Bar.amount('20 each', 60, tone: Tone.bad),
            Bar.amount('20 each, 30 together', 30, tone: Tone.good),
          ],
          limit: Limit('Workers you have', 40),
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'four-thousand-receipts',
      story:
          'At 6 pm on the day before the tax deadline, one adviser\'s office uploads 4,000 receipts. For the next hour and a half, the other offices wait and wait for a single page to be read.',
      facts: [
        '20 readers share one queue. A receipt takes a reader 30 seconds.',
        'All other offices together keep about 3 readers busy, until they close at 10 pm.',
        'The deadline is midnight tomorrow, 30 hours away.',
        'The big office checks its results this evening, as they come in.',
      ],
      question: 'What should change for uploads like this?',
      choices: [
        Choice(
          'forty-readers',
          'Double the readers to 40, so the queue empties twice as fast.',
          verdict: Verdict.breaks,
          result: 'Everyone else still waits up to 50 minutes.',
          because:
              '4,000 receipts fill 40 readers just as they filled 20. The queue is shorter, and it still belongs to one office.',
        ),
        Choice(
          'hundred-an-hour',
          'Accept at most 100 receipts an hour from each office.',
          verdict: Verdict.breaks,
          result: 'The big office misses the deadline.',
          because:
              '4,000 receipts at 100 an hour take 40 hours. It has 30. Most of the readers have nothing to do meanwhile.',
        ),
        Choice(
          'wait-until-ten',
          'Hold any upload over 500 receipts until 10 pm.',
          verdict: Verdict.costs,
          result: 'Others are fast. The big office waits until 11:40 pm.',
          because:
              'Until 10 pm the big office has nothing to check, although 17 readers are free. After that, 20 readers need 100 minutes.',
        ),
        Choice(
          'fifteen-for-big-uploads',
          'Let uploads over 500 receipts use at most 15 of the 20 readers.',
          verdict: Verdict.fits,
          result: 'Others are quick. The 4,000 finish by 8:15 pm.',
          because:
              '15 readers do 30 receipts a minute, so 4,000 take about 2 hours and 13 minutes. The 5 readers left are enough for everyone else.',
        ),
      ],
    ),
    Scene(
      id: 'blade-photos-delay-alarms',
      story:
          'Wind turbines out at sea send alarms to a control room. Since engineers began downloading photos of the blades, an alarm can take several seconds to arrive. The app already allows only five downloads at a time.',
      facts: [
        'One 10 megabit line carries both to shore. An alarm is a few hundred bytes.',
        'A single download uses all the speed it can get.',
        'A set of photos takes 7 minutes. Engineers want it within the hour, to find cracks early.',
      ],
      question: 'What gets the alarms through quickly?',
      choices: [
        Choice(
          'one-download',
          'Allow one download at a time instead of five.',
          verdict: Verdict.breaks,
          result: 'Alarms are still late during a download.',
          because:
              'One download fills the line as well as five do. The limit counts downloads, and what runs out is speed.',
        ),
        Choice(
          'photo-server',
          'Move photo downloads to a server of their own.',
          verdict: Verdict.breaks,
          result: 'Two servers now share the same full line.',
          because:
              'The app\'s server was never short of anything. Photos and alarms still meet on the 10 megabit line.',
        ),
        Choice(
          'seven-megabits',
          'Give all downloads together at most 7 of the 10 megabits.',
          verdict: Verdict.fits,
          result: 'Alarms find room. Photos take a little longer.',
          because:
              '3 megabits stay clear of photos, far more than an alarm needs. A set of photos now takes 10 minutes, well within the hour.',
        ),
        Choice(
          'photos-at-night',
          'Download the photos at night, when the daytime crew is home.',
          verdict: Verdict.breaks,
          result: 'Alarms at night are late. Cracks are seen late too.',
          because:
              'The line is clear by day. At night an alarm still waits behind photos, and a photo from the morning is not seen until the next day.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Azure Architecture Center: Bulkhead pattern',
      'https://learn.microsoft.com/en-us/azure/architecture/patterns/bulkhead',
    ),
    Source(
      'resilience4j: Bulkhead settings',
      'https://resilience4j.readme.io/docs/bulkhead',
    ),
  ],
);
