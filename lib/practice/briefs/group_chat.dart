import '../../content/quest.dart';
import '../brief.dart';

const groupChat = Brief(
  id: 'group-chat',
  title: 'Group chat',
  look: Domain.queues,
  story:
      'A football coach tells the parents that training has moved to 6 pm. Some are at their desks, some are underground with no signal. Everyone needs to see it, in order, once their phone is back.',
  facts: [
    '2 billion messages a day. Each goes to 20 people on average, and a group holds up to 1,000.',
    'At the busiest time, 10 million phones are connected. Many others are off or out of signal.',
    'The server keeps messages for 30 days. One takes about 1 KB.',
    'A message marked as sent must never be lost.',
  ],
  tasks: {
    Part.needs: Task(
      'What does sending a group message promise, and what will you leave out?',
      [
        Point(
          'Members who are offline get the message when they come back.',
          'Phones are often off. A chat that only reaches people who are online fails the parent on the train.',
        ),
        Point(
          'Says what order members see messages in.',
          'If "yes, I can" shows above "can anyone drive?", the chat stops making sense.',
        ),
        Point(
          'Says what each mark means, such as sent, delivered or read.',
          'Sent means the server has it. Delivered means a phone has it. Each is a different promise with a different cost.',
        ),
        Point(
          'Leaves something out on purpose, such as calls, search or large files.',
          'Each of these is a design of its own. The core is getting text to every member.',
        ),
      ],
    ),
    Part.numbers: Task(
      'How many messages and deliveries a second, how much storage, and how many connection servers?',
      [
        Point(
          'About 23,000 messages a second on average, more at busy times.',
          '2 billion divided by 86,400 seconds. Busy evenings will be higher.',
        ),
        Point(
          'About 460,000 deliveries a second, because each message has many readers.',
          '23,000 messages times 20 people. One message to a full group is about 1,000 deliveries.',
        ),
        Point(
          'Estimates storage and says whether it keeps one copy or one per member.',
          '2 billion times 1 KB is 2 TB a day, 60 TB in 30 days, before backups. A copy for each member is 20 times that, 1.2 PB.',
        ),
        Point(
          'Estimates how many servers it takes to hold 10 million open connections.',
          'If one server holds 100,000 connections, that is 100 servers, plus spares for when some fail.',
        ),
      ],
    ),
    Part.design: Task('Follow one message to a member who is online and one who is not.', [
      Point(
        'Saves the message safely before telling the sender it was sent.',
        'If the server says sent while the message is only in memory, a crash loses it.',
      ),
      Point(
        'Online phones get new messages pushed to them without asking over and over.',
        '10 million phones asking every second is 10 million requests a second, nearly all answered with nothing.',
      ),
      Point(
        "Says how a message reaches the servers that hold the members' connections.",
        'The members of one group are spread across many connection servers, and some are on none.',
      ),
      Point(
        'Treats a push notification as a nudge, not as the delivery.',
        'It can be late, dropped or turned off. An offline phone must still get the message from your storage.',
      ),
    ]),
    Part.hardPart: Task(
      'A phone is off for two days while a busy group keeps talking. How does it catch up?',
      [
        Point(
          'Orders messages within a group without trusting the clocks on phones.',
          'Phone clocks are wrong, and two people send at the same moment. The service needs its own way to decide.',
        ),
        Point(
          'The phone asks for what came after its last message, a page at a time.',
          'If the group sent 5,000 messages in those two days, one huge reply can fail on a weak signal and start again from zero.',
        ),
        Point(
          'A message that is sent or delivered twice shows only once.',
          'A phone loses signal before the reply and sends again. An ID made on the phone shows these are one message.',
        ),
        Point(
          'Notices missing messages in the middle and fetches them.',
          'A live message can arrive while older ones are still loading. Remembering only the newest one would skip the gap for good.',
        ),
      ],
    ),
    Part.failure: Task(
      'A server holding 100,000 connections dies at 8 pm. What do people see?',
      [
        Point(
          'Phones reconnect to another server and fetch what they missed.',
          'If nothing lived only on the dead server, people see a short pause and no missing messages.',
        ),
        Point(
          'Phones do not all reconnect in the same instant.',
          '100,000 phones arriving in one second can swamp the servers that are left. Random, growing waits spread them out.',
        ),
        Point(
          'A message not yet accepted shows as waiting and is sent again later.',
          'The coach can see it has not gone. If it looks sent, he thinks the parents know when they do not.',
        ),
        Point(
          'Says how you would notice that messages are arriving late.',
          'Watch the time from send to delivery. Servers can look healthy while messages pile up behind them.',
        ),
      ],
    ),
  },
);
