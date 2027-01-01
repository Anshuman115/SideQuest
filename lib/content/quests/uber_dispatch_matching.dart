import '../concepts/architecture.dart';
import '../concepts/databases.dart';
import '../picture.dart';
import '../quest.dart';

const uberDispatchMatching = Quest(
  title: 'The closest cab',
  domain: Domain.realTime,
  level: 2,
  concept: dispatchMatchingAlgorithm,
  related: [geospatialIndexing, optimisticConcurrencyControl],
  scene: Scene(
    id: 'uber-dispatch-matching',
    story:
        'Your cab app gives each rider a cab the instant they ask. Asha gets one 2 minutes away. Ben asks three seconds later, gets the only other free cab, and waits 12 minutes.',
    facts: [
      'Cab 1 is 2 minutes from Asha and 3 from Ben.',
      'Cab 2 is 4 minutes from Asha and 12 from Ben.',
      'Riders do not mind waiting five seconds to hear which cab is theirs.',
    ],
    question: 'How do you cut the total time riders wait for pickup?',
    choices: [
      Choice(
        'greedy-nearest',
        'Give each request the closest free cab as soon as it arrives.',
        verdict: Verdict.breaks,
        result: '14 minutes of waiting between them.',
        because:
            'The choice for Asha is made before anyone knows Ben exists. She saves 2 minutes, and it costs him 9.',
        picture: Bars(
          'Closest cab, one request at a time',
          unit: 'min',
          bars: [
            Bar.amount('Asha takes cab 1', 2),
            Bar.amount('Ben is left with cab 2', 12, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'batched-optimization',
        'Collect requests for five seconds, then pair riders and cabs together.',
        verdict: Verdict.fits,
        result: '7 minutes of waiting between them.',
        because:
            'With both requests in hand, the app sees that cab 1 matters far more to Ben. Asha waits 2 minutes longer so that Ben waits 9 minutes less.',
        picture: Bars(
          'Both requests are on the table',
          unit: 'min',
          bars: [
            Bar.amount('Asha takes cab 2', 4),
            Bar.amount('Ben takes cab 1', 3, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'wait-then-first-come',
        'Wait five seconds, then give riders their closest cab in asking order.',
        verdict: Verdict.breaks,
        result: 'Still 14 minutes.',
        because:
            'The app now knows about Ben, but still settles Asha first without looking at him. The pause adds delay and changes no pair.',
      ),
    ],
  ),
  takeaway:
      'Closest first can raise the total wait. Gather a few requests, then pair them together.',
  limit:
      'One rider can wait longer so the total falls. If it is always the same people, such as those at the edge of town, they will leave.',
  alternative:
      'If free cabs stand on every corner, the closest one is a good choice for everybody, and pairing gains nothing.',
  why: [
    Explanation(
      'Do ride apps do this?',
      'Uber says it looks at nearby drivers and riders in one batch and pairs them, aiming to reduce the average wait for everyone.',
    ),
    Explanation(
      'Why not wait a whole minute?',
      'More requests would give more possible pairs, but every rider stares at a spinner, and cabs move or get taken in the meantime.',
    ),
    Explanation(
      'Is distance on the map enough?',
      'No. A cab across a river can be near on the map and far by road. The number to compare is the time it takes to arrive.',
    ),
  ],
  twist: Scene(
    id: 'cab-offered-twice',
    story:
        'Two servers now do the pairing, one for each side of a main road. Cab 1 is near the road. Both pick it in the same second, and two riders are told it is coming.',
    facts: [
      'Both servers read and write one shared cab database.',
      'Riders on either side should be able to get any nearby cab.',
    ],
    question: 'How do you stop one cab being promised twice?',
    choices: [
      Choice(
        'check-then-assign',
        'Each server checks that the cab is free, then assigns it.',
        verdict: Verdict.breaks,
        result: 'Both riders still get cab 1.',
        because:
            'It works whenever they are a moment apart, so it passes most tests.',
        onlyIf: 'both check before either one writes',
      ),
      Choice(
        'claim-if-still-free',
        'Mark the cab taken only if still free, in one database step.',
        verdict: Verdict.fits,
        result: 'One rider gets cab 1.',
        because:
            'The database lets one claim through. The other server learns it lost and pairs its rider again with the cabs that are left.',
        picture: Messages(
          'Only one claim succeeds',
          actors: ['North', 'Cab record', 'South'],
          signals: [
            Signal(0, 1, 'Take cab 1 if free'),
            Signal(2, 1, 'Take cab 1 if free'),
            Signal(1, 0, 'Yours', tone: Tone.good),
            Signal(1, 2, 'Already taken'),
            Signal.note(2, 'Picks another cab'),
          ],
        ),
      ),
      Choice(
        'cab-belongs-to-side',
        'Give each cab to the server for the side of the road it is on.',
        verdict: Verdict.costs,
        result: 'No clashes, but riders miss nearby cabs.',
        because:
            'Only one server can promise each cab. A rider ten metres across the road can no longer get it, and waits for one further away.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'tutor-taken-first',
      story:
          'A homework help app gives each student the first free tutor. A maths student gets Lee. Ten seconds later a physics student arrives, and nobody can help them. Mira is free, but teaches only maths.',
      facts: [
        'Lee teaches maths and physics.',
        'Students accept a 30 second wait to be matched.',
        'Some evenings many students ask for maths and nobody asks for physics.',
      ],
      question: 'How should tutors be given out?',
      choices: [
        Choice(
          'first-free-fast',
          'Collect students for 30 seconds, then give each the first free tutor in asking order.',
          verdict: Verdict.breaks,
          result: 'Lee still goes to maths.',
          because:
              'The app waits, but settles the maths student without looking at who is behind them.',
        ),
        Choice(
          'collect-then-pair',
          'Collect students for 30 seconds, then help as many as possible.',
          verdict: Verdict.fits,
          result: 'Both students get a tutor.',
          because:
              'With both waiting, Mira takes maths and Lee takes physics. The tutor with two subjects goes where only that tutor can.',
        ),
        Choice(
          'save-lee-for-physics',
          'Keep Lee for physics students only.',
          verdict: Verdict.costs,
          result: 'Physics is covered. Maths students queue.',
          because:
              'On an evening with no physics questions, Lee sits idle while maths students wait for Mira.',
        ),
      ],
    ),
    Scene(
      id: 'ambulance-hold-calls',
      story:
          'A small town has three ambulances. A new manager wants to hold each emergency call for 30 seconds, so the software can pair ambulances with several callers at once.',
      facts: [
        'Calls come about twenty minutes apart.',
        'Every second of delay matters to the caller.',
      ],
      question: 'What should happen when a call comes in?',
      choices: [
        Choice(
          'hold-and-pair',
          'Hold it for 30 seconds, then pair all waiting calls.',
          verdict: Verdict.breaks,
          result: '30 seconds lost, usually for nothing.',
          because:
              'With calls twenty minutes apart, a second one rarely arrives in the window. There is nothing to pair.',
        ),
        Choice(
          'send-nearest-now',
          'Send the free ambulance that can get there soonest, at once.',
          verdict: Verdict.fits,
          result: 'The ambulance leaves with no delay.',
          because:
              'Waiting only pays when more requests are likely soon and people can spare the time. Neither is true here.',
        ),
        Choice(
          'send-two',
          'Send the two nearest ambulances to every call.',
          verdict: Verdict.costs,
          result: 'Fast help. Two thirds of the fleet gone.',
          because:
              'The second is farther away, so it rarely helps the caller. The rest of the town is left with one ambulance.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Uber: matching riders with drivers',
      'https://www.uber.com/us/en/marketplace/matching/',
    ),
  ],
);
