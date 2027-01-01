import '../../content/quest.dart';
import '../brief.dart';

const smartMeters = Brief(
  id: 'smart-meters',
  title: 'Smart meters',
  look: Domain.data,
  story:
      "A box in Ingrid's cellar reports how much electricity her home has used. She spent the last two weeks of June with her sister, and only the fridge was on. On 2 July the bill arrives, and she checks it against that.",
  facts: [
    '4 million homes. Every 15 minutes each meter sends its running total and the time, about 100 bytes.',
    'At any moment 1 meter in 100 is out of contact. It keeps its last 30 days and sends them later.',
    'Power is cheaper at night. Bills go out by the 3rd of the next month. Readings are kept for 3 years.',
    'No home may ever be billed for power it did not use.',
  ],
  tasks: {
    Part.needs: Task(
      'What do Ingrid and the power company need, and what will you leave out?',
      [
        Point(
          'One bill a month, and the use behind it that she can look at.',
          'She wants to see that the two quiet weeks are in there. A single amount does not show her that.',
        ),
        Point(
          "Says who may see one home's readings.",
          'A reading every 15 minutes can show when she gets up, and that nobody was home for two weeks.',
        ),
        Point(
          'Leaves something out on purpose, such as solar panels, forecasts or switching homes off.',
          'A message that can cut the power needs far more care than one that carries a number.',
        ),
      ],
    ),
    Part.numbers: Task(
      'How many readings a second, how much storage, and how much must the bills read?',
      [
        Point(
          'About 4,400 readings a second on average.',
          '4 million meters, once every 900 seconds. That is 384 million a day.',
        ),
        Point(
          'Sees that meters with the same clock all report at once.',
          'If all 4 million send within 10 seconds of the quarter hour, that is 400,000 a second. If each waits a random few minutes, most of the peak is gone.',
        ),
        Point(
          'About 42 TB of readings after three years, before copies.',
          '384 million times 100 bytes is 38 GB a day. Times 365 times 3 is 42 TB.',
        ),
        Point(
          'Works out how many readings a month of bills has to read.',
          'A home sends 96 times 30, so 2,880 a month. That is 11.5 billion for all homes. With running totals, two price changes a day need only about 60 a home.',
        ),
      ],
    ),
    Part.design: Task("Follow one reading from Ingrid's cellar to her monthly bill.", [
      Point(
        'The meter keeps a reading until it hears that the reading is saved.',
        'A cellar has a poor signal. If the meter forgets what it has sent, one lost message is a hole in the month.',
      ),
      Point(
        'The same reading sent twice counts once.',
        "The reply gets lost and the meter sends again. The meter's number and the time in UTC show that you already have it.",
      ),
      Point(
        'Says when the bills are worked out, and shows they are done by the 3rd.',
        'A run that takes all of the 1st makes 46 bills a second. That leaves the 2nd for anything that goes wrong.',
      ),
    ]),
    Part.hardPart: Task(
      "Ingrid's meter was out of contact for the last six days of June. What goes on her bill?",
      [
        Point(
          'Knows that readings are missing, and does not take the gap for zero use.',
          'A meter should send 96 readings a day in June. Counting them tells an empty house from a silent meter.',
        ),
        Point(
          'Bills only what the readings show, and leaves the missing part for later.',
          'A guess based on May charges her for a busy home while only the fridge was on. The six days can go on the next bill.',
        ),
        Point(
          'Separates how much was used in the gap from when it was used.',
          'The running totals before and after give the amount. Only the readings in between say how much of it was at the night price.',
        ),
        Point(
          'Says what happens to readings that arrive after the bill was sent.',
          'The meter comes back on 5 July with six days of June. Put them on the next bill or send a correction. If the old bill changes quietly, it no longer matches what she paid.',
        ),
      ],
    ),
    Part.failure: Task(
      'The billing run stops after 1.5 million of 4 million homes. What happens next?',
      [
        Point(
          'Starting again never gives a home two bills for June.',
          'The run can die between making a bill and noting that it did. Each home has one June bill, however often you start.',
        ),
        Point(
          'Carries on with the homes that are left, and knows if there is time.',
          'If the run was planned for 24 hours, it makes 46 bills a second. The other 2.5 million need 15 more hours.',
        ),
        Point(
          'Checks the bills for odd amounts before they go out.',
          'A new meter may start at zero, and a wrong night price hits every home. Comparing with last month can show it while the bills can still be stopped.',
        ),
      ],
    ),
  },
);
