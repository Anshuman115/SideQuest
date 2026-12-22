import '../concepts/databases.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const connectionPoolExhaustionSpike = Quest(
  title: 'Checkouts time out, database calm',
  domain: Domain.data,
  level: 2,
  concept: connectionPoolExhaustion,
  related: [acidTransactions, bulkheadPattern, ledgerReconciliation],
  scene: Scene(
    id: 'connection-pool-exhaustion-spike',
    story:
        'A sale triples traffic to an online shop. Checkouts start timing out. The database looks calm, at 20% CPU.',
    facts: [
      '8 app servers each get 180 checkouts a second. Each server has 20 database connections.',
      'A checkout holds one connection from start to finish, 200 ms on average.',
      'For 180 ms of that, it only waits for the payment company to reply.',
      'The database accepts 200 connections in total.',
    ],
    question: 'What do you change first?',
    choices: [
      Choice(
        'bigger-database',
        'Move the database to a machine with twice the CPU.',
        verdict: Verdict.breaks,
        result: 'Checkouts still time out.',
        because:
            'CPU was never short. Each server still has 20 connections, each held for 200 ms, so it finishes 100 checkouts a second while 180 arrive.',
      ),
      Choice(
        'release-before-payment-call',
        'Give the connection back before calling the payment company.',
        verdict: Verdict.fits,
        result: 'Checkouts stop waiting. About 4 connections are busy.',
        because:
            'Each checkout now holds a connection for 20 ms, not 200. At 180 a second, that keeps about 4 of the 20 busy, on average.',
        picture: Slots('One server, on average', [
          SlotRow(
            'Held through the call',
            used: 20,
            of: 20,
            note: 'The queue keeps growing',
            tone: Tone.bad,
          ),
          SlotRow('Given back for the call', used: 4, of: 20, tone: Tone.good),
        ]),
      ),
      Choice(
        'double-the-pool',
        'Raise each server from 20 database connections to 40.',
        verdict: Verdict.breaks,
        result: 'The database refuses connections. Checkouts still time out.',
        because:
            'Eight servers now ask for 320 and the database allows 200. Even an equal share of 25 each finishes only 125 checkouts a second, and 180 arrive.',
        picture: Bars(
          'Connections across all eight servers',
          unit: 'connections',
          bars: [
            Bar.amount('Needed to keep up', 288, tone: Tone.bad),
            Bar.amount('Asked for, 40 each', 320),
          ],
          limit: Limit('Database allows', 200),
        ),
      ),
    ],
  ),
  takeaway:
      'Give a database connection back before slow work that does not use the database.',
  limit:
      'Checkout is now two database steps with a gap between them. A crash in the gap can leave a paid order unmarked.',
  alternative:
      'If the database could comfortably take 320 connections, bigger pools would also stop these timeouts, with no change to checkout.',
  why: [
    Explanation(
      'How do you work out how many connections are busy?',
      'Multiply requests per second by the seconds each one holds a connection. 180 times 0.2 is 36, but a server has 20. Held for 20 ms, 180 times 0.02 is 3.6.',
    ),
    Explanation(
      'Why was the database so calm?',
      'Many open connections were doing nothing. Their checkouts were waiting on the payment company, so the database had no query to run for them.',
    ),
    Explanation(
      'Why did it work before the sale?',
      'Each server had 60 checkouts a second. 60 times 0.2 is 12 connections out of 20, so nobody waited. The slow call was there all along.',
    ),
    Explanation(
      'What happens to the order during the call?',
      'Save it as pending and commit. Give the connection back, call the payment company, then take a connection again and mark it paid. No transaction stays open during the call.',
    ),
  ],
  twist: Scene(
    id: 'paid-but-still-pending',
    story:
        'Checkout now saves the order as pending, calls the payment company, then marks it paid. A server crashes right after a payment succeeds. The order still says pending.',
    facts: [
      'You can look up any payment at the payment company by your order ID.',
      'Nothing ships while an order is pending.',
    ],
    question: 'How do you deal with pending orders?',
    choices: [
      Choice(
        'charge-again',
        'Charge the card again as a new payment when the customer returns.',
        verdict: Verdict.breaks,
        result: 'A second charge for the same order.',
        because:
            'The first payment had succeeded, but your database never heard. The new one goes out as a separate payment.',
        onlyIf: 'the customer comes back to the order',
      ),
      Choice(
        'cancel-after-a-while',
        'Cancel any order still pending after 15 minutes.',
        verdict: Verdict.breaks,
        result: 'Money taken, order cancelled.',
        because:
            'This order was paid. Its age alone cannot tell a paid order from an unpaid one.',
      ),
      Choice(
        'ask-payment-company',
        'Run a job that asks the payment company about old pending orders.',
        verdict: Verdict.fits,
        result: 'The order turns paid. No second charge.',
        because:
            'The payment company knows whether money moved. The job looks up the order ID and makes your record match, paid or not.',
        picture: Messages(
          'The job fills the gap the crash left',
          actors: ['Server', 'Database', 'Payments', 'Job'],
          signals: [
            Signal(0, 1, 'Order 81: pending'),
            Signal(0, 2, 'Charge order 81'),
            Signal(2, 0, 'Paid'),
            Signal.note(0, 'Crashes', tone: Tone.bad),
            Signal(3, 1, 'Which are still pending?'),
            Signal(1, 3, 'Order 81'),
            Signal(3, 2, 'Was order 81 paid?'),
            Signal(2, 3, 'Yes', tone: Tone.good),
            Signal(3, 1, 'Mark 81 paid', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'check-by-hand',
        'Have staff compare pending orders with the payment dashboard each evening.',
        verdict: Verdict.costs,
        result: 'Orders get fixed, hours later.',
        because:
            'It is accurate, but paid customers wait until evening for their goods, and staff do by hand what a job can do in seconds.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'booking-text-holds-connection',
      story:
          'A clinic app books appointments. One afternoon the text message company turns slow. Now even the doctor\'s day page, which sends no texts, times out.',
      facts: [
        'Booking opens a database transaction, saves, sends the text, then commits.',
        'All pages share 30 connections. The database has room for 100.',
        '10 bookings arrive each second, and a text now takes 4 seconds.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'commit-then-text',
          'Save and commit the booking, then send the text.',
          verdict: Verdict.fits,
          result: 'The day page loads again.',
          because:
              'A booking now holds a connection only while it saves. A slow text company can no longer use up the connections other pages need.',
        ),
        Choice(
          'bigger-booking-pool',
          'Raise the app\'s pool from 30 connections to 100.',
          verdict: Verdict.costs,
          result: 'The day page loads, for now.',
          because:
              'About 40 connections are busy at 4 seconds a text. If texts slow to 15 seconds, 150 are needed and every page fails again.',
        ),
        Choice(
          'index-day-page',
          'Add an index so the day page query runs faster.',
          verdict: Verdict.breaks,
          result: 'The day page still times out.',
          because:
              'Its query was never the slow part. It waits for a connection, and bookings waiting on texts hold all 30.',
        ),
      ],
    ),
    Scene(
      id: 'report-cards-block-logins',
      story:
          'At the end of term, teachers download report cards. Parents then cannot log in for a whole minute. The database is hardly busy.',
      facts: [
        'A download reads marks for 1 second, then draws the PDF for 29 seconds.',
        'It holds one of 10 database connections for the whole 30 seconds.',
        '20 teachers download at the same moment.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'read-then-draw',
          'Read the marks, give the connection back, then draw the PDF.',
          verdict: Verdict.fits,
          result: 'Parents log in. Each PDF still takes 29 seconds.',
          because:
              'A download holds a connection for 1 second, not 30. All 20 have read their marks within about 2 seconds.',
        ),
        Choice(
          'own-pool-for-downloads',
          'Give downloads their own three connections and leave seven for everything else.',
          verdict: Verdict.costs,
          result: 'Parents log in. Teachers queue.',
          because:
              'Three downloads run at a time, 30 seconds each. 20 take seven rounds, so the last teacher waits three and a half minutes.',
        ),
        Choice(
          'faster-marks-query',
          'Add an index so reading the marks takes half a second.',
          verdict: Verdict.breaks,
          result: 'Parents still wait.',
          because:
              'Each download now holds its connection for 29.5 seconds instead of 30. The PDF is the long part.',
        ),
      ],
    ),
  ],
);
