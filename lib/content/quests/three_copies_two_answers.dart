import '../concepts/databases.dart';
import '../concepts/distributed_systems.dart';
import '../concepts/interview_fundamentals.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['App', 'Server A', 'Server B', 'Server C'];

const threeCopiesTwoAnswers = Quest(
  title: 'Win, draw, win again',
  domain: Domain.data,
  level: 3,
  concept: quorumReadsWrites,
  related: [consistencyModels, databaseReplication, consensusAlgorithms],
  scene: Scene(
    id: 'three-copies-two-answers',
    story:
        'An arbiter corrects a chess game from a draw to a win, and the app says "Saved". She reloads the page three times. It shows a win, then a draw, then a win.',
    facts: [
      'Three servers each keep a copy. Today a save waits for one of them, and a page asks one.',
      'Any one server may be off for repairs. Saving and reading must carry on.',
      'A server that was off can take hours to catch up.',
      'Only the arbiter changes a game. Each save has a higher version number.',
    ],
    question: 'How many servers should a save wait for, and a page ask?',
    choices: [
      Choice(
        'save-three-read-one',
        'A save waits for all three. A page asks any one.',
        verdict: Verdict.breaks,
        result: 'Nobody can save during repairs.',
        because:
            'Every page would be right, because all three copies are. But a server that is off cannot confirm, so the save never finishes.',
        onlyIf: 'one server is off',
      ),
      Choice(
        'save-two-read-one',
        'A save waits for two. A page asks any one.',
        verdict: Verdict.breaks,
        result: 'The old draw still shows up.',
        because:
            'The third server may not have the win. A page that asks only that one has nothing to compare it with.',
        onlyIf: 'the page asks the server that missed the save',
        picture: Messages(
          'Server C was off during the save',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Win, version 2'),
            Signal(0, 2, 'Win, version 2'),
            Signal.lost(0, 3, 'Win, version 2'),
            Signal(1, 0, 'Stored'),
            Signal(2, 0, 'Stored'),
            Signal(0, 3, 'What is the result?'),
            Signal(3, 0, 'Draw, version 1', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'save-two-read-two',
        'A save waits for two. A page asks two and shows the higher version.',
        verdict: Verdict.fits,
        result: 'A win on every reload.',
        because:
            'Only one server can have missed the save, so at least one of any two has the win. Both jobs still work with one server off.',
        picture: Messages(
          'Server C was off, and the page asks B and C',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Win, version 2'),
            Signal(0, 2, 'Win, version 2'),
            Signal.lost(0, 3, 'Win, version 2'),
            Signal(1, 0, 'Stored'),
            Signal(2, 0, 'Stored'),
            Signal(0, 2, 'What is the result?'),
            Signal(0, 3, 'What is the result?'),
            Signal(2, 0, 'Win, version 2', tone: Tone.good),
            Signal(3, 0, 'Draw, version 1'),
          ],
        ),
      ),
      Choice(
        'save-one-read-three',
        'A save waits for one. A page waits for all three and shows the highest version.',
        verdict: Verdict.breaks,
        result: 'Pages stop loading during repairs.',
        because:
            'With all three answers, the win is always among them. With one server off, the third answer never comes.',
        onlyIf: 'one server is off',
      ),
    ],
  ),
  takeaway:
      'Make the servers that confirm a save plus the servers you ask add up to more than the number of copies.',
  limit:
      'This covers saves that finished. A save that reached one server and failed, or two people saving at the same moment, can still surprise you.',
  alternative:
      'If saving could wait until repairs end, save to all three and ask one. Pages would then cost half the reads.',
  why: [
    Explanation(
      'Why must the two groups share a server?',
      'Two that confirmed and two that you ask make four, and there are only three servers. At least one is in both groups. With one and two, or two and one, the sum is three and they can miss each other.',
    ),
    Explanation(
      'Does the database do the comparing?',
      'In Cassandra, yes. You set how many must answer each read and write, and it returns the newest value. It compares save times taken from clocks, so a clock that is wrong can make an old value win.',
    ),
    Explanation(
      'What does it cost?',
      'Each page now asks two servers instead of one, so reading does twice the work. It also waits for the slower of the two.',
    ),
  ],
  twist: Scene(
    id: 'not-saved-then-it-was',
    story:
        'The network stumbles during another correction, from a loss to a win. Only server A stores the win. The app needs two confirmations, gets one, and tells the arbiter "Not saved".',
    facts: [
      'The database does not undo a save that reached too few servers.',
      'All three servers can be reached again a minute later.',
    ],
    question: 'What should the app do about this save?',
    choices: [
      Choice(
        'leave-it-failed',
        'Leave the loss in place, since the save failed.',
        verdict: Verdict.breaks,
        result: 'The win turns up on its own.',
        because:
            'Server A still holds the higher version. A page that asks A and B shows a win. A page that asks B and C shows a loss.',
        onlyIf: 'a page asks server A',
        picture: Holders('After the failed save', [
          Holder('Server A', ['Win, version 3'], tone: Tone.bad),
          Holder('Server B', ['Loss, version 2']),
          Holder('Server C', ['Loss, version 2']),
        ]),
      ),
      Choice(
        'read-back-from-two',
        'Ask two servers what they have, and tell her that.',
        verdict: Verdict.breaks,
        result: 'It says loss, and later shows a win.',
        because:
            'B and C agree on the loss, so the app calls it settled. The win on server A is still there for a later page to find.',
        onlyIf: 'the app happens to ask B and C',
      ),
      Choice(
        'repeat-same-save',
        'Say it is not confirmed, and keep resending the same save.',
        verdict: Verdict.fits,
        result: 'A win on every reload, a minute later.',
        because:
            'Storing version 3 on server A again changes nothing. Once B or C has it too, any two servers include one with the win.',
      ),
      Choice(
        'save-the-loss-again',
        'Save the loss again with a higher version, then ask her to retry.',
        verdict: Verdict.costs,
        result: 'A steady loss, and her work to do twice.',
        because:
            'Version 4 beats the stray win once two servers have it. But every page then shows the wrong result until she types it again.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'two-vans-one-loading-bay',
      story:
          'Two delivery crews book the last loading bay for 14:00. Both looked, both saw it free, and both got "Booked". At 14:00 two vans arrive at one bay.',
      facts: [
        'Three servers keep each booking. A save waits for two, and a look asks two.',
        'The crews looked within the same second, before either had booked.',
        'Each server is off for repairs about an hour a month.',
      ],
      question: 'What stops the second booking?',
      choices: [
        Choice(
          'all-three-servers',
          'Have every save and every look wait for all three servers.',
          verdict: Verdict.breaks,
          result: 'Both crews still see a free bay.',
          because:
              'It was free on all three when they looked. The answer was right, and it was out of date a second later.',
        ),
        Choice(
          'look-again-after',
          "Look again after booking, and cancel if the other crew's name is there.",
          verdict: Verdict.breaks,
          result: 'Both crews find their own name.',
          because:
              'Crew one looks and sees itself. Then crew two saves over it, looks, and sees itself too.',
          onlyIf: 'crew one looks again before crew two saves',
        ),
        Choice(
          'one-server-per-bay',
          'Give each bay to one server, which takes its bookings one by one.',
          verdict: Verdict.costs,
          result: 'One booking. Some bays close for an hour a month.',
          because:
              "One server in charge sees the second booking arrive after the first. But nobody may decide for it while it is off, so its bays cannot be booked.",
        ),
        Choice(
          'store-only-if-free',
          'Store a booking only if two servers agree, in the same step, that the bay is free.',
          verdict: Verdict.fits,
          result: 'One "Booked", one "Already taken".',
          because:
              'Two groups of two always share a server, and it backs only one booking. Cassandra offers this as a lightweight transaction, at the price of extra messages.',
        ),
      ],
    ),
    Scene(
      id: 'exam-results-on-five-servers',
      story:
          'An exam board keeps every result on five servers. On results morning, one server was off for repairs. The other four were swamped, and pages took ten seconds.',
      facts: [
        'A save waits for three servers and a page asks three.',
        'At the peak, 40,000 pages a second are opened. A server can answer 25,000 questions a second.',
        'Only a few corrected results are saved each minute.',
        'One server may be off at any time. A page must show the latest saved result.',
      ],
      question: 'How do you stop it next year?',
      choices: [
        Choice(
          'three-and-two',
          'A save waits for three, and a page asks two.',
          verdict: Verdict.breaks,
          result: 'Some pages show an old result.',
          because:
              'Three and two make five, so they need not overlap. The two you ask can be the two that missed the save.',
          onlyIf: 'the page asks two servers that missed it',
        ),
        Choice(
          'four-and-two',
          'A save waits for four, and a page asks two.',
          verdict: Verdict.fits,
          result: '20,000 questions a second for each server.',
          because:
              '80,000 questions over four servers fit. Four and two make six, more than five, so pages are right. The few saves can wait for all four.',
        ),
        Choice(
          'five-and-one',
          'A save waits for all five, and a page asks one.',
          verdict: Verdict.breaks,
          result: 'Fast pages, but no new results.',
          because:
              'With one server off, a save can never collect five answers.',
          onlyIf: 'a server is off',
        ),
        Choice(
          'bigger-servers',
          'Keep three and three, and buy five servers that are twice as fast.',
          verdict: Verdict.costs,
          result: 'It holds. You pay all year for one day.',
          because:
              'With one off, four servers share 120,000 questions, 30,000 each. The new ones can answer 50,000. The rest of the year they are almost idle.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Apache Cassandra: Dynamo and tunable consistency',
      'https://cassandra.apache.org/doc/latest/cassandra/architecture/dynamo.html',
    ),
    Source(
      'DataStax: a failed write is not rolled back',
      'https://docs.datastax.com/en/cassandra-oss/3.x/cassandra/dml/dmlTransactionsDiffer.html',
    ),
    Source(
      'DataStax: lightweight transactions',
      'https://docs.datastax.com/en/cassandra-oss/3.x/cassandra/dml/dmlLtwtTransactions.html',
    ),
  ],
);
