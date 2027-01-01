import '../concepts/distributed_systems.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const _servers = ['Server 1', 'Database', 'Server 2'];

const twoPeopleRunTheSameImport = Quest(
  title: 'Every bout is listed twice',
  domain: Domain.reliability,
  level: 2,
  concept: distributedLock,
  related: [fencingToken, idempotency],
  scene: Scene(
    id: 'two-people-run-the-same-import',
    story:
        "Ilse and Bongani both import Saturday's bouts into the chess boxing league's website. They click within a minute of each other. Now every bout is listed twice, and the rankings are nonsense.",
    facts: [
      'The website refuses to start an import while another is running. For two years that worked.',
      'In spring it moved from one server to three, sharing one database.',
      'A few times a year a server restarts in the middle of an import.',
      'One import after another does no harm. The second replaces what the first wrote.',
    ],
    question: 'How do you keep it to one import at a time?',
    choices: [
      Choice(
        'grey-out-the-button',
        'Grey out the Import button for ten minutes after a click.',
        verdict: Verdict.breaks,
        result: "Bongani's button still works.",
        because:
            "It goes grey on Ilse's screen. Bongani opened the page before she clicked, and nothing tells his copy of it.",
      ),
      Choice(
        'running-mark',
        'Mark "running" in the database if nobody has, and clear it at the end.',
        verdict: Verdict.breaks,
        result: 'One restart, and nobody can import again.',
        because:
            'Two clicks are now safe. But a server that restarts halfway never clears its mark. It says "running" until someone edits the database by hand.',
        onlyIf: 'a server restarts during an import',
        picture: Messages(
          'If server 1 restarts halfway',
          actors: _servers,
          signals: [
            Signal(0, 1, 'Mark it "running"'),
            Signal(1, 0, 'Done'),
            Signal.note(0, 'Restarts', tone: Tone.bad),
            Signal(2, 1, 'Mark it "running"'),
            Signal(1, 2, 'Someone already has', tone: Tone.bad),
            Signal.note(2, 'Refuses, every time', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'lock-on-the-connection',
        'Take a lock in the database that lasts while your connection is open.',
        verdict: Verdict.fits,
        result: 'Ilse imports. Bongani is told to wait.',
        because:
            'All three servers ask the same database, and it gives the lock to one. If that server restarts, its connection closes and the lock is free again.',
        picture: Messages(
          'If server 1 restarts halfway',
          actors: _servers,
          signals: [
            Signal(0, 1, 'The import lock?'),
            Signal(1, 0, 'It is yours'),
            Signal(2, 1, 'The import lock?'),
            Signal(1, 2, 'Taken', tone: Tone.good),
            Signal.note(0, 'Restarts', tone: Tone.bad),
            Signal.note(1, 'Connection gone, frees it', tone: Tone.good),
            Signal(2, 1, 'The import lock?'),
            Signal(1, 2, 'It is yours', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'server-for-imports',
        'Add a fourth server that does nothing but run imports.',
        verdict: Verdict.costs,
        result: 'One at a time. The new server mostly sits idle.',
        because:
            'The old check works again, because every click meets the same server. You now pay for one more machine and keep it updated, for a few minutes of work a week.',
      ),
    ],
  ),
  takeaway:
      'Keep a lock where every machine can see it, and make sure it frees itself when its holder dies.',
  limit:
      'If a machine loses power, the database can take a long time to notice, and holds the lock until then. A pooler that shares connections per transaction also breaks this lock.',
  alternative:
      'A website that fits on one server needs no shared lock. A check in its own memory is enough, as it was here for two years.',
  why: [
    Explanation(
      'Why did the old check work for two years?',
      "It was a variable in the server's memory. With one server, every click met the same variable. With three, Ilse's click reached one server and Bongani's another, and each found its own variable empty.",
    ),
    Explanation(
      'What if the connection drops but the import carries on?',
      'Have the import write over the same connection, in one transaction. Then losing the lock also stops the writing, and the half import is undone. Emails or files sent elsewhere would not be stopped this way.',
    ),
    Explanation(
      'How does the database notice a dead machine?',
      'When a program stops, its machine closes the connection. A machine without power says nothing. PostgreSQL then relies on keepalive messages, timed by the operating system unless you set them. That can mean hours.',
    ),
    Explanation(
      'What is this lock called?',
      'In PostgreSQL, an advisory lock. Your code picks a number and locks that. The database does not know what the number stands for.',
    ),
  ],
  twist: Scene(
    id: 'lock-deleted-by-the-wrong-import',
    story:
        "The lock now lives in Redis, where it expires after 20 minutes. Ilse's import takes 25. At minute 20 Bongani's starts. At minute 25 hers ends and deletes the lock, and a third import starts beside his.",
    facts: [
      'Each import writes its own random value into the lock.',
      'Most imports take three minutes.',
    ],
    question: 'How should an import let go of the lock?',
    choices: [
      Choice(
        'let-it-expire',
        'Leave it alone, and let the 20 minutes run out.',
        verdict: Verdict.costs,
        result: 'No third import. Everyone waits far longer.',
        because:
            "Nobody can delete Bongani's lock by mistake. But a three minute import now keeps the next person waiting for another 17.",
      ),
      Choice(
        'read-then-delete',
        'Read the lock, and if it holds your own value, delete it.',
        verdict: Verdict.breaks,
        result: "It can still delete Bongani's lock.",
        because:
            'The value was Ilse\'s when her import looked. By the time the delete reaches Redis, the lock can be his. This is rare, and very hard to find later.',
        onlyIf: 'the lock expires between the read and the delete',
      ),
      Choice(
        'delete-if-still-mine',
        'Send Redis one command: delete this only if it holds your value.',
        verdict: Verdict.fits,
        result: "Redis finds Bongani's value and leaves it.",
        because:
            'Redis checks and deletes in one step, so nothing can happen in between. Before Redis 8.4 this takes a short script. The overlap at minute 20 still needs its own fix, such as renewing the lock.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'two-clubs-win-the-ham',
      story:
          'After each bingo night, a server draws one club to win a ham. The server that gets the "draw" lock picks the winner. On Thursday the team releases a version that calls it "ham-draw". Two clubs win.',
      facts: [
        'Ten servers are updated one after another, which takes 20 minutes.',
        'Bingo nights end at different times. Every server tries each draw that has no winner yet.',
        'Next month the lock gets another new name.',
      ],
      question: "How should the team release next month's change?",
      choices: [
        Choice(
          'update-much-faster',
          'Update all ten servers within one minute, so that old and new hardly overlap.',
          verdict: Verdict.breaks,
          result: 'Fewer second hams. Still some.',
          because:
              'For that minute, an old server and a new one can each hold a lock. They ask for different names, so neither gets in the way of the other.',
          onlyIf: 'a bingo night ends during that minute',
        ),
        Choice(
          'stop-all-first',
          'Stop all ten servers, then start them all with the new version.',
          verdict: Verdict.costs,
          result: 'One ham. No bingo while they restart.',
          because:
              'Old and new never run together, so only one name is in use. Every club that is playing sees the game go dead.',
        ),
        Choice(
          'take-both-names',
          'First release a version that takes the old and the new lock. Drop the old later.',
          verdict: Verdict.fits,
          result: 'One ham, and the game keeps running.',
          because:
              'A server that takes both locks shares one with the version before it and one with the version after it. The old name can go once every server takes both.',
        ),
      ],
    ),
    Scene(
      id: 'prizes-at-one-in-the-morning',
      story:
          'A darts app closes 60 tournaments at 20:00 every Sunday and pays the prizes. After some players were paid twice, the team put a shared lock around the closing job. Now the last winners are paid at one in the morning.',
      facts: [
        'Closing one tournament takes five minutes.',
        'Ten servers can each close six tournaments side by side.',
        'A job takes the lock, called "closing", checks that its tournament is still open, and pays.',
      ],
      question: 'How do you pay everyone sooner, and only once?',
      choices: [
        Choice(
          'ten-more-servers',
          'Add ten more servers.',
          verdict: Verdict.breaks,
          result: 'Still one in the morning.',
          because:
              'Only the holder of "closing" may work. Twenty servers take turns exactly as ten did: 60 jobs of five minutes make five hours.',
        ),
        Choice(
          'ten-holders-at-once',
          'Let ten jobs hold the lock at the same time.',
          verdict: Verdict.breaks,
          result: 'Done by 20:30, with some paid twice.',
          because:
              'The lock counts jobs and does not look at what they are. Two of the ten can find the same tournament still open, and both pay.',
          onlyIf: 'two servers pick up the same tournament',
        ),
        Choice(
          'lock-per-tournament',
          'Give each tournament a lock of its own, such as "closing-31".',
          verdict: Verdict.fits,
          result: 'Everyone is paid by about 20:05.',
          because:
              'A second job for tournament 31 has to wait, and then finds it closed. Tournament 32 has another lock, so it runs alongside. Ten servers have room for all 60.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL: advisory locks',
      'https://www.postgresql.org/docs/current/explicit-locking.html#ADVISORY-LOCKS',
    ),
    Source(
      'Redis: distributed locks, and how to release one',
      'https://redis.io/docs/latest/develop/clients/patterns/distributed-locks/',
    ),
    Source(
      'PgBouncer: which locks work with which kind of pooling',
      'https://www.pgbouncer.org/features.html',
    ),
  ],
);
