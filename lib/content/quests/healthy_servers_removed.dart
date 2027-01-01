import '../concepts/observability.dart';
import '../concepts/reliability.dart';
import '../concepts/scalability.dart';
import '../picture.dart';
import '../quest.dart';

const healthyServersRemoved = Quest(
  title: 'Every morning at eight',
  domain: Domain.reliability,
  level: 2,
  concept: healthChecks,
  related: [loadBalancing, gracefulDegradation],
  scene: Scene(
    id: 'healthy-servers-removed',
    story:
        'At eight each morning a radio station\'s website shows everyone an error for about a minute. All 8 web servers are running at that moment, and none of them is busy.',
    facts: [
      'Every 5 seconds the load balancer has each server run a small query on the shared database.',
      'After two bad answers in a row, a server gets no visitors. With none left, visitors get an error.',
      'At eight the database stalls for a minute. Only song requests use it.',
      'Last month one server froze. It accepted connections and never answered.',
    ],
    question: 'What should decide whether a server gets visitors?',
    choices: [
      Choice(
        'twenty-bad-answers',
        'The same query, but a server leaves only after 20 bad answers.',
        verdict: Verdict.costs,
        result: 'Eight o\'clock is fine. A frozen server stays 100 seconds.',
        because:
            'The stall gives about 12 bad answers, so nobody leaves. But a server that freezes keeps one visitor in eight waiting for all of those 100 seconds.',
      ),
      Choice(
        'accepts-connection',
        'Whether it accepts a new network connection.',
        verdict: Verdict.breaks,
        result: 'Eight o\'clock is fine. A frozen server is never removed.',
        because:
            'Last month\'s frozen server accepted connections too. One visitor in eight waited for a page that never came.',
        onlyIf: 'a server freezes as one did last month',
      ),
      Choice(
        'page-from-own-memory',
        'Whether it can return the live player page.',
        verdict: Verdict.fits,
        result: 'The site stays up at eight. Only song requests fail.',
        because:
            'The page comes from the server\'s own memory, so the stall changes no answer. A frozen server cannot return it, and is soon out.',
        picture: Messages(
          'Eight o\'clock, on a day when server 7 freezes',
          actors: ['Database', 'Balancer', 'Server 3', 'Server 7'],
          signals: [
            Signal.note(0, 'Stalls for a minute', tone: Tone.bad),
            Signal(1, 2, 'Player page?'),
            Signal(2, 1, 'Here it is', tone: Tone.good),
            Signal(1, 3, 'Player page?'),
            Signal.note(3, 'Frozen, no answer', tone: Tone.bad),
            Signal.note(1, 'Keeps 3, removes 7', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'query-and-page',
        'The query and the live player page. Both must work.',
        verdict: Verdict.breaks,
        result: 'The same error, every morning at eight.',
        because:
            'The page works on all 8 servers, and the query on none. A check that needs both fails everywhere at once.',
        picture: Slots('Servers that get visitors', [
          SlotRow('7:59', used: 8, of: 8),
          SlotRow(
            '8:00:15',
            used: 0,
            of: 8,
            note: 'Everyone sees an error',
            tone: Tone.bad,
          ),
          SlotRow('8:01:15', used: 8, of: 8),
        ]),
      ),
    ],
  ),
  takeaway:
      'Take a server out for its own faults. A check on something all servers share can remove all of them at once.',
  limit:
      'A server can return this page and still fail at everything else. The check only knows about that one page.',
  alternative:
      'If no page could work without the database, checking it would cost much less. Visitors would get a clear error in place of broken pages.',
  why: [
    Explanation(
      'Why not test everything a server needs?',
      'The check has one power: to remove this server. That helps when the other seven are better off. When the database stalls, all eight are in the same state, and removing them fixes nothing.',
    ),
    Explanation(
      'Who watches the database, then?',
      'Your monitoring does, and it tells a person. The load balancer cannot repair a database. All it can do about one is send visitors away.',
    ),
    Explanation(
      'How long should the check wait for an answer?',
      'Long enough for a busy server to pass, and short enough for a frozen one to fail. This page comes from memory, so a second or two is plenty.',
    ),
  ],
  twist: Scene(
    id: 'one-server-wrong-password',
    story:
        'Server 5 has an old database password in its settings file. It returns the player page, so it passes the check. Every song request that reaches it fails. That is one in eight, all weekend, until someone looks.',
    facts: [
      'Each server can take 5,000 listeners. The busiest hour brings 28,000.',
      'The database still stalls at eight each morning.',
      'Nobody is at work at the weekend.',
    ],
    question: 'How do you catch server 5 and still survive eight o\'clock?',
    choices: [
      Choice(
        'restart-on-failed-query',
        'Restart any server that fails the database query twice in a row.',
        verdict: Verdict.breaks,
        result: 'All 8 restart at eight. Server 5 is no better.',
        because:
            'The stall fails the query on every server. And server 5 starts again with the same old password.',
      ),
      Choice(
        'four-bad-queries',
        'Put the query back in the check, and wait for four bad answers.',
        verdict: Verdict.breaks,
        result: 'Server 5 goes. At eight, so do the others.',
        because:
            'Four bad answers take 20 seconds. The stall lasts 60, so all of them reach four.',
      ),
      Choice(
        'query-with-a-floor',
        'Put the query back. If fewer than six servers pass, use all eight.',
        verdict: Verdict.fits,
        result: 'Server 5 leaves. At eight, everyone stays.',
        because:
            '28,000 listeners need six servers. With fewer than that passing, removing servers does more harm than keeping them. AWS\'s load balancers have a setting for this.',
        picture: Slots('Servers that get visitors', [
          SlotRow(
            'Server 5 fails alone',
            used: 7,
            of: 8,
            note: '7 pass',
            tone: Tone.good,
          ),
          SlotRow(
            'All fail at eight',
            used: 8,
            of: 8,
            note: '0 pass, so all are used',
            tone: Tone.good,
          ),
        ]),
      ),
      Choice(
        'phone-someone',
        'Count failed song requests per server, and phone someone if one stands out.',
        verdict: Verdict.costs,
        result: 'Server 5 is found, and a weekend is interrupted.',
        because:
            'A person can tell a bad server from a bad database. One song request in eight fails until they have found a laptop.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'cod-stuck-at-four-ten',
      story:
          'Buyers at a fish market follow prices on their phones. Two servers send them. One morning half the buyers see cod stuck at €4.10 for six minutes. Both servers passed every check.',
      facts: [
        'Each server gets prices over its own open connection. One had gone dead.',
        'A new price comes every second or two.',
        'An old price costs a buyer more than an error page does.',
      ],
      question: 'What should the check ask each server?',
      choices: [
        Choice(
          'price-page-from-memory',
          'Can you return the price page from your own memory?',
          verdict: Verdict.breaks,
          result: 'Yes, says the stuck server.',
          because:
              'It returned that page for all six minutes, with cod at €4.10. The page was fine. The price on it was old.',
        ),
        Choice(
          'newest-price-age',
          'Did your newest price arrive less than 10 seconds ago?',
          verdict: Verdict.fits,
          result: 'The stuck server is out within seconds.',
          because:
              'If the prices stop for both, both leave, and an error page beats an old price. Some load balancers use every server when none passes, so check yours.',
        ),
        Choice(
          'reach-price-source',
          'Can you open a new connection to where prices come from?',
          verdict: Verdict.breaks,
          result: 'Yes, says the stuck server.',
          because:
              'A new connection opens without trouble. The old one, which the prices arrive on, is still dead.',
        ),
        Choice(
          'same-as-the-other',
          'Is your price the same as the other server\'s?',
          verdict: Verdict.breaks,
          result: 'Both answer no, and both are removed.',
          because:
              'The two disagree, and neither can tell which of them is behind. Buyers lose the good server along with the stuck one.',
        ),
      ],
    ),
    Scene(
      id: 'restarts-on-deadline-day',
      story:
          'On deadline day the tax office\'s server turns slow. At a company that files tax forms online, ten servers start restarting, again and again. Clients lose the forms they were halfway through.',
      facts: [
        'Every 10 seconds the platform has each server call the tax office. Three failures, and that server is restarted.',
        'A half-filled form is in the server\'s memory until the client saves it.',
        'About once a month a server freezes, and a restart cures it.',
      ],
      question: 'What should decide when a server is restarted?',
      choices: [
        Choice(
          'sixty-seconds-for-the-call',
          'The same call, with 60 seconds for the tax office to answer.',
          verdict: Verdict.breaks,
          result: 'The restarts come later, and still come.',
          because:
              'The tax office decides whether your servers live. On its worst day of the year, 60 seconds may not be enough.',
          onlyIf: 'the tax office takes longer than a minute',
        ),
        Choice(
          'one-restart-at-a-time',
          'The same call, but never restart two servers at once.',
          verdict: Verdict.breaks,
          result: 'Forms are lost one server at a time.',
          because:
              'Nine servers stay up while one restarts. Then it is the next one\'s turn, and none of the restarts makes the tax office faster.',
        ),
        Choice(
          'answers-tiny-request',
          'Whether the program itself still answers a tiny request.',
          verdict: Verdict.fits,
          result: 'No restarts today. Forms stay.',
          because:
              'A restart cures a frozen program, so test for that. The slow tax office only delays sending the finished forms.',
        ),
        Choice(
          'staff-restart-by-hand',
          'A person. Turn the check off and restart frozen servers by hand.',
          verdict: Verdict.costs,
          result: 'No restarts today. Next month a server stays frozen.',
          because:
              'Forms are safe on deadline day. But once a month, clients on a frozen server wait until somebody notices.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Amazon: Implementing health checks',
      'https://builder.aws.com/content/3Ev53O39izHCtWLzp4XU6t8PC1O/implementing-health-checks',
    ),
    Source(
      'AWS load balancer: target group health',
      'https://docs.aws.amazon.com/elasticloadbalancing/latest/application/load-balancer-target-groups.html',
    ),
    Source(
      'Kubernetes: Liveness and readiness probes',
      'https://kubernetes.io/docs/concepts/workloads/pods/probes/',
    ),
  ],
);
