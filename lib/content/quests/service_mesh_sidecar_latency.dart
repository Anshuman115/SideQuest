import '../concepts/architecture.dart';
import '../concepts/security.dart';
import '../picture.dart';
import '../quest.dart';

const serviceMeshSidecarLatency = Quest(
  title: 'Two milliseconds, thirty times over',
  domain: Domain.networking,
  level: 3,
  concept: sidecarProxy,
  related: [serviceMesh, mtls, microservices],
  scene: Scene(
    id: 'service-mesh-sidecar-latency',
    story:
        'A taxi company puts a helper program beside every service to encrypt calls between them. Each call now takes 2 ms longer. Matching a rider took 70 ms. Now it takes 130, and the rider app gives up at 100.',
    facts: [
      'Matching asks the driver service about 30 nearby drivers, one call each, in turn.',
      'Every call between services must be encrypted.',
      'The driver service already has a call that takes all 30 drivers at once.',
      'The helpers use only a small part of their CPU.',
    ],
    question: 'How do you get matching under 100 ms?',
    choices: [
      Choice(
        'remove-helpers',
        'Remove the helpers from these two services and call in the open.',
        verdict: Verdict.breaks,
        result: '70 ms again, but these calls are now open.',
        because: 'That breaks the rule that every call must be encrypted.',
      ),
      Choice(
        'more-helper-cpu',
        'Double the CPU of every helper.',
        verdict: Verdict.breaks,
        result: 'Still far over 100 ms.',
        because:
            'The helpers were not short of CPU. Each call still goes through two of them, 30 times over.',
        picture: Bars(
          'Where the 130 ms goes',
          unit: 'ms',
          bars: [
            Bar("The services' own time", 0, 70),
            Bar('30 calls × 2 ms in helpers', 70, 130, tone: Tone.bad),
          ],
          limit: Limit('Rider app gives up', 100),
        ),
      ),
      Choice(
        'encrypt-in-code',
        'Build encryption into these two services and drop their helpers.',
        verdict: Verdict.costs,
        result: 'Under 100 ms, with certificates now yours to manage.',
        because:
            'These two services must now renew certificates and follow the security rules themselves. The helpers did that for every team.',
        onlyIf: 'your own encryption adds under 1 ms to each call',
      ),
      Choice(
        'one-call-for-thirty',
        'Ask about all 30 drivers in one call, and keep the helpers.',
        verdict: Verdict.fits,
        result: 'At most 72 ms.',
        because:
            'The 2 ms is now paid once, not 30 times. Twenty-nine fewer trips across the network may save a little more.',
        picture: Bars(
          'One matching request',
          unit: 'ms',
          bars: [
            Bar.amount('Before the helpers', 70),
            Bar.amount('30 calls with helpers', 130, tone: Tone.bad),
            Bar.amount('1 call, at the very most', 72, tone: Tone.good),
          ],
          limit: Limit('Rider app gives up', 100),
        ),
      ),
    ],
  ),
  takeaway:
      'A helper costs a little on every call, so count the calls one request makes before you judge it.',
  limit:
      'Calls can be joined when one side can do all the steps. If each step needs a different service, the calls stay and you must save time elsewhere.',
  alternative:
      'Where one request makes only a few calls and the time limit has room, leave the calls alone. The helpers cost little there.',
  why: [
    Explanation(
      'Why does one call pay for two helpers?',
      'There is one beside the caller and one beside the service called. The request passes through both, and so does the answer. Each reads it and applies its rules.',
    ),
    Explanation(
      'Is 2 ms per call normal?',
      "It depends on hardware, message sizes and which features are on. Istio publishes its own measurements and notes that other hardware gives other numbers. Measure your own calls.",
    ),
    Explanation(
      'Why have helpers at all?',
      'They give every service encryption, retries, timeouts and measurements without changing its code, in any language. With many teams that saves a lot of repeated work.',
    ),
    Explanation(
      'Are there lighter designs?',
      'Yes. Istio also has a mode with no helper beside each service. One shared proxy on each machine handles the encryption, using less CPU and memory.',
    ),
  ],
  twist: Scene(
    id: 'calls-that-depend',
    story:
        'Another path is too slow. To price a trip, one service calls a rules service 30 times, and each call needs the previous answer. The helpers add 60 ms, and the time limit has room for only 10.',
    facts: [
      'The rules service has all it needs to run the 30 steps itself.',
      'Six other services also use the rules service.',
      'Calls between services must still be encrypted.',
    ],
    question: 'What do you change?',
    choices: [
      Choice(
        'send-all-at-once',
        'Send all 30 calls at the same time.',
        verdict: Verdict.breaks,
        result: 'Only the first call can be sent.',
        because:
            'Each call needs the one before, so there is nothing to send until that answer arrives.',
      ),
      Choice(
        'skip-the-helpers',
        'Let this pair of services call each other without the helpers.',
        verdict: Verdict.breaks,
        result: 'Fast, and blocked by the security rule.',
        because:
            'They are still two services talking over the network, so their calls must be encrypted.',
      ),
      Choice(
        'join-the-services',
        'Merge the two into one service, so the rules run inside it.',
        verdict: Verdict.costs,
        result: 'The 60 ms goes. Six services now depend on pricing.',
        because:
            'There is no network between the steps any more. But everyone else who needs the rules must now call the pricing service.',
      ),
      Choice(
        'run-steps-over-there',
        'Send the trip once, and let the rules service run all 30 steps.',
        verdict: Verdict.fits,
        result: 'One call. The helpers add 2 ms.',
        because:
            'Each step finds the last answer already at hand. Only the trip and the final price cross the network.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'three-services-one-language',
      story:
          'A school app has three services, all in one language. A developer proposes a helper program beside each one, to retry failed calls and record how long they take.',
      facts: [
        'One person looks after the servers, two days a week.',
        'The language has a well-used library for retries and timing.',
      ],
      question: 'What do you advise?',
      choices: [
        Choice(
          'install-the-mesh',
          'Install the helpers beside all three, as proposed.',
          verdict: Verdict.costs,
          result: 'It works, and one person now runs that too.',
          because:
              'No code changes, but every upgrade and strange failure in the helpers lands on someone who works two days a week.',
        ),
        Choice(
          'shared-library',
          'Add the library to the three services, and skip the helpers.',
          verdict: Verdict.fits,
          result: 'Retries and timings, with nothing new to run.',
          because:
              'Three services in one language are cheap to change. The helpers would bring a system of their own to install, upgrade and debug.',
        ),
        Choice(
          'write-it-by-hand',
          'Write the retry and timing code by hand in each service.',
          verdict: Verdict.costs,
          result: 'You maintain what a library already does.',
          because:
              'Waits, limits and timers are easy to get slightly wrong, and now any mistake is yours to find three times.',
        ),
      ],
    ),
    Scene(
      id: 'auditor-gives-two-months',
      story:
          'A bank runs 200 services in five languages, owned by 30 teams. An auditor gives it two months to encrypt every call between them. The slowest screen makes 4 calls in a row and has 200 ms to spare.',
      facts: [
        'In a trial, encrypting helper programs added 2 ms to each call.',
      ],
      question: 'How do you meet the deadline?',
      choices: [
        Choice(
          'every-team-codes-it',
          'Have each team add encryption to its own code.',
          verdict: Verdict.breaks,
          result: 'Some calls are still open on the date.',
          because:
              '30 teams in five languages must all build, test and release in time. One late team fails the audit.',
          onlyIf: 'any one of the 30 teams runs late',
        ),
        Choice(
          'helpers-everywhere',
          'Put an encrypting helper beside every service.',
          verdict: Verdict.fits,
          result: 'No code changes. The slowest screen gets 8 ms slower.',
          because:
              'Teams do not have to build anything. Four calls at 2 ms each use 8 of the 200 ms to spare.',
        ),
        Choice(
          'account-data-only',
          "Encrypt only the calls that cross from one team's services to another's.",
          verdict: Verdict.breaks,
          result: "Calls inside each team's services stay open.",
          because:
              'The auditor asked for every call between services, so the audit fails.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Istio: performance and scalability',
      'https://istio.io/latest/docs/ops/deployment/performance-and-scalability/',
    ),
  ],
);
