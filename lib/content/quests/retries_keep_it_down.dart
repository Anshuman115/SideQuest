import '../concepts/reliability.dart';
import '../concepts/scalability.dart';
import '../picture.dart';
import '../quest.dart';

const retriesKeepItDown = Quest(
  title: 'Still down after the last rocket',
  domain: Domain.reliability,
  level: 3,
  concept: retryBudget,
  related: [retriesAndBackoff, circuitBreaker, bulkheadPattern],
  scene: Scene(
    id: 'retries-keep-it-down',
    story:
        'A city streams its fireworks. The database behind the video and the chat stalls for ten seconds, then stays down for 40 minutes. No extra viewers came. When a call fails, the app tries it twice more.',
    facts: [
      'The app asks a stream service, which asks the database: 10,000 calls a second, before any second tries.',
      'The database can answer 12,000 a second. Asked for more, it times out on nearly all.',
      'On a normal day, 1 database call in 1,000 gets lost on the way.',
    ],
    question: 'What do you change?',
    choices: [
      Choice(
        'growing-random-waits',
        'Keep the app\'s three tries, with random waits that grow after each failure.',
        verdict: Verdict.breaks,
        result: 'Still about 30,000 calls a second.',
        because:
            'The waits delay the calls and remove none. New calls keep coming, so the old tries land on top of them, and the database stays down.',
        picture: Bars(
          'Calls a second, while nearly all fail',
          unit: 'calls',
          bars: [
            Bar('First tries', 0, 10000),
            Bar('Second tries, later', 10000, 20000, tone: Tone.bad),
            Bar('Third tries, later', 20000, 30000, tone: Tone.bad),
          ],
          limit: Limit('Database can answer', 12000),
        ),
      ),
      Choice(
        'two-tries',
        'Cut the app to two tries for each call.',
        verdict: Verdict.breaks,
        result: '20,000 calls a second. It takes 12,000.',
        because:
            'Fewer than before, and still too many. As long as nearly all calls fail, each one comes twice, so they go on failing.',
      ),
      Choice(
        'one-try-each',
        'Stop trying again. If a call fails, show an error at once.',
        verdict: Verdict.costs,
        result: 'The database recovers. Ten viewers a second see errors.',
        because:
            'At 10,000 a second, the database is never over its 12,000. But 1 call in 1,000 is lost on any normal day, and a second try would have saved it.',
      ),
      Choice(
        'one-in-ten-extra',
        'Let the stream service try again instead, for one call in ten at most.',
        verdict: Verdict.fits,
        result: 'At most 11,000 calls a second.',
        because:
            'On a normal day about 10 calls a second are lost, and each gets another try. When everything fails, only 1,000 do. The database has room for those, and it recovers.',
        picture: Bars(
          'Calls a second, while nearly all fail',
          unit: 'calls',
          bars: [
            Bar('First tries', 0, 10000),
            Bar('Second tries, 1 in 10', 10000, 11000, tone: Tone.good),
          ],
          limit: Limit('Database can answer', 12000),
        ),
      ),
    ],
  ),
  takeaway:
      'When a server has too much to do, retries keep it down. Let one layer retry, and cap its share.',
  limit:
      'People retry too. A viewer who sees an error presses Play again, and to your servers that is a new call.',
  alternative:
      'If the database could answer 30,000 calls a second, the app\'s three tries would be safe, and more viewers would get through a bad moment.',
  why: [
    Explanation(
      'Why did it stay down after the ten seconds?',
      'The stall made calls fail, so each came three times, and 30,000 a second is too much. Then calls failed because of the retries. The Google SRE Book describes this loop as something that keeps a server overloaded.',
    ),
    Explanation(
      'Why not keep the retries in the app?',
      'A phone makes only a handful of calls, so it has nothing to take ten percent of. The stream service makes all 10,000, and it is next to the database, so it sees each of them fail.',
    ),
    Explanation(
      'How does it count the ten percent?',
      'Each new call adds a tenth of a token, and a retry spends a whole one. No tokens, no retry. AWS\'s libraries do something similar in their standard mode. There the tokens come back only when calls work, so in an outage retries soon stop.',
    ),
    Explanation(
      'Why ten percent?',
      'It must fit in the room the database has left, which here is 20%. Google describes 10% for each client. The worst case is then 1.1 times the calls instead of 3.',
    ),
  ],
  twist: Scene(
    id: 'chat-spends-the-retries',
    story:
        'The limit works. A week later the chat table is locked for 20 minutes, and every chat load fails. The video tables are fine. Yet a lost video start is now rarely tried again, and that viewer sees a black screen.',
    facts: [
      'Of 10,000 calls a second, 9,000 load chat and 1,000 start a video.',
      'Together they may use 1,000 retries a second.',
      'The database can still answer 12,000 calls a second.',
    ],
    question: 'How do video starts get their retries back?',
    choices: [
      Choice(
        'raise-to-half',
        'Raise the limit from one extra call in ten to five in ten.',
        verdict: Verdict.breaks,
        result: '15,000 calls a second. Video goes down too.',
        because:
            '9,000 failing chat loads can use up all 5,000 retries. The database can answer 12,000 calls, so now everything times out.',
      ),
      Choice(
        'starts-without-limit',
        'Keep the limit for chat, and let video starts try three times freely.',
        verdict: Verdict.breaks,
        result: 'Up to 12,900 calls a second.',
        because:
            '10,000 calls, 900 chat retries and 2,000 more from the starts. It works while starts are healthy, and pushes the database under when they are not.',
        onlyIf: 'video starts begin to fail too',
      ),
      Choice(
        'limit-for-each-kind',
        'Give chat and video starts one extra call in ten each.',
        verdict: Verdict.fits,
        result: 'Chat gets 900 retries. Video starts get 100.',
        because:
            'About one start a second is lost, so 100 is plenty. Chat can use up only its own 900, and the total is still 11,000.',
        picture: Bars(
          'Retries while all chat loads fail',
          unit: 'a second',
          bars: [
            Bar.amount('Chat may use', 900),
            Bar.amount('Video starts may use', 100, tone: Tone.good),
            Bar.amount('Video starts need', 1),
          ],
        ),
      ),
      Choice(
        'chat-never-retries',
        'Stop retrying chat loads, so that only video starts can use the limit.',
        verdict: Verdict.costs,
        result: 'Starts are saved. Nine chats a second open empty.',
        because:
            'On a normal day 1 chat load in 1,000 is lost, which is 9 a second. A second try would fix those, and there is room for it.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'forty-five-tries-one-text',
      story:
          'An optician texts people when their glasses are ready. The text company is down for 20 minutes. Many people never get their text, and the bill shows 45 attempts for each of them.',
      facts: [
        'A queue hands out a failed text five times, one minute apart.',
        'Each time, the worker tries three times within a second. So does the library it calls.',
        'Failed attempts are charged. The company\'s outages last up to 30 minutes.',
        'A text may arrive an hour late.',
      ],
      question: 'Which tries do you keep?',
      choices: [
        Choice(
          'library-three-times',
          'Only those of the library: three times within a second.',
          verdict: Verdict.breaks,
          result: 'All three fall into the outage.',
          because:
              'The library is closest to the failure, but it is done after a second. The company needs half an hour.',
        ),
        Choice(
          'one-in-ten-texts',
          'Only those of the library, with one extra try for every ten texts.',
          verdict: Verdict.breaks,
          result: 'The texts of those 20 minutes are lost.',
          because:
              'That limit protects a company that has too much to do. This one is down, and its texts can wait.',
        ),
        Choice(
          'queue-ten-minutes',
          'Only those of the queue: five times, ten minutes apart.',
          verdict: Verdict.fits,
          result: 'Every text arrives, after five attempts at most.',
          because:
              'The last attempt comes 40 minutes after the first, and outages end within 30. Worker and library report the failure and try nothing themselves.',
        ),
        Choice(
          'all-ten-minutes',
          'All of them, but with ten minutes between the queue\'s five tries.',
          verdict: Verdict.costs,
          result: 'Every text arrives. You pay for nine tries each round.',
          because:
              'Three times three within one second is nine charges, and the eight extra ones find the same outage as the first.',
        ),
      ],
    ),
    Scene(
      id: 'night-bookings-give-up',
      story:
          'A coach ticket site asks the bus station\'s computer to confirm each booking. It tries up to three times, but retries stay under 10% of the calls. Days go well. At night each lost call is a failed booking.',
      facts: [
        'Calls a minute: 5,000 by day, 5 on most nights, 5,000 on the night before a holiday.',
        'The limit is worked out for each minute.',
        'The station can answer 6,000 calls a minute.',
        'Day and night, 1 call in 100 gets lost.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'half-of-calls',
          'Raise the limit from 10% to 50% of the calls.',
          verdict: Verdict.breaks,
          result: '7,500 calls a minute. The station takes 6,000.',
          because:
              'Half of 5 is two retries, so nights are fixed. By day, one stumble brings 7,500 calls a minute and keeps the station\'s computer down.',
          onlyIf: 'most calls fail during the day',
        ),
        Choice(
          'ten-percent-of-day',
          'Work out the 10% over a whole day instead of a minute.',
          verdict: Verdict.breaks,
          result: 'Up to 15,000 calls a minute.',
          because:
              'By noon there are over 100,000 unused retries. When the station\'s computer stumbles, every booking can use all three tries at once.',
          onlyIf: 'most calls fail during the day',
        ),
        Choice(
          'ten-or-ten',
          'Allow 10% of the calls or 10 retries a minute, whichever is more.',
          verdict: Verdict.fits,
          result: 'Nights get their retries. Days stay within 5,500.',
          because:
              '10% of 5 calls is half a retry, so nothing was ever tried again. Ten more calls a minute mean nothing to the station.',
        ),
        Choice(
          'no-limit-at-night',
          'Switch the limit off between 22:00 and 6:00.',
          verdict: Verdict.breaks,
          result: '15,000 calls a minute, the night before a holiday.',
          because:
              'On most nights, three times 5 calls is harmless. Before a holiday it is three times 5,000, and nothing holds the retries back.',
          onlyIf: 'most calls fail that night',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Google SRE Book: handling overload',
      'https://sre.google/sre-book/handling-overload/',
    ),
    Source(
      'Google SRE Book: retries at several layers',
      'https://sre.google/sre-book/addressing-cascading-failures/',
    ),
    Source(
      'AWS SDKs: retry behavior and retry quota',
      'https://docs.aws.amazon.com/sdkref/latest/guide/feature-retry-behavior.html',
    ),
  ],
);
