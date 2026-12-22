import '../concepts/architecture.dart';
import '../concepts/scalability.dart';
import '../picture.dart';
import '../quest.dart';

const coldStartServerlessLatency = Quest(
  title: 'Fast all day, slow at six',
  domain: Domain.reliability,
  level: 2,
  concept: coldStartLatency,
  related: [horizontalScaling],
  scene: Scene(
    id: 'cold-start-serverless-latency',
    story:
        "A cinema's seat lookup usually answers in 80 ms. At 6 p.m. each day, when tickets open, many customers wait 3 seconds. The code is the same and so are their requests.",
    facts: [
      'It runs on AWS Lambda, where each running copy handles one request at a time.',
      'In a slow request, the 3 seconds pass before the handler starts.',
      'At 6 p.m. requests jump from 2 at once to 200, for ten minutes.',
      'A copy kept ready is billed for every hour it waits.',
    ],
    question: 'How do you stop the 6 p.m. customers waiting?',
    choices: [
      Choice(
        'ping-every-minute',
        'Call the function once a minute, so it never goes quiet.',
        verdict: Verdict.breaks,
        result: 'Nearly all of the 200 still wait.',
        because:
            'One call at a time keeps only one copy busy. At six you need 200 at once, and nearly all of them have to start from nothing.',
        picture: Bars(
          'Copies needed and copies already running at six',
          unit: 'copies',
          bars: [
            Bar.amount('Needed at once', 200),
            Bar.amount('Already running', 2, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'ready-all-day',
        'Keep 200 copies set up all day and all night.',
        verdict: Verdict.costs,
        result: 'No wait at six, and a bill for 24 hours.',
        because:
            'It works, but 200 copies sit almost unused all day for the sake of a rush that lasts ten minutes.',
        picture: Bars(
          'Hours a day that 200 copies are billed',
          unit: 'hours',
          bars: [
            Bar.amount('Always ready', 24, tone: Tone.bad),
            Bar.amount('Ready 5:45 to 6:15', 0.5),
          ],
        ),
      ),
      Choice(
        'ready-before-six',
        'Have 200 copies set up at 5:45, and drop them after the rush.',
        verdict: Verdict.fits,
        result: 'The 6 p.m. customers no longer wait.',
        because:
            'Each copy loads and starts before anyone needs it, so a request finds one waiting. You pay for half an hour, not a day.',
        picture: Messages(
          'The waiting happens before customers arrive',
          actors: ['Schedule', 'Lambda', 'Customers'],
          signals: [
            Signal(0, 1, '5:45: have 200 ready'),
            Signal.note(1, 'Sets up 200', tone: Tone.good),
            Signal(2, 1, '6:00: seat lookups'),
            Signal(1, 2, 'Answers in 80 ms', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'A new copy must set itself up before it can answer. Have copies ready before a rush you can predict.',
  limit:
      'You get only as many ready copies as you asked for. A 201st request at the same moment starts a new one and waits, so watch how big the rush gets.',
  alternative:
      'If the rush has no known time and a rare slow answer hurts nobody, accept it. Idle copies would buy very little.',
  why: [
    Explanation(
      'Why is only the first request on a copy slow?',
      'Lambda has to fetch the code, start the language and run everything outside the handler, such as loading libraries. It then reuses the copy, so later requests skip all of that.',
    ),
    Explanation(
      'What does AWS call ready copies?',
      'Provisioned concurrency. You can raise and lower the number on a timetable with Application Auto Scaling.',
    ),
    Explanation(
      'Why ask at 5:45 and not at 6?',
      'The copies do not appear at once. AWS starts preparing them a minute or two after you ask, and each one still has to set itself up.',
    ),
  ],
  twist: Scene(
    id: 'cold-start-manual-opening',
    story:
        'A theatre now opens sales when a manager presses Open, at any time of day. Within seconds 200 people are looking for seats. It is over in ten minutes.',
    facts: [
      'Sales may open five minutes after the button is pressed.',
      'Setting up 200 copies takes about three minutes.',
    ],
    question: 'How do you have copies ready this time?',
    choices: [
      Choice(
        'follow-traffic',
        'Let the number of ready copies follow the traffic by itself.',
        verdict: Verdict.breaks,
        result: 'The first customers still wait.',
        because:
            'This kind of scaling acts only after about three minutes of high use. The crowd arrives in seconds, so each new copy starts while a customer waits.',
      ),
      Choice(
        'button-asks-first',
        'Let the button ask for 200 copies, then open sales five minutes later.',
        verdict: Verdict.fits,
        result: 'Customers arrive to copies that are ready.',
        because:
            'The button is your early warning. It gives the copies time to set up, and they can be dropped when the rush ends.',
      ),
      Choice(
        'ready-always',
        'Keep 200 copies ready at all times.',
        verdict: Verdict.costs,
        result: 'No waiting, and a large bill on quiet days.',
        because:
            'It works without any change to the button, but you pay for 200 idle copies to cover a few minutes.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'cold-start-first-patient',
      story:
          "Each morning the first patient on a clinic's booking page waits 20 seconds. The next ones are served at once. The same happens after every quiet lunch hour.",
      facts: [
        'The host stops the service after 15 quiet minutes.',
        'One small instance can serve all patients at the same time.',
        'Running one all day costs little.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'allow-more-instances',
          'Let the host start up to ten instances when busy.',
          verdict: Verdict.breaks,
          result: 'The first patient still waits.',
          because:
              'A higher ceiling does nothing when the number running is zero. One still has to start from nothing.',
        ),
        Choice(
          'keep-one-running',
          'Tell the host to keep at least one instance running.',
          verdict: Verdict.fits,
          result: 'The first patient is served at once.',
          because:
              'The service never drops to zero, so nobody has to wait while it starts.',
          picture: Holders('At 8 a.m. after a quiet night', [
            Holder('Before', [
              '0 running',
              'First patient waits 20 s',
            ], tone: Tone.bad),
            Holder('After', [
              '1 running',
              'First patient served',
            ], tone: Tone.good),
          ]),
        ),
        Choice(
          'longer-page-timeout',
          'Call the service once each morning, just before the clinic opens.',
          verdict: Verdict.breaks,
          result: 'The first patient after lunch still waits 20 seconds.',
          because:
              'One call covers the morning. After 15 quiet minutes at lunch, the service stops again.',
        ),
      ],
    ),
    Scene(
      id: 'cold-start-unused-copies',
      story:
          'A food ordering team pays for 50 ready copies of its menu function. At lunch, customers still wait 4 seconds, and the 50 copies sit unused.',
      facts: [
        'The copies are set on an alias named "live".',
        'The app calls the function by its plain name.',
        'Lunch needs about 40 copies at once.',
      ],
      question: 'What fixes the lunch rush?',
      choices: [
        Choice(
          'double-ready-copies',
          'Raise the number of ready copies from 50 to 100.',
          verdict: Verdict.breaks,
          result: 'The same wait, and twice the idle cost.',
          because:
              'The app never reaches the ready copies, however many there are. 50 was already more than lunch needs.',
        ),
        Choice(
          'call-the-alias',
          'Change the app to call the "live" alias.',
          verdict: Verdict.fits,
          result: 'Lunch requests use the ready copies.',
          because:
              'Ready copies belong to one alias or version. A plain name points to the latest unpublished code, which has none.',
          picture: Messages(
            'Which copies the app reaches',
            actors: ['App', 'Plain name', '"live"'],
            signals: [
              Signal(0, 1, 'Lunch order', tone: Tone.bad),
              Signal.note(1, 'Starts new copy', tone: Tone.bad),
              Signal(0, 2, 'After fix: lunch order', tone: Tone.good),
              Signal.note(2, '50 copies ready', tone: Tone.good),
            ],
          ),
        ),
        Choice(
          'ping-plain-name',
          'Call the function by its plain name every minute.',
          verdict: Verdict.breaks,
          result: 'Most of the lunch rush still waits.',
          because:
              'That may keep one copy of the unpublished code warm. Lunch needs many at once, and the 50 ready copies still sit unused.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'AWS Lambda: how functions scale',
      'https://docs.aws.amazon.com/lambda/latest/dg/lambda-concurrency.html',
    ),
    Source(
      'AWS Lambda: provisioned concurrency',
      'https://docs.aws.amazon.com/lambda/latest/dg/provisioned-concurrency.html',
    ),
  ],
);
