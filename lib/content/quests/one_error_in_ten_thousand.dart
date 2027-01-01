import '../concepts/networking.dart';
import '../concepts/reliability.dart';
import '../concepts/scalability.dart';
import '../picture.dart';
import '../quest.dart';

const oneErrorInTenThousand = Quest(
  title: 'One lift report in ten thousand',
  domain: Domain.networking,
  level: 3,
  concept: idleTimeouts,
  related: [idempotency, loadBalancing, connectionDraining],
  scene: Scene(
    id: 'one-error-in-ten-thousand',
    story:
        'Lifts in 900 buildings send reports to the company that repairs them. About 1 report in 10,000 comes back as error 502, mostly at night. The servers are healthy, and their logs have no trace of those reports.',
    facts: [
      'An AWS load balancer passes reports to your servers over connections it keeps and reuses.',
      'It closes a connection after 60 quiet seconds.',
      'Your servers close one after 5 quiet seconds.',
    ],
    question: 'What do you change?',
    choices: [
      Choice(
        'both-at-five',
        'Lower the load balancer to 5 seconds, so both sides agree.',
        verdict: Verdict.breaks,
        result: 'Some reports still fail.',
        because:
            'Both sides now give up at about the same moment. The load balancer can still send a report while the server is closing.',
        onlyIf: 'a report leaves just as the 5 seconds end',
      ),
      Choice(
        'balancer-ten-minutes',
        'Raise the load balancer to 10 minutes, so connections last longer.',
        verdict: Verdict.breaks,
        result: 'The same errors, just as often.',
        because:
            'Your servers still close after 5 quiet seconds. The load balancer still learns of it too late.',
        picture: Messages(
          'A report leaves while the server is closing',
          actors: ['Balancer', 'Server'],
          signals: [
            Signal(0, 1, 'Report 811'),
            Signal(1, 0, 'Saved'),
            Signal.note(1, '5 quiet seconds, closes'),
            Signal(0, 1, 'Report 812'),
            Signal(1, 0, 'This connection is closed', tone: Tone.bad),
            Signal.note(0, 'Answers the lift with 502', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'servers-seventy-five',
        'Raise the servers to 75 seconds, and leave the load balancer at 60.',
        verdict: Verdict.fits,
        result: 'The load balancer lets go first, every time.',
        because:
            'Only the load balancer starts requests. After 60 quiet seconds it stops using the connection, 15 seconds before the server would close it.',
        picture: Bars(
          'How long each side keeps a quiet connection',
          unit: 's',
          bars: [
            Bar.amount('Balancer', 60),
            Bar.amount('Server before', 5, tone: Tone.bad),
            Bar.amount('Server after', 75, tone: Tone.good),
          ],
          limit: Limit('Balancer lets go', 60),
        ),
      ),
      Choice(
        'connection-per-report',
        'Have your servers close each connection as soon as they have answered.',
        verdict: Verdict.costs,
        result: 'The errors stop. Every report waits a little longer.',
        because:
            'Each report travels on a fresh connection, so none closes at the wrong moment. The other 9,999 reports in 10,000 pay for a new one too.',
      ),
    ],
  ),
  takeaway:
      'Whoever sends the next request should be first to close a quiet connection. Give the other side a longer limit.',
  limit:
      'The limits only settle who closes a quiet connection. A server that crashes or restarts still cuts one off in the middle of a report.',
  alternative:
      'If two machines talk only a few times a day, open a connection each time. Nothing is kept, so nothing goes stale.',
  why: [
    Explanation(
      'Why is there nothing in the server log?',
      'The report arrived on a connection the server had already closed. The machine turned it away before your program saw a request. Only the load balancer knows it happened.',
    ),
    Explanation(
      'Why mostly at night?',
      'By day, a connection is used again within a second or so and never stays quiet for 5. At night the gaps grow. Now and then one lasts almost exactly 5 seconds.',
    ),
    Explanation(
      'Where does a limit of 5 seconds come from?',
      "It is the default in Node.js up to version 26. Recent releases wait one second more, to make this error rarer. AWS's Application Load Balancer waits 60 unless you change it, and AWS advises a longer limit on the server.",
    ),
    Explanation(
      'Why not keep connections forever?',
      'A machine that loses power never says goodbye. With no limit and no check that the other side is alive, the server holds its connection, and the memory for it, until the program restarts.',
    ),
  ],
  twist: Scene(
    id: 'server-dies-mid-report',
    story:
        'Those errors are gone. The company moves to its own machines, with nginx in front of them. Now and then a server crashes with a report half done, and nginx can hand the request to another.',
    facts: [
      'Lifts ask for their settings and report faults.',
      'Each new fault report sends a technician to the building.',
      'nginx cannot see whether the first server had saved the report.',
    ],
    question: 'Which failed requests should nginx hand on?',
    choices: [
      Choice(
        'hand-on-everything',
        'Every one that got no answer.',
        verdict: Verdict.breaks,
        result: 'Two technicians drive to one lift.',
        because:
            'The first server saved the report and died before answering. The second saves it as a new fault.',
        onlyIf: 'the first server saved the report before it crashed',
      ),
      Choice(
        'hand-on-quick-failures',
        'Those that fail within 100 ms, too soon for anything to be saved.',
        verdict: Verdict.breaks,
        result: 'Fewer double visits, but still some.',
        because:
            'Saving one row can take a few milliseconds. A quick failure does not prove that nothing happened.',
        onlyIf: 'a server saves a report and dies within 100 ms',
      ),
      Choice(
        'all-with-report-numbers',
        'Every one, once servers refuse a report number they already have.',
        verdict: Verdict.fits,
        result: 'One visit for each fault, and no report lost.',
        because:
            'Server 2 finds 812 saved and books no second visit. Reading settings twice was always safe. By default nginx does not hand on a POST, so you have to allow it.',
        picture: Messages(
          'The first server saves report 812, then dies',
          actors: ['nginx', 'Server 1', 'Server 2'],
          signals: [
            Signal(0, 1, 'Fault, report 812'),
            Signal.note(1, 'Saves 812, then dies'),
            Signal(0, 2, 'Fault, report 812'),
            Signal.note(2, '812 is already saved', tone: Tone.good),
            Signal(2, 0, 'Received', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'settings-only-staff-check',
        'Only those that ask for settings. Failed reports go on a list for staff.',
        verdict: Verdict.costs,
        result: 'No double visits. Failed reports wait for a person.',
        because:
            'Someone checks if a visit is already booked and settles each report by hand. After a crash at night, that is a stuck lift waiting until morning.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'first-search-each-morning',
      story:
          'A sign language agency searches its bookings through a program that keeps ten database connections open. Each morning the first few searches fail with "connection reset". Then all is well until the next day.',
      facts: [
        'An AWS NAT gateway sits between the program and the database.',
        'It forgets a connection after 350 quiet seconds, and says so only at the next use.',
        'The program never closes a quiet connection. The database does so after eight hours.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'database-a-full-day',
          'Have the database keep quiet connections for a full day.',
          verdict: Verdict.breaks,
          result: 'The same failures next morning.',
          because:
              'The database is not the one that gives up first. The gateway forgot all ten connections within six minutes of the last search.',
        ),
        Choice(
          'search-once-more',
          'When a search fails, have the program run it once more.',
          verdict: Verdict.breaks,
          result: 'Some first searches still fail.',
          because:
              'All ten connections went stale overnight. A search is safe to repeat, but the second try can pick another dead one.',
          onlyIf: 'the second try gets another old connection',
        ),
        Choice(
          'program-drops-after-five',
          'Have the program close connections that were quiet for five minutes.',
          verdict: Verdict.fits,
          result: 'The first search opens a fresh connection and works.',
          because:
              'Five minutes is 300 seconds, less than the 350 of the gateway. The program lets go while everyone in between still knows the connection.',
        ),
        Choice(
          'connection-per-search',
          'Have the program open a new connection for each search.',
          verdict: Verdict.costs,
          result: 'No failures, and a slower start to every search.',
          because:
              'No connection is quiet long enough to be forgotten. Each search now connects and logs in to the database first, all day long.',
        ),
      ],
    ),
    Scene(
      id: 'station-counts-on-election-night',
      story:
          'On election night, your district office sends the count of each polling station to the national server. It keeps its connections open. A few counts fail with "connection reset", and nobody knows if they were added.',
      facts: [
        'The national server closes a connection after 15 quiet seconds. You cannot change that.',
        'Your office keeps quiet connections for 60 seconds.',
        'The national server adds every count it receives, even one it already has.',
        'Opening a connection takes 2 seconds, and some minutes bring hundreds of counts.',
      ],
      question: 'What do you change at your office?',
      choices: [
        Choice(
          'office-five-minutes',
          'Keep quiet connections for five minutes instead of 60 seconds.',
          verdict: Verdict.breaks,
          result: 'As many resets as before.',
          because:
              'Your office is the one that sends. Holding on longer does not stop the other side from closing after 15 seconds.',
        ),
        Choice(
          'office-ten-seconds',
          'Close connections after 10 quiet seconds instead of 60.',
          verdict: Verdict.fits,
          result: 'Your office lets go before the server does.',
          because:
              'It stops using a quiet connection 5 seconds before the server would close it. When counts come in quick succession, connections are still reused.',
        ),
        Choice(
          'send-count-again',
          'After a reset, send the same count again on a new connection.',
          verdict: Verdict.breaks,
          result: 'A station is counted twice.',
          because:
              'A reset does not say how far the server got. This server cannot tell a repeat from a new count.',
          onlyIf: 'the server had added the count before the reset',
        ),
        Choice(
          'connection-per-count',
          'Open a new connection for every count, and never keep one.',
          verdict: Verdict.costs,
          result: 'No stale connections, and a handshake for every station.',
          because:
              'It avoids the problem. In a busy minute, each of hundreds of counts waits 2 seconds, although open connections were there to use.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'AWS: idle timeout of an Application Load Balancer',
      'https://docs.aws.amazon.com/elasticloadbalancing/latest/application/edit-load-balancer-attributes.html',
    ),
    Source(
      'Node.js: server.keepAliveTimeout',
      'https://nodejs.org/api/http.html#serverkeepalivetimeout',
    ),
    Source(
      'nginx: when a request goes to the next server',
      'https://nginx.org/en/docs/http/ngx_http_proxy_module.html#proxy_next_upstream',
    ),
    Source(
      'AWS: NAT gateway drops quiet connections',
      'https://docs.aws.amazon.com/vpc/latest/userguide/nat-gateway-troubleshooting.html',
    ),
  ],
);
