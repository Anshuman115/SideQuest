import '../concepts/networking.dart';
import '../concepts/observability.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const deployDropsRequests = Quest(
  title: 'Errors with every deploy',
  domain: Domain.releases,
  level: 1,
  concept: connectionDraining,
  related: [healthChecks, idempotency],
  scene: Scene(
    id: 'deploy-drops-requests',
    story:
        'A ticket site replaces its six servers one at a time. Every deploy, a few hundred people get an error page, some of them halfway through paying.',
    facts: [
      'A load balancer shares requests between the servers and can be told to skip one.',
      'It notices a dead server only at its next check, every ten seconds.',
      'A payment can take eight seconds. Requests never stop arriving.',
    ],
    question: 'How should each server be replaced?',
    choices: [
      Choice(
        'retry-in-app',
        'Keep stopping it at once, and have the app resend failures.',
        verdict: Verdict.breaks,
        result: 'Some people pay twice.',
        because:
            'An error does not say whether the payment happened. The server may have charged the card and died before answering.',
        onlyIf: 'a cut-off payment had already charged the card',
      ),
      Choice(
        'finish-then-exit',
        'Have it finish its open requests, refuse new ones, and exit.',
        verdict: Verdict.breaks,
        result: 'Payments finish. New requests still fail.',
        because:
            'The balancer has not been told, so it keeps sending requests to a server that now turns them away.',
        picture: Messages(
          'The balancer does not know yet',
          actors: ['Deploy', 'Balancer', 'Server 3'],
          signals: [
            Signal(0, 2, 'Finish up and exit'),
            Signal(1, 2, 'New request'),
            Signal(2, 1, 'Refused', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'drain-then-stop',
        'Tell the balancer to skip it, let open requests finish, then stop.',
        verdict: Verdict.fits,
        result: 'No error pages. Each server takes seconds longer.',
        because:
            'New requests go to the other five from that moment. The server stops only when it has nothing left to answer.',
        picture: Messages(
          'Replacing server 3',
          actors: ['Deploy', 'Balancer', 'Server 3'],
          signals: [
            Signal(0, 1, 'Skip server 3'),
            Signal.note(1, 'New ones go elsewhere'),
            Signal(2, 1, 'Last payment: paid', tone: Tone.good),
            Signal(0, 2, 'Now stop'),
          ],
        ),
      ),
      Choice(
        'skip-then-stop-now',
        'Tell the balancer to skip it, then stop it straight away.',
        verdict: Verdict.breaks,
        result: 'Payments already on it are cut off.',
        because:
            'No new requests arrive, but the ones it was working on die with it. A payment can need eight seconds, and it gets none.',
      ),
    ],
  ),
  takeaway:
      'Before stopping a server, stop sending it work, then give it time to finish the work it already has.',
  limit:
      'Work that outlasts the wait is still cut off. A crash or a lost machine gives no warning at all, so clients still meet errors.',
  alternative:
      'If every request is safe to repeat and takes milliseconds, resending failures can be enough and is less to set up.',
  why: [
    Explanation(
      'Why both steps, in that order?',
      'Telling the balancer stops new work. Waiting protects the old work. Wait first and new requests keep arriving, so the server is never finished.',
    ),
    Explanation(
      'How long should it wait?',
      'Long enough for the work in hand. Here a payment can take eight seconds. Set a limit as well, so that one stuck request cannot hold the deploy for ever. Stop early if nothing is open.',
    ),
    Explanation(
      'Do balancers do this for you?',
      "Many can. AWS's Application Load Balancer sends nothing new to a server being removed, and by default allows 300 seconds for open requests. Your deploy must keep the server running meanwhile.",
    ),
  ],
  twist: Scene(
    id: 'stop-signal-beats-the-news',
    story:
        'You move to a platform that tells the balancer and the old server at the same moment. A few errors are back with each deploy.',
    facts: [
      'The balancer takes up to five seconds to stop sending requests.',
      'On the stop signal, the server refuses new requests and finishes open ones.',
      'The platform kills the server 30 seconds after the signal.',
    ],
    question: 'What stops these errors?',
    choices: [
      Choice(
        'longer-kill-time',
        'Allow two minutes before the server is killed.',
        verdict: Verdict.breaks,
        result: 'The same errors as before.',
        because:
            'Open requests already had time to finish. The errors are new ones, refused while the balancer is still sending them.',
      ),
      Choice(
        'keep-accepting-briefly',
        'On the signal, keep accepting for ten seconds, then finish and exit.',
        verdict: Verdict.fits,
        result: 'No refusals. Each server takes longer to stop.',
        because:
            'By the time it turns anyone away, the balancer has stopped sending. Even an eight second payment sent late is done well before 30.',
        picture: Bars(
          'Seconds after the stop signal',
          unit: 's',
          bars: [
            Bar('Balancer may still send', 0, 5),
            Bar('Server still accepts', 0, 10, tone: Tone.good),
            Bar('Payment sent at second 5', 5, 13),
          ],
          limit: Limit('Killed', 30),
        ),
      ),
      Choice(
        'spare-server',
        'Start an extra server before each old one is stopped.',
        verdict: Verdict.breaks,
        result: 'More spare servers, same errors.',
        because:
            'The refused requests are the ones still aimed at the old server. Another server does not change where they are sent.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'print-jobs-done-twice',
      story:
          'A photo shop deploys new print workers during the day. After each deploy, a few customers receive two copies of the same order.',
      facts: [
        'A job printed but not marked done is handed out again.',
        'A job takes up to 40 seconds.',
        'The deploy can wait two minutes before killing a worker.',
      ],
      question: 'What should a worker do when told to stop?',
      choices: [
        Choice(
          'finish-job-in-hand',
          'Take no new jobs, finish the one in hand, mark it, exit.',
          verdict: Verdict.fits,
          result: 'One copy of each order.',
          because:
              'Forty seconds fits inside two minutes. No worker is stopped between printing and marking the job done.',
        ),
        Choice(
          'mark-done-on-pickup',
          'Mark the job in hand as done, then exit at once.',
          verdict: Verdict.breaks,
          result: 'No doubles, but some orders are never printed.',
          because:
              'The queue has already been told the job is done, so nobody else will take it.',
          onlyIf: 'a worker is told to stop before it has printed',
        ),
        Choice(
          'hand-out-later',
          'Exit at once, and make the queue wait longer before reissuing.',
          verdict: Verdict.breaks,
          result: 'The second copy just arrives later.',
          because:
              'The job is still not marked done, so it is handed out again after the longer wait.',
        ),
      ],
    ),
    Scene(
      id: 'thesis-uploads-cut-off',
      story:
          'A university site is deployed in deadline week. Students with large files see their uploads fail at every deploy.',
      facts: [
        'The server is taken off the balancer and stopped 30 seconds later.',
        'Uploads take up to four minutes.',
        'A slow deploy is fine. Students must be able to start uploads.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'faster-health-checks',
          'Have the balancer check each server every second.',
          verdict: Verdict.breaks,
          result: 'Uploads are still cut off.',
          because:
              'The balancer already skips this server. It is still stopped 30 seconds later, long before a large upload ends.',
        ),
        Choice(
          'block-uploads-before',
          'Refuse new uploads from five minutes before each deploy until it ends.',
          verdict: Verdict.costs,
          result: 'No cut-offs. Students cannot start uploading.',
          because:
              'Nothing is uploading when a server stops, but in deadline week students are turned away each time.',
        ),
        Choice(
          'wait-out-uploads',
          'Keep it running up to five minutes, until its uploads finish.',
          verdict: Verdict.fits,
          result: 'Uploads finish. Deploys take longer.',
          because:
              'New uploads go to other servers, and the old one is given longer than the longest upload it can hold.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'AWS, Deregistration delay',
      'https://docs.aws.amazon.com/elasticloadbalancing/latest/application/edit-target-group-attributes.html',
    ),
    Source(
      'Kubernetes, Termination of Pods',
      'https://kubernetes.io/docs/concepts/workloads/pods/pod-termination/',
    ),
  ],
);
