import '../concepts/databases.dart';
import '../picture.dart';
import '../quest.dart';

const deletedButStillThere = Quest(
  title: 'captain@ is already taken',
  domain: Domain.data,
  level: 1,
  concept: softDelete,
  related: [databaseIndexing, acidTransactions],
  scene: Scene(
    id: 'deleted-but-still-there',
    story:
        'Idris is the new captain of a cycling club. He signs up with captain@, the address that comes with the job. The site says it is already taken. Lena, the last captain, left in March.',
    facts: [
      'When someone leaves, their row gets a leaving date. It stays, because race results point to it.',
      'The database accepts each email address once.',
      'The treasurer matches late fee payments to former members by email address.',
    ],
    question: 'How do you let Idris sign up?',
    choices: [
      Choice(
        'clear-leaving-date',
        'Find the row that has this address, and clear its leaving date.',
        verdict: Verdict.breaks,
        result: 'Idris is inside Lena\'s account.',
        because:
            'The row still holds her name, her phone number and her race results. Only the email address passed to Idris.',
        picture: Holders('The members table after Idris signs up', [
          Holder('Row 118', [
            'captain@, current member',
            'Lena\'s name, phone and results',
            'Idris logs in here',
          ], tone: Tone.bad),
        ]),
      ),
      Choice(
        'delete-old-row',
        'Delete Lena\'s row for good, then create one for Idris.',
        verdict: Verdict.breaks,
        result: 'The delete is refused, or her results suffer.',
        because:
            'Race results point to her row. Depending on how that link was set up, the database blocks the delete, removes her results too, or leaves them without a rider.',
      ),
      Choice(
        'prefix-old-address',
        'When someone leaves, put "left-" in front of their address.',
        verdict: Verdict.costs,
        result: 'Idris gets in. Late payments no longer find their member.',
        because:
            'A payment comes with her old address, and the row now holds another one. Every program that looks up former members must first take "left-" off again.',
      ),
      Choice(
        'rule-for-current-members',
        'Let the database refuse a repeated address only among current members.',
        verdict: Verdict.fits,
        result: 'Idris gets his own row. Lena\'s is untouched.',
        because:
            'Her row has a leaving date, so the rule skips it. Two current members still cannot share an address.',
        picture: Holders('The members table after Idris signs up', [
          Holder('Row 118, Lena', [
            'captain@, left in March',
            'The rule skips this row',
          ]),
          Holder('Row 640, Idris', [
            'captain@, current member',
            'The only current captain@',
          ], tone: Tone.good),
        ]),
      ),
    ],
  ),
  takeaway:
      'If deleted rows stay in the table, a rule such as "each address once" should count only rows in use.',
  limit:
      'Two rows now hold captain@, so the login must look only at current members. Anything sent to the address on Lena\'s row reaches Idris.',
  alternative:
      'If nothing points to a row and nobody will ask for it again, delete it for real. Then no rule and no query has to know about a mark.',
  why: [
    Explanation(
      'How can a rule cover only some rows?',
      'With a unique index over part of the table. In PostgreSQL you give the index a condition, such as "where left_on is null". Rows that do not meet it are not in the index, so they can repeat an address.',
    ),
    Explanation(
      'Could the code check for current members instead?',
      'It could look first and then save. Two sign-ups at the same moment can both look, both find the address free and both save. The database checks while it saves, so one of them is refused.',
    ),
    Explanation(
      'What if the database has no such index?',
      'MySQL lets a unique column hold many empty (null) values. You can add a column that holds the address for current members and null for everyone else, and put the rule on that column.',
    ),
  ],
  twist: Scene(
    id: 'club-reports-1240-members',
    story:
        'The club applies for a grant and reports 1,240 members. The treasurer counts 910. The report\'s query counted every row, also those of people who left. Last month the newsletter did the same.',
    facts: [
      'Five programs read the members table, each with its own query.',
      'Only the results page and the treasurer\'s fee tool need people who left.',
      'Two more programs are planned.',
    ],
    question: 'How do you stop the next program making this mistake?',
    choices: [
      Choice(
        'fix-both-queries',
        'Add the missing condition to the report and the newsletter.',
        verdict: Verdict.breaks,
        result: 'Both are right now. The next one can forget too.',
        because:
            'The table still hands every row to anyone who asks. Two of five programs have already missed the condition.',
        onlyIf: 'the author of a new query leaves the condition out',
      ),
      Choice(
        'view-of-current-members',
        'Close the table to all but those two, and give the rest a view of current members.',
        verdict: Verdict.fits,
        result: 'A new program sees 910 people from its first query.',
        because:
            'A view is a saved query that can be read like a table. The condition is written once, inside it. The results page and the fee tool keep access to the full table.',
      ),
      Choice(
        'second-table-for-leavers',
        'Move people who leave into a table of former members.',
        verdict: Verdict.costs,
        result: 'Counts are right. Race results get harder.',
        because:
            'A result now points to a person who may be in either table. Every leaving and every return moves a row and whatever belongs to it.',
      ),
      Choice(
        'rule-in-the-guide',
        'Write the condition in the team\'s guide, and check for it in reviews.',
        verdict: Verdict.breaks,
        result: 'The next report can still count people who left.',
        onlyIf: 'a reviewer overlooks the missing line',
        because:
            'It costs nothing today. But a person has to notice a line that is absent, in every query from now on.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'tool-customer-wants-out',
      story:
          'Mr Haddad asks a tool rental shop to erase his personal data, as the law allows. An employee presses Delete. A month later, an export for a marketing firm contains his name and phone number.',
      facts: [
        'Delete sets a mark on the customer\'s row.',
        'Rentals point to that row. The shop counts them to decide which tools to buy.',
        'The shop has no legal reason to keep his data.',
      ],
      question: 'What should happen to his row?',
      choices: [
        Choice(
          'skip-in-exports',
          'Leave the mark on it, and make every export skip marked rows.',
          verdict: Verdict.breaks,
          result: 'He is hidden, and his data is still there.',
          because:
              'He asked for his data to be erased. His name and number are still in the table, for the next query that forgets the mark.',
        ),
        Choice(
          'remove-with-rentals',
          'Remove it, together with every rental that points to it.',
          verdict: Verdict.costs,
          result: 'He is gone. So are his rentals.',
          because:
              'Both tables are clean. But the drills he rented now look less popular than they were, and the shop buys tools from those counts.',
        ),
        Choice(
          'blank-personal-fields',
          'Empty his name, phone, email and address, and keep the numbered row.',
          verdict: Verdict.fits,
          result: 'Rentals still count. The row no longer names him.',
          because:
              'Row 2207 stays, so the rentals have something to point to. His name can also sit in notes and old exports, so those need clearing too.',
        ),
      ],
    ),
    Scene(
      id: 'orchestra-scans-deleted',
      story:
          'An orchestra\'s librarian deletes a folder with scans of 90 parts. Four days later she finds it was the wrong one. Two people spend a day getting it out of a backup.',
      facts: [
        'Wrong deletes are noticed within two weeks.',
        'Staff delete old folders every week, because the disk is nearly full.',
        'Without those deletes, it would be full in two months.',
      ],
      question: 'What should the Delete button do?',
      choices: [
        Choice(
          'type-the-name',
          'Delete only after staff have typed the full name of the folder.',
          verdict: Verdict.breaks,
          result: 'She types the name, and it is gone.',
          because:
              'She thought it was the right folder. Typing its name does not tell her otherwise, and she finds out four days later.',
          onlyIf: 'she is sure about the wrong folder',
        ),
        Choice(
          'hide-for-good',
          'Hide the folder from everyone, and keep it on the disk.',
          verdict: Verdict.breaks,
          result: 'Mistakes are easy to undo. The disk fills up.',
          because:
              'Hidden scans take as much space as visible ones. In two months nobody can save a new part.',
        ),
        Choice(
          'hide-thirty-days',
          'Hide the folder, and remove it from the disk after 30 days.',
          verdict: Verdict.fits,
          result: 'One click brings it back on day four.',
          because:
              'Wrong deletes come to light within two weeks, so 30 days is enough. After that, a nightly job frees the space.',
        ),
        Choice(
          'trash-staff-empty',
          'Move the folder to a Trash folder that staff can empty.',
          verdict: Verdict.breaks,
          result: 'On day four, the Trash is empty.',
          onlyIf: 'someone empties it to free space before then',
          because:
              'Staff delete folders because the disk is nearly full. The same need makes them empty the Trash, and nothing keeps a folder in it for two weeks.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL: partial indexes',
      'https://www.postgresql.org/docs/current/indexes-partial.html',
    ),
    Source(
      'MySQL: unique indexes and null values',
      'https://dev.mysql.com/doc/refman/8.4/en/create-index.html',
    ),
    Source(
      'GDPR: right to erasure, article 17',
      'https://eur-lex.europa.eu/eli/reg/2016/679/oj/eng',
    ),
  ],
);
