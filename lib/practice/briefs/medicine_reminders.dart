import '../../content/quest.dart';
import '../brief.dart';

const medicineReminders = Brief(
  id: 'medicine-reminders',
  title: 'Medicine reminders',
  look: Domain.reliability,
  story:
      'Rosa takes a heart pill at 8 every evening, and her phone reminds her. When she has taken it, she taps "taken". Tonight she is flying from Lisbon to Toronto, where it is five hours earlier, and her battery is at 9 percent.',
  facts: [
    '5 million people take 3 doses a day each. A reminder should come within a minute of its time.',
    'A quarter of all doses are due at exactly 8 pm. 2 in 5 of those are in one time zone.',
    'At any moment 2 phones in 100 are flat, off or without signal. If a dose is not confirmed in 30 minutes, a helper gets a message.',
    'One dose must never look like two.',
  ],
  tasks: {
    Part.needs: Task(
      'What does a reminder promise Rosa and her helper, and what will you leave out?',
      [
        Point(
          'She sets a medicine and its times, is reminded, and confirms each dose.',
          'Without the tap, nobody can tell a pill taken from a phone left in another room.',
        ),
        Point(
          'Says what "8 pm" means when she travels.',
          'A pill taken with dinner follows the new clock. Pills that must stay 12 hours apart cannot jump to it. The app has to know which kind this is.',
        ),
        Point(
          'Leaves something out on purpose, such as medical advice or ordering refills.',
          'Whether two medicines go together is a question for a pharmacist, and a wrong answer can hurt someone.',
        ),
      ],
    ),
    Part.numbers: Task(
      'How many doses a day, how many in the busiest minute, and how many phones will be silent?',
      [
        Point(
          'About 15 million doses a day, 174 a second on average.',
          '5 million times 3, divided by 86,400 seconds.',
        ),
        Point(
          'About 1.5 million doses are due in the same minute.',
          'A quarter of 15 million is 3.75 million, and 2 in 5 of those is 1.5 million. If a server sends them in that minute, that is 25,000 a second.',
        ),
        Point(
          'About 30,000 of those phones cannot be reached at that moment.',
          'That is 2 in 100 of 1.5 million, every evening.',
        ),
      ],
    ),
    Part.design: Task(
      'Follow the 8 pm pill from the day Rosa enters it to her tap on "taken".',
      [
        Point(
          'Saves what she meant, such as 8 pm local time, and works out each moment from that.',
          'If you save only the first moment and keep adding 24 hours, her evening pill rings at 9 pm once the clocks go forward.',
        ),
        Point(
          'The reminder does not depend on a message getting through at 8 pm.',
          'In a cellar nothing arrives, but an alarm already set on the phone can ring. Some phones drop alarms when they switch off, so the app must set them again.',
        ),
        Point(
          'The alarm, a message from the server and the tap all name the same dose.',
          'If the phone rings at 8:00 and a message lands at 8:01, she must see one pill for tonight. One ID for each dose ties them together.',
        ),
      ],
    ),
    Part.hardPart: Task(
      "Rosa's phone dies at 7 pm in Lisbon. She turns it on in Toronto, where it is just 8 pm. What does she see?",
      [
        Point(
          'Shows one dose for tonight, even though 8 pm has come twice.',
          '8 pm passed in Lisbon while her phone was off, and now the clock shows 8 pm again. Two reminders would look like two pills.',
        ),
        Point(
          'Does not decide for her whether it is too late to take it.',
          'For some medicines a late pill is fine, and for others it is not. The app can show what her doctor told her to do.',
        ),
        Point(
          'Her helper hears about it although her phone is dead, in words that are true.',
          'A dead phone cannot report itself, so something else must notice after 30 minutes. She may have taken the pill, so "missed" would be a guess.',
        ),
        Point(
          'Says whether later doses move to the new time zone, and how.',
          'If they do, 8 pm comes five hours sooner on the way home, and two pills are only 19 hours apart. She should see that before it happens.',
        ),
      ],
    ),
    Part.failure: Task(
      'Your servers are down from 7:55 to 8:10 pm in the busiest time zone. What happens to 1.5 million doses?',
      [
        Point(
          'After the restart, handles everything that came due while it was down.',
          'If it only asks what is due at 8:10, every dose from 7:55 to 8:09 is forgotten. It has to go on from the last minute it finished.',
        ),
        Point(
          'Gives waiting taps time to arrive before it reminds anyone late or tells a helper.',
          'By 8:10 many have taken the pill and tapped. If the late reminders go first, they ask for a pill that is already swallowed.',
        ),
        Point(
          'Someone on your team hears within minutes that reminders have stopped.',
          'A stopped server sends no errors. A test dose every minute, watched from outside, raises the alarm when it does not arrive.',
        ),
      ],
    ),
  },
);
