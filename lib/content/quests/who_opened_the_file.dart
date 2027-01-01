import '../concepts/access.dart';
import '../concepts/observability.dart';
import '../concepts/storage.dart';
import '../picture.dart';
import '../quest.dart';

const whoOpenedTheFile = Quest(
  title: 'Nobody changed the file',
  domain: Domain.security,
  level: 2,
  concept: auditTrail,
  related: [leastPrivilege, appendOnlyLog, structuredLogging],
  scene: Scene(
    id: 'who-opened-the-file',
    story:
        'A child\'s adoption file holds the birth mother\'s new address, which must stay secret. This week a stranger wrote to her there. The address came from the agency, where 40 caseworkers can open the file. Nobody can say who opened it.',
    facts: [
      'Nobody has changed the file since March.',
      'Any caseworker may get an urgent call about any child, and needs the file at once.',
      'The office shares one internet address, and the app uses one database login.',
    ],
    question: 'What do you add, so that next time you can see who looked?',
    choices: [
      Choice(
        'database-query-log',
        'The database\'s own log of every query, kept for a year.',
        verdict: Verdict.breaks,
        result: 'Every query carries the app\'s name.',
        because:
            'All 40 people reach the database through the app\'s one login. You see that file 212 was read, and that the app read it.',
      ),
      Choice(
        'keep-web-server-list',
        'The web server\'s access log for a year: page, time and internet address.',
        verdict: Verdict.breaks,
        result: 'You know when. You still do not know who.',
        because:
            'The log shows file 212 opened at 14:06 from the office. All 40 people have that same internet address.',
        picture: Holders('What the access log can tell you', [
          Holder('Page', ['File 212']),
          Holder('Time', ['Tuesday, 14:06']),
          Holder('Opened by', [
            'The office\'s internet address',
            'Any of 40 people',
          ], tone: Tone.bad),
        ]),
      ),
      Choice(
        'row-per-opening',
        'A row for each opening of a file: person, file and time.',
        verdict: Verdict.fits,
        result: 'You can name everyone who opened it.',
        because:
            'The app knows who is logged in and which file they asked for. It saves the row before it shows the page.',
        picture: Messages(
          'Kofi opens file 212',
          actors: ['Kofi', 'App', 'Trail'],
          signals: [
            Signal(0, 1, 'Open file 212'),
            Signal(1, 2, 'Kofi, file 212, 14:06', tone: Tone.good),
            Signal(2, 1, 'Saved'),
            Signal(1, 0, 'File 212'),
          ],
        ),
      ),
      Choice(
        'own-caseworker-only',
        'A lock on each file, so only the child\'s own caseworker can open it.',
        verdict: Verdict.breaks,
        result: 'One name, and an urgent file stays shut.',
        onlyIf: 'the child\'s caseworker is away when someone calls',
        because:
            'If the address gets out again, you know whom to ask. But when a school calls about a child whose caseworker is on holiday, nobody can open the file.',
      ),
    ],
  ),
  takeaway:
      'Record who looked as well as who changed. A history of changes says nothing about a secret that was only read.',
  limit:
      'It names people after the harm is done, and it names everyone who looked. If five people opened the file, you still have to ask all five.',
  alternative:
      'When only two people ever need a record, let only those two open it. Then there are two people to ask instead of forty.',
  why: [
    Explanation(
      'What goes into a row?',
      'The person, the file and the time. Leave out what the file said. Otherwise the trail holds every secret address too.',
    ),
    Explanation(
      'What if the row cannot be saved?',
      'Decide that before it happens. A bank can refuse to show an account until saving works again. This agency cannot, because an urgent call does not wait. Open the file, keep the row on the app\'s server and save it later.',
    ),
    Explanation(
      'Who may read the trail?',
      'Few people, and their reading is recorded too. The trail shows which caseworker is looking at which family, and that is private as well.',
    ),
  ],
  twist: Scene(
    id: 'missing-hour-in-the-trail',
    story:
        'The trail runs in the agency\'s own database. In June another address gets out. The trail has rows for every working hour that month, except 14:00 to 15:00 on the 9th. That hour is empty.',
    facts: [
      'Three administrators run the database and can change anything in it.',
      'When it breaks at night, one of them repairs it alone.',
    ],
    question: 'What would keep the next trail complete?',
    choices: [
      Choice(
        'app-may-only-add',
        'Let the app\'s login add rows, but never change or delete them.',
        verdict: Verdict.breaks,
        result: 'An administrator can still delete an hour.',
        because:
            'It does stop a break-in through the app from hiding its tracks. An administrator uses another login, and the limit is not on that one.',
      ),
      Choice(
        'checksum-of-row-before',
        'Give each row a checksum that also covers the row before it.',
        verdict: Verdict.breaks,
        result: 'The hour is gone, and every checksum matches.',
        because:
            'A row deleted from the middle breaks the chain, so a careless delete shows. But the whole chain is in one database, and whoever runs it can work out new checksums.',
        onlyIf: 'the person recalculates every later row',
      ),
      Choice(
        'copy-that-cannot-be-deleted',
        'Copy each row within seconds to storage that refuses deletion for seven years.',
        verdict: Verdict.fits,
        result: 'The copy still shows 14:00 to 15:00.',
        because:
            'The deleted rows are still in the copy. Compare the two each night, and the difference shows which hour somebody wanted to hide.',
        picture: Holders('After someone deletes an hour in the database', [
          Holder('Agency database', [
            '13:58 Kofi, file 90',
            '15:03 Marit, file 41',
          ], tone: Tone.bad),
          Holder('Locked storage', [
            '13:58 Kofi, file 90',
            '14:20 Anselm, file 212',
            '15:03 Marit, file 41',
          ], tone: Tone.good),
        ]),
      ),
      Choice(
        'two-administrators',
        'Require two administrators together for every login to the database.',
        verdict: Verdict.costs,
        result: 'Nobody deletes alone. Nobody repairs alone either.',
        because:
            'Two people would have to agree to hide something. But each breakdown at 3 a.m. now waits until a second one is awake.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'trainee-and-the-divorce-papers',
      story:
          'A law firm records each file its 300 staff open. A famous client\'s divorce papers reach a newspaper. The record shows it in a minute: a trainee from another team had opened 40 of that client\'s files over two months.',
      facts: [
        'Staff open about 90,000 files a week. The firm has a list of who works on each case.',
        'Some teams must read 500 files a day.',
        'People often help on a case for an hour before anyone adds them to the list.',
      ],
      question: 'How do you find this in the first week next time?',
      choices: [
        Choice(
          'stop-above-hundred',
          'Block anyone who opens more than 100 files in one day.',
          verdict: Verdict.breaks,
          result: 'The trainee passes. The reading teams are blocked.',
          because:
              'Forty files in two months is less than one a day. The limit stops the people whose job is to read 500.',
        ),
        Choice(
          'list-outsiders-each-morning',
          'Each morning, list files opened by people outside the case.',
          verdict: Verdict.fits,
          result: 'The trainee is listed the morning after file one.',
          because:
              'It leaves out nearly all of the 90,000. A few helpers show up too, and one question to the lawyer in charge clears them.',
        ),
        Choice(
          'mail-lead-lawyer',
          'Email the lawyer in charge each time one of their files is opened.',
          verdict: Verdict.breaks,
          result: '500 emails a day. The trainee\'s is one of them.',
          because:
              'On a big case a reading team sets off the same email all day. By Wednesday they go to a folder.',
          onlyIf: 'a reading team works on the same case',
        ),
        Choice(
          'case-members-only',
          'Refuse to open a file for anyone who is not on the case\'s list.',
          verdict: Verdict.costs,
          result: 'The trainee is refused. So is every helper.',
          because:
              'It stops the snooping. Each hour of quick help now begins with finding someone who can change the list.',
        ),
      ],
    ),
    Scene(
      id: 'hurdlers-heart-note',
      story:
          'A paper prints that hurdler Elin Nyström has a heart condition. It is in her medical file at the national team\'s clinic. The clinic records every opening of a file, and hers was not opened this year.',
      facts: [
        'Searching a name lists matching athletes, with the first line of each medical note.',
        'Doctors need that line to pick the right athlete.',
        'Before events, doctors export whole squads to a spreadsheet.',
      ],
      question: 'What change will tell you who saw a note next time?',
      choices: [
        Choice(
          'record-search-words',
          'Record every search too: the doctor, the time and the words typed.',
          verdict: Verdict.breaks,
          result: 'A list of typed letters, and nothing on exports.',
          because:
              'You would have to work out whose notes each search showed that day. The spreadsheets are still missing.',
        ),
        Choice(
          'drop-line-from-search',
          'Take the medical line out of the search list, so doctors open the file.',
          verdict: Verdict.breaks,
          result: 'Searches are clean. Exports still name nobody.',
          because:
              'Doctors now open several files to find the right person. A squad export carries her note without opening her file.',
          onlyIf: 'the note leaves in a spreadsheet',
        ),
        Choice(
          'row-per-athlete-shown',
          'Record each athlete whose note was shown or exported, and to whom.',
          verdict: Verdict.fits,
          result: 'Her name appears beside each doctor who saw it.',
          because:
              'The clinic recorded the file screen only. Search results and squad exports showed her note too, and left no record.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'OWASP: logging, including how to protect the logs',
      'https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html',
    ),
    Source(
      'Amazon S3: locking objects against deletion',
      'https://docs.aws.amazon.com/AmazonS3/latest/userguide/object-lock.html',
    ),
  ],
);
