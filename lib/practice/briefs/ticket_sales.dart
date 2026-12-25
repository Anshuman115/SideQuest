import '../../content/quest.dart';
import '../brief.dart';

const ticketSales = Brief(
  id: 'ticket-sales',
  title: 'Ticket sales',
  look: Domain.payments,
  story:
      'At 9:55 Nadia has the page open and her card ready. At 10:00 the concert goes on sale. She wants to pick two seats next to each other, pay, and know they are hers.',
  facts: [
    '30,000 seats, and about 500,000 people waiting at 10:00.',
    'A buyer has 5 minutes to pay after choosing seats.',
    'The card company usually answers in 3 seconds, but sometimes times out.',
    'A seat must never be sold to two people.',
  ],
  tasks: {
    Part.needs: Task('What must a buyer be able to do, and what will you leave out?', [
      Point(
        'See free seats, choose some, pay, and get a confirmed ticket.',
        'This is the whole sale. Everything else can happen before or after 10:00.',
      ),
      Point(
        'Chosen seats are set aside for a limited time while the buyer pays.',
        'Without a hold, someone buys her seat while she types. Without a time limit, abandoned seats stay blocked.',
      ),
      Point(
        'Says how buyers are ordered when far more arrive than seats exist.',
        'Fastest click, a draw and a queue each feel different to the 470,000 or more who miss out.',
      ),
      Point(
        'Leaves something out on purpose, such as resale, discounts or seat suggestions.',
        'Every extra feature is more to go wrong in the busiest minute.',
      ),
    ]),
    Part.numbers: Task(
      'How much traffic arrives at 10:00, and how many people can buy?',
      [
        Point(
          'Tens of thousands of requests a second in the first moments.',
          'If all 500,000 people act within 10 seconds, that is 50,000 requests a second, before anyone refreshes.',
        ),
        Point(
          'At most 6 in every 100 people can get a seat.',
          '30,000 seats for 500,000 people. If everyone buys two, only 15,000 people succeed, 3 in 100.',
        ),
        Point(
          'Sees that the seat data is small and the fight over it is not.',
          'If a seat takes 100 bytes, 30,000 seats are 3 MB. The trouble is thousands of people wanting the same rows.',
        ),
        Point(
          'Estimates payments a second and checks the card company can take them.',
          'At two seats each there are 15,000 orders. Over 5 minutes that is 50 a second. In 30 seconds it is 500, with about 1,500 calls waiting at once.',
        ),
      ],
    ),
    Part.design: Task('Follow Nadia from picking two seats to getting her tickets.', [
      Point(
        'Holds both seats in one step, or neither of them.',
        'One seat without the one beside it is not what she asked for.',
      ),
      Point(
        'Frees held seats on its own when the time to pay runs out.',
        'Closed tabs and dead batteries are normal. Those seats have to go back on sale.',
      ),
      Point(
        'Confirms the sale only if payment succeeds while the seats are still hers.',
        'Money can arrive at minute 6, after someone else took the seats. Then she needs a refund, not a ticket.',
      ),
      Point(
        'Charges her once, even if she or a server tries again.',
        'She taps pay twice on a slow page. Both taps must count as the same order.',
      ),
    ]),
    Part.hardPart: Task(
      'At 10:00, 500,000 people arrive and many click the same seats. What happens?',
      [
        Point(
          'Checks and claims a seat in one indivisible step, so one buyer wins.',
          'Two servers can both read a seat as free. If each then writes its buyer, one is wrongly told yes.',
        ),
        Point(
          'Lets buyers in at a rate the system can handle.',
          'A waiting room with a place in line is calmer than errors, and keeps the seat store working.',
        ),
        Point(
          'Serves the seat map cheaply, even if it is a little out of date.',
          'If 500,000 people reload every 5 seconds, that is 100,000 reads a second. The claim itself still checks the truth.',
        ),
        Point(
          'Tells a buyer quickly when their seats are taken or all are gone.',
          'A fast no lets her pick again. A spinner makes her reload, which adds more load.',
        ),
      ],
    ),
    Part.failure: Task(
      'The card company times out, or a server crashes, as Nadia pays. What does she see?',
      [
        Point(
          'Treats a timeout as unknown, and finds out before charging again.',
          'The money may already have left her account. A second try under a new order could charge twice.',
        ),
        Point(
          'Tells her the payment is being checked, not that it worked or failed.',
          'A false failure makes her try to pay again. A false success sends her to the gate with no ticket.',
        ),
        Point(
          'Keeps her seats held while checking, with an end and a refund path.',
          'A hold cannot last forever. If she was charged and the seats are gone, the money goes back.',
        ),
        Point(
          'Holds, orders and sales survive when a server crashes.',
          "A hold kept only in one machine's memory vanishes, and her seats are offered to someone else.",
        ),
      ],
    ),
  },
);
