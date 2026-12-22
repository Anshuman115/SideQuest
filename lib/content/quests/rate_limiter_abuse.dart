import '../concepts/reliability.dart';
import '../concepts/scalability.dart';
import '../picture.dart';
import '../quest.dart';

const rateLimiterAbuse = Quest(
  title: 'Sold 100, getting 900',
  domain: Domain.reliability,
  level: 1,
  concept: rateLimiting,
  related: [loadBalancing, horizontalScaling, gracefulDegradation],
  scene: Scene(
    id: 'rate-limiter-abuse',
    story:
        'You sell a weather API at 100 requests a second per customer. One customer is getting 900 a second through, yet no server has ever refused them.',
    facts: [
      'Ten servers share the traffic evenly.',
      'Each server counts requests in its own memory and refuses above 100 a second.',
      'Servers are added and removed as traffic changes, and each can handle 800 requests a second, refusals included.',
    ],
    question: 'How do you hold the customer to 100?',
    choices: [
      Choice(
        'ten-each',
        'Lower each server\'s limit to 10 requests a second.',
        verdict: Verdict.breaks,
        result: 'The total moves with the number of servers.',
        because:
            'With 10 servers it adds up to 100. At 20 servers it is 200, and at 5 a paying customer gets only 50.',
      ),
      Choice(
        'block-ip',
        'Have each server block any address that goes over 100 on that server.',
        verdict: Verdict.breaks,
        result: 'Nobody is blocked. The 900 continue.',
        because:
            'Each server sees only 90 a second from this customer, so none of them ever finds them over the line.',
        picture: Bars(
          'What is counted in one second',
          unit: 'requests',
          bars: [
            Bar.amount('Seen by server 1', 90),
            Bar.amount('Seen by server 2', 90),
            Bar.amount('Sent to all ten', 900, tone: Tone.bad),
          ],
          limit: Limit('Limit', 100),
        ),
      ),
      Choice(
        'shared-redis-counter',
        'Keep one count per customer in Redis, which every server adds to.',
        verdict: Verdict.fits,
        result: '100 get through each second. The rest are refused.',
        because:
            'Adding one returns the new total in a single step, so two servers cannot both take the hundredth place. It works with any number of servers.',
        picture: Messages(
          'Near the end of one second\'s count',
          actors: ['Server A', 'Redis', 'Server B'],
          signals: [
            Signal(0, 1, 'Add 1 for this customer'),
            Signal(1, 0, 'Total 100'),
            Signal.note(0, 'Allows it', tone: Tone.good),
            Signal(2, 1, 'Add 1 for this customer'),
            Signal(1, 2, 'Total 101'),
            Signal.note(2, 'Refuses it', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'pin-customer',
        'Send all of one customer\'s requests to the same server.',
        verdict: Verdict.breaks,
        result: 'That server drowns.',
        because:
            'It counts correctly, but 900 requests a second arrive at a server that handles 800. Other customers on it get errors too.',
      ),
    ],
  ),
  takeaway:
      'A limit across many servers needs one shared count, or each server\'s share of it.',
  limit:
      'Every request now waits for Redis. It also depends on Redis being up, and counting by whole seconds allows a short burst where two seconds meet.',
  alternative:
      'With a fixed set of servers, even traffic and a rough limit, giving each server a tenth avoids the extra call altogether.',
  why: [
    Explanation(
      'Why not read the count, then add one?',
      'Two servers can both read 99 and both allow a request. Adding first and looking at the number that comes back closes that gap.',
    ),
    Explanation(
      'How does the count start again each second?',
      'Put the second in the name of the counter, and let old counters expire. Each new second starts from zero.',
    ),
    Explanation(
      'What should a refused request receive?',
      'The status 429, which means too many requests. A Retry-After header can say when to try again, so well behaved programs slow down.',
    ),
  ],
  twist: Scene(
    id: 'shared-counter-silent',
    story:
        'Redis stops answering for 30 seconds. The servers give up waiting on it after a few milliseconds, and now have to decide what to do with each request.',
    facts: [
      'The forecast machines behind the API can handle 3,000 requests a second.',
      'All customers normally total 1,500 a second.',
      'The heavy customer can send 5,000 a second.',
      'Each server knows there are ten of them, with traffic spread evenly.',
    ],
    question: 'What should the servers do until Redis is back?',
    choices: [
      Choice(
        'refuse-all',
        'Refuse requests until the count can be checked again.',
        verdict: Verdict.breaks,
        result: 'Every customer gets errors for 30 seconds.',
        because:
            'The forecasts are working. A broken counter has turned into a full outage.',
      ),
      Choice(
        'allow-all',
        'Allow every request until Redis answers again.',
        verdict: Verdict.breaks,
        result: 'The forecast machines are overloaded.',
        because:
            '1,500 normal requests plus 5,000 is far above 3,000. Everyone suffers for one customer.',
        onlyIf: 'the heavy customer is sending hard during those 30 seconds',
      ),
      Choice(
        'local-share',
        'Count in each server\'s memory, allowing 10 a second per customer.',
        verdict: Verdict.fits,
        result: 'Service carries on, with roughly the same limit.',
        because:
            'Ten servers at 10 each is 100. It is less exact than the shared count, which is acceptable for half a minute.',
        picture: Bars(
          'Requests reaching the forecast machines each second',
          unit: 'requests',
          bars: [
            Bar.amount('Allow everything', 6500, tone: Tone.bad),
            Bar.amount('Each server takes a share', 1600, tone: Tone.good),
          ],
          limit: Limit('Machines handle', 3000),
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'gym-password-guesses',
      story:
          'A gym app should allow 5 wrong passwords a minute on each account. The logs show one account taking 40 wrong guesses a minute.',
      facts: [
        'The app runs on 8 servers, each counting in its own memory.',
        'Guesses can come from many internet addresses.',
        'Members often mistype once or twice.',
      ],
      question: 'How do you get back to 5 a minute?',
      choices: [
        Choice(
          'one-guess-each',
          'Allow only 1 wrong guess a minute on each server.',
          verdict: Verdict.breaks,
          result: 'Still 8 a minute, and typos lock members out.',
          because:
              'Eight servers allow one each. A member who mistypes twice on the same server is refused.',
        ),
        Choice(
          'count-per-address',
          'Keep one count per internet address in a store all servers share.',
          verdict: Verdict.breaks,
          result: 'The account is still guessed at.',
          because:
              'Each address stays under its own limit while together they keep trying one password after another.',
          onlyIf: 'the guesses come from many addresses',
        ),
        Choice(
          'count-per-account-shared',
          'Keep one count per account in a store all servers share.',
          verdict: Verdict.fits,
          result: '5 wrong guesses a minute, however they arrive.',
          because:
              'Every server adds to the same number, and it follows the account under attack, not the sender.',
        ),
      ],
    ),
    Scene(
      id: 'sms-send-limit',
      story:
          'A shop sends order updates by SMS. Each of its six workers is set to send up to 30 messages a second, and the SMS company rejects many of them.',
      facts: [
        'The SMS company allows 30 messages a second for the whole shop.',
        'Often only one or two workers have messages to send.',
        'All workers can reach the same Redis.',
      ],
      question: 'How should the workers pace themselves?',
      choices: [
        Choice(
          'five-each',
          'Limit each of the six workers to 5 a second.',
          verdict: Verdict.costs,
          result: 'No rejections, but a lone busy worker crawls.',
          because: 'It sends 5 a second while 25 of the allowed 30 go unused.',
        ),
        Choice(
          'resend-at-once',
          'Send every rejected message again straight away.',
          verdict: Verdict.breaks,
          result: 'Even more messages are rejected.',
          because:
              'The workers were already over the limit, and each rejection now adds another request.',
        ),
        Choice(
          'shared-send-count',
          'Have workers take each send from one shared count of 30 a second.',
          verdict: Verdict.fits,
          result: '30 a second in total, shared as needed.',
          because:
              'A lone worker may use all 30. Six busy workers split them, and nobody goes over.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Redis INCR: the rate limiter pattern',
      'https://redis.io/docs/latest/commands/incr/',
    ),
  ],
);
