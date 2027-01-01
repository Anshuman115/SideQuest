import '../concepts/databases.dart';
import '../concepts/distributed_systems.dart';
import '../concepts/scalability.dart';
import '../picture.dart';
import '../quest.dart';

const otherRegionCannotTakeIt = Quest(
  title: 'Dublin fails, then Frankfurt',
  domain: Domain.reliability,
  level: 3,
  concept: multiRegionActiveActive,
  related: [loadBalancing, databaseReplication, autoscaling],
  scene: Scene(
    id: 'other-region-cannot-take-it',
    story:
        'A charity telethon takes donations in Dublin and Frankfurt at the same time. In the middle of the biggest appeal, Dublin loses power. Its donors are sent to Frankfurt, as planned. A minute later Frankfurt stops answering too.',
    facts: [
      'Each site can take 1,000 donations a second, but starts to time out above 85% of that.',
      'At the peak, each got 700. Next year 10% more are expected.',
      'An appeal\'s peak lasts five minutes. New servers need eight minutes to start.',
      'A donor who is asked to wait usually gives nothing.',
    ],
    question: 'What do you change before next year?',
    choices: [
      Choice(
        'add-when-traffic-rises',
        'Let each site add servers by itself as soon as its traffic rises.',
        verdict: Verdict.breaks,
        result: 'Frankfurt is down until the peak is over.',
        because:
            'Its new servers are ready after eight minutes. The five minutes with the most donations are over by then.',
      ),
      Choice(
        'fourteen-hundred-each',
        'Give each site enough servers for 1,400 a second, twice what each got.',
        verdict: Verdict.breaks,
        result: '1,540 a second arrive. Frankfurt fails again.',
        because:
            '1,400 is last year\'s total with nothing to spare. Growth of 10% goes past it, and timeouts begin at 85% of it, which is 1,190.',
        picture: Bars(
          'Next year, with 1,400 a second at each site',
          unit: 'a second',
          bars: [
            Bar.amount('Frankfurt, both working', 770),
            Bar.amount('Frankfurt, Dublin down', 1540, tone: Tone.bad),
          ],
          limit: Limit('85% of 1,400', 1190),
        ),
      ),
      Choice(
        'waiting-page',
        'Let each site take what it can, and show a waiting page to the rest.',
        verdict: Verdict.costs,
        result: 'Frankfurt stays up. Almost half the donors are turned away.',
        because:
            'It can take 850 of the 1,540 without timeouts. The other 690 a second are asked to wait, and most of those give nothing.',
      ),
      Choice(
        'nineteen-hundred-each',
        'Give each site enough servers for 1,900 donations a second.',
        verdict: Verdict.fits,
        result: 'Frankfurt carries everyone, 81% busy.',
        because:
            '1,540 divided by 1,900 is 81%. While both sites work, each is only 40% busy even at the peak. That empty part is what you pay for.',
        picture: Bars(
          'Next year, with 1,900 a second at each site',
          unit: 'a second',
          bars: [
            Bar.amount('Frankfurt, both working', 770),
            Bar.amount('Frankfurt, Dublin down', 1540, tone: Tone.good),
          ],
          limit: Limit('85% of 1,900', 1615),
        ),
      ),
    ],
  ),
  takeaway:
      'One site must carry the load of both at their busiest moment, with servers that are already running.',
  limit:
      'Servers do not bring back data. Donations that Dublin had not copied yet are out of reach until it has power again.',
  alternative:
      'With three sites, any two must carry the peak. That takes about 950 a second at each, or 2,850 in all instead of 3,800. You then have a third site to run.',
  why: [
    Explanation(
      'Why did Frankfurt stop completely?',
      '1,400 a second arrived at a site that can take 1,000. Requests piled up until none was answered in time. The Google SRE Book draws the same case: one cluster fails, and its traffic overloads the other.',
    ),
    Explanation(
      'Could you buy servers at the moment of failure?',
      'Other companies hit by the same failure may be asking for them too. AWS warns its customers of this. To be sure of servers in the second region, it says, have them running or reserved beforehand.',
    ),
    Explanation(
      'How busy may each site be?',
      'Count the sites that are left after a failure. AWS gives an example with three zones of one region, each at 66% of its tested load. With two sites that peak together, half is the limit, and you want to stay under it.',
    ),
    Explanation(
      'What else fills up when traffic moves?',
      'Database connections, the payment company\'s limit for that site, and caches that hold nothing about the newcomers. None of these shows up when you count servers.',
    ),
  ],
  twist: Scene(
    id: 'dublin-has-power-again',
    story:
        'Frankfurt came back after the appeal. An hour later Dublin has power too. It holds 40 donations that it took in its last seconds and never copied. Frankfurt has taken 90,000 since.',
    facts: [
      'Every donation has its own ID, and none is ever edited.',
      'Donors can look up what they gave. Some give again when they do not find it.',
      'Frankfurt can carry the rest of the evening alone. If it fails too, donations stop.',
    ],
    question: 'How do you bring Dublin back?',
    choices: [
      Choice(
        'copy-frankfurt-over',
        'Replace Dublin\'s donations with a full copy of Frankfurt\'s, then send donors.',
        verdict: Verdict.breaks,
        result: '40 donations are gone for good.',
        because:
            'Frankfurt never had them, so its copy does not either. Those donors were charged and thanked.',
        picture: Holders('Before the copy', [
          Holder('Dublin', [
            '40 that only Dublin has',
            'Nothing from the last hour',
          ], tone: Tone.bad),
          Holder('Frankfurt', [
            '90,000 from the last hour',
            'Nothing about the 40',
          ]),
        ]),
      ),
      Choice(
        'donors-first',
        'Send half of the donors to Dublin now, while the two sites copy.',
        verdict: Verdict.breaks,
        result: 'People look for their gift, and give again.',
        because:
            'Dublin lacks the last hour. Someone who gave ten minutes ago is told there is no such donation.',
        onlyIf: 'a donor lands in Dublin before the copying is done',
      ),
      Choice(
        'fill-gaps-by-id',
        'Send each site the donations it lacks, by ID. Then send donors to Dublin.',
        verdict: Verdict.fits,
        result: 'Both sites hold every donation.',
        because:
            'The 40 go to Frankfurt and the 90,000 to Dublin. No two gifts share an ID, so none is overwritten. If one of the 40 donors gave again meanwhile, both gifts now show, and you can ask.',
        picture: Messages(
          'Dublin fills its gaps before any donor arrives',
          actors: ['Dublin', 'Frankfurt', 'Donors'],
          signals: [
            Signal(0, 1, '40 you do not have'),
            Signal(1, 0, '90,000 you do not have'),
            Signal.note(0, 'Has everything', tone: Tone.good),
            Signal(2, 0, 'First few donors'),
            Signal(2, 0, 'Half of the donors'),
          ],
        ),
      ),
      Choice(
        'dublin-off-tonight',
        'Keep Dublin off tonight, and compare the two lists tomorrow.',
        verdict: Verdict.costs,
        result: 'Correct by noon. One site until then.',
        because:
            'Until then the 40 donors cannot find their gift, and some give again. If Frankfurt fails tonight, there is no second site.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'sydney-greets-level-one',
      story:
          'A word game runs in Tokyo and Sydney. Tokyo goes down for an evening, and its players are sent to Sydney. They are welcomed as new players, on level 1.',
      facts: [
        'Sydney was 35% busy, and it can carry everybody.',
        'Progress is saved after each move, in the player\'s own city.',
        'A message to the other city and back takes 120 ms. Players notice a pause of 50.',
        'Repeating the last few moves is no problem.',
      ],
      question: 'What do you change for the next time?',
      choices: [
        Choice(
          'copy-every-night',
          'Copy each player\'s progress to the other city once a night.',
          verdict: Verdict.breaks,
          result: 'Tokyo\'s players lose the whole day.',
          because:
              'By the evening the copy is most of a day old. Every level won since then is missing from it.',
        ),
        Choice(
          'both-cities-each-move',
          'While both cities are up, save each move in both before the next one.',
          verdict: Verdict.costs,
          result: 'Nothing is lost. Each move takes a pause.',
          because:
              '120 ms after every move, all year, for every player. It protects a few moves that nobody minds repeating.',
        ),
        Choice(
          'copy-moments-later',
          'Save in the home city, and send the other one a copy moments later.',
          verdict: Verdict.fits,
          result: 'Players go on from a few moves back.',
          because:
              'Play never waits for the other city. When Tokyo fails, the last seconds are missing in Sydney, and the rest is there.',
        ),
        Choice(
          'merge-when-back',
          'Let them start afresh in Sydney, and combine the two games when Tokyo is back.',
          verdict: Verdict.breaks,
          result: 'A level 240 player sees level 1 all evening.',
          because:
              'Combining may work later. Tonight people think their progress is gone, and that is what they came to continue.',
        ),
      ],
    ),
    Scene(
      id: 'sixty-plus-sixty-five',
      story:
          'An air cargo company takes bookings in Rotterdam and Singapore. The director reads about another company\'s outage. "We are at 60% and 65% at peak. That makes 125%. Double both sites."',
      facts: [
        'Both sites are the same size, and both hold every booking.',
        'At 6:00 Rotterdam is 60% busy and Singapore 20%. At 1:00 it is 10% and 65%.',
        'No hour of the day adds up to more than 80%.',
        'Each site works well up to 85%.',
      ],
      question: 'What do you advise?',
      choices: [
        Choice(
          'double-both',
          'Double both, so either can carry the two peaks together.',
          verdict: Verdict.costs,
          result: 'Safe, for twice the money.',
          because:
              'The two peaks are five hours apart. You would pay for a 125% hour that does not exist, and never pass 40%.',
        ),
        Choice(
          'one-site-is-enough',
          'Close Singapore. One site never gets more than 80% busy.',
          verdict: Verdict.breaks,
          result: 'No bookings anywhere.',
          because:
              'The sum is right, and it is the reason two sites are safe today. With one, there is nowhere to send people.',
          onlyIf: 'Rotterdam has a failure',
        ),
        Choice(
          'keep-and-rehearse',
          'Keep both sizes, and try running on one site during the busiest hour.',
          verdict: Verdict.fits,
          result: 'One site carries 80%, and you have seen it.',
          because:
              'What counts is the worst single hour of the two together. The trial also shows the limits that no busy figure mentions, such as connections.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'AWS Builders\' Library: static stability',
      'https://aws.amazon.com/builders-library/static-stability-using-availability-zones/',
    ),
    Source(
      'Google SRE Book: cascading failures',
      'https://sre.google/sre-book/addressing-cascading-failures/',
    ),
    Source(
      'AWS: servers in a second region',
      'https://docs.aws.amazon.com/whitepapers/latest/aws-fault-isolation-boundaries/regional-services.html',
    ),
  ],
);
