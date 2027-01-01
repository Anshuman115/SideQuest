import '../concepts/databases.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Customer', 'Main', 'Copy'];

const failoverLostWrite = Quest(
  title: 'Order confirmed, then gone',
  domain: Domain.data,
  level: 3,
  concept: databaseReplication,
  related: [readReplicaLag, acidTransactions],
  scene: Scene(
    id: 'failover-lost-write',
    story:
        'A customer orders ₹900 of groceries and sees "Order confirmed". One second later the main database\'s machine dies. A copy takes over, and the order is not in it.',
    facts: [
      'The main database confirms a save first, then sends it to two copies.',
      "The dead machine's disk may never come back. The copy that has received the most takes over.",
      'Saving an order may take a few milliseconds longer, but orders must keep coming in if one copy fails.',
    ],
    question: 'What would have saved this order?',
    choices: [
      Choice(
        'wait-for-one-copy',
        'Confirm an order only after at least one copy has it on disk.',
        verdict: Verdict.fits,
        result: 'The order survives the crash.',
        because:
            'No order is confirmed while it sits on one machine. Any copy that confirmed it, or has received even more, holds it when it takes over.',
        picture: Messages(
          'A copy has the order before the customer hears',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Order ₹900'),
            Signal(1, 2, 'Order ₹900'),
            Signal(2, 1, 'On disk', tone: Tone.good),
            Signal(1, 0, 'Order confirmed'),
            Signal.note(1, 'Machine dies', tone: Tone.bad),
            Signal.note(2, 'Takes over with it', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'wait-for-both-copies',
        'Confirm an order only after both copies have it on disk.',
        verdict: Verdict.costs,
        result: 'It survives. Either copy can now stall all orders.',
        because:
            'One extra machine already covers the loss of the main one. Needing both means that when either copy hangs or dies, no order can be confirmed.',
      ),
      Choice(
        'hourly-backup',
        'Back up the main database to separate storage every hour.',
        verdict: Verdict.breaks,
        result: 'The order is still gone.',
        because:
            'A backup holds what existed when it ran. This order was one second old, so it was only on the dead machine.',
      ),
      Choice(
        'faster-copies',
        'Give the copies a faster network so they trail less.',
        verdict: Verdict.breaks,
        result: 'Fewer orders vanish, but some still can.',
        because:
            'The gap gets shorter and stays open. The customer is still told "confirmed" while only one machine has the order.',
        onlyIf: 'the machine dies before the order reaches a copy',
        picture: Messages(
          'If the machine dies inside the gap',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Order ₹900'),
            Signal(1, 0, 'Order confirmed'),
            Signal.lost(1, 2, 'Order ₹900'),
            Signal.note(1, 'Machine dies', tone: Tone.bad),
            Signal.note(2, 'Takes over without it', tone: Tone.bad),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'If a confirmed write must not be lost, confirm it only after a second machine has it.',
  limit:
      'A confirmed order can still be lost if every machine that has it dies together. And while no copy can answer, no order gets confirmed.',
  alternative:
      'If losing the last second of orders only means calling a few customers, confirm without waiting. Saves are faster and a dead copy stops nothing.',
  why: [
    Explanation(
      'Why say "confirmed" when one machine had it?',
      'It is the usual default. PostgreSQL, for example, reports success once the main machine has saved, without waiting for any copy. A crash before the copy gets it loses it.',
    ),
    Explanation(
      'Which copy should take over after the crash?',
      'The one that has received the most. Copies can be a moment apart, and the one behind may lack an order the other has.',
    ),
    Explanation(
      'What does the wait cost?',
      'At least one trip to the copy and back for each order. A copy nearby adds little. One across an ocean adds a lot.',
    ),
  ],
  twist: Scene(
    id: 'confirming-copy-dies',
    story:
        "You set it up so copy A must confirm every order. Then copy A's disk fails. Every new order now hangs, although the main database and copy B are healthy.",
    facts: ['A confirmed order must still survive the main machine dying.'],
    question: 'How do you stop one dead copy halting all orders?',
    choices: [
      Choice(
        'either-copy-confirms',
        'Accept a confirmation from either copy, whichever answers first.',
        verdict: Verdict.fits,
        result: 'Orders flow, each on two machines.',
        because:
            'Copy B confirms while A is down. Whichever copy has received the most still holds every confirmed order. PostgreSQL calls this ANY 1.',
        picture: Holders('Copy A is dead, orders still confirm', [
          Holder('Main', ['Order 512']),
          Holder('Copy A', ['Disk failed'], tone: Tone.bad),
          Holder('Copy B', ['Order 512, confirmed'], tone: Tone.good),
        ]),
      ),
      Choice(
        'stop-waiting',
        'Stop waiting for copies until the disk is replaced.',
        verdict: Verdict.breaks,
        result: 'Orders flow, but a crash can lose them.',
        because:
            'You are back to one machine holding a confirmed order, at the moment you already have one machine less.',
        onlyIf: 'the main machine dies while waiting is off',
      ),
      Choice(
        'require-both',
        'Make copy B the one that must confirm, instead of A.',
        verdict: Verdict.costs,
        result: "Orders flow again, until B's disk fails.",
        because:
            'Then every order hangs again until someone changes the setting. You still depend on one particular copy.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'paid-sword-and-footsteps',
      story:
          'A game saves purchases and player positions in one database. A crash lost paid items. The team made every save wait for a distant copy, and now movement stutters.',
      facts: [
        'Positions are saved ten times a second and are stale almost at once.',
        'Waiting for the copy adds 40 ms to a save.',
        'A paid item must not disappear.',
      ],
      question: 'Which saves should wait for the copy?',
      choices: [
        Choice(
          'purchases-only',
          'Purchases only. Position saves carry on without waiting.',
          verdict: Verdict.fits,
          result: 'Paid items are safe. Movement is smooth.',
          because:
              'A lost position is replaced a tenth of a second later. A lost purchase is money taken for nothing, and it can bear 40 ms.',
        ),
        Choice(
          'every-save',
          'Every save, because any lost data is a bug.',
          verdict: Verdict.breaks,
          result: 'Movement still stutters.',
          because:
              'Nothing confirmed is lost, but players still pay 40 ms ten times a second to protect positions that nobody would miss.',
        ),
        Choice(
          'no-save',
          'None. Back up more often to cover the purchases.',
          verdict: Verdict.breaks,
          result: 'Paid items can vanish again.',
          because:
              'A purchase made after the last backup and not yet copied exists on one machine.',
          onlyIf: 'the main machine dies before the purchase is copied',
        ),
      ],
    ),
    Scene(
      id: 'flooded-server-room',
      story:
          "A clinic's database waits for a copy before confirming anything. Both machines sit in one basement room. A pipe bursts, floods the room and ruins both, along with the morning's test results.",
      facts: [
        'A confirmed record must survive the loss of a whole room.',
        'A link to another building adds about 5 ms to each save.',
      ],
      question: 'Where should the confirming copy go?',
      choices: [
        Choice(
          'other-building',
          'In another building. The main database still waits for it before confirming.',
          verdict: Verdict.fits,
          result: 'The records survive the flood.',
          because:
              'Every confirmed record is in two places that one pipe cannot reach. The price is about 5 ms a save.',
        ),
        Choice(
          'second-disk',
          'In another building, sent after the main database has confirmed.',
          verdict: Verdict.breaks,
          result: 'The last results can still be lost.',
          because:
              'Staff saw them confirmed while they existed only in the basement.',
          onlyIf: 'the room floods before the newest records are sent',
        ),
        Choice(
          'two-copies-same-room',
          'Keep it there, and add a second copy beside it.',
          verdict: Verdict.breaks,
          result: 'The flood takes all three machines.',
          because:
              'More machines in one room protect against machines failing, not against the room failing.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL: synchronous replication',
      'https://www.postgresql.org/docs/current/warm-standby.html',
    ),
  ],
);
