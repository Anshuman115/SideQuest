import '../concepts/interview_fundamentals.dart';
import '../concepts/networking.dart';
import '../concepts/observability.dart';
import '../picture.dart';
import '../quest.dart';

const grpcVsRestInternal = Quest(
  title: 'Is JSON the slow part?',
  domain: Domain.networking,
  level: 2,
  concept: grpc,
  related: [distributedTracing, latencyVsThroughput],
  scene: Scene(
    id: 'grpc-vs-rest-internal',
    story:
        "A shoe shop's checkout takes 900 ms. It calls four other services, one after another, sending a little JSON each time. An engineer says a faster binary protocol between them will fix it.",
    facts: [
      'For each call, writing and reading the JSON takes under 1 ms in total.',
      'The services already keep their connections open between calls.',
    ],
    question: 'What do you do first?',
    choices: [
      Choice(
        'switch-protocol',
        'Move the four calls to the binary protocol.',
        verdict: Verdict.breaks,
        result: 'Checkout still takes nearly 900 ms.',
        because:
            'Four calls at under 1 ms each is under 4 ms of JSON work. A new format cannot save time it never took.',
        picture: Bars(
          'The most a new format could save',
          unit: 'ms',
          bars: [
            Bar.amount('Checkout today', 900),
            Bar.amount('With no JSON work at all', 896, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'try-one-call',
        'Move one of the four calls over, and see how much faster it gets.',
        verdict: Verdict.breaks,
        result: 'Under 1 ms saved. The delay is still unexplained.',
        because:
            'It tests one guess that could never save more than that, and tells you nothing about the other 899 ms.',
      ),
      Choice(
        'double-servers',
        'Double the servers for all four services.',
        verdict: Verdict.breaks,
        result: 'A bigger bill, and still about 900 ms.',
        because:
            'More servers help when requests queue for one. Nothing here says they do.',
        onlyIf: 'requests are not waiting for a busy server',
      ),
      Choice(
        'time-each-step',
        'Time every step of one checkout.',
        verdict: Verdict.fits,
        result: 'You see which step holds the time.',
        because:
            'A timed checkout splits the 900 ms into parts. Then you change the big part, whatever it turns out to be.',
        picture: Bars(
          'What you know before timing anything',
          unit: 'ms',
          bars: [
            Bar('JSON in 4 calls, at most', 0, 4),
            Bar('Not yet explained', 4, 900, tone: Tone.bad),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Measure where the time goes before you replace anything. A faster part helps only if it was the slow part.',
  limit:
      'One timed checkout shows one case. Time many, including the slow ones, before you trust where the time goes.',
  alternative:
      "If teams keep breaking each other's calls, one shared description of every message can be a reason to move, even with no time saved.",
  why: [
    Explanation(
      'What would gRPC change?',
      'It usually sends Protocol Buffers, a compact binary form described in a shared file, over HTTP/2. Both sides generate their code from that file.',
    ),
    Explanation(
      'Is binary not faster anyway?',
      'It is usually quicker to write and read, and smaller to send. That only helps if writing, reading and sending were a real part of the time.',
    ),
    Explanation(
      'What does the switch cost?',
      'A shared schema file, generated code, and new tools for reading traffic, since you cannot read the bytes by eye. Browsers cannot speak plain gRPC and need a variant called gRPC-Web.',
    ),
    Explanation(
      'How do you time each step?',
      'Give each checkout an ID, pass it to every service, and record when each step starts and ends. Tracing tools such as OpenTelemetry do this.',
    ),
  ],
  twist: Scene(
    id: 'location-lists-burn-cpu',
    story:
        'A location service sends 20,000 messages a second, each holding 2,000 map points. Its servers spend 60% of their CPU writing and reading JSON.',
    facts: ["Only your own team's services read these messages."],
    question: 'What do you do about that CPU?',
    choices: [
      Choice(
        'add-servers',
        'Add more servers and keep sending JSON.',
        verdict: Verdict.costs,
        result: 'It copes, and you pay every month.',
        because:
            'Each message needs the same work as before. You buy machines to keep doing it.',
      ),
      Choice(
        'compress-json',
        'Compress each message before sending it.',
        verdict: Verdict.breaks,
        result: 'Smaller messages, and even more CPU.',
        because:
            'The JSON is still written and read as before, and now it is packed and unpacked too.',
      ),
      Choice(
        'trial-grpc-here',
        'Trial gRPC, with its binary format, on this one path.',
        verdict: Verdict.fits,
        result: 'You measure the gain before changing anything else.',
        because:
            'Thousands of numbers are costly as text, and a binary format usually cuts that sharply. The trial shows by how much in your language.',
        picture: Bars(
          'CPU on the location servers today',
          unit: '%',
          bars: [
            Bar('Writing and reading JSON', 0, 60, tone: Tone.bad),
            Bar('Everything else', 60, 100),
          ],
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'partner-ticket-api',
      story:
          'A ticket seller offers a JSON web API to 300 small shops, which mostly use their own scripts. An engineer wants to replace it with a binary protocol to save bandwidth. It serves 50 messages of 2 KB a second.',
      facts: ['Bandwidth is a tiny part of the monthly bill.'],
      question: 'What do you do with the API?',
      choices: [
        Choice(
          'replace-with-deadline',
          'Replace it, and give the shops six months to move.',
          verdict: Verdict.breaks,
          result: 'Some shops stop working on that date.',
          because:
              'All 300 shops must rewrite code to save you almost nothing. Those that do not can no longer sell.',
          onlyIf: 'any shop has not rewritten its script in time',
        ),
        Choice(
          'run-both',
          'Offer the binary protocol next to JSON.',
          verdict: Verdict.costs,
          result: 'Two APIs to maintain, for a tiny saving.',
          because:
              '50 messages of 2 KB is about 100 KB a second. There is little bandwidth to save.',
        ),
        Choice(
          'keep-json',
          'Keep the JSON API as it is.',
          verdict: Verdict.fits,
          result: 'Shops keep selling. The bill barely differs.',
          because:
              'Plain web requests are easy for a small shop to write and read, and the saving on offer is too small to matter.',
        ),
      ],
    ),
    Scene(
      id: 'sensor-gateway-handshakes',
      story:
          "A farm's gateway sends your server 500 sensor readings a second, each as a small JSON request. Server CPU is high. A profile shows 70% of it goes into setting up encrypted connections.",
      facts: ['The gateway opens a new connection for every reading.'],
      question: 'What do you change first?',
      choices: [
        Choice(
          'binary-protocol',
          'Move gateway and server to a binary protocol over long connections.',
          verdict: Verdict.costs,
          result: 'CPU falls, after rewriting both ends.',
          because:
              'The long connections do the saving here. The new format adds a rewrite that a smaller change would avoid.',
        ),
        Choice(
          'shorter-field-names',
          'Shorten the JSON field names to shrink each reading.',
          verdict: Verdict.breaks,
          result: 'CPU barely moves.',
          because:
              'Most of the CPU is spent on setup, before any reading is sent.',
        ),
        Choice(
          'reuse-connections',
          'Have the gateway keep connections open and reuse them.',
          verdict: Verdict.fits,
          result: 'Most of that 70% goes away.',
          because:
              'The costly part was setup, done 500 times a second. Now a few connections are set up once and reused.',
        ),
      ],
    ),
  ],
  sources: [
    Source('Protocol Buffers: overview', 'https://protobuf.dev/overview/'),
  ],
);
