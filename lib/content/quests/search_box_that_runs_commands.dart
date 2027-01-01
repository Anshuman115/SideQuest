import '../concepts/security.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Visitor', 'Server', 'Database'];

const searchBoxThatRunsCommands = Quest(
  title: "L'Orfeo breaks the search",
  domain: Domain.security,
  level: 1,
  concept: parameterizedQueries,
  related: [outputEncoding],
  scene: Scene(
    id: 'search-box-that-runs-commands',
    story:
        "A sheet music shop has a search box. Typing Orfeo finds the opera. Typing L'Orfeo shows a database error. Last night a visitor typed something odder, and the page listed 300 scores that are not on sale yet.",
    facts: [
      'The server pastes the search text between two quote marks inside its PostgreSQL query.',
      'A second filter, number of voices, is pasted in without quote marks.',
      "Real titles include \"L'Orfeo\" and \"Drop, Drop, Slow Tears\".",
    ],
    question: 'How should the server search for what people type?',
    choices: [
      Choice(
        'refuse-command-words',
        'Refuse searches that contain database words such as SELECT, UNION or DROP.',
        verdict: Verdict.breaks,
        result: '"Drop, Drop, Slow Tears" is refused. L\'Orfeo still errors.',
        because:
            'Database words are ordinary words too, so honest titles get blocked. L\'Orfeo holds none of them and still breaks the query, because the text is still pasted in.',
      ),
      Choice(
        'friendly-error-page',
        'Catch database errors and show a friendly page instead.',
        verdict: Verdict.breaks,
        result: 'The 300 hidden scores can still be listed.',
        because:
            'Last night\'s search caused no error. The database understood it and did what it said. Only the honest customer looking for L\'Orfeo meets the friendly page.',
        picture: Messages(
          'Last night, with the friendly page in place',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Odd search text'),
            Signal(1, 2, 'Query with the text in it'),
            Signal.note(2, 'Reads text as a command', tone: Tone.bad),
            Signal(2, 1, '300 hidden scores'),
            Signal(1, 0, '300 hidden scores', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'double-the-quotes',
        'Write each quote mark twice, which the database reads as one plain quote.',
        verdict: Verdict.breaks,
        result: "L'Orfeo works. The voices filter is still open.",
        because:
            'The voices filter has no quote marks around it, so text can become part of the command without using any. Each new filter needs its own rule, and somebody has to remember it.',
      ),
      Choice(
        'send-values-apart',
        'Send the query with gaps, and every typed value beside it.',
        verdict: Verdict.fits,
        result: "L'Orfeo is found. Odd text finds nothing.",
        because:
            'A typed value can only be compared, and never read as part of the command. An apostrophe is then one more letter. The voices filter gets a gap too.',
        picture: Messages(
          "Someone searches for L'Orfeo",
          actors: _actors,
          signals: [
            Signal(0, 1, "L'Orfeo"),
            Signal(1, 2, 'Find titles that have ?'),
            Signal(1, 2, "For ? use L'Orfeo", tone: Tone.good),
            Signal.note(2, 'Compares it as text', tone: Tone.good),
            Signal(2, 1, '2 scores'),
            Signal(1, 0, '2 scores'),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Send the command and the values separately, so nothing a person types can become part of the command.',
  limit:
      'It does not decide who may see a row. A perfectly safe query for order 71 still returns it to the wrong customer.',
  alternative:
      "If your database library has no way to send values apart, use the quoting function that comes with it. Never write your own, and test with names like O'Brien.",
  why: [
    Explanation(
      "Why did L'Orfeo cause an error?",
      'The query had the title between quote marks. The apostrophe closed them early, so the database read Orfeo as part of the command and did not understand it. Last night\'s visitor typed something it did understand.',
    ),
    Explanation(
      'Are the words really sent separately?',
      'With some libraries. Psycopg 3, a PostgreSQL library for Python, sends the query and the values to the server separately. Others join them on your side and do the quoting for you, so read what yours does.',
    ),
    Explanation(
      'Does an ORM take care of this?',
      'For ordinary lookups, usually yes. Most also let you write a query as text. If you paste typed words into that text, you are back where the shop started.',
    ),
    Explanation(
      'Should you still check what people type?',
      'Yes, so the values make sense. A number of voices should be a number. OWASP says such checks do not replace separate values, because text can pass a check and still be unsafe to paste in.',
    ),
  ],
  twist: Scene(
    id: 'sort-scores-by-column',
    story:
        'Shoppers want to sort by title, price or composer. The page sends the column name, and you put it in a gap like everything else. There is no error, but the list comes back unsorted.',
    facts: [
      'A gap can hold a value to compare. It cannot name a column.',
      'The scores table also has a column with what you paid for each score.',
      'A search for "Ave Maria" matches 4,000 scores, and a page shows 20.',
    ],
    question: 'How do you let shoppers choose the order?',
    choices: [
      Choice(
        'paste-column-name',
        'Paste the column name into the query, since the page offers only three.',
        verdict: Verdict.breaks,
        result: 'A shopper can run commands again.',
        because:
            'The page offers three names, but the request can carry any text. Anyone can edit it before it leaves their browser.',
        onlyIf: 'someone edits the request',
      ),
      Choice(
        'quote-column-name',
        'Pass the name through the database\'s own quoting for column names.',
        verdict: Verdict.breaks,
        result: 'Shoppers can rank scores by what you paid.',
        because:
            'The quoting stops new commands, but any real column is accepted. The purchase cost is a real column.',
        onlyIf: 'someone asks for a column the page does not offer',
      ),
      Choice(
        'match-three-names',
        'Match it to one of three names written in your code, or refuse.',
        verdict: Verdict.fits,
        result: 'Three ways to sort, and no others.',
        because:
            'The request only picks from your list. The text that goes into the query is always text you wrote yourself.',
      ),
      Choice(
        'sort-in-server',
        'Fetch all matches with the safe query, and sort them in your server.',
        verdict: Verdict.costs,
        result: 'Safe, but 4,000 rows are fetched to show 20.',
        because:
            'Nothing typed reaches the query. Every search now moves all its matches to your server, on every page turn.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'stencil-file-name',
      story:
          'A tattoo studio\'s site turns uploaded drawings into stencils with a command line program. A drawing called "rose & dagger.png" fails. The log says "dagger.png: command not found".',
      facts: [
        'The server writes the program and file name as one line, and a shell runs that line.',
        'Customers name their files in many languages, with any characters.',
        'There is no code library that does the same job.',
      ],
      question: 'How should the server run the program?',
      choices: [
        Choice(
          'quote-file-name',
          'Put quote marks around the file name in the line.',
          verdict: Verdict.breaks,
          result: 'The rose works. Another name can still run commands.',
          because:
              'A quote mark in the name can close yours early, and a dollar sign keeps its meaning inside double quotes. Either way the shell may run part of the name.',
          onlyIf: 'a name holds characters the shell still reads',
        ),
        Choice(
          'start-program-directly',
          'Start it without a shell, handing over the file path as one item.',
          verdict: Verdict.fits,
          result: 'The stencil is made, whatever the file is called.',
          because:
              'With no shell, nobody reads the name for commands. A full path also starts with a slash, so the program cannot mistake a name like -v for an option.',
        ),
        Choice(
          'refuse-odd-names',
          'Accept only names made of a to z, digits and one dot.',
          verdict: Verdict.costs,
          result: 'Safe. Many customers must rename their files.',
          because:
              'Nothing in such a name means anything to a shell. But a customer whose drawing is called corazón.png has to rename it before every upload.',
        ),
      ],
    ),
    Scene(
      id: 'ohara-birth-record',
      story:
          "A genealogist's archive already sends every typed name to the database separately. Searching for O'Hara works on every page except birth records, which shows a database error.",
      facts: [
        'The birth page calls a procedure stored in PostgreSQL, and passes the name separately.',
        'The procedure builds a query by joining text, then runs it.',
        'Three other programs call the same procedure.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'double-before-calling',
          'In all four programs, double the apostrophe before calling the procedure.',
          verdict: Verdict.costs,
          result: "O'Hara is found. One fault now has four patches.",
          because:
              'The doubled mark survives the joining. A fifth program has to know about it too, and all of them must stop on the day someone repairs the procedure.',
        ),
        Choice(
          'gap-inside-procedure',
          'Inside the procedure, pass the name to its query as a value.',
          verdict: Verdict.fits,
          result: "O'Hara is found from all four programs.",
          because:
              'The name was safe on its way in, then got pasted into a command inside. PostgreSQL can pass values to such a query with EXECUTE and USING.',
        ),
        Choice(
          'prepare-the-call',
          'Prepare the call to the procedure once, and reuse it for every search.',
          verdict: Verdict.breaks,
          result: "The same error for O'Hara.",
          because:
              'The call was already fine. The joining happens after it, inside the procedure, where preparing the call changes nothing.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'OWASP: SQL injection prevention',
      'https://cheatsheetseries.owasp.org/cheatsheets/SQL_Injection_Prevention_Cheat_Sheet.html',
    ),
    Source(
      'Psycopg 3: passing parameters to SQL queries',
      'https://www.psycopg.org/psycopg3/docs/basic/params.html',
    ),
    Source(
      'PostgreSQL: executing dynamic commands',
      'https://www.postgresql.org/docs/current/plpgsql-statements.html#PLPGSQL-STATEMENTS-EXECUTING-DYN',
    ),
    Source(
      'OWASP: OS command injection defense',
      'https://cheatsheetseries.owasp.org/cheatsheets/OS_Command_Injection_Defense_Cheat_Sheet.html',
    ),
  ],
);
