import '../concepts/observability.dart';
import '../concepts/reliability.dart';
import '../concepts/scalability.dart';
import '../picture.dart';
import '../quest.dart';

const loadBalancerChoice = Quest(
  title: 'Stuck behind a long history',
  domain: Domain.networking,
  level: 1,
  concept: loadBalancing,
  related: [tailLatency, healthChecks],
  scene: Scene(
    id: 'load-balancer-choice',
    story:
        "A clinic app shows a patient's history. Most histories load in 0.1 seconds. A few, with years of records, take 5 seconds. Four servers take requests in turn. Patients with short histories often wait several seconds.",
    facts: [
      'All four servers are the same. Each works on one request at a time.',
      'Nothing in a request shows whether it will be quick or slow.',
      'About 10 requests arrive each second, and 1 in 50 is slow.',
    ],
    question: 'What should decide where a request goes?',
    choices: [
      Choice(
        'more-servers',
        'Add four more servers, and keep taking turns.',
        verdict: Verdict.breaks,
        result: 'Shorter queues, but quick requests still wait seconds.',
        because:
            'Turns do not look at who is busy. The server stuck on a long history is still sent every eighth request.',
        picture: Bars(
          'Eight servers, still taking turns',
          unit: 'seconds',
          bars: [
            Bar('Long history on server A', 0, 5),
            Bar('Request 9, waiting for A', 0.8, 5.1, tone: Tone.bad),
            Bar('Request 17, waiting for A', 1.6, 5.2, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'lowest-cpu',
        "Check each server's CPU every minute, and send requests to the least busy one.",
        verdict: Verdict.breaks,
        result: 'One server gets a whole minute of requests.',
        because:
            'The reading stays the same until the next check. About 600 requests pile onto the server that looked quiet.',
        picture: Bars(
          'Requests sent in the minute after one check',
          unit: 'requests',
          bars: [
            Bar.amount('Server A, looked quiet', 600, tone: Tone.bad),
            Bar.amount('Server B', 0),
            Bar.amount('Server C', 0),
            Bar.amount('Server D', 0),
          ],
        ),
      ),
      Choice(
        'fewest-open',
        'Send it to the server with the fewest unanswered requests.',
        verdict: Verdict.fits,
        result: 'Quick requests rarely queue behind slow ones.',
        because:
            'A server working on a long history has not answered it yet. New requests go to servers with nothing waiting.',
        picture: Messages(
          'The balancer counts what is unanswered',
          actors: ['Balancer', 'Server A', 'Server B'],
          signals: [
            Signal(0, 1, 'Long history'),
            Signal.note(1, 'Busy for 5 s'),
            Signal(0, 2, 'Short history'),
            Signal(2, 0, 'Done in 0.1 s', tone: Tone.good),
            Signal.note(0, 'A has 1 open, B has 0'),
            Signal(0, 2, 'Next short history', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'When request times differ a lot, send each new one to the server with the fewest unfinished requests.',
  limit:
      'It chooses when a request arrives. When every server is busy, a quick one can still land behind a slow one. One queue that free servers pull from avoids that.',
  alternative:
      'If requests all cost about the same, turns are enough. If you can spot a slow one in advance, give slow ones separate servers.',
  why: [
    Explanation(
      'Is taking turns ever right?',
      'Yes. When the servers match and requests cost about the same, turns are simple and fair. AWS Application Load Balancers use turns by default.',
    ),
    Explanation(
      'What is this rule called?',
      'AWS calls it least outstanding requests. nginx calls it least connections, and you turn it on with the line least_conn.',
    ),
    Explanation(
      'How does the balancer know a server is slow?',
      'It does not need to know. It counts what it sent and has not had back. A slow request and a slow machine both make that number grow.',
    ),
    Explanation(
      'What if there are many balancers?',
      'Each counts only what it sent itself. In its least request mode, Envoy picks two servers at random and takes the less busy one. That keeps balancers from all rushing to the same server.',
    ),
  ],
  twist: Scene(
    id: 'one-server-fails-fast',
    story:
        'At the morning rush, every server has requests waiting. Then server B loses its database connection. It answers each request with an error in 5 milliseconds. Soon most patients see errors.',
    facts: [
      'The program on B still runs and replies to anything that needs no database.',
    ],
    question: 'What do you change?',
    choices: [
      Choice(
        'back-to-turns',
        'Go back to taking turns, so B gets only one request in four.',
        verdict: Verdict.breaks,
        result: 'One patient in four still sees an error.',
        because:
            'Turns do not look at whether B fails, so it keeps its share. Short histories also queue behind long ones again.',
      ),
      Choice(
        'ping-check',
        'Ping each server every second, and drop one that does not reply.',
        verdict: Verdict.breaks,
        result: 'B stays in, and errors continue.',
        because:
            'B is running and replies to the ping. Only real requests fail.',
        picture: Holders('Why B keeps winning the count', [
          Holder('Server A', ['4 unanswered']),
          Holder('Server B', [
            '0 unanswered',
            'Gets the next request',
          ], tone: Tone.bad),
          Holder('Server C', ['3 unanswered']),
        ]),
      ),
      Choice(
        'watch-replies',
        'Drop a server whose recent replies are mostly errors, and share the work among the rest.',
        verdict: Verdict.fits,
        result: 'B is dropped within seconds. Errors stop.',
        because:
            'The balancer sees every reply, so B shows itself quickly. The other three share the work, fewest unanswered first.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'video-conversion-line',
      story:
          'A video site converts each upload on one of eight machines. A clip takes 10 seconds, a film 20 minutes. Uploads go to the machines in turn. Some clips wait 40 minutes while other machines sit idle.',
      facts: [
        'Nobody knows the length of an upload before a machine opens it.',
        'Each machine converts one video at a time.',
        'In the evening rush, all eight are often busy, some on films and some on clips.',
      ],
      question: 'How should uploads reach the machines?',
      choices: [
        Choice(
          'shortest-line',
          'Give each upload to the machine with the fewest unfinished videos.',
          verdict: Verdict.breaks,
          result: 'A clip lands behind a film.',
          because:
              'With all machines busy, a film and a clip each count as one. The clip may be sent behind the film and stay there.',
          onlyIf: 'every machine is busy when the clip arrives',
        ),
        Choice(
          'one-shared-queue',
          'Keep one queue, and let a machine take the next video when free.',
          verdict: Verdict.fits,
          result: 'No clip waits behind a film while machines idle.',
          because:
              'Nothing is assigned early. A machine busy with a film takes no more work, and a free one takes the next upload.',
        ),
        Choice(
          'double-machines',
          'Rent eight more machines and keep taking turns.',
          verdict: Verdict.breaks,
          result: 'Fewer clips get stuck, but some still do.',
          because:
              'A film still holds a machine for 20 minutes, and turns keep sending uploads to it.',
        ),
      ],
    ),
    Scene(
      id: 'backup-slows-a-server',
      story:
          "A bakery's order site runs on four servers, which get orders in turn. Once an hour, one server copies its files elsewhere and slows to a crawl. Orders sent to it pile up.",
      facts: ['Which server slows down, and for how long, changes each time.'],
      question: 'How should orders be shared out?',
      choices: [
        Choice(
          'lower-share',
          'Give each order to the server that has had the fewest orders today.',
          verdict: Verdict.breaks,
          result: 'The slow server gets as many orders as the others.',
          because:
              'A daily total counts what was sent, not what is still waiting. To keep the totals even, the slow server must get its full share.',
        ),
        Choice(
          'stick-customer',
          'Send each customer to the same server every time.',
          verdict: Verdict.breaks,
          result: 'Customers of the slow server wait.',
          because:
              'Their orders go to it however long its queue is, while three other servers are free.',
        ),
        Choice(
          'fewest-unfinished',
          'Give each order to the server still working on the fewest.',
          verdict: Verdict.fits,
          result: 'The slow server gets few orders until it recovers.',
          because:
              'Its orders take longer to finish, so its count stays high and new ones go elsewhere. Nobody has to know a backup is running.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'AWS: Application Load Balancer routing algorithms',
      'https://docs.aws.amazon.com/elasticloadbalancing/latest/application/edit-target-group-attributes.html#modify-routing-algorithm',
    ),
    Source(
      'nginx: least_conn',
      'https://nginx.org/en/docs/http/ngx_http_upstream_module.html#least_conn',
    ),
  ],
);
