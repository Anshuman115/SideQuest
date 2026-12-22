import '../concepts/distributed_systems.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Worker A', 'Lock', 'Worker B', 'Storage'];

const clockSkewLockTtl = Quest(
  title: 'The worker that woke up late',
  domain: Domain.reliability,
  level: 3,
  concept: fencingToken,
  related: [distributedLock],
  scene: Scene(
    id: 'clock-skew-lock-ttl',
    story:
        "A sailing club's bookings live in one file. A worker must take a lock before changing it. Worker A stopped for 40 seconds mid-job, then carried on. Every booking worker B had saved meanwhile was gone.",
    facts: [
      'The lock expires after 10 seconds, so a crashed worker cannot keep it.',
      'A worker can stall at any line of code, for longer than you expect.',
      'You can change the workers, the lock and the storage.',
    ],
    question: "What stops a late worker from wiping newer bookings?",
    choices: [
      Choice(
        'longer-lock',
        'Make the lock last 5 minutes instead of 10 seconds.',
        verdict: Verdict.breaks,
        result: 'Newer bookings are wiped again.',
        because:
            'A longer lock only moves the line. And when a worker does crash, nobody can change the file for five minutes.',
        onlyIf: 'a stall lasts more than five minutes',
      ),
      Choice(
        'renew-lock',
        'Worker A renews the lock every 3 seconds while it works.',
        verdict: Verdict.breaks,
        result: 'The lock still runs out, and A still writes.',
        because:
            'A stalled worker cannot renew anything. It wakes and can save the file before it learns that the lock has gone.',
        onlyIf: 'the whole worker stalls for over 10 seconds',
      ),
      Choice(
        'check-before-write',
        'Worker A checks it still holds the lock just before saving.',
        verdict: Verdict.breaks,
        result: "A saves its old file over B's bookings.",
        because:
            'The answer was true when A asked. A stall after the check leaves A acting on old news.',
        onlyIf: 'the stall falls between the check and the save',
        picture: Messages(
          'The stall comes right after the check',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Still mine?'),
            Signal(1, 0, 'Yes'),
            Signal.note(0, 'Stalls 40 s', tone: Tone.bad),
            Signal(1, 2, 'Lock is yours'),
            Signal(2, 3, "Save B's bookings"),
            Signal(0, 3, "Save A's old file", tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'numbered-lock',
        'Each lock gets a higher number, and storage refuses older numbers.',
        verdict: Verdict.fits,
        result: "A's save is refused. B's bookings stay.",
        because:
            "A's save carries 33. Storage has already accepted 34 from B, so it turns 33 away, however late it arrives.",
        picture: Messages(
          'Storage checks the number on each save',
          actors: _actors,
          signals: [
            Signal(1, 0, 'Lock, number 33'),
            Signal.note(0, 'Stalls 40 s', tone: Tone.bad),
            Signal(1, 2, 'Lock, number 34'),
            Signal(2, 3, 'Save with 34'),
            Signal(0, 3, 'Save with 33'),
            Signal(3, 0, 'Refused, 34 is newer', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'An expiring lock cannot stop a late worker. Have storage refuse any number older than one it has seen.',
  limit:
      'Storage must check the number itself. A printer or a payment company that cannot will still do what the late worker asks.',
  alternative:
      'If storage can refuse a save because the file changed since you read it, that check protects the file without numbers.',
  why: [
    Explanation(
      'Why does worker A not notice the stall?',
      'A long memory cleanup or a paused virtual machine stops every line of code, then carries on from the next one. Even if the worker checks the clock there, it can stall again right after.',
    ),
    Explanation(
      'Who hands out the number?',
      'The lock service, each time it grants the lock. With ZooKeeper, the ID of the transaction that created the lock node works, because it only goes up.',
    ),
    Explanation(
      'What if A wakes before B has saved?',
      'Storage has not seen 34 yet, so it takes 33, and B may then save over it. To close this, have storage note 34 when B first reads the file.',
    ),
  ],
  twist: Scene(
    id: 'numbered-lock-in-database',
    story:
        "The bookings now sit in a database row beside the last number accepted, 32. A's late save with 33 and B's save with 34 arrive at almost the same moment.",
    question: "Which way of saving leaves B's bookings in place?",
    choices: [
      Choice(
        'read-number-then-save',
        'Read the stored number. If yours is higher, save in a second step.',
        verdict: Verdict.breaks,
        result: "A's old bookings can land on top.",
        because:
            'A reads 32 and passes. B saves with 34. Then A saves anyway, because its check is already behind it.',
        onlyIf: 'B saves between the two steps of A',
        picture: Messages(
          'B saves between the two steps of A',
          actors: ['Worker A', 'Database', 'Worker B'],
          signals: [
            Signal(0, 1, 'Stored number?'),
            Signal(1, 0, '32'),
            Signal(2, 1, 'Save with 34'),
            Signal(0, 1, 'Save with 33', tone: Tone.bad),
            Signal.note(1, 'Now holds 33', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'save-if-higher',
        'Save in one statement that changes the row only if its number is lower than yours.',
        verdict: Verdict.fits,
        result: "B's bookings stay, whichever save arrives first.",
        because:
            'The database checks and changes the row in one step. If B is first, A changes nothing. If A is first, B saves over it.',
      ),
      Choice(
        'latest-time-wins',
        "Stamp each save with the worker's time, and keep the latest stamp.",
        verdict: Verdict.breaks,
        result: "A's old bookings can win.",
        because:
            'A stamps its save when it sends it. After a stall that is a late time, so old bookings carry the newest stamp.',
        onlyIf: 'A stalls before it stamps the save',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'match-score-rewound',
      story:
          "A match server's virtual machine freezes for two minutes. A second server takes over the match and saves new scores. The first wakes and saves its old score.",
      facts: [
        'A server owns a match through a lease that lasts 30 seconds.',
        'A referee can take a point back.',
      ],
      question: 'What keeps the old score out?',
      choices: [
        Choice(
          'wait-before-takeover',
          'The second server waits 30 more seconds before taking over.',
          verdict: Verdict.breaks,
          result: 'The old score still comes back.',
          because:
              'The first server was away for two minutes. It wakes long after the extra wait has ended.',
        ),
        Choice(
          'last-save-wins',
          'The score store refuses any score lower than the one it holds.',
          verdict: Verdict.breaks,
          result: 'A real correction is refused.',
          because:
              'The old score stays out. So does the lower score the referee just set.',
          onlyIf: 'a referee takes a point back',
        ),
        Choice(
          'lease-term-number',
          'The store records each takeover, and refuses saves from a replaced server.',
          verdict: Verdict.fits,
          result: 'The old score is refused.',
          because:
              'Each takeover gets a higher number. The store has seen 8, so it turns away a save sent under 7. Corrections from the new server still pass.',
          picture: Holders('When the first server wakes up', [
            Holder('First server', ['Lease number 7', 'An old score']),
            Holder('Score store', [
              'Highest number seen: 8',
              'Refuses 7',
            ], tone: Tone.good),
          ]),
        ),
      ],
    ),
    Scene(
      id: 'suggestions-built-twice',
      story:
          'A shop rebuilds its search suggestions each night. A lock lets one worker do it. Twice this year the lock expired mid-build, and a second worker built the same file again.',
      facts: [
        'Both builds read the same data, and each replaces the whole file at once.',
        'A spare build costs a few minutes of one machine.',
      ],
      question: 'What do you do about it?',
      choices: [
        Choice(
          'keep-the-lock',
          'Keep the lock as it is and accept a rare spare build.',
          verdict: Verdict.fits,
          result: 'Now and then, a few minutes are wasted.',
          because:
              'The lock is here to save work, not to protect data. Either build leaves the same correct file behind.',
        ),
        Choice(
          'add-numbers-anyway',
          'Add rising numbers to the lock and check them in storage.',
          verdict: Verdict.costs,
          result: 'The spare build still runs.',
          because:
              'Numbers can refuse a late save, but the work is already done by then. You build and test a check that protects nothing here.',
        ),
        Choice(
          'week-long-lock',
          'Make the lock last a week, so it cannot expire mid-build.',
          verdict: Verdict.breaks,
          result: 'No new suggestions for a week.',
          because:
              'A crashed worker never releases the lock, and every other worker waits for it to expire.',
          onlyIf: 'a worker crashes while it holds the lock',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Martin Kleppmann: How to do distributed locking',
      'https://martin.kleppmann.com/2016/02/08/how-to-do-distributed-locking.html',
    ),
  ],
);
