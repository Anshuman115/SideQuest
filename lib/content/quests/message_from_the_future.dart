import '../concepts/distributed_systems.dart';
import '../concepts/messaging.dart';
import '../picture.dart';
import '../quest.dart';

const messageFromTheFuture = Quest(
  title: 'Still asking about the fox',
  domain: Domain.realTime,
  level: 2,
  concept: clockSkew,
  related: [messageOrdering, vectorClocks],
  scene: Scene(
    id: 'message-from-the-future',
    story:
        'A children\'s play has a live chat beside the video. For two hours the last line of the chat has been "Is that a fox?" Every newer message appears above it, and most people miss them.',
    facts: [
      "The chat sorts messages by the time on the sender's phone.",
      'Some phones are a few seconds wrong. Some are wrong by hours.',
      'All messages pass through one server.',
    ],
    question: 'How should the chat order its messages?',
    choices: [
      Choice(
        'refuse-future-times',
        "Keep the phones' times, but refuse any that are later than the server's.",
        verdict: Verdict.breaks,
        result: 'Fast phones cannot post at all.',
        because:
            'A phone that is a few seconds fast is refused every time. One that is an hour slow still gets in, and its message lands an hour up the chat.',
      ),
      Choice(
        'trust-within-a-minute',
        "Keep the phone's time, unless it is over a minute wrong.",
        verdict: Verdict.breaks,
        result: 'A fast phone stays last for 50 seconds.',
        because:
            'Fifty seconds passes the test. In a busy chat that is still long enough to sit below everyone else, and to put a question under its answer.',
        onlyIf: 'a phone is wrong by a little under a minute',
        picture: Holders('If one phone is 50 seconds fast', [
          Holder('Fast phone', [
            'Asks at 19:05:00',
            'Its clock says 19:05:50',
          ], tone: Tone.bad),
          Holder('Next phone', [
            'Answers at 19:05:20',
            'Its clock says 19:05:20',
          ]),
          Holder('The chat', [
            '19:05:20 "Yes, a fox!"',
            '19:05:50 "Is that a fox?"',
          ], tone: Tone.bad),
        ]),
      ),
      Choice(
        'correct-every-phone',
        "Each phone asks for the server's time first, then corrects its own times.",
        verdict: Verdict.costs,
        result: 'The fox moves on. Quick replies can swap.',
        because:
            'The time is a little old when it reaches the phone, which can only guess how old. A shout and its answer, a moment apart, can land the wrong way round.',
      ),
      Choice(
        'number-on-arrival',
        'The server gives each message the next number, and the chat sorts by that.',
        verdict: Verdict.fits,
        result: 'The fox scrolls away with the rest.',
        because:
            'It gets number 412, and the message after it gets 413. What the phone thinks the time is no longer matters.',
        picture: Messages(
          'One phone is two hours fast',
          actors: ['Fast phone', 'Server', 'Next phone'],
          signals: [
            Signal(0, 1, 'Is that a fox? 21:05'),
            Signal.note(1, 'Number 412'),
            Signal(2, 1, 'Yes, a fox! 19:05'),
            Signal.note(1, 'Number 413, goes last', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'To put messages in order, count them in one place. The clocks of the people who send them will disagree.',
  limit:
      'The number shows when the server received a message, which can be long after it was typed. Two servers that each count alone would hand out the same numbers.',
  alternative:
      "In a guest book where notes come hours apart, sort by the server's clock and skip the counter. A few milliseconds change nothing there.",
  why: [
    Explanation(
      'Phones set their own clocks. Why are some wrong?',
      "Anyone can set them by hand, and the phone network can set them too. Android's documentation warns that this clock may jump backwards or forwards without notice.",
    ),
    Explanation(
      "Would the server's own clock do?",
      'Almost. But two messages can arrive in the same millisecond, and a server clock can be set back as well. A number that only goes up has neither problem.',
    ),
    Explanation(
      'What time should appear beside each message?',
      'The time the server received it, shown in the time zone of whoever is reading. That is good enough for people, as long as nothing is sorted by it.',
    ),
  ],
  twist: Scene(
    id: 'shouted-in-act-two',
    story:
        'Olga types "Behind you!" at the start of act two, just as her phone loses signal. It is sent 15 minutes later, in act three, and gets number 5,210. The other viewers look for something behind the king.',
    facts: [
      'Olga wants the others to see what she typed.',
      'Viewers read the bottom of the chat and rarely scroll up.',
    ],
    question: 'How should the chat show her message?',
    choices: [
      Choice(
        'move-it-back-up',
        'Fifteen minutes up, between the messages of act two.',
        verdict: Verdict.costs,
        result: 'It makes sense there. Hardly anyone sees it.',
        because:
            'The place is right. But the message slips in above what people are reading, and Olga gets no reply.',
      ),
      Choice(
        'last-with-phone-time',
        "At the bottom, with the time from Olga's phone beside it.",
        verdict: Verdict.breaks,
        result: 'The label can point to the wrong act.',
        because:
            'Her phone may be an hour out. Then the label sends people looking for a scene that has nothing to do with her shout.',
        onlyIf: "the clock on Olga's phone is wrong",
      ),
      Choice(
        'last-with-its-age',
        'At the bottom, marked "typed 15 minutes earlier".',
        verdict: Verdict.fits,
        result: 'People see it, and know what she meant.',
        because:
            'It sits where new messages go, so people read it. Her phone measured the wait with a timer, which runs correctly even when the clock is wrong.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'fastest-crews-all-row-after-lunch',
      story:
          'A regatta runs 60 rowing races from nine until five. One tablet notes the start and another, 2,000 metres away, notes the finish. By three o\'clock, the six fastest times all belong to crews that raced after lunch.',
      facts: [
        "Race time is the finish tablet's clock minus the start tablet's clock.",
        'The two clocks drift apart by a tenth of a second every hour.',
        'A message to the server takes 0.2 to 3 seconds. A radio signal between the tablets takes under a thousandth.',
        'The fastest times go to the final, and they are often hundredths apart.',
      ],
      question: 'How should the races be timed?',
      choices: [
        Choice(
          'set-both-at-nine',
          'Lay both tablets side by side at nine, and set them to the same time.',
          verdict: Verdict.breaks,
          result: 'Right at nine, half a second out by two.',
          because:
              'Five hours of drift is five tenths. Afternoon crews get into the final on time they did not earn.',
        ),
        Choice(
          'server-stamps-both',
          'Both tablets message the server, which notes when each message arrives.',
          verdict: Verdict.breaks,
          result: 'Times are out by up to 2.8 seconds.',
          because:
              'It is one clock, but it times the messages. If the start takes 3 seconds to arrive and the finish 0.2, the crew gains the difference.',
          onlyIf: 'the two messages take different times to arrive',
        ),
        Choice(
          'one-tablet-times-all',
          'A radio signal at the start sets off a timer on the finish tablet.',
          verdict: Verdict.fits,
          result: 'One clock times the whole race.',
          because:
              'Both ends are read from the same tablet, so drift between two of them no longer counts. The signal is late by less than a thousandth.',
        ),
        Choice(
          'measure-the-gap',
          'Compare the two clocks by radio before and after each race, and correct for the gap.',
          verdict: Verdict.costs,
          result: 'Good times, after 120 checks a day.',
          because:
              'Two checks show how far apart the clocks were at the start and at the finish. If someone skips one, that race is wrong and nothing shows it.',
        ),
      ],
    ),
    Scene(
      id: 'run-of-minus-nine-minutes',
      story:
          'A running app times training runs. Ivo runs through a forest for 41 minutes. The app says he started at 10:02, finished at 9:53, and ran for minus 9 minutes. Other runners have runs that are two hours too long.',
      facts: [
        "The app subtracts the phone's clock at the start from its clock at the finish.",
        'Much of the forest has no signal. Phones often correct their clock when it returns.',
        'Runners carry the phone in a pocket with the screen off.',
      ],
      question: 'How should the app time a run?',
      choices: [
        Choice(
          'drop-negative-runs',
          'As now, but throw away any run that comes out negative.',
          verdict: Verdict.breaks,
          result: "Ivo's run is gone. The long ones stay.",
          because:
              'A clock that jumps forward makes a run longer. That number looks possible, so nothing catches it.',
        ),
        Choice(
          'count-in-the-app',
          'Have the app add one to a counter every second of the run.',
          verdict: Verdict.breaks,
          result: 'The app says 12 minutes.',
          because:
              'In a pocket the phone goes to sleep to save its battery, and the app sleeps with it. The seconds it sleeps through are never counted.',
          onlyIf: 'the phone goes to sleep during the run',
        ),
        Choice(
          'count-since-power-on',
          'Read the timer that counts from when the phone was switched on.',
          verdict: Verdict.fits,
          result: '41 minutes.',
          because:
              'Correcting the clock does not move that timer, and it needs no signal. Android has one that keeps counting while the phone sleeps. A restart sets it to zero.',
        ),
        Choice(
          'fix-it-by-hand',
          'As now, but let runners type in the right time.',
          verdict: Verdict.costs,
          result: 'Ivo fixes his. Small errors stay.',
          because:
              'Anyone notices minus 9 minutes. Few would notice a run that is 90 seconds too short, and it goes down as a personal best.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Android: SystemClock, and which clock to use',
      'https://developer.android.com/reference/android/os/SystemClock',
    ),
    Source(
      'Leslie Lamport: putting events in order with counters',
      'https://lamport.azurewebsites.net/pubs/time-clocks.pdf',
    ),
  ],
);
