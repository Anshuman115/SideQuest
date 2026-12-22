import '../concepts/architecture.dart';
import '../concepts/networking.dart';
import '../concepts/observability.dart';
import '../picture.dart';
import '../quest.dart';

const serviceDiscoveryDeployFailure = Quest(
  title: 'Refused calls during every release',
  domain: Domain.networking,
  level: 2,
  concept: serviceDiscovery,
  related: [connectionDraining, healthChecks],
  scene: Scene(
    id: 'service-discovery-deploy-failure',
    story:
        'A food delivery company releases a new version of its menu service, replacing old servers one by one. At each release, the order service gets "connection refused" for a few seconds.',
    facts: [
      'Twelve teams call the menu service, hundreds of times a second.',
      'Each caller fetches the list of menu servers every 10 seconds and keeps it.',
      'A new server is ready before any old one is stopped.',
      'You control what an old server does when told to stop.',
    ],
    question: 'How do you stop the refused calls?',
    choices: [
      Choice(
        'drain-only',
        'The old server leaves the list, finishes current calls, and exits.',
        verdict: Verdict.breaks,
        result: 'Calls are still refused for up to 10 seconds.',
        because:
            'The list is right at once, but callers hold their old copy. They call a server that has stopped listening.',
        picture: Messages(
          'It leaves before callers have heard',
          actors: ['Caller', 'List', 'Old server'],
          signals: [
            Signal(2, 1, 'Remove me'),
            Signal.note(2, 'Finishes work, exits'),
            Signal(0, 2, 'Call, using old copy', tone: Tone.bad),
            Signal(2, 0, 'Connection refused', tone: Tone.bad),
            Signal(0, 1, 'Fetch list, seconds later'),
          ],
        ),
      ),
      Choice(
        'refresh-faster',
        'Callers fetch the list every second instead of every ten.',
        verdict: Verdict.breaks,
        result: 'Fewer refused calls, not none.',
        because:
            'A caller can still hold a stopped address for up to a second. The list also gets ten times as many requests.',
      ),
      Choice(
        'retry-another',
        'Every caller tries another server when a call is refused.',
        verdict: Verdict.costs,
        result: 'Calls succeed, once all twelve teams add it.',
        because:
            'A refused call never reached a server, so repeating it is safe. But every team that calls must build this, and keep it working.',
        onlyIf:
            'every caller adds the retry, and the next server it tries is alive',
      ),
      Choice(
        'leave-list-then-wait',
        'The old server leaves the list, serves 15 more seconds, finishes running calls, and exits.',
        verdict: Verdict.fits,
        result: 'No refused calls.',
        because:
            'Every caller fetches the list within those 15 seconds and drops the address. Until then, the old server still answers.',
        picture: Bars(
          'It answers until every caller has a new list',
          unit: 'seconds',
          bars: [
            Bar('Some callers still call it', 0, 10),
            Bar('It still answers', 0, 15, tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Take a server off the list first, and keep it answering until every caller has had time to notice.',
  limit:
      'A server that crashes or loses power cannot wait. Only health checks and retries cover that.',
  alternative:
      'If you cannot change how the server stops, let callers retry a refused call on another address. A refused call never started.',
  why: [
    Explanation(
      'Why not leave the list and stop at once?',
      'Leaving changes the list, not the copies callers already hold. The server has to stay until the last caller has looked again.',
    ),
    Explanation(
      'Where do the 15 seconds come from?',
      'Callers fetch every 10 seconds, and 5 more covers a slow fetch. Proxies and DNS caches add their own delay, so measure yours.',
    ),
    Explanation(
      'Does Kubernetes do this for me?',
      'Not by itself. It starts taking a stopping pod out of its Services at the same moment it starts the shutdown, not before. A preStop hook that sleeps for a few seconds holds the exit back.',
    ),
    Explanation(
      'What happens to calls already running?',
      'They finish before exit, as long as each is shorter than the time you allow. Kubernetes allows 30 seconds by default, then forces the program to stop.',
    ),
  ],
  twist: Scene(
    id: 'kept-connection-after-drain',
    story:
        'After your fix, one caller still gets errors at each release. It opens a connection to a menu server when it starts, then sends every call over it for hours.',
    facts: ['It reads the list only when it opens a connection.'],
    question: 'What does the stopping server need to add?',
    choices: [
      Choice(
        'wait-much-longer',
        'Keep serving for ten minutes before exiting, not 15 seconds.',
        verdict: Verdict.breaks,
        result: 'The same errors, ten minutes later.',
        because:
            'The connection lasts for hours and nothing asks the caller to leave. Releases also slow to a crawl.',
      ),
      Choice(
        'push-the-list',
        'Send that caller the new list over the open connection.',
        verdict: Verdict.breaks,
        result: 'It gets the list and keeps calling.',
        because:
            'It is not choosing an address for each call. It chose one when it connected, and it reads lists only then.',
      ),
      Choice(
        'tell-to-reconnect',
        'Tell each connected caller to finish up and connect elsewhere.',
        verdict: Verdict.fits,
        result: 'The caller moves before the server exits.',
        because:
            'The notice travels on the open connection itself, so even a caller that never rereads the list hears it. HTTP/2 calls it GOAWAY.',
        onlyIf: "the caller's library acts on the notice, as gRPC clients do",
        picture: Messages(
          'The server says goodbye on the open connection',
          actors: ['Caller', 'Old server', 'New server'],
          signals: [
            Signal.note(1, 'Told to stop'),
            Signal(1, 0, 'Finish, then reconnect', tone: Tone.good),
            Signal(0, 2, 'Connect'),
            Signal(0, 2, 'Later calls', tone: Tone.good),
            Signal.note(1, 'Exits'),
          ],
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'ticket-server-power-cut',
      story:
          "A cinema chain's tills find its five ticket servers through a shared list. One server loses power. Hours later, one sale in five still fails, and the dead server is still listed.",
      facts: [
        'A server adds itself to the list at start and removes itself when stopping.',
        'Cinemas sell until 2 am, with nobody technical on duty at night.',
      ],
      question: 'What keeps the list right?',
      choices: [
        Choice(
          'shutdown-tries-harder',
          'Run a second program on each server that removes the entry if the first one dies.',
          verdict: Verdict.breaks,
          result: 'The entry stays.',
          because:
              'The power cut stopped the whole machine, second program included. This covers a crash, not a dead machine.',
        ),
        Choice(
          'renew-or-expire',
          'Each server renews its entry every few seconds, or the entry expires.',
          verdict: Verdict.fits,
          result: 'The dead server drops off within seconds.',
          because:
              'It stops renewing because it is dead. Nothing has to notice or act for the entry to run out.',
        ),
        Choice(
          'alert-and-delete',
          'Alert staff when sales fail, and have them delete the entry.',
          verdict: Verdict.costs,
          result: 'It works once someone wakes up to do it.',
          because:
              'The list gets fixed, but every dead server means failed sales until a person acts.',
        ),
      ],
    ),
    Scene(
      id: 'listed-before-ready',
      story:
          'A travel site adds servers at busy times. Each new one joins the list as soon as its program starts, then spends 40 seconds loading fare data. Searches sent to it meanwhile fail.',
      facts: [
        'A traffic spike needs new servers helping within about a minute.',
        'The fare data grows every month.',
      ],
      question: 'When should a server join the list?',
      choices: [
        Choice(
          'five-seconds',
          'Five seconds after the program starts.',
          verdict: Verdict.breaks,
          result: 'Searches still fail for 35 seconds.',
          because:
              'Loading takes 40 seconds. A fixed wait is a guess, and this guess is short.',
        ),
        Choice(
          'five-minutes',
          'Sixty seconds after the program starts.',
          verdict: Verdict.costs,
          result: 'No failed searches today, but each new server waits longer.',
          because:
              'Ready servers sit idle for 20 seconds. And once growing fare data takes over 60 seconds to load, searches fail again.',
        ),
        Choice(
          'after-test-search',
          'After loading and passing a test search.',
          verdict: Verdict.fits,
          result: 'No search reaches a server that is still loading.',
          because:
              'The server proves it can do the job before any caller hears of it, however long loading takes.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Kubernetes: termination of pods',
      'https://kubernetes.io/docs/concepts/workloads/pods/pod-termination/',
    ),
    Source(
      'gRPC: graceful shutdown',
      'https://grpc.io/docs/guides/server-graceful-stop/',
    ),
  ],
);
