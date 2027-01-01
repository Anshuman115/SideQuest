import '../concepts/databases.dart';
import '../concepts/distributed_systems.dart';
import '../concepts/messaging.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Coordinator', 'Store', 'Clinic'];

const bothDatabasesOrNeither = Quest(
  title: 'Ten vials out, none in',
  domain: Domain.data,
  level: 3,
  concept: twoPhaseCommit,
  related: [sagaPattern, transactionalOutbox, acidTransactions],
  scene: Scene(
    id: 'both-databases-or-neither',
    story:
        "A courier hands a clinic 10 vials of ketamine from the vet network's central store. The store's database says 10 went out. The clinic's says none came in. A server had crashed between the two saves.",
    facts: [
      'You run both databases, in the same building.',
      "The clinic's database refuses vials that would put its safe over the legal limit.",
      'Each confirmed entry goes straight to the drug inspector. A false one means a fine.',
    ],
    question: 'How do you record a handover so that both databases agree?',
    choices: [
      Choice(
        'store-first-add-back',
        'Save in the store first. If the clinic refuses, add the 10 back.',
        verdict: Verdict.breaks,
        result: 'The inspector receives a false entry.',
        because:
            'The store confirms before anyone has asked the clinic. Adding 10 back is a second entry, and the false one has already been sent. A crash between the saves also does what it did before.',
        onlyIf: 'the clinic refuses, or a server crashes between the saves',
      ),
      Choice(
        'delivery-note',
        'Save the 10 and a delivery note together. A worker retries the note until it is accepted.',
        verdict: Verdict.breaks,
        result: 'The clinic refuses the note, again and again.',
        because:
            'A crash can no longer lose the note. But the store has already reported 10 vials gone, and the clinic will not take them.',
        onlyIf: "the clinic's safe would go over its limit",
        picture: Messages(
          'The clinic has room for only 4 more',
          actors: ['Store', 'Worker', 'Clinic'],
          signals: [
            Signal.note(0, '10 out, confirmed'),
            Signal(0, 1, 'Note: 10 to clinic'),
            Signal(1, 2, 'Add 10'),
            Signal(2, 1, 'No, over the limit', tone: Tone.bad),
            Signal(1, 2, 'Add 10'),
            Signal(2, 1, 'No, over the limit', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'ask-room-then-save',
        'Ask the clinic if it has room. If yes, save in both, one after the other.',
        verdict: Verdict.breaks,
        result: 'Sometimes it is still 10 out and none in.',
        because:
            'The answer was true when it was given, and nothing holds the room. A crash between the two saves also does what it did before.',
        onlyIf: 'another delivery takes the room, or a server crashes',
      ),
      Choice(
        'both-promise-first',
        'Have both hold the entry as pending. Confirm only once both have accepted.',
        verdict: Verdict.fits,
        result: 'Both have the entry, or neither does.',
        because:
            'Either side can still refuse while the entry is pending, and the inspector has seen nothing yet. A side that has accepted may no longer back out, so both can be confirmed.',
        picture: Messages(
          'Both accept, then both are told',
          actors: _actors,
          signals: [
            Signal(0, 1, '10 out. Can you?'),
            Signal(0, 2, '10 in. Can you?'),
            Signal(1, 0, 'Yes, held as pending'),
            Signal(2, 0, 'Yes, held as pending'),
            Signal.note(0, 'Two yeses', tone: Tone.good),
            Signal(0, 1, 'Confirm'),
            Signal(0, 2, 'Confirm'),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'When two databases must change together and either may refuse, get a promise from both before you confirm either.',
  limit:
      'If the server in charge dies after a promise, both databases are left waiting. Outside companies rarely let you hold an entry in their database this way.',
  alternative:
      'If both registers could live in one database, one ordinary transaction would do the whole job, with no promises to keep.',
  why: [
    Explanation(
      'What does a database promise when it says yes?',
      'That it will not refuse later. It checks its own rules first, such as the limit on the safe, and says yes only if none of them is broken. PostgreSQL has a command for this step, PREPARE TRANSACTION.',
    ),
    Explanation(
      'Do both change at the same instant?',
      'No. Each confirms when the message reaches it. Someone who reads both databases in that short gap can see the store changed and the clinic not yet.',
    ),
    Explanation(
      'Can my app call PREPARE TRANSACTION itself?',
      'The PostgreSQL manual says it probably should not. The command is meant for a transaction manager, a program that sees every pending transaction through to the end. Without one, the manual says to leave the feature off, as it is by default.',
    ),
  ],
  twist: Scene(
    id: 'coordinator-dies-mid-transfer',
    story:
        "The clinic's database has promised to take 10 vials. Then the coordinator dies. The ketamine row stays locked, and a vet cannot record the vial she has just used.",
    facts: [
      'The coordinator writes its decision to disk before it tells anyone.',
      'Another server can reach that disk within five minutes. Repairing the dead one takes a day.',
      "The clinic's database does not know what the store's has done.",
    ],
    question: 'How does the ketamine row get unlocked?',
    choices: [
      Choice(
        'clinic-cancels-alone',
        'The clinic cancels on its own after a minute without news.',
        verdict: Verdict.breaks,
        result: '10 out and none in, once more.',
        because:
            "The store may have heard \"confirm\" just before the coordinator died. The clinic cannot tell, and it had promised to wait.",
        onlyIf: 'the store was already told to confirm',
      ),
      Choice(
        'clinic-confirms-alone',
        'The clinic confirms on its own, because it has already said yes.',
        verdict: Verdict.breaks,
        result: 'The same 10 vials are in both databases.',
        because:
            "The clinic's yes was only one of two. If the store said no, its 10 vials never left.",
        onlyIf: 'the store had refused',
      ),
      Choice(
        'spare-reads-decision',
        'Start a second coordinator, and let it finish what the first one began.',
        verdict: Verdict.fits,
        result: 'Both agree, five minutes later.',
        because:
            "It looks at the first one's disk. If \"confirm\" is there, both confirm. If it is not, then nobody was ever told to confirm, and both can cancel.",
        picture: Messages(
          'The store had already heard the decision',
          actors: ['Second', 'Store', 'Clinic'],
          signals: [
            Signal.note(1, 'Already confirmed'),
            Signal.note(2, 'Waiting, row locked', tone: Tone.bad),
            Signal.note(0, 'Disk says: confirm'),
            Signal(0, 1, 'Confirm'),
            Signal(0, 2, 'Confirm'),
            Signal.note(2, 'Row unlocked', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'wait-for-repair',
        'Leave it locked until the dead server has been repaired.',
        verdict: Verdict.costs,
        result: 'Both agree, a day later.',
        because:
            'The decision is safe on its disk. Until then the clinic writes its ketamine use on paper.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'barley-swapped-for-rye',
      story:
          'Two seed vaults swap 200 barley seeds for 200 rye. A server asks both databases "Can you?" and hears yes twice. It tells both to save. North does. South answers "Not enough rye left".',
      facts: [
        'To answer, a database looks at its stock. Staff take out seeds all day.',
        'The database servers restart now and then.',
        'The line between the vaults fails a few times a year. Staff must still be able to work.',
      ],
      question: 'How do you stop half a swap?',
      choices: [
        Choice(
          'yes-held-in-memory',
          'After saying yes, a database blocks those seeds in memory until told.',
          verdict: Verdict.breaks,
          result: 'Half a swap, less often.',
          because:
              'A restart wipes the block. Someone takes the rye, and the save order comes for seeds that are gone.',
          onlyIf: 'a database restarts, and someone then takes the rye',
        ),
        Choice(
          'yes-written-to-disk',
          'Before saying yes, save the swap to disk and lock those seeds.',
          verdict: Verdict.fits,
          result: 'After a yes, the rye is still there.',
          because:
              'Staff cannot take locked seeds, and a restart finds the swap on disk. If South has too little rye, it says no before North has changed anything.',
        ),
        Choice(
          'answer-again-quickly',
          'Ask both a second time, right before telling them to save.',
          verdict: Verdict.breaks,
          result: 'South can still refuse after North has saved.',
          because:
              'The gap is shorter, but it is still there. Nothing keeps the rye in place after the second yes.',
          onlyIf: 'someone takes the rye in that gap',
        ),
        Choice(
          'one-stock-database',
          "Move both vaults' stock into one database, in the north vault.",
          verdict: Verdict.breaks,
          result: 'Staff in the south cannot work.',
          because:
              'One transaction covers both kinds of seed, so half a swap cannot happen. But with the line down, the south cannot reach its own stock.',
          onlyIf: 'the line between the vaults fails',
        ),
      ],
    ),
    Scene(
      id: 'chess-results-missing-from-ratings',
      story:
          'After each game, a chess federation saves the result in one database and adds it to the ratings in another. Every Sunday some results never reach the ratings.',
      facts: [
        'The ratings database is closed for an hour on Sundays, while games are played.',
        'Arbiters must be able to save a result at any time.',
        'Ratings accept any valid result, and count the same result only once.',
        'Players hope to see their new rating the same evening.',
      ],
      question: 'How do you get every result into the ratings?',
      choices: [
        Choice(
          'confirm-both-together',
          'Have both databases promise first, then confirm the result in both.',
          verdict: Verdict.breaks,
          result: 'No results can be saved for an hour.',
          because:
              'A closed database promises nothing, so each Sunday the arbiters are turned away for an hour.',
        ),
        Choice(
          'result-with-send-mark',
          'Save each result with a "not sent" mark. A worker sends marked ones until accepted.',
          verdict: Verdict.fits,
          result: 'All results arrive once the ratings reopen.',
          because:
              'The mark is saved with the result, so none is forgotten. The ratings never refuse, so there is nothing to take back.',
        ),
        Choice(
          'three-more-tries',
          'Save the result, then try the ratings up to four times, a minute apart.',
          verdict: Verdict.breaks,
          result: 'Most results from that hour are still missing.',
          because:
              'Four tries are over within minutes, and the ratings are closed for an hour. Then the server gives up and nothing remembers the result.',
        ),
        Choice(
          'nightly-copy',
          'Each night, send all results of the day to the ratings again.',
          verdict: Verdict.costs,
          result: 'Complete ratings, but only the next morning.',
          because:
              'Repeats count once, so nothing is counted twice. Players wait until morning for their new rating.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL: PREPARE TRANSACTION',
      'https://www.postgresql.org/docs/current/sql-prepare-transaction.html',
    ),
  ],
);
