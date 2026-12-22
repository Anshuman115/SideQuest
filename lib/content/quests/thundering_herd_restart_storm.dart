import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const thunderingHerdRestartStorm = Quest(
  title: 'Two seconds off, then down',
  domain: Domain.reliability,
  level: 1,
  concept: retriesAndBackoff,
  related: [thunderingHerd, connectionPoolExhaustion],
  scene: Scene(
    id: 'thundering-herd-restart-storm',
    story:
        'The network to your database drops for two seconds. All 400 app servers lose their connections. The network comes back, but the database stops responding and stays that way.',
    facts: [
      'Above 100 new connection attempts a second, nearly all of them time out.',
      'A server that fails to connect tries again exactly one second later.',
      'These short drops happen often, sometimes at night.',
    ],
    question: 'How should the servers reconnect?',
    choices: [
      Choice(
        'wait-ten-seconds',
        'Each server waits 10 seconds between tries instead of 1.',
        verdict: Verdict.breaks,
        result: '400 attempts arrive together every 10 seconds.',
        because:
            'The servers failed together, so they wait together. The gaps are longer, but each burst is as big as before.',
      ),
      Choice(
        'double-the-wait',
        'Each server doubles its wait after each failure: 1, 2, 4, 8 seconds.',
        verdict: Verdict.breaks,
        result: 'Every round is still 400 at once.',
        because:
            'All 400 do the same sums from the same starting moment. The bursts get rarer, not smaller.',
        picture: Bars(
          'Each try happens on all servers together',
          unit: 'attempts',
          bars: [
            Bar.amount('Try at 0 seconds', 400, tone: Tone.bad),
            Bar.amount('Try at 1 second', 400, tone: Tone.bad),
            Bar.amount('Try at 3 seconds', 400, tone: Tone.bad),
            Bar.amount('Try at 7 seconds', 400, tone: Tone.bad),
          ],
          limit: Limit('Database copes with', 100),
        ),
      ),
      Choice(
        'random-growing-wait',
        'Each server waits a random time, from a range that doubles after each failure.',
        verdict: Verdict.fits,
        result: 'All 400 get back in within a few rounds.',
        because:
            'First the tries spread over 1 second, then 2, 4 and 8. Once they arrive below 100 a second they succeed, and those servers stop asking.',
        picture: Bars(
          'If every server still needs to connect each round',
          unit: 'a second',
          bars: [
            Bar.amount('Spread over 1 second', 400, tone: Tone.bad),
            Bar.amount('Spread over 2 seconds', 200, tone: Tone.bad),
            Bar.amount('Spread over 4 seconds', 100),
            Bar.amount('Spread over 8 seconds', 50, tone: Tone.good),
          ],
          limit: Limit('Database copes with', 100),
        ),
      ),
      Choice(
        'restart-in-groups',
        'Someone stops all app servers, then starts them again 50 at a time.',
        verdict: Verdict.costs,
        result: 'It recovers once somebody gets up and does it.',
        because:
            '50 at a time is well under the limit. But the whole service is off meanwhile, and a two second drop now needs a person.',
      ),
    ],
  ),
  takeaway:
      'Grow the wait after each failure, and make it random so that machines that failed together do not return together.',
  limit:
      'Spreading tries out cannot help if the database cannot carry the normal load afterwards, or if there are far more clients than the waits can spread.',
  alternative:
      'With only a handful of app servers, all of them together stay far below 100 a second. A plain short wait would do.',
  why: [
    Explanation(
      'Should the very first try be random too?',
      'Yes. If all 400 try the moment the network returns, the first burst hits at full size. A small random delay before it costs almost nothing.',
    ),
    Explanation(
      'Why grow the range at all?',
      'You do not know how crowded it is. A small range is quick when only a few servers failed. Each new failure suggests the crowd is bigger than you thought, so the range widens.',
    ),
    Explanation(
      'Does randomness make recovery slower?',
      'Some servers wait longer than one second. But the database answers them, so the whole group is back far sooner than by failing together again and again.',
    ),
    Explanation(
      'Is every call safe to retry?',
      'Connecting is. A write that may already have happened is not, unless the database or your code can recognise the repeat.',
    ),
  ],
  twist: Scene(
    id: 'ten-minute-network-outage',
    story:
        'Your servers now wait a random time from a doubling range. Then the network fails for 10 minutes, not two seconds.',
    facts: [
      'Above 100 attempts a second, the database still times out.',
      'The business can accept two minutes of recovery after the network returns.',
    ],
    question: 'How far should the range be allowed to grow?',
    choices: [
      Choice(
        'no-limit',
        'No limit. Keep doubling for as long as tries fail.',
        verdict: Verdict.breaks,
        result: 'Many servers stay idle for minutes after recovery.',
        because:
            'Doubling from 1 second, the range can be about 17 minutes by then. A server that just picked a long wait cannot know the network is back.',
      ),
      Choice(
        'cap-two-seconds',
        'Stop growing at 2 seconds, so servers return quickly.',
        verdict: Verdict.breaks,
        result: 'The database is flooded again.',
        because:
            'With waits of 2 seconds at most, 400 servers make at least 200 tries a second. That is at least double what the database takes.',
      ),
      Choice(
        'cap-sixty-seconds',
        'Stop growing at 60 seconds, and keep picking at random.',
        verdict: Verdict.fits,
        result: 'Everyone is back within about a minute.',
        because:
            'No server waits more than 60 seconds, and 400 servers spread that widely stay far below 100 tries a second.',
        picture: Bars(
          'Longest wait after the network returns',
          unit: 'seconds',
          bars: [
            Bar.amount('Range capped at 60', 60, tone: Tone.good),
            Bar.amount('No cap, after 10 minutes', 1000, tone: Tone.bad),
          ],
          limit: Limit('Two minutes allowed', 120),
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'chat-phones-reconnect',
      story:
          'A chat server restarts. 300,000 phones lose their connection at the same moment and reconnect at once. The server falls over as soon as it is back, again and again.',
      facts: [
        'A server can take 8,000 new connections a second.',
        'People accept up to a minute before messages resume.',
      ],
      question: 'What should the phone app do?',
      choices: [
        Choice(
          'wait-five-seconds',
          'Wait 5 seconds after losing the connection, then reconnect.',
          verdict: Verdict.breaks,
          result: 'The same crowd arrives 5 seconds later.',
          because:
              'Every phone lost the connection together, so a fixed wait ends together.',
        ),
        Choice(
          'random-minute',
          'Wait a random time up to 60 seconds, then reconnect.',
          verdict: Verdict.fits,
          result: 'About 5,000 a second. The server stays up.',
          because:
              '300,000 phones spread over 60 seconds is 5,000 a second, under the 8,000 it can take.',
        ),
        Choice(
          'retry-without-waiting',
          'Reconnect at once, and keep trying until it works.',
          verdict: Verdict.breaks,
          result: 'The server keeps falling over.',
          because:
              'Each failed phone comes straight back, so the crowd never gets smaller.',
        ),
      ],
    ),
    Scene(
      id: 'library-search-pileup',
      story:
          'A bookshop\'s search slows down for a moment. Seconds later the database is buried. One shopper\'s search can reach it 27 times.',
      facts: [
        'The phone app tries a failed search three times in all.',
        'The web server and the database driver each do the same.',
        'A single dropped request is common and worth one more try.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'shorter-waits',
          'Give each layer a shorter timeout, so failures show sooner.',
          verdict: Verdict.breaks,
          result: 'The retries just start earlier.',
          because:
              'Three layers still multiply three tries each, and slow searches that would have finished are now repeated too.',
        ),
        Choice(
          'random-at-every-layer',
          'Keep three tries in every layer, with random growing waits.',
          verdict: Verdict.breaks,
          result: 'Still up to 27 queries per search.',
          because:
              'Random waits spread the load over time but do not make it smaller. A struggling database still gets all of it.',
        ),
        Choice(
          'retry-in-one-layer',
          'Retry in the phone app only, with random growing waits.',
          verdict: Verdict.fits,
          result: 'At most 3 queries per search.',
          because:
              'A request dropped anywhere on the way is still tried again. The other two layers pass the error up without repeating it.',
        ),
        Choice(
          'remove-retries',
          'Remove retries from all three layers.',
          verdict: Verdict.costs,
          result: '1 query per search, but shoppers see more errors.',
          because:
              'The pile up is gone. So is the easy rescue of a single dropped request.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'AWS Architecture Blog: Exponential Backoff and Jitter',
      'https://aws.amazon.com/blogs/architecture/exponential-backoff-and-jitter/',
    ),
  ],
);
