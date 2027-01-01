import '../../content/quest.dart';
import '../brief.dart';

const friendPayments = Brief(
  id: 'friend-payments',
  title: 'Paying a friend',
  look: Domain.payments,
  story:
      'Lucía paid for dinner. On the stairs down to the metro, Kofi sends her his 18 euros. The app shows a spinner, then his signal is gone. She wants to see the money. He wants to pay it once.',
  facts: [
    '8 million people keep a balance in the app. They make 10 million payments a day.',
    'The busiest minute has 10 times the average rate. A payment should take under 2 seconds.',
    'Payments are kept for 7 years. One takes about 1 KB with everything written about it.',
    'A balance must never be wrong, and never go below zero.',
  ],
  tasks: {
    Part.needs: Task(
      'What must Kofi and Lucía be able to do, and what will you leave out?',
      [
        Point(
          'Send an amount to a friend, see your balance, and see past payments.',
          'Both of them look at the same 18 euros. His list says it left, and hers says it came from him.',
        ),
        Point(
          'The sender sees who will get the money before confirming.',
          'If he picks a friend by phone number, one wrong digit can send it to a stranger.',
        ),
        Point(
          'Says whether a sent payment can be taken back, and by whom.',
          'If Kofi can pull it back alone, Lucía cannot trust money she already has.',
        ),
        Point(
          'Leaves something out on purpose, such as other currencies, shops or splitting a bill.',
          'Two currencies need a rate and a rule for rounding. Paying shops brings refunds and disputes.',
        ),
      ],
    ),
    Part.numbers: Task('How many payments a second, and how much history?', [
      Point(
        'About 116 payments a second on average, about 1,160 a second in the busiest minute.',
        '10 million divided by 86,400 seconds, then times 10.',
      ),
      Point(
        'About 26 TB of history after seven years, before copies.',
        '10 million times 1 KB is 10 GB a day. Times 365 times 7 is 25.6 TB.',
      ),
      Point(
        'Sees that the balances themselves are small.',
        'If a balance takes 100 bytes, 8 million of them are 800 MB. It is the history that grows.',
      ),
    ]),
    Part.design: Task("Follow Kofi's 18 euros from his tap to Lucía's balance.", [
      Point(
        'Money that leaves Kofi always reaches Lucía or comes back to him.',
        'If the server stops after taking the money and before giving it, 18 euros have left him and reached nobody.',
      ),
      Point(
        'One payment is counted once, even if it is sent twice.',
        'His phone never got the reply, so it asks again at the next station. An ID made on the phone at the first tap shows that both requests are one payment.',
      ),
      Point(
        'Keeps a record of every movement that is never edited, so a balance can be explained.',
        'Lucía asks why she has 61 euros. The movements add up to the answer. A number that is only overwritten cannot say how it got there.',
      ),
      Point(
        'Checks that it is really Kofi before his money moves.',
        'Someone who grabs his unlocked phone can open the app too. Asking for a PIN or a fingerprint before each payment stops most of that.',
      ),
    ]),
    Part.hardPart: Task(
      'Kofi has 20 euros. From two devices, he sends 18 to two friends at the same moment. What happens?',
      [
        Point(
          'Checks the balance and takes the money in one indivisible step.',
          'Two servers can both read 20 and both say yes. His friends get 36 euros, and he only had 20.',
        ),
        Point(
          'The payment that loses is refused in full, and he is told why.',
          'The second friend must never see money that is then taken away. Kofi can add money and try again.',
        ),
        Point(
          'Says how a payment stays right if the two balances are on different machines, or keeps them on one.',
          'One transaction can change both balances if the database allows it. If not, the money needs a recorded place to be while it is on its way.',
        ),
      ],
    ),
    Part.failure: Task(
      "The main database dies just after saving Kofi's payment. What do he and Lucía see?",
      [
        Point(
          'A payment shown as done is still there when another machine takes over.',
          'If a copy one second behind takes over in the busiest minute, about 1,160 payments vanish. Lucía sees 18 euros disappear.',
        ),
        Point(
          'Shows a payment with no reply as being checked, and finds out what happened.',
          'It may have been saved or not. If the app says it failed, he may send a new one and pay her twice.',
        ),
        Point(
          'Never approves a payment from a copy that may be behind.',
          'An old copy still says he has 20 euros after 18 are gone. It can show last month, but it cannot decide what he can spend.',
        ),
        Point(
          'Regularly checks that all balances and recorded movements still add up, and warns someone if not.',
          'Only top-ups and withdrawals change the total. If it is one cent off at any one moment, there is a bug, easier to find today than next year.',
        ),
      ],
    ),
  },
);
