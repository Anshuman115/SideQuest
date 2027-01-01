import '../concepts/access.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const otherCompanysInvoices = Quest(
  title: '4,312 invoices, two of them Turin\'s',
  domain: Domain.security,
  level: 2,
  concept: tenantIsolation,
  related: [leastPrivilege, connectionPoolExhaustion],
  scene: Scene(
    id: 'other-companys-invoices',
    story:
        'A supplier sells glassware to 900 laboratories through one website. It adds a new page, Overdue. A lab in Turin opens it and sees 4,312 overdue invoices. Two are its own. The rest show other labs\' names and discounts.',
    facts: [
      'All invoices are in one table, with a lab number on each row.',
      'Three teams write 140 different queries on it. The reports team writes plain SQL.',
      'Every older page shows the right rows.',
    ],
    question: 'How do you keep the next new page from doing this?',
    choices: [
      Choice(
        'check-all-queries',
        'Correct the Overdue query, then read through all 140 for the same mistake.',
        verdict: Verdict.breaks,
        result: 'All 140 are right. Query 141 is not checked.',
        because:
            'You looked at the queries that exist today. Next month\'s page still depends on somebody remembering one condition.',
        onlyIf: 'a later query leaves out the lab number',
      ),
      Choice(
        'shared-helper',
        'Write one helper that adds the lab number, for all page code to call.',
        verdict: Verdict.breaks,
        result: 'The next report shows every lab.',
        because:
            'It covers each query that goes through it, and those are most of them. The reports team\'s plain SQL goes straight to the table.',
        onlyIf: 'a report leaves out the lab number',
        picture: Messages(
          'A report that forgets the lab number',
          actors: ['Report', 'Helper', 'Database'],
          signals: [
            Signal(0, 2, 'All overdue invoices'),
            Signal.note(1, 'Never asked'),
            Signal(2, 0, '4,312 rows', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'database-filters-rows',
        'Tell the database which lab is asking. It hides all other rows from every query.',
        verdict: Verdict.fits,
        result: 'The same faulty query returns two invoices.',
        because:
            'The filter sits below all three teams\' code. A forgotten condition now costs nothing, because the other rows never leave the database.',
        picture: Messages(
          'The faulty Overdue page, asked by the Turin lab',
          actors: ['Page', 'Database'],
          signals: [
            Signal(0, 1, 'This request is for lab 17'),
            Signal(0, 1, 'All overdue invoices'),
            Signal.note(1, 'Skips rows of other labs', tone: Tone.good),
            Signal(1, 0, '2 rows', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'database-per-lab',
        'Give each of the 900 labs a database of its own.',
        verdict: Verdict.costs,
        result: 'No mixing. A new column means 900 changes.',
        because:
            'Turin\'s page connects to Turin\'s database, and nothing else is in it. You now update, watch and back up 900 of them.',
      ),
    ],
  ),
  takeaway:
      'Let the database apply the customer filter to every query, so a forgotten condition cannot show another customer\'s rows.',
  limit:
      'It trusts the customer number your code sets. Take that from the login. A number from the page address lets anyone ask for another lab.',
  alternative:
      'If one small team writes every query through one piece of code, a filter there may be enough. It is easier to read and to test.',
  why: [
    Explanation(
      'Is this built into the database?',
      'PostgreSQL calls it row-level security. You switch it on for a table and write a rule, such as "the row\'s lab number equals the current one". If you switch it on and write no rule, an ordinary login sees no rows at all.',
    ),
    Explanation(
      'Why might the rule seem to do nothing?',
      'In PostgreSQL the table\'s owner normally skips it, and a superuser always does. A view normally runs with its owner\'s rights, so it can skip the rule too. Let the app log in as someone else, and run your tests with that same login.',
    ),
    Explanation(
      'Do the queries still need the lab number?',
      'Keep it. The condition tells the next reader what the query is for. The rule is there for the day somebody forgets.',
    ),
    Explanation(
      'What about staff who need to see every lab?',
      'Give their tool a separate login with its own rule, and keep that login out of the customer website.',
    ),
  ],
  twist: Scene(
    id: 'lab-number-left-behind',
    story:
        'The rule is on. Twice this month, a lab still saw another lab\'s invoices, and after a reload they were gone. A request takes an open database connection, sets the lab number on it, runs its queries and hands it back.',
    facts: [
      'Now and then a piece of code forgets to set the number.',
      'With no number set, the rule shows no rows.',
      'Opening a new connection takes 40 ms. A page\'s queries take 15 ms.',
    ],
    question: 'How do you stop one request using another\'s lab number?',
    choices: [
      Choice(
        'number-for-one-transaction',
        'Set the number for a single transaction, so it ends together with it.',
        verdict: Verdict.fits,
        result: 'The buggy page gets an empty list.',
        because:
            'The number is gone before the connection moves on. PostgreSQL has SET LOCAL for this. Someone reports a page with no invoices, and that leads you to the bug.',
        picture: Messages(
          'A buggy page reuses the connection',
          actors: ['Lab 17', 'Connection', 'Buggy page'],
          signals: [
            Signal(0, 1, 'Start, lab is 17'),
            Signal(1, 0, 'Rows of lab 17'),
            Signal(0, 1, 'Commit'),
            Signal.note(1, 'Lab number is gone', tone: Tone.good),
            Signal(2, 1, 'Show invoices'),
            Signal(1, 2, 'No rows', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'clear-at-the-end',
        'Have every request clear the number as its last step.',
        verdict: Verdict.breaks,
        result: 'A failed request leaves its number behind.',
        because:
            'An error skips the last step, and the connection goes back with lab 17 on it. A finally block helps, until one piece of code leaves that out too.',
        onlyIf: 'a request fails before its last step',
        picture: Messages(
          'Lab 17\'s request fails before it clears',
          actors: ['Lab 17', 'Connection', 'Buggy page'],
          signals: [
            Signal(0, 1, 'Lab is 17'),
            Signal.note(0, 'Fails half way', tone: Tone.bad),
            Signal(2, 1, 'Show invoices'),
            Signal(1, 2, 'Rows of lab 17', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'fresh-connection',
        'Open a fresh connection for each request, and close it afterwards.',
        verdict: Verdict.costs,
        result: 'Nothing is left over. 15 ms becomes 55.',
        because:
            'A new connection knows no lab number. But each page now waits 40 ms before its first query starts.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'galway-scripts-in-cork',
      story:
          'A broadcaster\'s 40 local stations write news scripts in one tool. The database already shows each station only its own scripts. Yet an editor in Cork searches for "harbour" and reads Galway\'s unaired story.',
      facts: [
        'Search runs on a separate server, which gets a copy of every script and its station.',
        'A search returns its best 20 matches.',
      ],
      question: 'How do you keep Galway\'s scripts out of Cork\'s results?',
      choices: [
        Choice(
          'stricter-database-rule',
          'Write a stricter rule on the scripts table in the database.',
          verdict: Verdict.breaks,
          result: 'Cork still finds the harbour story.',
          because:
              'The search server answers from its own copy. It never asks the database, so the rule there is never applied.',
        ),
        Choice(
          'hide-in-the-page',
          'Have the web page hide other stations\' scripts in the browser.',
          verdict: Verdict.breaks,
          result: 'The page looks right. The scripts still arrive.',
          because:
              'Galway\'s text has already been sent to the computer in Cork. The browser\'s own tools show it.',
          onlyIf: 'someone looks at what the browser received',
        ),
        Choice(
          'recheck-each-match',
          'Look up each of the 20 matches in the database before showing it.',
          verdict: Verdict.costs,
          result: 'Galway is gone. Some searches show three results.',
          because:
              'The database rule drops the others\' scripts. When 17 of the best 20 belong elsewhere, Cork sees three, though it has more further down.',
        ),
        Choice(
          'station-in-every-search',
          'Have your server add the user\'s station to every search.',
          verdict: Verdict.fits,
          result: 'Cork gets the 20 best Cork scripts.',
          because:
              'Your server takes the station from the login, so the editor cannot change it. Let nothing else talk to the search server, or a new page can skip this.',
        ),
      ],
    ),
    Scene(
      id: 'one-firm-back-to-yesterday',
      story:
          'You are building an app where 12 accounting firms will keep client files. The contract says that any firm may ask for its data as it was last night, within an hour. The other 11 must not notice. If one firm ever sees another\'s clients, all of them leave.',
      facts: [
        'Each firm will have about 30 tables, and they change all day.',
        'Your backup tool restores a whole database at a time.',
        'You expect to stay under 20 firms.',
      ],
      question: 'How do you store the firms\' data?',
      choices: [
        Choice(
          'one-set-of-tables',
          'One database. A firm number on each row, and a rule that filters by it.',
          verdict: Verdict.breaks,
          result: 'Firms stay apart. The restore misses the hour.',
          because:
              'You restore everything to a spare server, then swap one firm\'s rows in 30 live tables without touching the rest.',
          onlyIf: 'picking out one firm\'s rows takes longer than an hour',
        ),
        Choice(
          'database-per-firm',
          'One database per firm, with a login that opens only that one.',
          verdict: Verdict.fits,
          result: 'You restore one database. Eleven firms keep working.',
          because:
              'Twelve databases are few enough to update with a script. The unit you restore is now the same as the unit in the contract.',
        ),
        Choice(
          'server-per-firm',
          'One server per firm, each with its own database and backup.',
          verdict: Verdict.costs,
          result: 'You restore one server, and pay for twelve.',
          because:
              'The other firms cannot notice, because nothing is shared. Most of the twelve servers sit idle, and each needs updates.',
        ),
        Choice(
          'database-per-firm-one-login',
          'One database per firm. The app opens them all with one login.',
          verdict: Verdict.breaks,
          result: 'Restores work. A mixed-up name opens another firm.',
          because:
              'The hour is easy to keep. But the database accepts the login everywhere, so nothing catches the app when it picks the wrong firm.',
          onlyIf: 'the app picks the wrong database',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL: row security policies',
      'https://www.postgresql.org/docs/current/ddl-rowsecurity.html',
    ),
    Source(
      'OWASP: multi-tenant security',
      'https://cheatsheetseries.owasp.org/cheatsheets/Multi_Tenant_Security_Cheat_Sheet.html',
    ),
  ],
);
