import '../concepts/databases.dart';
import '../concepts/payments.dart';
import '../concepts/reliability.dart';
import '../concepts/storage.dart';
import '../picture.dart';
import '../quest.dart';

const balanceNobodyCanExplain = Quest(
  title: 'Ivana is €45 short',
  domain: Domain.payments,
  level: 2,
  concept: doubleEntryLedger,
  related: [ledgerReconciliation, appendOnlyLog, acidTransactions],
  scene: Scene(
    id: 'balance-nobody-can-explain',
    story:
        'A site keeps a balance for each language tutor and pays it out weekly. Ivana expects €340. Her balance says €295. Support can see that number and nothing else, so nobody can tell her where the €45 went.',
    facts: [
      'Lessons, refunds, gifts and payouts all change balances.',
      'A €30 lesson should give the tutor €27 and the site €3.',
      'Student, tutor and site balances add up to €1,200 less than the money held.',
    ],
    question: 'What should be saved from now on?',
    choices: [
      Choice(
        'history-per-balance',
        'Every change to a balance, with the time and the reason.',
        verdict: Verdict.costs,
        result: 'Ivana gets an answer. Gaps like the €1,200 can grow.',
        because:
            "Say a lesson takes €30 from the student and a bug skips the site's €3. Every line in the history is true, and nothing shows that one is missing.",
        picture: Holders("A €30 lesson, when a bug skips the site's part", [
          Holder('Student', ['minus €30, lesson']),
          Holder('Ivana', ['plus €27, lesson']),
          Holder('Site', ['no line at all'], tone: Tone.bad),
        ]),
      ),
      Choice(
        'both-ends',
        'Every movement as one entry, with what each account gave or received.',
        verdict: Verdict.fits,
        result: 'A lesson that loses €3 cannot be saved.',
        because:
            "An entry is saved only if the amounts given and received are equal. With €30 out and €27 in, it is refused, and the bug shows up that day. Ivana's balance is a list she can read.",
        picture: Holders('The same €30 lesson with every side saved', [
          Holder('Student', ['minus €30']),
          Holder('Ivana', ['plus €27']),
          Holder('Site', ['plus €3']),
          Holder('Sum', ['€0, so it may be saved'], tone: Tone.good),
        ]),
      ),
      Choice(
        'nightly-copies',
        'A copy of all balances every night, to compare one day with the next.',
        verdict: Verdict.breaks,
        result: 'You learn which day it fell, and stop there.',
        because:
            'If she had two lessons, a refund and a gift that day, the copies show one difference for all four, and no reason.',
      ),
      Choice(
        'recount-from-records',
        'Nothing new. Work out her balance again from lessons, refunds, gifts and payouts.',
        verdict: Verdict.costs,
        result: 'Ivana may get an answer, after a day of digging.',
        because:
            'Someone lays four lists side by side for one tutor. The next complaint takes another day, and a wrong balance that nobody complains about stays wrong.',
      ),
    ],
  ),
  takeaway:
      'Save where money came from and where it went, in equal amounts. A balance is then a sum you can explain.',
  limit:
      'Equal sides show that no saved movement lost money on the way. They do not show that every movement was saved, or that the bank agrees.',
  alternative:
      'For a number that is never paid out, such as practice points, a plain history of changes is enough and takes less work.',
  why: [
    Explanation(
      'Who is on the other side of a gift?',
      'The site. Move its gift money into an account of its own. A €10 gift takes €10 from there and adds €10 to the tutor, so you can also see how much is left to give.',
    ),
    Explanation(
      'How do you correct a wrong entry?',
      "Leave it, and add a new one that reverses it. Stripe's internal ledger works like this. Entries that have been published there cannot be changed or deleted.",
    ),
    Explanation(
      'What happens to the balances we already have?',
      'Start with one entry that sets all the old balances against the money held. The €1,200 left over goes to an account called "unexplained", and stays visible until someone finds the cause.',
    ),
  ],
  twist: Scene(
    id: 'twenty-million-gift-lines',
    story:
        "Balances are now added up from their lines. The site's gift account has 20 million lines, and adding them takes four seconds. Every gift checks that balance first, so every gift takes four seconds.",
    facts: [
      'Gifts must stop the moment the account is empty.',
      'Tutors ask about gifts up to a year later.',
      'About 20 gifts are given each minute.',
    ],
    question: 'How do you make the check fast?',
    choices: [
      Choice(
        'total-every-minute',
        'Have a job add up the lines every minute and save the total.',
        verdict: Verdict.breaks,
        result: 'Gifts go out after the money is gone.',
        because:
            'About 20 gifts can pass between two runs, and all of them see the same old total.',
        onlyIf: 'the account runs empty between two runs',
      ),
      Choice(
        'squash-old-lines',
        'Replace all lines older than a month with one line holding their sum.',
        verdict: Verdict.breaks,
        result: 'Fast, until a tutor asks about last spring.',
        because:
            'The balance is right, but the gift she asks about is now part of one big number. That is the problem you started with.',
      ),
      Choice(
        'balance-beside-lines',
        'Store a balance too, and change it in the same transaction as the lines.',
        verdict: Verdict.fits,
        result: 'One number to read, and it matches its lines.',
        because:
            'Both are saved or neither is. The update takes the money only if enough is there, so two gifts cannot spend the same euro. A nightly job can still add up every line, to prove the number right.',
      ),
      Choice(
        'midnight-total',
        'Lock the account, then add newer lines to a total saved at midnight.',
        verdict: Verdict.costs,
        result: "Right, but each gift adds up the day's lines.",
        because:
            'At 20 a minute, that is almost 29,000 lines by the end of the day. The midnight job also needs an exact cut-off, or a line saved meanwhile is missed or counted twice.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'sixty-lost-pallets',
      story:
          'A freight broker owns 2,000 wooden pallets, spread over 40 depots. Each depot keeps one number and changes it when a truck comes or goes. Tonight the 40 numbers add up to 1,940.',
      facts: [
        'All pallets are alike. Some break, and some are stolen on the road.',
        'The broker wants to know where pallets go missing.',
      ],
      question: 'How should pallets be counted?',
      choices: [
        Choice(
          'label-each-pallet',
          'One by one, with a numbered label scanned at every depot door.',
          verdict: Verdict.costs,
          result: 'You see where each missing pallet was last scanned.',
          because:
              'It answers the question, at the price of 2,000 labels, scanners at 40 doors and new labels when wood splits. Nobody here needs one particular pallet.',
        ),
        Choice(
          'left-and-reached',
          'As moves from one place to another, with trucks and "broken" as places.',
          verdict: Verdict.fits,
          result: 'The places always add up to 2,000.',
          because:
              'A pallet cannot leave one place without entering another. One that never arrives stays under "on truck 12", and you know which driver to ask.',
        ),
        Choice(
          'monthly-count',
          'As one number per depot, corrected by a full count every month.',
          verdict: Verdict.costs,
          result: 'Right once a month. The 60 are written off.',
          because:
              '40 depots stop work to count. You learn which ones are short, up to a month late. You still do not learn whether the pallets broke, were stolen on the road or never left.',
        ),
        Choice(
          'reason-per-change',
          'As one number per depot, with a reason typed in for each change.',
          verdict: Verdict.costs,
          result: 'Lyon typed "sent 60". Nobody typed "received".',
          because:
              'You can find it by reading the notes of 40 depots side by side. Nothing tells you that half of a move is missing.',
          onlyIf: 'the 60 were lost between two depots',
        ),
      ],
    ),
    Scene(
      id: 'lamp-maker-short',
      story:
          'A crowdfunding site saves both sides of every pledge: out of the backer\'s account, into a project\'s account. All lines add up to zero. Yet Hana, who is building a lamp, says \$600 pledged to her never reached her project.',
      facts: [
        'The pledge page keeps what each backer chose: amount, reward and project.',
        'All of her backers were charged, and every charge is in the books.',
      ],
      question: 'What do you do about the \$600?',
      choices: [
        Choice(
          'find-odd-line',
          'Search all lines for one whose other side is missing.',
          verdict: Verdict.breaks,
          result: 'There is none. The sum was already zero.',
          because:
              'A pledge that went to the wrong project still has two equal sides.',
        ),
        Choice(
          'compare-with-bank',
          'Go through the bank statement and match it to the books, payment by payment.',
          verdict: Verdict.breaks,
          result: 'Every payment matches.',
          because:
              'The money did reach the site. The bank was never told which project it was for, so a wrong project looks fine there.',
        ),
        Choice(
          'pledge-against-line',
          'Compare the project on each pledge with the account its line went to.',
          verdict: Verdict.fits,
          result: "The \$600 is in another project's account.",
          because:
              'The backer picked the lamp and the line says something else. Move the money with a new entry, and run the same comparison every night.',
        ),
        Choice(
          'pay-her-from-site',
          "Pay Hana \$600 from the site's own account, and note the reason.",
          verdict: Verdict.costs,
          result: 'Hana is paid. The site is \$600 poorer.',
          because:
              'Another project still holds her pledges and may spend them. The next wrong pledge will go unseen too.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL tutorial: transactions',
      'https://www.postgresql.org/docs/current/tutorial-transactions.html',
    ),
    Source(
      'Stripe: how its Ledger tracks money movement',
      'https://stripe.dev/blog/ledger-stripe-system-for-tracking-and-validating-money-movement',
    ),
    Source(
      'TigerBeetle: debit and credit',
      'https://docs.tigerbeetle.com/concepts/debit-credit/',
    ),
  ],
);
