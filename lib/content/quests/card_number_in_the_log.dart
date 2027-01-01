import '../concepts/access.dart';
import '../concepts/observability.dart';
import '../picture.dart';
import '../quest.dart';

const cardNumberInTheLog = Quest(
  title: 'Line 48,210 of the log',
  domain: Domain.security,
  level: 1,
  concept: dataMinimization,
  related: [structuredLogging, logAggregationPipeline],
  scene: Scene(
    id: 'card-number-in-the-log',
    story:
        'An olive grower sells oil by the case online. Looking for a failed order in the log, a developer finds a customer\'s full card number on line 48,210, and the three digits from the back. So far, 61,000 orders have been logged like this.',
    facts: [
      'The code logs everything the order form sends.',
      'Each line goes at once to a search tool, a backup and an outside error tracker.',
      'Next month the form also asks for a date of birth.',
    ],
    question: 'What do you change for the orders still to come?',
    choices: [
      Choice(
        'nightly-clean-up',
        'Run a job each night that finds card numbers in the log and removes them.',
        verdict: Verdict.breaks,
        result: 'The log is clean by morning. Three copies are not.',
        because:
            'Each line left the server the moment it was written. The job tidies one of four places, some hours late.',
        picture: Messages(
          'One order at 14:06',
          actors: ['Server log', 'Search', 'Tracker'],
          signals: [
            Signal(0, 1, 'Card number', tone: Tone.bad),
            Signal(0, 2, 'Card number', tone: Tone.bad),
            Signal.note(0, 'Cleaned at 2 a.m.'),
            Signal.note(1, 'Still has the number', tone: Tone.bad),
            Signal.note(2, 'Still has the number', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'mask-named-fields',
        'Before writing a line, replace card numbers, security codes and birth dates with stars.',
        verdict: Verdict.costs,
        result: 'All three are starred. The next new field is not.',
        because:
            'It covers the fields you named. Each new one needs its own rule, and somebody has to remember that before the form goes live.',
      ),
      Choice(
        'chosen-fields-only',
        'Write only three fields: order number, amount and what went wrong.',
        verdict: Verdict.fits,
        result: 'No new card data. Failed orders can be found.',
        because:
            'Four copies of the line exist, and none of them matters to a thief. The date of birth stays out next month without anybody remembering it.',
        picture: Holders('What each copy of the line holds', [
          Holder('Search tool', [
            'Order 7731, €184, bank refused',
          ], tone: Tone.good),
          Holder('Backup', ['Order 7731, €184, bank refused'], tone: Tone.good),
          Holder('Error tracker', [
            'Order 7731, €184, bank refused',
          ], tone: Tone.good),
        ]),
      ),
      Choice(
        'encrypt-the-log',
        'Encrypt the log, the backup and the search tool\'s disk.',
        verdict: Verdict.breaks,
        result: 'The developer\'s next search shows a card number.',
        because:
            'Encryption helps if a disk is stolen. Everyone who may search the log still reads it, and so does the outside tracker.',
      ),
    ],
  ),
  takeaway:
      'List the fields a log may hold, and write nothing else. What you never store cannot leak.',
  limit:
      'It covers lines your code writes. An error message can still quote the customer\'s input, and a library may log on its own. Search the log for a test card number.',
  alternative:
      'Better still, let the payment company\'s own form take the card. Then your server never sees the number, and no log of yours can hold it.',
  why: [
    Explanation(
      'Are the three digits worse than the number?',
      'The card industry\'s rules, PCI DSS, treat them more strictly. Once the bank has said yes or no, a shop may not keep them, even encrypted. They are meant to show that the buyer is holding the card.',
    ),
    Explanation(
      'What about the 61,000 orders already logged?',
      'Tell whoever handles card security at the shop first, because the bank may need to know what was logged. Then remove the lines in all four places, old backups included. Ask the error tracker\'s company to do the same.',
    ),
    Explanation(
      'Why list what is allowed, and not what is forbidden?',
      'A forbidden list is out of date when someone adds a field. With an allowed list, a new field stays out until a person decides it belongs there.',
    ),
  ],
  twist: Scene(
    id: 'find-one-buyer-in-the-log',
    story:
        'The log has no names or emails now. A buyer phones: every order he tries fails. Support has his email address and cannot tell which lines are his.',
    facts: [
      'Each buyer has a customer number, which only the shop\'s database links to a person.',
      'A failed order is never saved in that database.',
      'The outside error tracker still gets every line. It must not learn who a buyer is.',
    ],
    question: 'What do you add to each line from now on?',
    choices: [
      Choice(
        'email-itself',
        'The buyer\'s email address.',
        verdict: Verdict.breaks,
        result: 'Found in one search. The tracker has every email.',
        because:
            'You are back to sending people\'s addresses to four places, for a search support does a few times a week.',
      ),
      Choice(
        'hash-of-email',
        'A hash of the email address.',
        verdict: Verdict.breaks,
        result: 'It looks like noise, and it names him anyway.',
        because:
            'The same email always gives the same hash. Anyone with a list of email addresses can hash them all and see which ones match.',
        onlyIf: 'someone with the lines also has a list of emails',
        picture: Messages(
          'Someone holds the log and a mailing list',
          actors: ['Mailing list', 'Log line'],
          signals: [
            Signal.note(1, 'Buyer 9f3a, order failed'),
            Signal.note(0, 'Hash of ruben@... is 9f3a'),
            Signal(0, 1, 'Same value, so it is Ruben', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'customer-number',
        'The buyer\'s customer number.',
        verdict: Verdict.fits,
        result: 'Email to number, number to lines. Two steps.',
        because:
            'To the error tracker, 20418 is only a number. The one table that says who it is stays in your own database.',
        picture: Messages(
          'Support finds Ruben\'s lines',
          actors: ['Support', 'Database', 'Log'],
          signals: [
            Signal(0, 1, 'Who has this email?'),
            Signal(1, 0, 'Customer 20418'),
            Signal(0, 2, 'Lines for 20418'),
            Signal(2, 0, '6 failed orders', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'number-on-error-page',
        'A random number, also shown to the buyer on the error page.',
        verdict: Verdict.costs,
        result: 'One order found, if he wrote the number down.',
        because:
            'It gives nothing away, and it is good for a single failure. It cannot link his orders to each other, so he must note a number for each.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'customer-search-in-visitor-statistics',
      story:
          'A gas supplier uses an outside company to count website visits. In its report of most viewed pages, someone reads "/help/arrears?search=arrears after divorce&name=Halvorsen".',
      facts: [
        'The statistics company receives the full address of each page.',
        'The supplier wants to know which help pages people read, to write better ones.',
      ],
      question: 'What do you send to the statistics company?',
      choices: [
        Choice(
          'switch-on-email-filter',
          'Full addresses, with its filter for email addresses switched on.',
          verdict: Verdict.breaks,
          result: 'Halvorsen\'s search is in the next report too.',
          because:
              'The filter looks for the shape of an email. A surname and a divorce have no shape it could recognise.',
        ),
        Choice(
          'page-name-only',
          'The path, such as "/help/arrears", cut off before the question mark.',
          verdict: Verdict.fits,
          result: 'Each help page is counted. The searches stay home.',
          because:
              'On this site, everything a visitor typed comes after the question mark. Counting readers per page needs none of it.',
        ),
        Choice(
          'ask-to-delete-monthly',
          'Full addresses, with a request to delete the old ones each month.',
          verdict: Verdict.breaks,
          result: 'Up to a month of searches sits with strangers.',
          because:
              'You depend on another company to delete it on time, everywhere. The count never needed it.',
        ),
        Choice(
          'send-nothing',
          'Nothing. Remove the statistics company from the website.',
          verdict: Verdict.costs,
          result: 'Nothing leaks, and nobody knows what is read.',
          because:
              'It is the safest choice, and right if no one uses the report. Here the writers do, and now they are guessing.',
        ),
      ],
    ),
    Scene(
      id: 'where-the-ambulance-was',
      story:
          'An ambulance service stores each vehicle\'s position every five seconds, with the patient\'s name and home. Four years are piled up. A new manager wants to stop storing positions at all.',
      facts: [
        'Families can complain about a late ambulance for 90 days. The route answers them.',
        'The yearly report needs only the minutes to arrive, per district.',
        'Patient records are kept elsewhere, and nothing else uses these rows.',
      ],
      question: 'What do you keep?',
      choices: [
        Choice(
          'no-positions',
          'No positions from now on, only when each call began and ended.',
          verdict: Verdict.breaks,
          result: 'A family asks why it took so long. Nobody knows.',
          because:
              'A blocked bridge and a wrong turn now look the same. The positions had a use, and it lasts 90 days.',
          onlyIf: 'a family complains about a late ambulance',
        ),
        Choice(
          'ninety-days-then-minutes',
          'Everything for 90 days, longer while a complaint is open. Then only minutes and district.',
          verdict: Verdict.fits,
          result: 'Complaints get answers. Old homes are gone.',
          because:
              'Each field stays as long as someone needs it. If the database is stolen, it holds about three months of homes instead of four years.',
        ),
        Choice(
          'remove-names',
          'All positions, with the patients\' names taken out.',
          verdict: Verdict.costs,
          result: 'Names are gone. Four years of homes remain.',
          because:
              'Complaints and the report still work. But for most houses an address is as good as a name, and every row still has one.',
        ),
        Choice(
          'locked-archive',
          'All of it, with rows older than 90 days in an archive for two managers.',
          verdict: Verdict.costs,
          result: 'Fewer people can look. Four years can still leak.',
          because:
              'It works for complaints and for the report. You keep paying to guard data that has no use left.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'OWASP: what to keep out of logs',
      'https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html',
    ),
    Source(
      'PCI council: may a shop store the card\'s security code?',
      'https://www.pcisecuritystandards.org/faqs/1280',
    ),
    Source(
      'PCI council: glossary, where a declined payment counts too',
      'https://www.pcisecuritystandards.org/glossary/',
    ),
  ],
);
