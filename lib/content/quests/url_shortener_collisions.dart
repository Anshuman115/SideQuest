import '../concepts/databases.dart';
import '../picture.dart';
import '../quest.dart';

const urlShortenerCollisions = Quest(
  title: 'A short link to test results',
  domain: Domain.data,
  level: 2,
  concept: idGeneration,
  related: [databaseIndexing, databaseSharding],
  scene: Scene(
    id: 'url-shortener-collisions',
    story:
        'A lab texts each patient a short link to their test report. Anyone who opens the link sees the report. Several servers create these links at the same time.',
    facts: [
      'Patients have no password and will not make an account.',
      "Nobody should be able to work out another patient's link.",
      'Reports have numbered addresses, such as /report/48213.',
      'The database can refuse to store the same code twice.',
    ],
    question: 'How should the servers make each short code?',
    choices: [
      Choice(
        'random-code',
        'Draw ten secure random characters, and draw again if already taken.',
        verdict: Verdict.fits,
        result: 'Every link is unique and hard to guess.',
        because:
            'Your code tells you nothing about anyone else\'s. The database refuses the rare repeat, and the server draws again.',
        picture: Messages(
          'If two servers draw the same code',
          actors: ['Server A', 'Database', 'Server B'],
          signals: [
            Signal(0, 1, 'Store k7Qm2xPa9d'),
            Signal(1, 0, 'Stored', tone: Tone.good),
            Signal(2, 1, 'Store k7Qm2xPa9d'),
            Signal(1, 2, 'Refused, taken'),
            Signal(2, 1, 'Store Zt4nW8cR1e'),
            Signal(1, 2, 'Stored', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'server-number-blocks',
        'Give each server its own block of numbers, and encode the next.',
        verdict: Verdict.breaks,
        result: "No repeats, but others' reports can be opened.",
        because:
            'Codes from one server run in order. A patient who changes the last character of their link is likely to land on a neighbour.',
        picture: Holders('Links made one after the other', [
          Holder('Your link', ['lab.in/r/8Mf2']),
          Holder('The next patient', ['lab.in/r/8Mf3'], tone: Tone.bad),
        ]),
      ),
      Choice(
        'hash-prefix',
        "Hash the report's address and keep the first ten characters.",
        verdict: Verdict.breaks,
        result: 'Anyone who learns the recipe can make links.',
        because:
            'The codes look random but are not. The addresses are numbered, so someone can hash /report/48214 and open it.',
        onlyIf: 'someone guesses how the code is made',
      ),
    ],
  ),
  takeaway:
      'When a link is the only key, make it random, and let the database refuse repeats.',
  limit:
      'Anyone holding the link can open it, after a forwarded text or on a shared phone. Randomness stops guessing, not sharing.',
  alternative:
      'If codes only need to be unique, as for public menu pages, numbered blocks per server are simpler and never need a second try.',
  why: [
    Explanation(
      'Why ten characters?',
      'Small letters, capitals and digits give 62 choices each, so ten make about 839 quadrillion codes. With 100 million reports, one random guess in about 8 billion would hit one.',
    ),
    Explanation(
      'What else should such a link have?',
      "W3C's guidance says links that grant access should expire. A way to switch one off also helps when it reaches the wrong person.",
    ),
    Explanation(
      'Will redrawing slow things down?',
      'Hardly. With so many possible codes, a new draw almost never matches one already stored.',
    ),
  ],
  twist: Scene(
    id: 'codes-across-eight-databases',
    story:
        'The lab grows, and links are now spread over eight databases. Each database can refuse a repeat only among the codes it holds itself.',
    facts: [
      'The lab now has eight branches, one for each database.',
      'A visitor who opens a link gives the server only the code.',
    ],
    question: 'How do you keep every code unique?',
    choices: [
      Choice(
        'code-chooses-database',
        'Work out from the code which database must store it.',
        verdict: Verdict.fits,
        result: 'A repeat meets the original and is refused.',
        because:
            'The same code always goes to the same database, so its own check is enough. Opening a link uses the same rule to find it.',
        picture: Holders('Where a repeated code ends up', [
          Holder('Database 3', [
            'Has k7Qm2xPa9d',
            'Refuses it again',
          ], tone: Tone.good),
          Holder('The other seven', ['Never asked to store it']),
        ]),
      ),
      Choice(
        'branch-chooses-database',
        "Store each link in the database of the patient's branch.",
        verdict: Verdict.breaks,
        result: 'Two branches can hold the same code.',
        because:
            'Neither database sees the other. The code alone also cannot say which branch to ask.',
        onlyIf: 'two branches draw the same code',
      ),
      Choice(
        'ask-all-first',
        'Ask all eight whether the code exists, then store it.',
        verdict: Verdict.breaks,
        result: 'Two servers can both be told "free".',
        because:
            'Asking and storing are separate steps. Both servers can finish asking before either one stores.',
        onlyIf: 'two servers draw one code at the same moment',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'parcel-labels-offline',
      story:
          "A courier's handheld scanners print parcel labels in basements and villages with no signal. Each label needs a number no other label has. Two scanners recently printed the same one.",
      facts: [
        'Scanners can be offline for a whole day.',
        'The numbers are not secret.',
        'Each scanner is set up at the office before first use.',
      ],
      question: 'How should a scanner make label numbers?',
      choices: [
        Choice(
          'scanner-id-and-counter',
          "Join the scanner's own ID to a counter it keeps on disk.",
          verdict: Verdict.fits,
          result: 'No two labels match, even offline.',
          because:
              'Each scanner has a different ID, so two counters never make the same full number. A wiped scanner needs a new ID.',
        ),
        Choice(
          'time-to-second',
          'Use the date and time, down to the second.',
          verdict: Verdict.breaks,
          result: 'Two labels can get one number.',
          because:
              'Scanners work in parallel, and their clocks can show the same second.',
          onlyIf: 'two scanners print in the same second',
        ),
        Choice(
          'ask-office-server',
          'Ask the office server for the next number each time.',
          verdict: Verdict.breaks,
          result: 'No signal, no label.',
          because:
              'The numbers would be unique, but a scanner in a basement cannot ask for one.',
        ),
      ],
    ),
    Scene(
      id: 'pizza-vouchers-guessed',
      story:
          'A pizza chain prints a different ₹500 voucher on each flyer: PIZZA00001, PIZZA00002 and so on. Vouchers are being used from flyers that were never handed out.',
      facts: [
        'Each voucher works once.',
        'Anyone can type a code on the website.',
      ],
      question: 'What do you change for the next print run?',
      choices: [
        Choice(
          'random-voucher',
          'Use long random codes, and accept only stored ones.',
          verdict: Verdict.fits,
          result: 'A guessed code almost never works.',
          because:
              'Real codes are a tiny, scattered part of all possible codes, and one voucher gives no clue to the next.',
        ),
        Choice(
          'count-downwards',
          'Add a secret check digit to the end of each number.',
          verdict: Verdict.breaks,
          result: 'Guessing gets slower, not stopped.',
          because:
              'Try all ten digits on the next number and one of them is a real voucher.',
        ),
        Choice(
          'block-wrong-guesses',
          'Block anyone who types five wrong codes.',
          verdict: Verdict.breaks,
          result: 'Nobody is blocked. The guesses are right.',
          because:
              'Someone counting up from their own flyer types real codes, so they never collect five wrong ones.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'W3C: good practices for capability URLs',
      'https://www.w3.org/TR/capability-urls/',
    ),
  ],
);
