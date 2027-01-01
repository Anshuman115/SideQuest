import '../concepts/databases.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Move A', 'Stock', 'Move B'];

const twoTransfersWaitingForever = Quest(
  title: 'Three drills north, two saws south',
  domain: Domain.data,
  level: 2,
  concept: deadlock,
  related: [acidTransactions, retriesAndBackoff, longTransactions],
  scene: Scene(
    id: 'two-transfers-waiting-forever',
    story:
        'A tool rental chain moves stock between its shops. Most moves are saved at once. Now and then one hangs for a second and fails. It happens only when two shops send tools to each other at the same time.',
    facts: [
      'A move is one transaction. It takes tools off the sending shop\'s row, then adds them to the other.',
      'A changed row stays locked until its transaction ends.',
      'The 80 shops make most of their moves in the same hour.',
    ],
    question: 'How do you stop these moves failing?',
    choices: [
      Choice(
        'wait-thirty-seconds',
        'Let a move wait up to 30 seconds for a row before it fails.',
        verdict: Verdict.breaks,
        result: 'Nothing changes. One still fails after a second.',
        because:
            'Each waits for a row that the other gives back only when it is finished. The database notices and cancels one, long before the 30 seconds are over.',
        picture: Messages(
          'Shops 1 and 2 send to each other',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Lock shop 1'),
            Signal(2, 1, 'Lock shop 2'),
            Signal(0, 1, 'Lock shop 2'),
            Signal.note(0, 'Waits for B', tone: Tone.bad),
            Signal(2, 1, 'Lock shop 1'),
            Signal.note(2, 'Waits for A', tone: Tone.bad),
            Signal(1, 2, 'Cancelled', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'two-small-transactions',
        'Save the subtraction first, then add in a transaction of its own.',
        verdict: Verdict.breaks,
        result: 'Three drills leave one shop and arrive nowhere.',
        because:
            'No move holds two rows any more, so nothing hangs. But the first half is saved, and nothing makes the second half happen.',
        onlyIf: 'the server stops between the two',
      ),
      Choice(
        'lower-shop-first',
        'Change the shop with the lower number first, whichever way the tools go.',
        verdict: Verdict.fits,
        result: 'The second move waits a moment, then goes through.',
        because:
            'Both moves now want shop 1 first. One gets it. The other waits without holding any row, so it blocks nobody.',
        picture: Messages(
          'The same two moves, shop 1 first',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Lock shop 1'),
            Signal(2, 1, 'Lock shop 1'),
            Signal.note(2, 'Waits, holds nothing'),
            Signal(0, 1, 'Lock shop 2'),
            Signal.note(0, 'Saved', tone: Tone.good),
            Signal(1, 2, 'Shop 1 is free'),
            Signal(2, 1, 'Lock shop 2'),
            Signal.note(2, 'Saved', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'lock-whole-table',
        'Lock the whole stock table at the start of every move.',
        verdict: Verdict.costs,
        result: 'No failures. All 80 shops move one at a time.',
        because:
            'With a single lock, nobody can hold half of what they need. But moves between other shops, which were never in the way, now queue too, all in the same hour.',
      ),
    ],
  ),
  takeaway:
      'When a job locks more than one row, lock them in the same order in every job.',
  limit:
      'Every program has to follow it. One that locks the other way round brings the failures back, and so can a trigger that locks a row you did not think of.',
  alternative:
      'If one program takes all moves from a queue, one after another, two moves never meet. Then the order does not matter.',
  why: [
    Explanation(
      'Who decides which move fails?',
      'The database. When a move has waited one second, PostgreSQL by default checks whether the waiting goes round in a circle. If it does, it cancels one of the transactions. You cannot count on which one.',
    ),
    Explanation(
      'Would one UPDATE for both shops help?',
      'Not reliably. One statement still locks its rows one after another, in an order you did not choose. Lock them first with a SELECT that has ORDER BY and FOR UPDATE, and then change them.',
    ),
    Explanation(
      'Why does it happen so rarely?',
      'Both moves have to take their first row before either takes its second. That gap may last a few milliseconds. A test with one user never sees it, and a busy hour does.',
    ),
  ],
  twist: Scene(
    id: 'move-cancelled-once-a-week',
    story:
        "Your moves now lock in order. A supplier's program, which you may not change, does not. About once a week, the database cancels one of your moves with a deadlock error. By then the driver has already been texted.",
    facts: [
      'Your job texts the driver first, then runs the transaction.',
      'A cancelled transaction leaves no changes.',
      'Most moves run at five in the morning, when nobody is at work.',
    ],
    question: 'What should your job do about the error?',
    choices: [
      Choice(
        'repeat-the-statement',
        'Send the statement that failed once more, then carry on.',
        verdict: Verdict.breaks,
        result: 'The move is lost, or only half of it saved.',
        because:
            'The error ended the whole transaction, so the first change was undone too. PostgreSQL refuses anything more in it. MySQL can save the repeated half on its own.',
      ),
      Choice(
        'repeat-the-job',
        'Run the job again from the top, up to three times.',
        verdict: Verdict.costs,
        result: 'The stock is right. The driver gets two texts.',
        because:
            'The second try goes through, because the other program has moved on. But the text was never part of the transaction, so the cancel did not take it back.',
      ),
      Choice(
        'repeat-transaction-then-text',
        'Run the transaction again, up to three times. Text when it is saved.',
        verdict: Verdict.fits,
        result: 'One move and one text.',
        because:
            'The cancelled try left nothing behind, so starting over is safe. The driver hears only about a move that was saved.',
        picture: Messages(
          'The other program gets in the way once',
          actors: ['Job', 'Database', 'Driver'],
          signals: [
            Signal(0, 1, 'Move three drills'),
            Signal(1, 0, 'Cancelled', tone: Tone.bad),
            Signal(0, 1, 'Move three drills'),
            Signal(1, 0, 'Saved', tone: Tone.good),
            Signal(0, 2, 'Pick up three drills', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'repeat-transaction-text-first',
        'Run the transaction again, up to three times. Keep the text before it.',
        verdict: Verdict.costs,
        result: 'One text, now and then for a move that failed.',
        because:
            'The second try nearly always works. When all three are cancelled, the driver sets off for a move that is not in the books.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'two-cranes-stand-still',
      story:
          'Several times a week, both cranes at a recycling plant stop with a load in the air. An operator resets one of them, and both go on. Each load needs the belt and the press, which cranes reserve one after the other.',
      facts: [
        'Each crane reserves the nearer machine first. A stands by the belt, B by the press.',
        'A crane keeps both until its load is done.',
        'After a reset, the load has to be weighed again. That takes ten minutes.',
      ],
      question: 'What do you change in the control program?',
      choices: [
        Choice(
          'crane-b-waits',
          'Crane B waits five seconds before it reserves anything.',
          verdict: Verdict.breaks,
          result: 'They still stop, at other moments.',
          because:
              'The pause moves crane B\'s start. Crane A can still take the belt just after B has taken the press.',
          onlyIf: 'A takes the belt between B\'s two reservations',
        ),
        Choice(
          'belt-first-for-both',
          'Both cranes reserve the belt first, even when the press is nearer.',
          verdict: Verdict.fits,
          result: 'One crane waits. Neither gets stuck.',
          because:
              'Whoever has the belt can always get the press in the end. The other crane waits before it has reserved anything.',
        ),
        Choice(
          'reset-after-two-minutes',
          'A crane that has waited for two minutes resets itself.',
          verdict: Verdict.costs,
          result: 'Nobody walks over. Loads are still weighed twice.',
          because:
              'The cranes free themselves, after two minutes of standing still and ten of weighing, several times a week.',
        ),
        Choice(
          'one-crane-at-a-time',
          'Only one crane may handle a load at any moment.',
          verdict: Verdict.costs,
          result: 'They never get stuck. Much of the time, one idles.',
          because:
              'Crane B could swing its load over while A uses the press. Now it has to wait for A to finish everything.',
        ),
      ],
    ),
    Scene(
      id: 'penalty-points-same-licence',
      story:
          'Two inspectors add penalty points to the same fishing licence at the same moment. Both requests hang for a second. Then one of them fails. They touch no other row.',
      facts: [
        'Each request reads the points with a shared lock, adds its own, and saves.',
        'Many requests can share that lock. Saving needs the row alone.',
        'Points from both inspectors must count.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'licences-in-order',
          'Lock licences in the order of their numbers.',
          verdict: Verdict.breaks,
          result: 'It fails as before.',
          because:
              'There is only one licence, so there is nothing to put in order. Each request holds the shared lock and waits for the other to let go.',
        ),
        Choice(
          'read-without-lock',
          'Read the points without taking a lock.',
          verdict: Verdict.breaks,
          result: 'Both save. One inspector\'s points are gone.',
          because:
              'Both add to the same old number. The second save then overwrites the first.',
          onlyIf: 'both read before either one saves',
        ),
        Choice(
          'own-lock-from-start',
          'Take a lock only one request can hold, then read the points.',
          verdict: Verdict.fits,
          result: 'The second waits, then adds to the new number.',
          because:
              'Only one request gets past the first step. PostgreSQL calls this SELECT FOR UPDATE. If adding is all you do, a single UPDATE takes such a lock by itself.',
        ),
        Choice(
          'run-failed-again',
          'Keep the locks, and run a failed request again.',
          verdict: Verdict.costs,
          result: 'All points count. Some inspectors wait a second more.',
          because:
              'The second try finds the row free and reads the new number. Each clash still costs a wait and a cancelled request.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL: deadlocks and row locks',
      'https://www.postgresql.org/docs/current/explicit-locking.html',
    ),
    Source(
      'PostgreSQL: retrying failed transactions',
      'https://www.postgresql.org/docs/current/mvcc-serialization-failure-handling.html',
    ),
    Source(
      'PostgreSQL: when it checks for a deadlock',
      'https://www.postgresql.org/docs/current/runtime-config-locks.html',
    ),
  ],
);
