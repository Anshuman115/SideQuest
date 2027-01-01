import '../concepts/messaging.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Program', 'Kafka', 'Billing'];

const countedTwiceAfterACrash = Quest(
  title: '300 fees after the crash',
  domain: Domain.queues,
  level: 3,
  concept: exactlyOnceSemantics,
  related: [kafka, atLeastOnceDelivery, idempotency],
  scene: Scene(
    id: 'counted-twice-after-a-crash',
    story:
        'A program reads electricity trades from a log, 300 at a time. It writes a fee for each to another log, then saves the place it has read up to. After a crash on Tuesday, 300 trades were billed twice.',
    facts: [
      'The trades, the fees and the saved place are all in Kafka.',
      'Billing reads the fees. You can change its settings, but its code belongs to a vendor.',
      'A missing fee is as bad as a double one.',
    ],
    question: 'What stops a crash from doubling or losing fees?',
    choices: [
      Choice(
        'place-first',
        'Save the place first, then write the 300 fees.',
        verdict: Verdict.breaks,
        result: '300 trades are never billed.',
        because:
            'After the restart, the program carries on after those trades. Nothing tells it that their fees are missing.',
        onlyIf: 'it crashes between the two steps',
        picture: Messages(
          'A crash after saving the place',
          actors: _actors,
          signals: [
            Signal(1, 0, 'Trades 1 to 300'),
            Signal(0, 1, 'Place: 300'),
            Signal.note(0, 'Crashes and restarts', tone: Tone.bad),
            Signal(1, 0, 'Trades 301 to 600'),
            Signal(0, 1, 'Fees 301 to 600'),
            Signal(1, 2, 'Fees 301 to 600'),
            Signal.note(2, 'Never gets 1 to 300', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'fees-then-place',
        'Write the fees in one transaction, then save the place. Have billing read only finished ones.',
        verdict: Verdict.breaks,
        result: '300 trades are billed twice again.',
        because:
            'The fees are finished, so billing has them. The place was never saved, so the restart reads the same trades and writes their fees again.',
        onlyIf: 'it crashes after the transaction and before the save',
      ),
      Choice(
        'drop-resent-messages',
        'Rely on Kafka\'s setting that drops a message the writer has sent twice.',
        verdict: Verdict.breaks,
        result: '300 trades are billed twice again.',
        because:
            'That setting is on by default, and covers a resend after a lost reply. After a restart, the program works out the fees afresh, and Kafka takes them as new messages.',
        onlyIf: 'it crashes between the two steps',
      ),
      Choice(
        'one-transaction',
        'Write fees and place in one transaction. Have billing read only finished ones.',
        verdict: Verdict.fits,
        result: 'Billing sees one fee for every trade.',
        because:
            'The crash leaves a transaction unfinished, so billing never sees those 300 fees. The restart cancels it and reads the same trades again.',
        picture: Messages(
          'A crash halfway through the transaction',
          actors: _actors,
          signals: [
            Signal(1, 0, 'Trades 1 to 300'),
            Signal(0, 1, 'Fees 1 to 300'),
            Signal.note(0, 'Crashes and restarts', tone: Tone.bad),
            Signal(0, 1, 'Cancel what I left open'),
            Signal(1, 0, 'Trades 1 to 300'),
            Signal(0, 1, 'Fees, place 300, finish', tone: Tone.good),
            Signal(1, 2, 'Fees 1 to 300, once', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Save the output and the place you read up to in one step. Anything outside that step can happen twice.',
  limit:
      'The transaction ends where Kafka ends. If billing takes a fee from a trader\'s account and crashes before it saves its own place, it can take that fee twice.',
  alternative:
      'If you can change the program that reads the fees, give each fee its trade\'s ID and have the reader skip IDs it has seen. That works outside Kafka too.',
  why: [
    Explanation(
      'Can Kafka not deliver each trade only once?',
      'A program can crash after doing the work and before saying so. After the restart nobody knows which it was, so the trades are read again. What can be made to count once is the result.',
    ),
    Explanation(
      'Why does billing need a new setting?',
      'The unfinished fees are already in the log, and by default Kafka readers are given them. With isolation.level set to read_committed, billing gets only fees from finished transactions.',
    ),
    Explanation(
      'What does it cost?',
      'Billing gets no fee until its transaction finishes, so it waits for all 300. A transaction left open also holds back later fees in the same part of the log. By default Kafka cancels it after one minute.',
    ),
  ],
  twist: Scene(
    id: 'fee-emails-sent-twice',
    story:
        'The program now also emails each trader about their fee as it works through a batch of 300. After a crash, 212 traders got that email twice. Billing saw every fee once.',
    facts: [
      'The email company cannot tell a repeat from a new email.',
      'Every trader must get the email within the hour.',
      'On a bad day, sending one email takes five seconds.',
    ],
    question: 'Where should the emails be sent from?',
    choices: [
      Choice(
        'inside-transaction',
        'From inside the Kafka transaction, so that a crash cancels them too.',
        verdict: Verdict.breaks,
        result: 'Up to 300 traders get it twice again.',
        because:
            'Kafka can cancel its own messages. An email that has left stays sent, and the restart sends it again with the rest of the batch.',
        onlyIf: 'it crashes before the transaction finishes',
      ),
      Choice(
        'after-the-commit',
        'From the same program, as soon as the batch\'s transaction has finished.',
        verdict: Verdict.breaks,
        result: 'Some traders are never emailed.',
        because:
            'The transaction has already saved the place. After the restart the program takes the next batch, and nothing goes back for the emails that had not left.',
        onlyIf: 'it crashes before the last email has left',
        picture: Messages(
          'A crash after 212 emails',
          actors: ['Program', 'Kafka', 'Email firm'],
          signals: [
            Signal(0, 1, 'Fees, place 300, finish'),
            Signal(0, 2, 'Emails 1 to 212'),
            Signal.note(0, 'Crashes and restarts', tone: Tone.bad),
            Signal(1, 0, 'Trades 301 to 600'),
            Signal.note(2, 'Never gets 213 to 300', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'one-trade-per-transaction',
        'From the same program, with one trade and its email in each transaction.',
        verdict: Verdict.costs,
        result: 'One repeat at most. Billing waits up to 25 minutes.',
        because:
            'Each fee now waits for the emails before it. For a batch of 300 at five seconds each, that is 1,500 seconds.',
        onlyIf: 'the email company is slow that day',
      ),
      Choice(
        'second-program',
        'From a second program that reads finished fees and saves its place after each email.',
        verdict: Verdict.fits,
        result: 'Everyone is emailed. A crash repeats one at most.',
        because:
            'It has a place of its own, so it goes on where its emails stopped. A slow email company holds up this program and leaves billing alone.',
        picture: Messages(
          'The second program crashes after email 212',
          actors: ['Kafka', 'Mailer', 'Email firm'],
          signals: [
            Signal(0, 1, 'Fees 1 to 300'),
            Signal(1, 2, 'Emails 1 to 212'),
            Signal.note(1, 'Crashes, place is 211', tone: Tone.bad),
            Signal(0, 1, 'Fees 212 to 300'),
            Signal(1, 2, 'Email 212 again'),
            Signal(1, 2, 'Emails 213 to 300', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'depot-returns-copied-twice',
      story:
          'A recycling firm copies bottle returns from its depot\'s Kafka to head office\'s Kafka, 500 at a time. Each batch is one transaction. Then the program saves its place at the depot. After a crash, head office has 500 returns twice.',
      facts: [
        'These are two separate Kafka clusters, and a transaction works within one.',
        'Nine programs at head office read the returns. All of them skip unfinished transactions.',
      ],
      question: 'What stops a crash from copying returns twice?',
      choices: [
        Choice(
          'depot-place-first',
          'Save the place at the depot first, then copy the batch.',
          verdict: Verdict.breaks,
          result: '500 returns never reach head office.',
          because:
              'The restart carries on after returns that were never copied.',
          onlyIf: 'it crashes between the two steps',
        ),
        Choice(
          'depot-transaction',
          'Save the place at the depot in a transaction of its own.',
          verdict: Verdict.breaks,
          result: '500 returns arrive twice again.',
          because:
              'Now there are two transactions, one in each cluster. The first can finish without the second.',
          onlyIf: 'it crashes between the two transactions',
        ),
        Choice(
          'place-at-head-office',
          'Save the place at head office, in the same transaction as the returns.',
          verdict: Verdict.fits,
          result: 'Every return arrives once.',
          because:
              'After a crash, the program asks head office how far it got and starts reading the depot from there. Returns and place were saved together or not at all.',
        ),
        Choice(
          'readers-skip-repeats',
          'Give every return an ID, and have each reader skip IDs it has seen.',
          verdict: Verdict.costs,
          result: 'The counts are right, after nine changes.',
          because:
              'The repeats still arrive. All nine programs have to remember IDs, and so does the tenth when someone writes it.',
        ),
      ],
    ),
    Scene(
      id: 'storeroom-humidity-repeats',
      story:
          'Sensors in a tea warehouse send messages such as "room 3 is at 62%". A program writes each number over the room\'s last one, then saves its place. After a crash it goes through ten seconds of messages again.',
      facts: [
        'A wall screen shows the current number for each room. Nobody uses the old ones.',
        'The screen may be up to 30 seconds behind.',
        'A sensor sends only when its room changes, sometimes hours apart.',
      ],
      question: 'What should change?',
      choices: [
        Choice(
          'add-a-transaction',
          'Save the numbers and the place together, in one transaction.',
          verdict: Verdict.costs,
          result: 'The screen looks the same as before.',
          because:
              'It removes a repeat nobody could see. From now on, everyone who changes the program has to keep the two saves together.',
        ),
        Choice(
          'save-place-early',
          'Save the place before writing the numbers.',
          verdict: Verdict.breaks,
          result: 'A room keeps showing an old number.',
          because:
              'Its message is skipped, and the number stays wrong until that room\'s sensor sends another.',
          onlyIf: 'it crashes between the two steps',
        ),
        Choice(
          'leave-it',
          'Nothing. Let it go through those ten seconds again.',
          verdict: Verdict.fits,
          result: 'Every room ends on the right number.',
          because:
              'Writing 62% twice leaves 62%. For a moment a room can show a number from ten seconds ago, and the screen allows 30.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Apache Kafka: message delivery semantics and transactions',
      'https://kafka.apache.org/44/design/design/',
    ),
    Source(
      'Apache Kafka: isolation.level',
      'https://kafka.apache.org/44/configuration/consumer-configs/',
    ),
    Source(
      'Apache Kafka: enable.idempotence and transaction.timeout.ms',
      'https://kafka.apache.org/44/configuration/producer-configs/',
    ),
  ],
);
