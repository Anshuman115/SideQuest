import '../concepts/interview_fundamentals.dart';
import '../concepts/messaging.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const fasterEachSlowerForAll = Quest(
  title: '10 milliseconds, half an hour',
  domain: Domain.reliability,
  level: 2,
  concept: latencyVsThroughput,
  related: [batchWindowAggregation, backpressure, tailLatency],
  scene: Scene(
    id: 'faster-each-slower-for-all',
    story:
        'To make receipts quicker, an engineer changes a tax site to save each return the moment it arrives. On deadline evening, an hour into the rush, a receipt takes half an hour.',
    facts: [
      'The archive does one save at a time. It takes 10 ms, with 1 return in it or 100.',
      'On deadline evening 150 returns arrive a second. In summer it is one every five minutes.',
      'The receipt is shown once the return is saved.',
    ],
    question: 'How should returns be saved?',
    choices: [
      Choice(
        'faster-disk',
        'One at a time, on a faster disk that needs 8 ms for each save.',
        verdict: Verdict.breaks,
        result: 'After an hour, receipts take 12 minutes.',
        because:
            'At 8 ms each, 125 are saved a second and 150 arrive. The queue grows by 25 a second, so 90,000 people are waiting after an hour.',
        picture: Bars(
          'Returns saved on deadline evening',
          unit: 'a second',
          bars: [
            Bar.amount('One at a time, 10 ms', 100, tone: Tone.bad),
            Bar.amount('One at a time, 8 ms', 125, tone: Tone.bad),
            Bar.amount('Four archives', 400),
          ],
          limit: Limit('Returns arriving', 150),
        ),
      ),
      Choice(
        'when-hundred-wait',
        'Each time 100 returns have come in, save those 100 together.',
        verdict: Verdict.breaks,
        result: 'In summer, a receipt takes eight hours.',
        because:
            'On deadline evening 100 returns gather in under a second. In summer the first one waits for 99 others, at five minutes each.',
      ),
      Choice(
        'every-fifty-ms',
        'Every 50 ms, save all the returns that have come in since the last time.',
        verdict: Verdict.fits,
        result: 'Everyone has a receipt within about 60 ms.',
        because:
            'On deadline evening each save holds 7 or 8 returns, so no queue builds up. In summer a save holds one, and nobody notices the 50 ms.',
        picture: Bars(
          'A return that has just missed a save',
          unit: 'ms',
          bars: [
            Bar('Waits for the next save', 0, 50),
            Bar('Saved, 7 or 8 together', 50, 60, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'four-archives',
        'One at a time, but spread over four archives instead of one.',
        verdict: Verdict.costs,
        result: '400 a second. Four archives to look after.',
        because:
            'Receipts arrive at once. But you run and back up four archives all year, for the sake of one busy evening.',
      ),
    ],
  ),
  takeaway:
      'A quick job can still have a long queue. Compare how many finish in a second with how many arrive.',
  limit:
      'If a save fails, everyone in that group waits for it to be tried again. And a program that saves 1,000 times in a row would feel every 50 ms.',
  alternative:
      'If the archive never got more than 20 or 30 returns a second, saving each one on arrival would be quicker for everybody.',
  why: [
    Explanation(
      'Where does the half hour come from?',
      '150 arrive and 100 are saved, so 50 people join the queue every second. After an hour that is 180,000 people. At 100 a second, the last one waits 1,800 seconds.',
    ),
    Explanation(
      'Does grouping always make each one slower?',
      'Under load it often does not. Kafka raised its default waiting time from 0 to 5 ms in version 4.0, because larger groups usually gave similar or lower delays.',
    ),
    Explanation(
      'Why 50 ms?',
      'Anything from 20 to 100 ms works here. At 20 ms the archive is busy half the time, with 3 returns in each save. A longer wait leaves it more room and makes every receipt a little later.',
    ),
  ],
  twist: Scene(
    id: 'no-idle-servers-please',
    story:
        'Saving is quick now. Each return is first checked for mistakes, on other servers. Finance has seen those half idle, and wants fewer next year.',
    facts: [
      '150 returns a second are forecast. Last year\'s forecast was 10% too low.',
      'One server can check 5 returns a second at most.',
      'Tests: a check takes 0.4 seconds on a half-busy server, 1 at 80%, 2 at 90%, 4 at 95%.',
      'People accept a check of up to 2 seconds.',
    ],
    question: 'How many checking servers do you run?',
    choices: [
      Choice(
        'thirty-two',
        '32 servers, just above the 30 that the forecast needs.',
        verdict: Verdict.breaks,
        result: 'About 3 seconds, even if the forecast is right.',
        because:
            '150 returns over 32 servers keep each one 94% busy. In the tests, a check took 4 seconds at 95%.',
      ),
      Choice(
        'thirty-four',
        '34 servers, which stay just under 90% busy at the forecast.',
        verdict: Verdict.breaks,
        result: 'Checks take over 4 seconds.',
        because:
            'At 150 a second they are 88% busy, which is fine. At 165 they are 97% busy, and the wait has more than doubled.',
        onlyIf: 'the forecast is 10% too low again',
      ),
      Choice(
        'forty',
        '40 servers, which stay about 75% busy at the forecast.',
        verdict: Verdict.fits,
        result: 'About 1 second, on forecast or 10% over.',
        because:
            'At 165 a second they are 83% busy, close to the 80% where a check took 1 second. The idle time is what keeps the wait short.',
        picture: Bars(
          'If 165 returns arrive a second',
          unit: '% busy',
          bars: [
            Bar.amount('32 servers', 103, tone: Tone.bad),
            Bar.amount('34 servers', 97, tone: Tone.bad),
            Bar.amount('40 servers', 83, tone: Tone.good),
            Bar.amount('60 servers', 55),
          ],
          limit: Limit('A check takes 2 seconds', 90),
        ),
      ),
      Choice(
        'sixty',
        '60 servers, which stay about half busy at the forecast.',
        verdict: Verdict.costs,
        result: 'About 0.4 seconds, for half as much money again.',
        because:
            'Each check is about half a second quicker than with 40. People accept 2 seconds, so finance pays for 20 servers that nobody would miss.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'speaking-exam-silence',
      story:
          'In a language exam, candidates talk with a computer. One graphics card works out the replies. To get more from it, a developer has it wait for eight answers and do them together. Candidates now sit in silence and think the exam has crashed.',
      facts: [
        'The card needs 0.3 seconds, for one reply or for eight.',
        'Even at the busiest hour, only about 2 answers come in each second.',
        'A pause of more than 1 second feels like a crash.',
      ],
      question: 'When should the card start on a reply?',
      choices: [
        Choice(
          'at-four-answers',
          'When four answers have come in, instead of eight.',
          verdict: Verdict.breaks,
          result: 'The first of the four waits almost 2 seconds.',
          because:
              'Three more answers take 1.5 seconds to arrive, and then the card needs 0.3.',
        ),
        Choice(
          'after-one-second',
          'After one second, with whatever answers have come in by then.',
          verdict: Verdict.breaks,
          result: 'Pauses of up to 1.3 seconds.',
          because:
              'The wait alone uses the whole second. At 2 answers a second, it gathers a group that the card did not need.',
        ),
        Choice(
          'when-card-is-free',
          'As soon as it is free, with every answer that is waiting.',
          verdict: Verdict.fits,
          result: 'A reply within 0.6 seconds.',
          because:
              'At worst an answer waits 0.3 seconds for the run before it, then 0.3 for its own. Groups form only when several people are waiting.',
        ),
        Choice(
          'second-card',
          'At once, one answer at a time, with a second card to share the work.',
          verdict: Verdict.costs,
          result: 'Quick replies from two costly cards.',
          because:
              'Two answers a second keep one card 60% busy, or two cards 30% each. You buy the second one only to avoid grouping.',
        ),
      ],
    ),
    Scene(
      id: 'forty-reports-at-six',
      story:
          'At 6:00 a grain exchange opens, and 40 traders each ask for a report on their own crops. For 100 seconds nobody gets anything. Then all 40 reports appear together.',
      facts: [
        'The server has 4 processor cores and works on all 40 reports at the same time.',
        'A report needs 10 seconds of one core. It cannot use two.',
        'After this rush the server has little to do until the next morning.',
      ],
      question: 'How should the reports be built?',
      choices: [
        Choice(
          'one-report-at-a-time',
          'One at a time, so that each has the whole server to itself.',
          verdict: Verdict.breaks,
          result: 'The last trader waits 400 seconds.',
          because:
              'A report uses one core. The other three stand still while 40 reports of 10 seconds go by in a row.',
        ),
        Choice(
          'four-at-a-time',
          'Four at a time, in the order the traders asked.',
          verdict: Verdict.fits,
          result: 'First reports at 10 seconds. The average is 55.',
          because:
              'The last ones still finish at 100 seconds, because the work is the same. Everybody else gets theirs sooner.',
        ),
        Choice(
          'forty-on-two-servers',
          'All at the same time, on two such servers instead of one.',
          verdict: Verdict.costs,
          result: 'Everybody waits 50 seconds.',
          because:
              'Twice the cores finish in half the time. You pay for a second server that works for one minute a day.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Kafka: producer settings, linger.ms',
      'https://kafka.apache.org/41/configuration/producer-configs/',
    ),
    Source(
      'PostgreSQL: saving several commits together',
      'https://www.postgresql.org/docs/current/wal-configuration.html',
    ),
    Source(
      'Marc Brooker: latency and utilization',
      'https://brooker.co.za/blog/2021/08/05/utilization.html',
    ),
  ],
);
