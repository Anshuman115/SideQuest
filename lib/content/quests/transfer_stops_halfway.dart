import '../concepts/databases.dart';
import '../concepts/distributed_systems.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const transferStopsHalfway = Quest(
  title: '500 shillings left, none arrived',
  domain: Domain.payments,
  level: 1,
  concept: acidTransactions,
  related: [idempotency, sagaPattern, optimisticConcurrencyControl],
  scene: Scene(
    id: 'transfer-stops-halfway',
    story:
        "A kiosk in Nairobi sells phone credit. Its owner sends 500 shillings of credit to a customer. The kiosk's balance drops by 500. The customer's balance stays the same. The app server had restarted at that moment.",
    facts: [
      'Both balances are in the same database.',
      "The code saves the kiosk's new balance, then the customer's.",
      'Every sale and top-up is added to a list before any balance changes.',
    ],
    question: 'What do you change?',
    choices: [
      Choice(
        'customer-first',
        "Save the customer's new balance first, and the kiosk's second.",
        verdict: Verdict.breaks,
        result: 'The customer gets 500 that nobody paid for.',
        because:
            'The restart still falls between the two saves. Now the kiosk keeps its 500, and nobody rings to tell you.',
      ),
      Choice(
        'code-puts-it-back',
        'If the second save fails, have the code give the 500 back.',
        verdict: Verdict.breaks,
        result: 'The 500 is still gone.',
        because:
            'The code that should give it back stopped along with the server. It would help with an error, while the server is still running.',
        picture: Messages(
          'The server restarts between the two saves',
          actors: ['Server', 'Database'],
          signals: [
            Signal(0, 1, 'Kiosk minus 500'),
            Signal(1, 0, 'Saved'),
            Signal.note(0, 'Restarts', tone: Tone.bad),
            Signal.note(0, 'Has forgotten the transfer', tone: Tone.bad),
            Signal.note(1, 'Kiosk is 500 short', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'both-in-one-transaction',
        'Send the list entry and both balances to the database as one transaction.',
        verdict: Verdict.fits,
        result: 'The kiosk still has its 500.',
        because:
            'The restart came before the commit, the message that makes the changes final. The database drops the list entry and the first change, and the owner can send the credit again.',
        picture: Messages(
          'The same restart, inside a transaction',
          actors: ['Server', 'Database'],
          signals: [
            Signal(0, 1, 'Begin'),
            Signal(0, 1, 'Add the sale to the list'),
            Signal(0, 1, 'Kiosk minus 500'),
            Signal.note(0, 'Restarts', tone: Tone.bad),
            Signal.note(1, 'No commit arrives'),
            Signal.note(1, 'Drops both changes', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'fix-at-night',
        'Each night, work out both balances from the list, and correct them.',
        verdict: Verdict.costs,
        result: 'Put right by morning. The customer left without credit.',
        because:
            "The list says the customer's balance should be 500 higher, so the job raises it. That is hours after the customer paid and needed to make a call.",
      ),
    ],
  ),
  takeaway:
      'Put changes that belong together in one transaction. A crash then leaves all of them or none.',
  limit:
      'It covers one database. A text message that was already sent, or a charge at another company, is not undone with it.',
  alternative:
      'If the two balances belong to two companies, no shared transaction exists. Record each step before you take it, and finish or undo it later.',
  why: [
    Explanation(
      'How does the database know what to drop?',
      "The app server's connection breaks when it restarts, and the database undoes whatever that connection had not committed. If the database itself restarts, changes with no commit in its log do not count.",
    ),
    Explanation(
      'Can anyone see the half-finished transfer?',
      'Not in PostgreSQL. Nobody else sees either change before the commit. A transaction that starts after it sees both.',
    ),
    Explanation(
      'What if the restart comes just after the commit?',
      'Then the transfer is saved, but the owner may never see the reply and send it again. Give each transfer its own key, so the server can spot the repeat.',
    ),
  ],
  twist: Scene(
    id: 'two-accounts-one-limit',
    story:
        'The owner has two accounts with 300 shillings each. Either may go below zero, as long as the two together do not. He sends 500 from the first. In the same second, his sister sends 500 from the second.',
    facts: [
      'Each transfer runs in its own transaction, at the default settings of PostgreSQL.',
      'It adds up both accounts, checks that 500 is there, then takes the money.',
    ],
    question: 'How do you stop both transfers going through?',
    choices: [
      Choice(
        'add-up-again',
        'Add up both accounts again at the end, before the commit.',
        verdict: Verdict.breaks,
        result: 'Each sees 100 left. Together they are 400 below zero.',
        because:
            "At the default setting, a transaction cannot see another one's changes until they are committed. Each sees only its own 500 go.",
        onlyIf: 'both add up before either one commits',
      ),
      Choice(
        'own-account-unchanged',
        'Take the money only if that account is unchanged since it was read.',
        verdict: Verdict.breaks,
        result: 'Both accounts are unchanged. Both transfers pass.',
        because:
            'He takes from the first and she takes from the second. Neither touches the account the other one is watching.',
        onlyIf: 'both read before either one commits',
      ),
      Choice(
        'lock-the-pair',
        'Lock both accounts, always in the same order, then add up and take.',
        verdict: Verdict.fits,
        result: 'The second transfer waits, sees 100 and is refused.',
        because:
            "The check covers two accounts, so the lock must too. PostgreSQL's serializable setting also works. It cancels one of the two, and your code has to try that one again.",
        picture: Messages(
          'His transfer gets the lock first',
          actors: ['Owner', 'Accounts', 'Sister'],
          signals: [
            Signal(0, 1, 'Lock both'),
            Signal(2, 1, 'Lock both'),
            Signal.note(2, 'Waits'),
            Signal(0, 1, '600 there, take 500'),
            Signal(0, 1, 'Commit'),
            Signal(1, 2, 'Locked, 100 there', tone: Tone.good),
            Signal.note(2, 'Refused', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'no-account-below-zero',
        'Have the database refuse any change that puts an account below zero.',
        verdict: Verdict.breaks,
        result: 'He cannot send the 500 he does have.',
        because:
            'Both transfers are refused. One account may go below zero here, and this rule forbids it. With 600 in total, he can send only 300 from either.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'quote-with-two-price-lists',
      story:
          'A dental lab raises all 900 prices in one transaction. It worked, and no price was missed. Yet a quote made that same evening has old prices on its first lines and new prices on the rest.',
      facts: [
        'The quote program reads its 30 prices with 30 queries, one after another.',
        'The database runs at the default settings of PostgreSQL.',
      ],
      question: 'What keeps a quote from mixing the two lists?',
      choices: [
        Choice(
          'wrap-the-thirty',
          'Keep the 30 queries, and put them inside one transaction.',
          verdict: Verdict.breaks,
          result: 'Quotes can still mix old and new prices.',
          because:
              'At the default setting, every query sees what was committed before that query began. The stricter "repeatable read" setting would give all 30 the same view.',
          onlyIf: 'the price rise commits halfway through a quote',
        ),
        Choice(
          'one-query-for-thirty',
          'Read all 30 prices with a single query.',
          verdict: Verdict.fits,
          result: 'Each quote is all old or all new.',
          because:
              'One query sees the database as it was when that query began. The price rise was committed by then, or it was not.',
        ),
        Choice(
          'close-for-the-rise',
          'Stop making quotes while the price rise runs.',
          verdict: Verdict.costs,
          result: 'No mixed quotes. Dentists wait.',
          because:
              'The rise must first wait for quotes that are half made, and new ones must wait for the rise. Both programs now have to know about each other.',
        ),
      ],
    ),
    Scene(
      id: 'sixth-student',
      story:
          'A language tutor takes five students at most, and has four. Two people sign up in the same second. Now she has six. Each sign-up counts her students and adds one, in a single transaction.',
      facts: [
        'Every student is a row of their own.',
        'The database runs at the default settings of PostgreSQL.',
        'Hundreds of people a minute sign up with other tutors.',
      ],
      question: 'What keeps her at five?',
      choices: [
        Choice(
          'count-after-adding',
          'Count again after adding, and undo it if there are six.',
          verdict: Verdict.breaks,
          result: 'Both count five, and both stay.',
          because:
              'Each sees the four old students and its own new one. The other row is hidden until its commit.',
          onlyIf: 'both count before either one commits',
        ),
        Choice(
          'lock-her-row',
          "Lock the tutor's own row, then count and add.",
          verdict: Verdict.fits,
          result: 'The second waits, counts five and is turned away.',
          because:
              'The fifth and sixth rows do not exist yet, so nobody can lock them. The tutor has a row already, and both sign-ups line up there. Other tutors are not affected.',
        ),
        Choice(
          'one-row-per-pair',
          'Let the database refuse a second row for the same student and tutor.',
          verdict: Verdict.breaks,
          result: 'Two different people, so both rows are fine.',
          because:
              'That rule stops one person signing up twice. It cannot count.',
        ),
        Choice(
          'whole-site-in-line',
          'Handle all sign-ups on the site one after another.',
          verdict: Verdict.costs,
          result: 'She stays at five. Everyone else waits in line.',
          because:
              'One slow sign-up now holds up hundreds of people who picked different tutors.',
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
      'PostgreSQL: transaction isolation',
      'https://www.postgresql.org/docs/current/transaction-iso.html',
    ),
    Source(
      'PostgreSQL: what happens when a connection ends',
      'https://www.postgresql.org/docs/current/protocol-flow.html',
    ),
    Source(
      'PostgreSQL: row locks',
      'https://www.postgresql.org/docs/current/explicit-locking.html',
    ),
  ],
);
