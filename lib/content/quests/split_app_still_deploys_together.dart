import '../concepts/architecture.dart';
import '../concepts/databases.dart';
import '../picture.dart';
import '../quest.dart';

const splitAppStillDeploysTogether = Quest(
  title: 'Five services, one Thursday night',
  domain: Domain.releases,
  level: 3,
  concept: microservices,
  related: [acidTransactions, onlineSchemaChange, eventDrivenArchitecture],
  scene: Scene(
    id: 'split-app-still-deploys-together',
    story:
        'An equipment leasing firm split its application into five services so that teams could release alone. A year later all five still go out together, every Thursday night. The one time repairs went first, it renamed a column, and no invoice could be sent.',
    facts: [
      'All five services read and write the same tables.',
      'In most weeks a team renames or reshapes a column that another service uses.',
      'Repairs wants to release daily. A release with invoice code waits a week for an auditor.',
      'There are three teams.',
    ],
    question: 'What lets a team release alone?',
    choices: [
      Choice(
        'pipeline-per-service',
        'A release pipeline for each service, so that nobody waits for Thursday.',
        verdict: Verdict.breaks,
        result: 'The next rename stops the invoices on a Tuesday.',
        because:
            'Repairs can now ship whenever it likes. Invoices still reads the column by its old name, and most weeks bring a change like that.',
        picture: Messages(
          'Repairs ships alone on Tuesday',
          actors: ['Repairs', 'Tables', 'Invoices'],
          signals: [
            Signal(0, 1, 'Rename cost to price'),
            Signal(2, 1, 'Read cost of repair 14'),
            Signal(1, 2, 'No such column', tone: Tone.bad),
            Signal.note(2, 'Cannot send the invoice', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'add-before-remove',
        'A rule: add only optional columns, and remove one only when no service uses it.',
        verdict: Verdict.costs,
        result: 'Teams release alone. Each rename takes weeks.',
        because:
            'Old and new code can share the tables. For each rename someone has to search five services for every use, and one of those waits for the auditor. A new rename comes most weeks.',
      ),
      Choice(
        'owner-for-each-table',
        'One service that owns each table. The others ask it, and never touch the table.',
        verdict: Verdict.fits,
        result: 'Repairs renames its column and ships that day.',
        because:
            'Only repairs uses that table now. Invoices calls repairs and asks what repair 14 cost, and that call has not changed.',
        picture: Messages(
          'The same rename, with one owner',
          actors: ['Invoices', 'Repairs', 'Its tables'],
          signals: [
            Signal(1, 2, 'Rename cost to price'),
            Signal(0, 1, 'What did repair 14 cost?'),
            Signal(1, 2, 'Read price'),
            Signal(1, 0, '€320', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'one-application-again',
        'One application again, with all three teams working in it.',
        verdict: Verdict.breaks,
        result: 'Every team waits for the auditor.',
        because:
            'There is less to run, and a rename changes every use in one go. But every release now contains the invoice code, so repairs waits a week each time.',
      ),
    ],
  ),
  takeaway:
      'Services that share tables have to move together. A service can release alone once nobody else touches its data.',
  limit:
      'A list that used to join three tables now makes calls to three services. Each call is slower than reading a table, and each can fail.',
  alternative:
      'If columns hardly ever change, keep the shared tables. Adding a new column first and removing the old one last is far less work than moving every table.',
  why: [
    Explanation(
      'Why did splitting the code not help?',
      'Each service depends on the names and meaning of columns in tables that anyone may change. The shared tables are an agreement between all five, and nobody ever wrote it down.',
    ),
    Explanation(
      'Does every service need its own database server?',
      "No. One server can hold a separate schema for each service. Give each service a login that reaches only its own schema, or someone in a hurry will read a neighbour's table again.",
    ),
    Explanation(
      'How do you get there from shared tables?',
      'One table at a time. Pick the owner, add a call for what others read, move the readers over, then take away their access. The last step finds the reader everyone forgot.',
    ),
    Explanation(
      'Was it wrong to start with one application?',
      'Probably not. Martin Fowler wrote that almost all the successful microservice stories he had heard began with one application that grew too big and was split. By then a team knows where the parts meet.',
    ),
  ],
  twist: Scene(
    id: 'one-digger-two-builders',
    story:
        'Each service now owns its tables. Bookings asks the calendar service if the days are free, saves the rental, then asks it to mark them as taken. On Monday that last call timed out. The same digger was rented to two builders.',
    facts: [
      '8 of the last 10 changes to bookings needed a change to the calendar too.',
      'One team owns both services.',
      'No other service writes to the calendar.',
    ],
    question: 'What do you change?',
    choices: [
      Choice(
        'repeat-calendar-call',
        'Save the missed call with the rental, and repeat it until the calendar answers.',
        verdict: Verdict.breaks,
        result: 'Rented again at 9:03, before the repeat at 9:05.',
        because:
            'The calendar does catch up in the end. Until then it shows the digger as free.',
        onlyIf: 'someone books the digger before the repeat gets through',
      ),
      Choice(
        'days-before-rental',
        'Have the calendar mark the days first, and save the rental only after that.',
        verdict: Verdict.costs,
        result: 'Never two builders. Some days taken by nobody.',
        because:
            'If saving the rental fails, the days stay blocked until a clean-up job finds them. The two services also still change together, 8 times in 10.',
      ),
      Choice(
        'join-the-two',
        'Make bookings and the calendar one service, and save both in one transaction.',
        verdict: Verdict.fits,
        result: 'One rental, with its days, or neither.',
        because:
            'The rental and its days are saved together, and if a day is already taken, neither is. One team works on them, and nearly every change touches both, so nothing is lost by joining them.',
        picture: Holders('Who holds what now', [
          Holder('Bookings service', [
            'Rentals',
            'Days taken',
            'Saved in one transaction',
          ], tone: Tone.good),
          Holder('Repairs service', ['Machines and their faults']),
          Holder('Invoices service', ['Invoices, checked by an auditor']),
        ]),
      ),
      Choice(
        'longer-calendar-wait',
        'Give the calendar longer to answer, and try three times before giving up.',
        verdict: Verdict.breaks,
        result: 'It happens less often, and it happens again.',
        because:
            'Three tries get past a short fault. After a longer one the rental is saved and the days look free, as on Monday.',
        onlyIf: 'the calendar stays down through all three tries',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'forty-minutes-to-release',
      story:
          'Five people build the booking application for a chain of dentists. A release takes 40 minutes, so they save up changes and release once a week. When something breaks, nobody knows which change did it. The new lead wants to split the application into ten services.',
      facts: [
        '35 of the 40 minutes are tests, run one after another.',
        'No test depends on another.',
        'Everyone works on every part.',
        'Someone has to watch each release from start to end.',
      ],
      question: 'What gets them to a release a day?',
      choices: [
        Choice(
          'ten-small-services',
          'The split, with separate tests for each of the ten.',
          verdict: Verdict.costs,
          result: 'Short releases, and two services for each person.',
          because:
              'Each service has fewer tests to run. Five people who work on everything now plan changes across services, and handle calls that can fail.',
        ),
        Choice(
          'tests-on-seven-machines',
          'The same application, with its tests spread over seven machines.',
          verdict: Verdict.fits,
          result: 'A release takes about 10 minutes.',
          because:
              '35 minutes of tests over seven machines is 5, plus the other 5. The tests were slow, and the application did not have to change for that.',
        ),
        Choice(
          'tests-only-on-fridays',
          'Daily releases without tests, and the full tests every Friday.',
          verdict: Verdict.breaks,
          result: 'A fault from Monday is found on Friday.',
          because:
              'Releases take 5 minutes. Four days of changes are live by the time a test looks at them, and again nobody knows which one did it.',
          onlyIf: 'one of the changes has a fault the tests would catch',
        ),
      ],
    ),
    Scene(
      id: 'statue-finder-takes-tickets-down',
      story:
          'A museum app names a statue from a photo. That part crashes twice a day. It runs in the same application as ticket sales and six other parts, so each crash also closes the ticket desk for ten minutes.',
      facts: [
        'The statue part takes in a photo and gives back a name. It reads no other data.',
        'It uses 12 GB of memory. The other seven parts use 1 GB together.',
        'The team is six people. The other parts have not crashed this year.',
      ],
      question: 'What should run on its own?',
      choices: [
        Choice(
          'every-part-alone',
          'All eight parts, so that no crash can reach another part.',
          verdict: Verdict.costs,
          result: 'Tickets are safe. Six people run eight services.',
          because:
              'The crashes stay in one service. But you also cut apart seven parts that share data and never gave trouble. Each cut turns a function call into a network call.',
        ),
        Choice(
          'ticket-sales-alone',
          'Ticket sales, because that is the part that must stay up.',
          verdict: Verdict.costs,
          result: 'Tickets stay up. Six other parts still go down.',
          because:
              'The money is safe. The opening hours, the map and the rest still share a program with the statue part, and go down with it.',
        ),
        Choice(
          'statue-part-alone',
          'The part that names statues, and nothing else.',
          verdict: Verdict.fits,
          result: 'It crashes alone. Everything else stays up.',
          because:
              'A photo in and a name out is a very small thing to agree on. The 12 GB machine can also be bought for that part only.',
        ),
        Choice(
          'nothing-more-memory',
          'Nothing. Move the whole application to a machine with 64 GB.',
          verdict: Verdict.breaks,
          result: 'The ticket desk still closes twice a day.',
          because:
              'A bigger machine helps only when memory was the problem. A fault in the statue code still ends the one program that everything runs in.',
          onlyIf: 'the crashes have another cause than memory',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'microservices.io: a database per service',
      'https://microservices.io/patterns/data/database-per-service.html',
    ),
    Source(
      'Martin Fowler: Monolith First',
      'https://martinfowler.com/bliki/MonolithFirst.html',
    ),
  ],
);
