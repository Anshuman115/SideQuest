import '../concepts/databases.dart';
import '../concepts/storage.dart';
import '../picture.dart';
import '../quest.dart';

const copyThatCopiedTheMistake = Quest(
  title: '90,000 ancestors, deleted at 14:05',
  domain: Domain.data,
  level: 1,
  concept: pointInTimeRecovery,
  related: [databaseReplication, writeAheadLog],
  scene: Scene(
    id: 'copy-that-copied-the-mistake',
    story:
        "At 14:05 a volunteer at a genealogy site runs a clean-up on the wrong database. 90,000 people vanish from members' family trees. It is noticed at 16:20. The standby database has lost them too.",
    facts: [
      'The standby repeats every change within a second.',
      "Last night's full backup is from 2 a.m. Members have added people all day since.",
      'A full backup takes 50 minutes and slows the site.',
    ],
    question: 'What do you set up so that such a mistake loses almost nothing?',
    choices: [
      Choice(
        'second-standby',
        'Add a second standby in another city, away from the first.',
        verdict: Verdict.breaks,
        result: 'All three databases delete the 90,000.',
        because:
            'A standby is there for a broken machine. This machine worked, and passed on what it was told to do.',
        picture: Messages(
          '14:05, with two standbys',
          actors: ['Volunteer', 'Main', 'Standby', 'New city'],
          signals: [
            Signal(0, 1, 'Delete 90,000 people'),
            Signal.note(1, 'Deleted'),
            Signal(1, 2, 'Delete 90,000 people'),
            Signal(1, 3, 'Delete 90,000 people'),
            Signal.note(2, 'Deleted', tone: Tone.bad),
            Signal.note(3, 'Deleted', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'standby-one-hour-late',
        'Keep the standby one hour behind the main database.',
        verdict: Verdict.breaks,
        result: 'By 16:20 it has deleted them too.',
        because:
            'It would have repeated the mistake at 15:05. An hour is enough only for mistakes that someone sees within the hour.',
        onlyIf: 'nobody notices for more than an hour',
      ),
      Choice(
        'hourly-full-backup',
        'Take a full backup every hour instead of every night.',
        verdict: Verdict.costs,
        result: 'Up to an hour of new people is lost.',
        because:
            'Going back an hour beats going back to 2 a.m. But each backup takes 50 minutes, so the site is slow nearly all the time.',
      ),
      Choice(
        'keep-every-change',
        'Keep every change since the nightly backup, ready to replay up to any minute.',
        verdict: Verdict.fits,
        result: 'All 90,000 are back, as of 14:04.',
        because:
            "Load the 2 a.m. backup on another machine and repeat the day's changes in order. Stop one minute before the clean-up.",
        picture: Bars(
          'How far each brings you, in hours after midnight',
          unit: 'h',
          bars: [
            Bar.amount('Nightly backup alone', 2),
            Bar.amount('Backup and changes', 14, tone: Tone.good),
            Bar.amount('Late standby, at 16:20', 15.3, tone: Tone.bad),
          ],
          limit: Limit('The mistake, 14:05', 14.1),
        ),
      ),
    ],
  ),
  takeaway:
      'A standby repeats your mistakes. Keep a backup and every change since, so you can stop just before one.',
  limit:
      "It is not quick. The backup has to be loaded and the day's changes replayed before anyone is back.",
  alternative:
      'If mistakes were always noticed within minutes, a standby kept an hour behind would be quicker, because its data is already loaded.',
  why: [
    Explanation(
      'Where does the list of changes come from?',
      'The database writes it anyway. PostgreSQL logs each change before it touches the tables, so that it can recover from a crash. You keep copies of those log files somewhere safe.',
    ),
    Explanation(
      'Can you really stop at 14:04?',
      'Yes. PostgreSQL can end the replay at any moment after the full backup finished, and the data is consistent there. If you guess the minute wrong, load the backup again and pick another.',
    ),
    Explanation(
      'Where should the backups live?',
      'Somewhere that the volunteer\'s login cannot delete from. A backup that the same mistake or the same thief can reach may be gone when you need it.',
    ),
    Explanation(
      'Has this happened to a real company?',
      "To GitLab, in January 2017. An engineer deleted the main database's files by mistake. The standby had been emptied shortly before, and the nightly backups were missing when people looked. They went back to a copy six hours old.",
    ),
  ],
  twist: Scene(
    id: 'change-files-that-were-empty',
    story:
        'In November someone makes another mistake. You load the nightly backup and replay the changes. The replay fails. Every change file since March is empty. A new script had been saving them that way.',
    facts: [
      'The script reported success for each file.',
      'New files kept arriving in the folder every few minutes.',
    ],
    question: 'What would have told you, back in March?',
    choices: [
      Choice(
        'phone-on-failure',
        'Send a message to the engineer on duty whenever the script fails.',
        verdict: Verdict.breaks,
        result: 'No message in eight months.',
        because:
            'The script believed it had worked. A warning about failures can only repeat what the script knows.',
      ),
      Choice(
        'new-file-check',
        'Check every morning that files have arrived during the night.',
        verdict: Verdict.breaks,
        result: 'The check passes every morning.',
        because:
            'The files are there, on time, with the right names. This check never opens one.',
      ),
      Choice(
        'weekly-test-restore',
        'Each week, rebuild the database on a spare machine and compare it with the live one.',
        verdict: Verdict.fits,
        result: 'You know within a week.',
        because:
            'The first rebuild in March stops at the first empty file. The live database is still healthy then, and nobody is waiting for the rebuilt one.',
        picture: Holders('The first weekly test in March', [
          Holder('Live database', ['Newest person added at 10:58']),
          Holder('Rebuilt, up to 11:00', [
            'Newest person added at 1:59',
            'Replay failed at the first change file',
          ], tone: Tone.bad),
        ]),
      ),
      Choice(
        'monthly-drill',
        'Practise a full rebuild by hand every month, with the whole team.',
        verdict: Verdict.costs,
        result: 'You know within a month, at a price.',
        because:
            'The drill finds the empty files, and people learn the steps. But the whole team stops work for it twelve times a year.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'import-over-four-thousand-meters',
      story:
          "At 9:00 a wrong file overwrites last month's readings for 4,000 water meters. Someone spots it at noon. You have a full backup and every change since, so you can rebuild any minute.",
      facts: [
        'Since 9:00, other meters have sent 200,000 good readings. Each is sent once.',
        'The standby repeats every change within a second.',
        'Bills go out tomorrow.',
      ],
      question: 'How do you repair the readings?',
      choices: [
        Choice(
          'rewind-live-database',
          'Rebuild the database as of 8:59, and use it in place of the live one.',
          verdict: Verdict.breaks,
          result: '200,000 good readings are gone.',
          because:
              'The rebuilt database knows nothing after 8:59. The meters will not send those three hours again.',
        ),
        Choice(
          'rebuild-beside-live',
          'Rebuild 8:59 on a spare server, and copy back only what the file overwrote.',
          verdict: Verdict.fits,
          result: 'Old readings restored, new ones kept.',
          because:
              "The live database stays in use. Last month's readings for 4,000 meters come from the spare, and nothing else is touched.",
        ),
        Choice(
          'take-from-standby',
          'Copy the 4,000 meters back from the standby.',
          verdict: Verdict.breaks,
          result: 'You copy the same wrong readings.',
          because: 'The standby repeated the wrong file a second after nine.',
        ),
        Choice(
          'estimate-the-month',
          'Estimate last month for each meter from its earlier months.',
          verdict: Verdict.breaks,
          result: 'Bills go out on guesses, some of them wrong.',
          because:
              'Earlier months cannot show a burst pipe or an empty house. And you can still rebuild what the meters really sent.',
        ),
      ],
    ),
    Scene(
      id: 'marathon-rebuild-too-slow',
      story:
          "A marathon keeps its runners in a database. After any mistake it must be back within an hour. On Saturday the team tests a rebuild to that morning. It takes three hours and 20 minutes.",
      facts: [
        'A full backup runs early each Sunday. Every change after it is kept.',
        'Loading a full backup takes 20 minutes. Replaying one day of changes takes 30.',
        'A full backup slows sign-ups for 15 minutes.',
      ],
      question: 'What brings a rebuild under an hour?',
      choices: [
        Choice(
          'faster-loading',
          'Keep the backup on faster disks, so that it loads in 5 minutes.',
          verdict: Verdict.breaks,
          result: 'Still more than three hours.',
          because:
              'Loading was only 20 of the 200 minutes. Six days of changes still take 180.',
        ),
        Choice(
          'nightly-full-backup',
          'Take the full backup every night instead of every Sunday.',
          verdict: Verdict.fits,
          result: '50 minutes at most.',
          because:
              '20 minutes to load, and never more than one day of changes to replay, which takes 30. Sign-ups are slow for 15 minutes while runners sleep.',
        ),
        Choice(
          'twice-a-week',
          'Take the full backup on Wednesdays as well as Sundays.',
          verdict: Verdict.breaks,
          result: 'Up to 140 minutes.',
          because:
              'From Wednesday to Sunday there are four days of changes. Replaying them takes 120 minutes, after 20 of loading.',
          onlyIf: 'the mistake comes two or more days after a backup',
        ),
        Choice(
          'hourly-backup-and-changes',
          'Take a full backup every hour, and keep the changes in between.',
          verdict: Verdict.costs,
          result: 'About 21 minutes. Sign-ups suffer all day.',
          because:
              'There is hardly anything to replay. But a quarter of every hour is slow, to save minutes nobody asked for.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL: continuous archiving and point-in-time recovery',
      'https://www.postgresql.org/docs/current/continuous-archiving.html',
    ),
    Source(
      'GitLab: the database outage of January 2017',
      'https://about.gitlab.com/blog/postmortem-of-database-outage-of-january-31/',
    ),
  ],
);
