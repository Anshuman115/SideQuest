import '../concepts/observability.dart';
import '../picture.dart';
import '../quest.dart';

const findOneFailedBooking = Quest(
  title: 'Somewhere in 300,000 lines',
  domain: Domain.reliability,
  level: 1,
  concept: structuredLogging,
  related: [distributedTracing, logAggregationPipeline],
  scene: Scene(
    id: 'find-one-failed-booking',
    story:
        'A couple phones a notary\'s office. Yesterday around four, the website would not book their appointment. You open the log and find 300,000 lines for that day. Some say "slot taken", some say "date ok". None says whose.',
    facts: [
      'One request writes about 12 lines, mixed with lines from other requests.',
      'The booking form asks for names, birth dates and passport numbers.',
      'The error page says only "Please try again".',
    ],
    question: 'What lets you find the next caller\'s request in a minute?',
    choices: [
      Choice(
        'json-with-level',
        'Write each line as JSON, with the time, the level and the message.',
        verdict: Verdict.breaks,
        result: 'You can list all errors. You cannot pick theirs.',
        because:
            'Named fields help you filter, but none of these three says which request. The 12 lines of one request still have nothing in common.',
        picture: Holders('Three lines after the change', [
          Holder('16:02:11', ['level: info', 'message: date ok']),
          Holder('16:02:11', [
            'level: error',
            'message: slot taken',
            'Whose? Nobody knows',
          ], tone: Tone.bad),
          Holder('16:02:12', ['level: error', 'message: slot taken']),
        ]),
      ),
      Choice(
        'log-more-steps',
        'Log every step in more detail, so the reason is always there.',
        verdict: Verdict.breaks,
        result: 'More lines, and still none says whose.',
        because:
            'You would have the reason for every failure that day, and no way to tell which one is theirs.',
      ),
      Choice(
        'whole-form-on-error',
        'When a booking fails, log the whole form next to the error.',
        verdict: Verdict.costs,
        result: 'You find them by name. So can anyone else.',
        because:
            'Every developer who can search the log can now read passport numbers and birth dates.',
      ),
      Choice(
        'request-number-shown',
        'Give each request a number, put it on every line, and show it on errors.',
        verdict: Verdict.fits,
        result: 'They read out 7F3A92C1. You see their 12 lines.',
        because:
            'You search for one value and get the whole story in order. No line had to say who they are.',
        picture: Holders('A search for request 7F3A92C1', [
          Holder('16:02:11', ['request: 7F3A92C1', 'step: date', 'result: ok']),
          Holder('16:02:11', [
            'request: 7F3A92C1',
            'step: hold slot',
            'result: ok',
          ]),
          Holder('16:02:14', [
            'request: 7F3A92C1',
            'step: check passport',
            'result: no answer in 3 s',
          ], tone: Tone.good),
        ]),
      ),
    ],
  ),
  takeaway:
      'Put what you will search for in a field of its own on every log line, and give the caller that value.',
  limit:
      'The trail ends where the number is not passed on. If a second service writes its own lines without it, you are back to guessing by time.',
  alternative:
      'For a small script that you run yourself, plain sentences are enough. You read the whole log from top to bottom anyway.',
  why: [
    Explanation(
      'Why a field, and why is a sentence not enough?',
      'A log tool can filter on a field, count by it and sort by it. From a sentence it must first cut the value out, and that fails as soon as someone changes the wording.',
    ),
    Explanation(
      'Where does the number come from?',
      'The first server makes a random one when the request arrives. Many logging libraries can then add it to every line for that request. Set that up once, and check that it follows work handed to another thread.',
    ),
    Explanation(
      'What must stay out of the log?',
      'Passwords, card and passport numbers, and anything about health. A log is often read by more people than the database, and often kept longer, so write as little about a person as you can.',
    ),
  ],
  twist: Scene(
    id: 'caller-remembers-only-email',
    story:
        'Most callers did not write the number down. They do know their email address. A colleague suggests putting it on every log line, so that support can search for it.',
    facts: [
      'An outside company stores the logs for a year. Lines cannot be changed.',
      'When a customer asks to be erased, after 30 days no log line may lead to them.',
      'Your database finds a customer by email, and erases them when they ask.',
    ],
    question: 'What do you put on each log line?',
    choices: [
      Choice(
        'email-restricted-search',
        'The email address, and let only support staff search the logs.',
        verdict: Verdict.breaks,
        result: 'Erased customers stay in the logs for a year.',
        because:
            'Fewer people can look. But the address is on thousands of lines that nobody can change, long after the 30 days are over.',
        onlyIf: 'a customer asks to be erased',
      ),
      Choice(
        'scrambled-email',
        'A scrambled form of the address, the same each time.',
        verdict: Verdict.breaks,
        result: 'An erased customer\'s lines can still be found.',
        because:
            'The same address always gives the same text. Support must be able to scramble an address to search, so they can still do it after the erasure.',
        onlyIf: 'someone scrambles that customer\'s address again',
      ),
      Choice(
        'customer-number',
        'The customer number. Support looks it up by email in the database.',
        verdict: Verdict.fits,
        result: 'One more step per call. Erasing still works.',
        because:
            'Erase the customer from the database, and the number leads nowhere, as long as nothing else on the lines names them.',
        picture: Messages(
          'A call, and later an erasure',
          actors: ['Support', 'Database', 'Logs'],
          signals: [
            Signal(0, 1, 'Whose email is this?'),
            Signal(1, 0, 'Customer 5082'),
            Signal(0, 2, 'Lines for 5082?'),
            Signal(2, 0, 'Here are 12'),
            Signal.note(1, 'Customer is erased'),
            Signal.note(2, '5082 leads nowhere', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'own-store-thirty-days',
        'The email address, in a log store of your own that deletes after 30 days.',
        verdict: Verdict.costs,
        result: 'It meets the rule. Older lines are gone.',
        because:
            'Support can search at once. But you now run a log store yourself, and a complaint about something five weeks ago finds nothing.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'drum-stuck-door-ok',
      story:
          'A laundry chain\'s 900 washers send fault notes such as "drum stuck", "E4 drum" and "door ok, drum slow?". The manager asks which washer model has the most drum faults. After two days of reading notes, you have a guess.',
      facts: [
        'You can send new software to every washer.',
        'The notes do not name the model.',
        'Next month she will ask something else.',
      ],
      question: 'What should the washers send from now on?',
      choices: [
        Choice(
          'fixed-sentence',
          'The same sentence each time, such as "Model A: drum stuck".',
          verdict: Verdict.breaks,
          result: 'It works until one model words it differently.',
          because:
              'Your count depends on every washer sending exactly the same words. The first "Model A - drum jammed" is left out, and nothing tells you.',
          onlyIf: 'some washer\'s software writes it another way',
        ),
        Choice(
          'four-separate-values',
          'Machine, model, fault code and time, each as a separate value.',
          verdict: Verdict.fits,
          result: 'Count drum faults by model in one search.',
          because:
              'Next month she may ask about doors, or about faults after midnight. The same values answer that too.',
        ),
        Choice(
          'count-per-model',
          'A running count of its own drum faults, with its model.',
          verdict: Verdict.costs,
          result: 'This question is answered. The next one is not.',
          because:
              'It is a tiny message and an exact answer. A question about doors needs new software on 900 washers, and starts counting from zero.',
        ),
      ],
    ),
    Scene(
      id: 'recalled-hearing-aid',
      story:
          'A hearing aid is recalled, and you must find everything that happened to it. You search the logs for serial number HA-20417 and get its factory test. Its sale in March and its repair in October do not come up.',
      facts: [
        'Three programs write to one log. They call it "serial", "device_id" and "sn".',
        'The shop\'s program writes HA20417, without the dash.',
        'Thousands of other lines contain 20417, in order and invoice numbers.',
      ],
      question: "What lets one search find only this unit's lines from now on?",
      choices: [
        Choice(
          'number-every-request',
          'Give each request a number, and put it on every line.',
          verdict: Verdict.breaks,
          result: 'Three visits, three different numbers.',
          because:
              'A request number ties together lines written within a few seconds. The test, the sale and the repair were months apart.',
        ),
        Choice(
          'search-digits-anywhere',
          'Search the text of every line for the digits 20417.',
          verdict: Verdict.breaks,
          result: 'All three are there, among thousands of other lines.',
          because:
              'The digits also match orders and invoices. Somebody has to read each hit and decide, for every recall.',
        ),
        Choice(
          'one-name-one-format',
          'Have all three programs write "serial", always with the dash.',
          verdict: Verdict.fits,
          result: 'One search finds each new test, sale and repair.',
          because:
              'A field helps only when everyone fills in the same one. Lines from before the change keep their old names, so those still need the longer search.',
        ),
        Choice(
          'three-names-each-time',
          'Keep a list of every name and spelling, and search for them all.',
          verdict: Verdict.costs,
          result: 'It works today, and somebody must keep the list.',
          because:
              'Nothing has to be rebuilt, and old lines are found too. But when a fourth program brings a fourth name, its lines are missed until someone adds it.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'OWASP: Logging cheat sheet',
      'https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html',
    ),
    Source(
      'Google Cloud: Structured logging',
      'https://docs.cloud.google.com/logging/docs/structured-logging',
    ),
  ],
);
