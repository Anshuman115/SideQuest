import '../concepts/databases.dart';
import '../concepts/interview_fundamentals.dart';
import '../concepts/scalability.dart';
import '../picture.dart';
import '../quest.dart';

const oneCustomerFillsAShard = Quest(
  title: '1,800 GB on server eight',
  domain: Domain.data,
  level: 2,
  concept: databaseSharding,
  related: [hotPartition, consistentHashing, backOfEnvelopeEstimation],
  scene: Scene(
    id: 'one-customer-fills-a-shard',
    story:
        'A podcast host keeps a row for every play, on eight database servers. The network that owns the show decides the server. Seven hold about 500 GB each. The eighth holds 1,800 GB, nearly all from one network. Its disk ends at 2,000, and plays keep arriving.',
    facts: [
      'The busiest page shows the plays of one show. It opens 400 times a second.',
      'The big network owns 900 shows. No show on any network fills more than 30 GB.',
      'No server can take a bigger disk.',
    ],
    question: 'What should decide which server a play goes to?',
    choices: [
      Choice(
        'network-own-server',
        'The network, as now, but keep server eight for the big one alone.',
        verdict: Verdict.breaks,
        result: 'Server eight still fills up.',
        because:
            'Hardly anything on it belongs to anyone else, so moving the others off frees almost no space. The big network keeps growing on one disk.',
      ),
      Choice(
        'play-id',
        'The ID of the play itself, scrambled so that rows spread evenly.',
        verdict: Verdict.costs,
        result: 'Even disks. Every page asks all eight servers.',
        because:
            "A show's plays are now everywhere. 400 pages a second become 3,200 queries, and each page waits for the slowest of eight answers.",
        picture: Bars(
          'Database queries each second for the show page',
          unit: 'queries',
          bars: [
            Bar.amount('A show on one server', 400),
            Bar.amount('A show on all eight', 3200, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'show-id',
        'The show that was played, whichever network owns it.',
        verdict: Verdict.fits,
        result: 'About 660 GB on each server.',
        because:
            "The big network's 900 shows scatter over all eight servers. Each show stays whole, so its page still asks only one.",
        picture: Bars(
          'The same 5,300 GB, before and after',
          unit: 'GB',
          bars: [
            Bar.amount('Seven servers, by network', 500),
            Bar.amount('Server eight, by network', 1800, tone: Tone.bad),
            Bar.amount('Each server, by show', 660, tone: Tone.good),
          ],
          limit: Limit('Disk full', 2000),
        ),
      ),
    ],
  ),
  takeaway:
      'Split data by the thing your busiest page shows, if one such thing always fits on one server.',
  limit:
      'A single show could still grow too big or too popular for its server, and this rule has no answer to that.',
  alternative:
      'If most pages covered a whole network, and no network could outgrow a server, splitting by network would be the better choice.',
  why: [
    Explanation(
      'Where does 660 GB come from?',
      'Seven servers with 500 GB and one with 1,800 make 5,300 GB. Divided by eight, that is about 660. It comes out close to even because the largest show is only 30 GB.',
    ),
    Explanation(
      'How does a page know which server to ask?',
      'It applies the same rule as the save did: this show, so that server. In MongoDB, for example, this happens for you. A query that names the chosen field goes only to servers holding it. Any other query goes to all of them.',
    ),
    Explanation(
      'Can the rule be changed later?',
      'Yes, but many rows have to move while people use the site. From version 5.0, MongoDB can do the moving for you. If your own app does it, it must know both places until the last row has moved.',
    ),
  ],
  twist: Scene(
    id: 'totals-for-nine-hundred-shows',
    story:
        "Plays are now split by show. The big network's owner opens her home page, which adds up 30 days of plays for all 900 shows, one show after another. It takes 40 seconds.",
    facts: [
      'Networks open their home pages about 30 times a second in total.',
      'The totals may be ten minutes old.',
    ],
    question: 'Where should the home page get its totals?',
    choices: [
      Choice(
        'all-servers-at-once',
        'From all eight servers at the same time, adding up their answers.',
        verdict: Verdict.costs,
        result: 'About 5 seconds, and a heavy read every time.',
        because:
            "Eight servers share the adding, about 112 shows each. Every opening still rereads 30 days of raw plays, and slows the pages of other people's shows.",
      ),
      Choice(
        'daily-totals-by-network',
        'From a second table with one row per show per day, split by network.',
        verdict: Verdict.fits,
        result: 'One server, 27,000 small rows.',
        because:
            '900 shows over 30 days make 27,000 totals, refreshed every ten minutes. Her whole network fits on one server again, because a total stays the same size however many people listen.',
        picture: Holders('The same plays, kept two ways', [
          Holder('Raw plays', [
            'One row per play',
            'Split by show',
            'Read by the show page',
          ]),
          Holder('Daily totals', [
            'One row per show per day',
            'Split by network',
            'Read by the home page',
          ], tone: Tone.good),
        ]),
      ),
      Choice(
        'network-side-by-side',
        "From the raw plays, moved so that one network's shows share a server.",
        verdict: Verdict.breaks,
        result: 'The full disk is back.',
        because:
            "All of the big network's plays return to one server, and they were what filled it.",
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'two-drones-that-never-land',
      story:
          'A survey firm keeps flight readings on six servers, split by drone. It owns eight drones. Two of them fly day and night, and their two servers are nearly full. The other four have plenty of room.',
      facts: [
        'A page shows the readings of one drone for one day.',
        'A full day of one drone takes 2 GB. A server holds 2,000 GB.',
      ],
      question: 'What should decide which server a reading goes to?',
      choices: [
        Choice(
          'busy-drones-alone',
          'The drone, as now, with a server reserved for each of the busy two.',
          verdict: Verdict.breaks,
          result: 'The same two servers still fill up.',
          because:
              'Each busy drone adds 2 GB a day to one disk. Moving other drones off that disk buys some room, once.',
        ),
        Choice(
          'drone-and-day',
          'The drone and the date, taken together as one value.',
          verdict: Verdict.fits,
          result: 'All six fill evenly. A page asks one.',
          because:
              "A busy drone's Monday and Tuesday can now sit on different servers. Each day is a 2 GB piece that stays whole, and a page wants exactly one.",
        ),
        Choice(
          'reading-id',
          'The ID of the reading, scrambled so that rows spread evenly.',
          verdict: Verdict.costs,
          result: 'All six fill evenly. A page asks all six.',
          because:
              "One drone's day is scattered over every server. Each page sends six queries and waits for the slowest.",
        ),
      ],
    ),
    Scene(
      id: 'meter-readings-this-month',
      story:
          "A water utility keeps meter readings on 12 servers, one for each month. Since meters began reporting every minute, this month's server cannot keep up. The other eleven are almost idle.",
      facts: [
        '4 million meters send about 67,000 readings a second. One server can save about 20,000.',
        "A bill, or a check for leaks, reads one meter's past year.",
      ],
      question: 'What should decide where a reading goes?',
      choices: [
        Choice(
          'hour-of-reading',
          'The hour it was taken, so that a new server takes over every hour.',
          verdict: Verdict.breaks,
          result: 'A different server falls behind every hour.',
          because:
              'All 67,000 readings a second carry the same hour, so they still arrive at one server.',
        ),
        Choice(
          'meter-that-sent-it',
          'The meter that sent it, whatever the date.',
          verdict: Verdict.fits,
          result: 'About 5,600 readings a second on each server.',
          because:
              "Every minute's readings spread over all 12 servers. A meter's year sits on one of them, so a bill asks once.",
        ),
        Choice(
          'random-number',
          'A random number, drawn for each reading as it arrives.',
          verdict: Verdict.costs,
          result: 'Saving keeps up. Each bill asks 12 servers.',
          because:
              "One meter's year is scattered over every server. Billing all 4 million meters takes 48 million queries.",
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'MongoDB: choose a shard key',
      'https://www.mongodb.com/docs/manual/core/sharding-choose-a-shard-key/',
    ),
    Source(
      'MongoDB: change the shard key later',
      'https://www.mongodb.com/docs/manual/core/sharding-reshard-a-collection/',
    ),
  ],
);
