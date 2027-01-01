import '../concepts/databases.dart';
import '../concepts/observability.dart';
import '../concepts/storage.dart';
import '../picture.dart';
import '../quest.dart';

const whoChangedTheDose = Quest(
  title: 'How much coffee in March?',
  domain: Domain.queues,
  level: 2,
  concept: appendOnlyLog,
  related: [structuredLogging, acidTransactions],
  scene: Scene(
    id: 'who-changed-the-dose',
    story:
        'Customers say the coffee pods packed in early March taste weak. Today\'s recipe says 5.8 grams a pod. Nobody at the roaster can say what it was in March, or who has changed it since.',
    facts: [
      'Six people edit recipes, sometimes twice in one day.',
      'Complaints arrive up to three months after packing.',
      'The servers\' text logs are deleted after 30 days.',
      'The filling machine reads the recipe before every batch.',
    ],
    question: 'What should the recipe program save from now on?',
    choices: [
      Choice(
        'previous-dose-beside',
        'Beside each dose, the previous dose, who changed it and when.',
        verdict: Verdict.breaks,
        result: 'It goes back one step. March is gone.',
        because:
            'Each edit pushes out the one before. With six people editing, a dose from three months ago has been replaced.',
        onlyIf: 'the recipe was edited twice after that day',
        picture: Holders(
          'The one row, rewritten each time. Only the last stays',
          [
            Holder('On 3 March', ['5.1 grams, was 5.8, Goran']),
            Holder('On 9 March', ['5.5 grams, was 5.1, Aiko']),
            Holder('On 20 May', ['5.8 grams, was 5.5, Salma'], tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'nightly-recipe-copy',
        'Each night, a dated copy of every recipe, kept for a year.',
        verdict: Verdict.breaks,
        result: 'It shows the dose at midnight, and no name.',
        because:
            'A dose changed at 9 am and put back at 4 pm leaves no mark, though a day of pods was filled with it. No copy says who made a change.',
      ),
      Choice(
        'text-log-line',
        'For each edit, a line in the server\'s text log with name and doses.',
        verdict: Verdict.breaks,
        result: 'The line is gone before the complaint arrives.',
        because:
            'The line says all the right things, in a file that lasts 30 days. Complaints can take three months.',
        onlyIf: 'the complaint comes after more than 30 days',
      ),
      Choice(
        'row-per-edit',
        'For each edit, a new database row with name, time and both doses.',
        verdict: Verdict.fits,
        result: 'The next complaint finds its dose and a name.',
        because:
            'The recipe keeps its current dose for the machine. Each edit also adds a row, saved in the same transaction, and nobody changes old rows.',
        picture: Holders('What June\'s complaint finds', [
          Holder('Recipe', ['Now: 5.8 grams']),
          Holder('Edits', [
            '3 March: 5.8 to 5.1, Goran',
            '9 March: 5.1 to 5.5, Aiko',
            '20 May: 5.5 to 5.8, Salma',
          ], tone: Tone.good),
        ]),
      ),
    ],
  ),
  takeaway:
      'Add a row for every change and leave old rows alone. The newest value cannot say how it got there.',
  limit:
      'It shows only the edits that go through the recipe program. A change made any other way leaves no row.',
  alternative:
      'If the only question is ever "who touched this last?", two extra columns answer it with nothing new to store or clean up.',
  why: [
    Explanation(
      'How do I find the dose at 10 am on 7 March?',
      'Take the last edit of that recipe before that moment. With an index on recipe and time, the database goes straight to it.',
    ),
    Explanation(
      'Could the rows replace the recipe itself?',
      'Yes. Work the current value out from the rows and you have event sourcing. It changes how you store and read that data, and Microsoft\'s guide says ordinary storage is enough for most software. A history beside the recipe answers this complaint.',
    ),
    Explanation(
      'What if a row is wrong?',
      'Add another one that corrects it. If people could edit the history, you would need a second history to know who did.',
    ),
    Explanation(
      'How big does it get?',
      'Small. Ten edits a day is 3,650 rows a year.',
    ),
  ],
  twist: Scene(
    id: 'dose-typed-into-database',
    story:
        'Weeks later the recipe says 6.1 grams, but the newest row in the history says 5.8. Someone at a supplier had typed the new dose straight into the database. The recipe program and all three suppliers share one database login.',
    facts: [
      'The suppliers have to be able to change doses themselves.',
      'After a bad batch, the manager needs to know which supplier to call.',
    ],
    question: 'How do you get their changes into the history too?',
    choices: [
      Choice(
        'ask-for-a-row',
        'Ask the suppliers to add a history row whenever they change a dose.',
        verdict: Verdict.breaks,
        result: 'The history has a hole again.',
        because:
            'Nothing stops a change without a row, so you find the hole the way you found this one.',
        onlyIf: 'someone forgets',
      ),
      Choice(
        'database-writes-row',
        'Have the database add a row by itself whenever a dose changes.',
        verdict: Verdict.breaks,
        result: 'Every change is there. Nobody to call.',
        because:
            'A database trigger sees each change, whoever makes it. But the login it records is the same for all of them.',
      ),
      Choice(
        'typed-name-required',
        'Have the database refuse a dose change that comes without a name.',
        verdict: Verdict.costs,
        result: 'Every change has a name that someone typed.',
        because:
            'Nobody can leave it out. But the database takes any name, so "admin" passes, and you find out on the day you need to call.',
      ),
      Choice(
        'login-per-supplier',
        'Give each supplier a login, and have the database add a row with it.',
        verdict: Verdict.fits,
        result: 'The row says 6.1 grams, supplier B.',
        because:
            "The database writes the row and takes the name from the login, so a supplier cannot leave it out or change it. The recipe program gets its own login and still writes the person's name.",
        picture: Messages(
          'If supplier B changes the dose',
          actors: ['Supplier B', 'Database'],
          signals: [
            Signal(0, 1, 'Log in as supplier B'),
            Signal(0, 1, 'Set the dose to 6.1'),
            Signal.note(1, 'Dose is 6.1'),
            Signal.note(1, 'Row: 5.8 to 6.1, supplier B', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'wind-forecast-replaced',
      story:
          'At 9 am Oyelaran sold power for the evening. The forecast said strong wind, so he expected low prices. By noon it said calm, and prices jumped. His manager opens the forecast and asks why he sold.',
      facts: [
        'A new forecast replaces the old one every 15 minutes.',
        'He makes about 60 sales a day.',
      ],
      question: 'How can they see what he saw at nine?',
      choices: [
        Choice(
          'first-and-newest',
          'Keep the day\'s first forecast beside the newest one.',
          verdict: Verdict.breaks,
          result: 'Neither shows what he saw at nine.',
          because:
              'Up to 36 forecasts came between midnight and nine. The one he used has been replaced.',
          onlyIf: 'the forecast changed before nine',
        ),
        Choice(
          'note-with-each-sale',
          'Have him type the forecast he used into every sale.',
          verdict: Verdict.costs,
          result: 'It works for each sale he fills in.',
          because:
              'That is 60 notes a day, typed in a hurry. A mistyped one cannot be checked against anything.',
        ),
        Choice(
          'row-per-hour-ahead',
          'Keep a row for each hour ahead, and update it as forecasts arrive.',
          verdict: Verdict.breaks,
          result: 'The evening\'s row says calm, like the screen.',
          because:
              'There is a row for every hour, so it looks complete. Each new forecast still writes over the one before it.',
        ),
        Choice(
          'row-per-forecast',
          'Add every forecast as a new row, with the time it arrived.',
          verdict: Verdict.fits,
          result: 'The last row before nine says strong wind.',
          because:
              'A new forecast no longer replaces anything. That is 96 rows a day for each place.',
        ),
      ],
    ),
    Scene(
      id: 'walker-asks-to-be-removed',
      story:
          'A mountain rescue team keeps a log in which nobody may change a line. A rescued walker asks the team to remove her name and phone number. Both are in 14 lines. The team\'s lawyer says she has the right.',
      facts: [
        'The team must keep what happened, and when, for ten years.',
        'Other walkers will ask too.',
      ],
      question: 'How should rescues be logged from now on?',
      choices: [
        Choice(
          'line-says-removed',
          'The same way. Add a line saying that her details are removed.',
          verdict: Verdict.breaks,
          result: 'Her phone number is still in 14 lines.',
          because:
              'A correcting line works when the old one may stay. Here the old lines are the problem.',
        ),
        Choice(
          'leader-blacks-out',
          'The same way, but the leader may black out names and phone numbers.',
          verdict: Verdict.costs,
          result: 'Both are gone. The log is easier to doubt.',
          because:
              'It was trusted because nobody could change a line. Now one person can, for every walker who asks.',
        ),
        Choice(
          'number-for-each-person',
          'Write an ID for each person, and keep their details in a separate table.',
          verdict: Verdict.fits,
          result: 'Next time, delete one row. The log stays whole.',
          because:
              'The log says "person 88 reached at 14:10". Without the row, the log alone does not say who 88 is. The 14 old lines still have to be rewritten once.',
        ),
        Choice(
          'delete-her-lines',
          'The same way, and delete the lines of anyone who asks.',
          verdict: Verdict.breaks,
          result: 'The record of her rescue is gone.',
          because:
              'The team can no longer show when she was found or what was done, and it must for ten years.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Microsoft: event sourcing pattern',
      'https://learn.microsoft.com/en-us/azure/architecture/patterns/event-sourcing',
    ),
    Source(
      'Martin Fowler: Event Sourcing',
      'https://martinfowler.com/eaaDev/EventSourcing.html',
    ),
    Source(
      'PostgreSQL: triggers',
      'https://www.postgresql.org/docs/current/trigger-definition.html',
    ),
  ],
);
