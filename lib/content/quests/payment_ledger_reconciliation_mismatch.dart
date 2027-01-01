import '../concepts/messaging.dart';
import '../concepts/reliability.dart';
import '../concepts/storage.dart';
import '../picture.dart';
import '../quest.dart';

const paymentLedgerReconciliationMismatch = Quest(
  title: 'Where did €900 go?',
  domain: Domain.payments,
  level: 2,
  concept: ledgerReconciliation,
  related: [atLeastOnceDelivery, appendOnlyLog],
  scene: Scene(
    id: 'payment-ledger-reconciliation-mismatch',
    story:
        'An online school\'s books show €48,000 of March sales. Only €47,100 reached its bank. Finance asks what the other €900 is, and nobody can say.',
    facts: [
      'The payment company takes out its fees and any refunds before paying you.',
      'It offers a report of every payment, refund and fee, with its ID and bank payout.',
      'Your books record payments from its notices, and now and then one is missed.',
    ],
    question: 'How do you explain the gap, this month and every month?',
    choices: [
      Choice(
        'compare-totals',
        'Each month, compare total sales in your books with the bank total.',
        verdict: Verdict.breaks,
        result: 'The totals differ, and you cannot say why.',
        because:
            'Fees, refunds and late-March payments that arrive in April all sit inside one number. A truly missing payment hides among them.',
        picture: Bars(
          'March, as two totals',
          unit: 'euros',
          bars: [
            Bar.amount('Books', 48000),
            Bar.amount('Bank', 47100, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'fix-notice-code',
        'Fix the notice handling, so that no payment is missed again.',
        verdict: Verdict.breaks,
        result: 'The €900 is still unexplained.',
        because:
            'It may help from now on, but says nothing about March. Fees and refunds are not missed payments, so better notice code explains neither.',
      ),
      Choice(
        'copy-report-over',
        'Each night, replace your payment records with the company\'s report.',
        verdict: Verdict.breaks,
        result: 'The numbers agree, and your mistakes are hidden.',
        because:
            'A student who paid and got no course now looks like any other row. Nobody can show what the books said before, or why it changed.',
      ),
      Choice(
        'match-line-by-line',
        'Daily, match books to the report by ID, and payouts to the bank.',
        verdict: Verdict.fits,
        result: 'Each euro of the gap gets a reason.',
        because:
            'Fees and refunds have their own lines, and late March money shows up in an April payout. That leaves a short list: payments only one side has, and amounts that disagree.',
        picture: Holders('One day, matched by payment ID', [
          Holder('Your books', [
            'P1: €100 paid',
            'P2: €60 paid',
            'P3: nothing',
          ], tone: Tone.bad),
          Holder('Their report', [
            'P1: €100, €2 fee',
            'P2: €60, then refunded',
            'P3: €40 paid',
          ]),
        ]),
      ),
    ],
  ),
  takeaway:
      'Match your records against the money\'s own records, line by line, and explain every difference.',
  limit:
      'It finds problems after they happen, at best a day later. It does not by itself stop a double charge or a lost notice.',
  alternative:
      'If your payment table only feeds a sales chart, and no money or access depends on it, reloading it from the report is enough.',
  why: [
    Explanation(
      'Why not treat their report as the truth?',
      'It is a strong record of the money, but not of what you promised. A payment it shows and you lack may mean a student is waiting for a course.',
    ),
    Explanation(
      'What counts as a match?',
      'The same ID, the same amount and the same status. If one of the three differs, the line goes on the list. A payment you call paid and they call refunded has the right ID and still needs a look.',
    ),
    Explanation(
      'Why match by ID, not by amount and date?',
      'Hundreds of students pay the same price for the same course on the same morning. Only the ID says which payment is which.',
    ),
    Explanation(
      'Is this needed if notices rarely get lost?',
      'Yes. The match is how you learn that they do. It also catches refunds made by hand, disputed charges and your own bugs.',
    ),
  ],
  twist: Scene(
    id: 'differences-nobody-reads',
    story:
        'The daily match works. But each morning it lists about 60 differences, and most are gone next day. Staff stopped opening it, and a real problem sat unseen.',
    facts: [
      'A payment near midnight reaches the report a day later. A slow notice reaches your books late too.',
      'Almost every late line finds its pair within two days.',
      'A real gap can mean a student paid and got nothing.',
    ],
    question: 'How do you make the list worth reading?',
    choices: [
      Choice(
        'wait-two-days',
        'List a line only after two days without a pair.',
        verdict: Verdict.fits,
        result: 'A short list of likely problems.',
        because:
            'Almost all late lines pair up and never appear. Whatever is left is worth a person\'s time, and a real problem waits two days, not forever.',
      ),
      Choice(
        'hide-small-amounts',
        'List only differences of €50 or more.',
        verdict: Verdict.breaks,
        result: 'Small real problems never show.',
        because:
            'A student who paid €40 and got nothing is filtered out, while late payments above €50 still fill the list.',
        onlyIf: 'a real problem is under €50',
      ),
      Choice(
        'match-monthly',
        'Run the match once a month instead of daily.',
        verdict: Verdict.costs,
        result: 'Less noise, but problems wait weeks.',
        because:
            'Most late lines have paired by then. A student who paid and got nothing can wait a month before anyone looks.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'two-extra-transfers',
      story:
          'A marketplace pays its sellers by bank transfer. Its database says 1,000 payouts went out in May. The bank statement shows 1,002.',
      facts: [
        'Every transfer on the statement carries the reference you sent with it.',
        'A bank request that timed out may still have been carried out.',
      ],
      question: 'What do you do about the extra two?',
      choices: [
        Choice(
          'read-server-logs',
          'Count the successful transfers in your server logs.',
          verdict: Verdict.breaks,
          result: 'The logs also say 1,000.',
          because:
              'Logs hold what your code believed happened. A transfer it recorded as failed, after a timeout, is not counted as sent.',
          onlyIf: 'the extra two looked like failures to your code',
        ),
        Choice(
          'match-statement-lines',
          'Match each statement line to one payout record by its reference.',
          verdict: Verdict.fits,
          result: 'The extra lines are left without a record.',
          because:
              'The bank\'s list is made apart from your code, so it can show what your code does not know. The leftovers show who got the extra money.',
        ),
        Choice(
          'one-payout-per-order',
          'Add a database rule allowing one payout record per order.',
          verdict: Verdict.breaks,
          result: 'The two transfers are still not found.',
          because:
              'It guards your records from now on. The bank can still receive one request twice while your database holds one row.',
        ),
      ],
    ),
    Scene(
      id: 'refund-missing-from-march',
      story:
          'The daily match finds a €60 refund that a cafe owner made in April on the payment company\'s website. The books still show only the sale.',
      facts: [
        'The sale was in March, and March\'s figures are already filed.',
        'An auditor may ask why any number changed.',
      ],
      question: 'How do you correct the books?',
      choices: [
        Choice(
          'edit-the-sale',
          'Change the March sale from €60 to zero.',
          verdict: Verdict.breaks,
          result: 'The filed March total no longer adds up.',
          because:
              'The sale did happen. Rewriting it changes a month that was already reported, and hides that money went back.',
        ),
        Choice(
          'delete-the-sale',
          'Delete the sale, since the customer got the money back.',
          verdict: Verdict.breaks,
          result: 'The payment company shows a sale you lack.',
          because:
              'The next match finds their sale and refund with nothing on your side. The history of both is gone.',
        ),
        Choice(
          'add-refund-entry',
          'Add a €60 refund entry that points to the sale.',
          verdict: Verdict.fits,
          result: 'Sale and refund both stand.',
          because:
              'March stays as filed, the money going back is on record with its date, and both sides now match.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Stripe: payout reconciliation report',
      'https://docs.stripe.com/reports/payout-reconciliation',
    ),
  ],
);
