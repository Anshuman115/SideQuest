import '../concepts/architecture.dart';
import '../concepts/messaging.dart';
import '../picture.dart';
import '../quest.dart';

const oldMessagesNewReader = Quest(
  title: 'Error: currency missing',
  domain: Domain.queues,
  level: 2,
  concept: schemaCompatibility,
  related: [kafka, apiVersioning],
  scene: Scene(
    id: 'old-messages-new-reader',
    story:
        'Bottle return machines send a message for each bottle. At midnight a payout program reads the day\'s messages from a log. On Monday afternoon you release a new payout program and start updating the machines. That night it stops at the first message: "currency missing".',
    facts: [
      'Old messages say "cents: 25". New ones say "amount: 25, currency: EUR".',
      'Updating all 900 machines takes a week.',
      'So far, every machine has paid in euros.',
    ],
    question: 'How should this change have been released?',
    choices: [
      Choice(
        'machines-first',
        'Update the 900 machines first, then the payout program a week later.',
        verdict: Verdict.breaks,
        result: 'The old program stops on Monday night instead.',
        because:
            'The first updated machine sends "amount", and the old program looks for "cents".',
        picture: Messages(
          'The first night of that week',
          actors: ['Old machine', 'New machine', 'Old payout'],
          signals: [
            Signal(0, 2, 'cents: 25'),
            Signal.note(2, 'Pays €0.25'),
            Signal(1, 2, 'amount: 25, EUR'),
            Signal.note(2, 'No "cents". Stops', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'skip-without-currency',
        'Have the new program skip any message that has no currency.',
        verdict: Verdict.breaks,
        result: 'Most people are not paid on Monday.',
        because:
            'The run ends without an error. Every bottle from a machine that is not updated yet is left out.',
      ),
      Choice(
        'second-log',
        'Send new messages to a second log, with a payout program of its own.',
        verdict: Verdict.costs,
        result: 'Everyone is paid, some in two parts.',
        because:
            'Each program sees only the shape it knows. You run both until the last machine is updated, and someone who used an old and a new machine gets two payments.',
      ),
      Choice(
        'read-both-shapes',
        'Have the new program read both. "cents" alone means euro cents.',
        verdict: Verdict.fits,
        result: 'Everyone is paid, every night of the week.',
        because:
            'Monday\'s bottles, and those from machines not yet updated, say "cents". The new program reads them, so once it is live the machines can change in any order.',
        picture: Messages(
          'The same night with the new program',
          actors: ['Old machine', 'New machine', 'New payout'],
          signals: [
            Signal(0, 2, 'cents: 25'),
            Signal.note(2, 'Pays €0.25', tone: Tone.good),
            Signal(1, 2, 'amount: 25, EUR'),
            Signal.note(2, 'Pays €0.25', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Stored messages outlive the code that wrote them. A new reader must understand every shape still waiting.',
  limit:
      'Every change adds one more shape to read and test. After a few, put one step at the front that turns old messages into the newest shape.',
  alternative:
      'If every sender can stop until it is updated, and messages are deleted once read, let the reader finish first and then update both sides.',
  why: [
    Explanation(
      'Who should be updated first?',
      'Ask who can read what. If new readers understand old messages, readers go first. If old readers understand new messages, senders can go first. If both hold, the order does not matter.',
    ),
    Explanation(
      'Can the message format help?',
      'Partly. In Avro, a new field can have a default, which the reader fills in when an old message lacks it. Without a default, reading that old message is an error.',
    ),
    Explanation(
      'Could a tool have stopped this release?',
      'Perhaps. A schema registry checks each new version against the rule you chose. Confluent\'s default rule is that a new reader can read the version before. That refuses a new field with no default. It passes one whose default is wrong.',
    ),
  ],
  twist: Scene(
    id: 'when-old-shape-code-goes',
    story:
        'The last machine was updated on 8 May. It is now June, and for three weeks no nightly run has met the word "cents". A colleague wants to delete the code that reads it.',
    facts: [
      'The log keeps every message for a year.',
      'When an auditor asks, the payout program rereads months of it.',
    ],
    question: 'When can the old code go?',
    choices: [
      Choice(
        'delete-now',
        'Now. Every machine is updated, and three weeks of runs prove it.',
        verdict: Verdict.breaks,
        result: 'The next audit stops at "currency missing".',
        because:
            'The machines have moved on, but the log has not. It holds "cents" messages until next May.',
        onlyIf: 'an auditor asks about the months before 8 May',
      ),
      Choice(
        'after-next-audit',
        'After the next audit has been through all of last year.',
        verdict: Verdict.breaks,
        result: 'The audit after that one stops.',
        because:
            'An audit reads the old messages and leaves them where they are. A second auditor can ask for the same months.',
        onlyIf: 'another audit comes before next May',
      ),
      Choice(
        'convert-the-log',
        'Now, once the whole log is copied into a new one in the new shape.',
        verdict: Verdict.costs,
        result: 'The code goes. So does the original record.',
        because:
            'A year of messages is rewritten, and every program moves to the new log. The auditor has to trust your copy instead of what the machines sent.',
      ),
      Choice(
        'after-a-year',
        'Next May, once the oldest message left in the log has a currency.',
        verdict: Verdict.fits,
        result: 'Every audit works, before and after.',
        because:
            'By then the last "cents" message is over a year old and deleted. Look at the oldest one before you remove the code, since clean-up can run late.',
        picture: Bars(
          'Months since the last machine was updated',
          unit: 'months',
          bars: [
            Bar('Messages with "cents" remain', 0, 12, tone: Tone.bad),
            Bar('Only messages with currency', 12, 15, tone: Tone.good),
          ],
          limit: Limit('Three weeks of clean runs', 0.7),
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'organic-before-june',
      story:
          'In June a tea exporter added "organic: yes" or "organic: no" to its parcel messages. Its yearly report reads them all from the log. It shows no organic tea before June, although some farms have grown nothing else for years.',
      facts: [
        'Every message, old or new, names the farm.',
        'A list shows which farms were certified, with start and end dates. Certified farms send only organic tea.',
      ],
      question: 'How should the report read a parcel from before June?',
      choices: [
        Choice(
          'missing-means-no',
          'As "no", with a footnote that the field began in June.',
          verdict: Verdict.breaks,
          result: 'Organic parcels are still counted as ordinary.',
          because:
              'Nobody wrote "no" in those messages. The sender had no way to say either.',
        ),
        Choice(
          'certified-today',
          'As "yes" if the farm is certified today, and as "no" otherwise.',
          verdict: Verdict.breaks,
          result: 'Some ordinary tea is reported as organic.',
          because:
              'A farm certified in May also sent parcels in February, before it had the certificate.',
          onlyIf: 'a farm was certified partway through the year',
        ),
        Choice(
          'certified-that-day',
          'As unknown, and then look up the farm\'s certificate for that day.',
          verdict: Verdict.fits,
          result: 'The whole year is counted right.',
          because:
              'The message cannot answer, but it names the farm and the list has the dates. The next report can do the same without changing old messages.',
        ),
        Choice(
          'start-in-june',
          'Leave it out, and start the organic figures in June.',
          verdict: Verdict.costs,
          result: 'True figures for seven months of the year.',
          because:
              'Nothing is guessed. But buyers who ask about spring tea get no answer, and the list could have given one.',
        ),
      ],
    ),
    Scene(
      id: 'battery-in-field-four',
      story:
          'A scooter company\'s messages have numbered fields and no names. Field 4 was the speed until March, when it was removed. A developer now gives number 4 to the battery level. In a trial, the yearly report shows full scooters at 18% battery.',
      facts: [
        'The log keeps messages for two years, and several programs reread it.',
        'Speed goes from 0 to 25, battery from 0 to 100.',
      ],
      question: 'What do you change before the release?',
      choices: [
        Choice(
          'update-all-scooters',
          'Update every scooter first, and only then run the yearly report.',
          verdict: Verdict.breaks,
          result: 'Full scooters still show 18%.',
          because:
              'The 18 comes from February, when field 4 was a speed. Updating a scooter does not touch messages already in the log.',
        ),
        Choice(
          'split-by-value',
          'Read field 4 as a speed when it is 25 or less.',
          verdict: Verdict.breaks,
          result: 'A nearly empty scooter shows a speed of 18.',
          because:
              'Battery levels from 0 to 25 are real too, and they are the ones the company most needs to see.',
        ),
        Choice(
          'split-by-date',
          'Read field 4 as a speed before April, and as battery after.',
          verdict: Verdict.costs,
          result: 'The report is right in this program.',
          because:
              'Every other program that rereads the log needs the same rule. Whoever writes the next one has to be told about April.',
        ),
        Choice(
          'fresh-number',
          'Give the battery number 9, and mark 4 as never to be used again.',
          verdict: Verdict.fits,
          result: 'An old speed is never read as battery again.',
          because:
              'Field 4 means speed in every message that has it. In Protocol Buffers, "reserved" stops anyone from taking 4 again. Mark field 9 "optional", or old messages read as 0%.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Confluent: schema evolution and compatibility',
      'https://docs.confluent.io/platform/current/schema-registry/fundamentals/schema-evolution.html',
    ),
    Source(
      'Protocol Buffers: reusing field numbers',
      'https://protobuf.dev/programming-guides/proto3/#consequences',
    ),
    Source(
      'Apache Avro: schema resolution',
      'https://avro.apache.org/docs/1.12.0/specification/#schema-resolution',
    ),
  ],
);
