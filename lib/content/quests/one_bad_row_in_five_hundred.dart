import '../concepts/apis.dart';
import '../concepts/architecture.dart';
import '../concepts/databases.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Broker', 'Your API'];

const oneBadRowInFiveHundred = Quest(
  title: 'One missing postcode, 499 parcels waiting',
  domain: Domain.networking,
  level: 2,
  concept: partialSuccess,
  related: [idempotency, acidTransactions, apiVersioning],
  scene: Scene(
    id: 'one-bad-row-in-five-hundred',
    story:
        'A customs broker\'s software sends you 500 parcels in one request. One has no postcode, so your API saves none and answers "Postcode missing". The clerk fixes it, sends again, and hits the next bad parcel. At 18:00 the lorry leaves empty.',
    facts: [
      'Each parcel is cleared by itself. None needs another.',
      'About 10 parcels in 500 have a mistake.',
      'Fixing one takes a phone call to the customer.',
      'You and the broker can both change your software.',
    ],
    question: 'What should your API do with the 500?',
    choices: [
      Choice(
        'every-mistake-at-once',
        'Save none, and answer with every mistake in the 500.',
        verdict: Verdict.costs,
        result: 'One round of fixing. 490 good parcels wait for it.',
        because:
            'The clerk makes ten phone calls and sends once more. If one customer does not pick up, the whole lorry waits for that call.',
      ),
      Choice(
        'save-and-count',
        'Save the good ones, and answer "490 saved, 10 refused".',
        verdict: Verdict.breaks,
        result: '490 saved. The broker cannot tell which ten failed.',
        because:
            'The clerk has two numbers and 500 parcels. Finding the ten means checking them one by one.',
        picture: Holders('After the reply', [
          Holder('Your API', ['490 parcels saved', 'Knows which 10 failed']),
          Holder('Broker', [
            '500 parcels sent',
            '10 are not saved, but which?',
          ], tone: Tone.bad),
        ]),
      ),
      Choice(
        'stop-at-the-mistake',
        'Save in order, stop at the first mistake, and say where you stopped.',
        verdict: Verdict.breaks,
        result: 'Parcel 12 is bad. The 488 behind it wait.',
        because:
            'The clerk fixes 12, sends the rest, and stops at the next bad one. Ten mistakes mean ten rounds and ten phone calls, one after another.',
        onlyIf: 'the first bad parcel comes early in the list',
      ),
      Choice(
        'one-answer-per-parcel',
        'Save the good ones, and answer for every number: saved, or why not.',
        verdict: Verdict.fits,
        result: '490 leave at 18:00. The clerk knows the other ten.',
        because:
            'The clerk phones about ten parcels while the others are loaded, and sends only those ten again.',
        picture: Messages(
          'The same 500, answered one by one',
          actors: _actors,
          signals: [
            Signal(0, 1, '500 parcels'),
            Signal.note(1, 'Checks each one alone'),
            Signal(1, 0, '490 numbers: saved', tone: Tone.good),
            Signal(1, 0, 'Number 12: no postcode'),
            Signal(1, 0, '9 more, each with a reason'),
            Signal(0, 1, 'Number 12, with its postcode'),
            Signal(1, 0, 'Number 12: saved', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'When the items in a batch do not need each other, judge each one alone and report on every one.',
  limit:
      'The sender has to read the list. A program that sees "success" and stops there loses the ten refused parcels without a word.',
  alternative:
      'If mistakes are rare and take a minute to fix, saving none and listing every mistake is less to build, for you and for the broker.',
  why: [
    Explanation(
      'How does the broker match an answer to a parcel?',
      'By a number the broker chose, sent with each parcel and repeated in its answer. The position in the list works too, as long as neither side reorders or drops anything.',
    ),
    Explanation(
      'What status should the whole reply have?',
      'Amazon SQS answers 200 even when some messages in a batch failed, and tells callers to check the list every time. Whatever you pick, write it down, and give brokers a mixed reply to test with.',
    ),
    Explanation(
      'Could the broker send all 500 again?',
      'Only if you recognise a parcel you already have. Then 490 come back as "already saved". Without that, you save them twice.',
    ),
    Explanation(
      'Why do some guides advise against this?',
      "All or nothing gives the caller one outcome to handle. Google's API guide says to avoid partial errors, and then allows them for bulk work, where failing a large request over one entry would be hostile to users.",
    ),
  ],
  twist: Scene(
    id: 'forty-brokers-old-software',
    story:
        'You switch this on for everyone. Forty other brokers have software written for the old reply, where success means all 500 are saved. That evening parcels are missing from their lorries, and no program has reported a problem.',
    facts: [
      'You cannot change their software. Some update it once a year.',
      'After an error, it sends all 500 again.',
      'Your API saves a parcel twice if it arrives twice.',
    ],
    question: 'What do you do about their requests?',
    choices: [
      Choice(
        'error-if-any-refused',
        'Answer with an error status if even one parcel is refused, plus the list.',
        verdict: Verdict.breaks,
        result: '490 parcels are saved twice.',
        because:
            'Their software now notices the problem. It reads the error as "nothing was saved" and sends all 500 again.',
      ),
      Choice(
        'old-rule-unless-asked',
        'Save all or none, as before, unless the request asks for separate answers.',
        verdict: Verdict.fits,
        result: 'The forty work as before. The first broker asks.',
        because:
            'Old software never sends the new setting, so it never gets a reply it cannot read. Each broker can start asking when its software is ready.',
        picture: Messages(
          'Old and new software on the same day',
          actors: ['Old broker', 'Your API', 'New broker'],
          signals: [
            Signal(0, 1, '500 parcels, 1 bad'),
            Signal(1, 0, 'None saved, as before'),
            Signal(2, 1, '500, answer each one'),
            Signal(1, 2, 'Saved 499. No. 12: refused', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'hourly-mail-of-refused',
        'Email each broker its refused parcels, once an hour.',
        verdict: Verdict.breaks,
        result: 'The lorry has left without them.',
        because:
            'The old software still says that all 500 are saved, so nobody holds the lorry. The email can come up to an hour after the reply.',
        onlyIf: 'the lorry leaves before a clerk reads the email',
      ),
      Choice(
        'wait-for-all-forty',
        'Go back to all or none for everyone, until all forty have updated.',
        verdict: Verdict.costs,
        result: 'No parcel is missing. The first broker waits a year.',
        because:
            'Every program gets the reply it was written for. The broker whose lorry left empty is stuck with the old rule until the slowest of the forty is ready.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'outing-with-27-tickets',
      story:
          'A company books a guided brewery tour for 30 colleagues in one request. 27 of them get a ticket. For each of the other three the reply says "tour is full". The organiser spends an hour cancelling tickets, then starts again with another tour.',
      facts: [
        'The colleagues want to take the tour together.',
        'There are eight tours a day.',
        'Tickets for the same tour are also sold at the desk.',
      ],
      question: 'How should a request for 30 people work?',
      choices: [
        Choice(
          'offer-next-tour-to-three',
          'Book the 27, and put the other three on the next tour.',
          verdict: Verdict.breaks,
          result: 'Everyone has a ticket, on two tours.',
          because:
              'Every name gets a yes, and the outing is still split. The organiser cancels by hand again.',
        ),
        Choice(
          'count-places-first',
          'Let the organiser look up the free places before sending 30 names.',
          verdict: Verdict.breaks,
          result: 'The page says 30 free. 27 get in.',
          because:
              'Looking and booking are two steps, and the desk keeps selling between them.',
          onlyIf: 'the desk sells three tickets in between',
        ),
        Choice(
          'thirty-or-none',
          'Book all 30 or nobody, and list the tours that have 30 places.',
          verdict: Verdict.fits,
          result: 'One tour for 30, or no tickets to cancel.',
          because:
              'Here one refusal makes the other 29 tickets useless. Checking and booking all 30 in one transaction leaves nothing half done.',
        ),
      ],
    ),
    Scene(
      id: 'birds-without-an-owner',
      story:
          "A pigeon racing club imports 400 rows from a spreadsheet, checking each row by itself. Some rows are members, and some are their birds. Afterwards 26 birds belong to nobody. Their owners' rows were refused for a badly typed email address.",
      facts: [
        'Each bird row names the member who owns it.',
        "A vet must be able to phone a bird's owner.",
        'About 5 members in every import have a mistake.',
      ],
      question: 'Which rows should be saved when some are wrong?',
      choices: [
        Choice(
          'all-400-or-none',
          'All 400 rows, or none of them if any is wrong.',
          verdict: Verdict.costs,
          result: 'No stray birds, and nothing is imported today.',
          because:
              'Each import has about 5 mistakes, so each one is refused at first. The other members wait for five email addresses.',
        ),
        Choice(
          'members-then-birds',
          'Each row by itself, as now, but with all members before any bird.',
          verdict: Verdict.breaks,
          result: 'The 26 birds still have no owner.',
          because:
              'The five members are refused first. Their birds come later, nothing in a bird row looks wrong by itself, and they are saved.',
        ),
        Choice(
          'member-with-birds',
          'Each member together with their birds, or neither.',
          verdict: Verdict.fits,
          result: 'Five members wait, and their birds wait too.',
          because:
              'A bird needs its owner, and one member does not need another. So the unit that succeeds or fails is a member with their birds.',
        ),
        Choice(
          'owner-to-follow',
          'Every bird, marked "owner to follow" where the member was refused.',
          verdict: Verdict.breaks,
          result: 'A vet finds 26 birds and no phone number.',
          because:
              'The mark explains the gap and leaves it open. Until someone fixes the five members, there is nobody to phone.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Amazon SQS: SendMessageBatch',
      'https://docs.aws.amazon.com/AWSSimpleQueueService/latest/APIReference/API_SendMessageBatch.html',
    ),
    Source(
      'Google API guide: partial errors',
      'https://google.aip.dev/193#partial-errors',
    ),
  ],
);
