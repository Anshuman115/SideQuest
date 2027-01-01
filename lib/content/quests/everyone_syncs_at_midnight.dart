import '../concepts/architecture.dart';
import '../concepts/interview_fundamentals.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const everyoneSyncsAtMidnight = Quest(
  title: 'Every night at 00:00:00',
  domain: Domain.reliability,
  level: 2,
  concept: thunderingHerd,
  related: [cronSchedulingService, backOfEnvelopeEstimation, retriesAndBackoff],
  scene: Scene(
    id: 'everyone-syncs-at-midnight',
    story:
        'A karaoke app keeps the evening\'s recordings on the phone and uploads them at midnight. Every night the server stops answering at 00:00. In the morning, most recordings are missing from the charts.',
    facts: [
      '1,200,000 phones upload. The server takes 2,000 uploads a second.',
      'With more than that, most get no answer, and those phones give up until the next night.',
      'The charts are made at 6:00.',
      'Users agreed to uploads at night only, over Wi-Fi.',
    ],
    question: 'When should each phone upload?',
    choices: [
      Choice(
        'within-ten-minutes',
        'At a random moment in the first ten minutes after midnight.',
        verdict: Verdict.breaks,
        result: 'About every other second brings too many phones.',
        because:
            '1,200,000 phones over 600 seconds is 2,000 a second on average, with nothing to spare. Random times bunch, and in a crowded second most phones get no answer.',
      ),
      Choice(
        'ten-groups',
        'In ten groups by ID. A whole group uploads together, ten minutes after the last.',
        verdict: Verdict.breaks,
        result: 'Ten crowds of 120,000 instead of one crowd.',
        because:
            'Everyone in the fourth group arrives at 00:30 sharp. That is a minute of work landing in one second, ten times a night.',
        picture: Bars(
          'Phones arriving in the same second',
          unit: 'phones',
          bars: [
            Bar.amount('Group 1, at 00:00', 120000, tone: Tone.bad),
            Bar.amount('Group 2, at 00:10', 120000, tone: Tone.bad),
            Bar.amount('Group 3, at 00:20', 120000, tone: Tone.bad),
          ],
          limit: Limit('Server takes', 2000),
        ),
      ),
      Choice(
        'five-hours',
        'At a random moment between midnight and 5:00.',
        verdict: Verdict.fits,
        result: 'About 67 uploads a second, all night.',
        because:
            'Five hours are 18,000 seconds, and 1,200,000 divided by that is 67. The last phones are done an hour before the charts are made.',
        picture: Bars(
          'The average rate, for windows of different length',
          unit: 'a second',
          bars: [
            Bar.amount('Ten minutes', 2000, tone: Tone.bad),
            Bar.amount('One hour', 333),
            Bar.amount('Five hours', 67, tone: Tone.good),
          ],
          limit: Limit('Server takes', 2000),
        ),
      ),
      Choice(
        'servers-for-midnight',
        'At midnight, with enough servers rented to take all phones in one second.',
        verdict: Verdict.costs,
        result: 'All recordings arrive, through 600 times the servers.',
        because:
            '1,200,000 divided by 2,000 is 600. You rent them for one second of work, and nobody needs the recordings before 6:00.',
      ),
    ],
  ),
  takeaway:
      'When many devices follow one clock, give each its own time. Size the window by what the server can take.',
  limit:
      'Spreading works for things that can wait. If the night\'s total is more than the server can take by 6:00, no window is wide enough.',
  alternative:
      'If users allowed uploads right after each song, the evening would spread them without any schedule, and the charts could be live.',
  why: [
    Explanation(
      'How wide must the window be?',
      '1,200,000 uploads at 2,000 a second take 600 seconds. So ten minutes is the least on paper. Five hours is thirty times that, so even a crowded second stays far below the limit.',
    ),
    Explanation(
      'A new random time every night, or the same one?',
      'Both spread the load. Amazon describes giving each machine a fixed time of its own. Trouble then returns at the same hour each night, which makes it easier to find.',
    ),
    Explanation(
      'Do jobs on servers have this problem?',
      'Yes. Google writes that daily jobs are commonly set to midnight. Its scheduler accepts a question mark instead of an hour, and then picks the hour itself.',
    ),
    Explanation(
      'What if a phone has no Wi-Fi at its time?',
      'It picks another random moment in the time that is left. If all such phones tried at 5:00 instead, they would crowd the server again.',
    ),
  ],
  twist: Scene(
    id: 'three-hundred-wake-for-one',
    story:
        '67 recordings now arrive each second, and 300 workers score them. The database that hands them out is at its limit. Nearly every reply it sends says "already taken".',
    facts: [
      'A worker needs 1 second for a recording, so about 230 are idle.',
      'Each new recording is announced to all idle workers, and each of them asks for it.',
      'On Saturdays four times as many recordings arrive, all to be scored by 6:00.',
    ],
    question: 'How do you take the load off the database?',
    choices: [
      Choice(
        'random-pause-first',
        'Each worker waits a random time of up to 10 ms before it asks.',
        verdict: Verdict.breaks,
        result: 'Still about 15,000 questions a second.',
        because:
            '67 recordings times 230 idle workers is about 15,000. The questions about one recording are spread out a little, and there are just as many.',
      ),
      Choice(
        'hundred-workers',
        'Run 100 workers instead of 300.',
        verdict: Verdict.breaks,
        result: 'On Saturdays, more than half miss the charts.',
        because:
            'Fine on weekdays. On Saturdays 268 recordings arrive a second and 100 are scored, so the rest are still waiting at 6:00.',
      ),
      Choice(
        'wake-one',
        'Wake one idle worker for each new recording.',
        verdict: Verdict.fits,
        result: 'About 67 questions a second.',
        because:
            'One recording, one worker, one question. The other 229 stay asleep until there is something for them.',
        picture: Bars(
          'Questions to the database on a weekday',
          unit: 'a second',
          bars: [
            Bar.amount('Wake every idle worker', 15000, tone: Tone.bad),
            Bar.amount('Wake one', 67, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'larger-database',
        'Move the database to a machine that is twice as fast.',
        verdict: Verdict.costs,
        result: 'It copes, half busy with saying no.',
        because:
            'You pay for a larger machine that spends nearly all its time telling workers that a recording is gone. Every worker you add makes that worse.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'thirty-jobs-at-one',
      story:
          'At a supermarket chain, 30 teams each have a nightly job. All of them chose 1:00. The database crawls, jobs that need ten minutes take hours, and some fail.',
      facts: [
        'The database copes with four jobs at once.',
        'Everything must be done by 7:00.',
        'The price report needs the numbers that the import job loads that night.',
      ],
      question: 'How do you set the start times?',
      choices: [
        Choice(
          'random-until-half-past',
          'Each job starts at a random minute between 1:00 and 1:30.',
          verdict: Verdict.breaks,
          result: 'Seven or eight jobs at once.',
          because:
              '30 jobs of ten minutes are 300 minutes of work. Pushed into 40 minutes, that is nearly twice what the database copes with.',
        ),
        Choice(
          'random-until-five',
          'Each job starts at a random minute between 1:00 and 5:00.',
          verdict: Verdict.breaks,
          result: 'The report shows yesterday\'s prices.',
          because:
              'The database is fine. But the report may run at 2:00 and the import at 4:00, and no error tells anyone.',
          onlyIf: 'the report starts before the import has finished',
        ),
        Choice(
          'spread-and-follow',
          'Space 29 jobs evenly from 1:00 to 5:00. The import\'s end starts the report.',
          verdict: Verdict.fits,
          result: 'Three jobs at once at most. The report is right.',
          because:
              'A job starts about every nine minutes and takes ten. The report has no time of its own, so it cannot run too early.',
        ),
        Choice(
          'one-after-another',
          'Run them from one list, each starting when the one before it ends.',
          verdict: Verdict.costs,
          result: 'Done by 6:00, unless one job hangs.',
          because:
              '30 times ten minutes is five hours. A job that hangs at 2:00 holds up every job after it, and someone has to get up for it.',
        ),
      ],
    ),
    Scene(
      id: 'exam-paper-at-ten',
      story:
          'An online nursing exam opens at 10:00. At that moment every candidate\'s screen asks for the paper. The last candidates see it ten minutes late, and complain.',
      facts: [
        'To be fair, the exam must start at 10:00 for everybody.',
        '60,000 candidates need 20 MB each. The server sends 2,000 MB a second.',
        'Candidates sign in to show their ID between 9:00 and 9:45.',
        'On a slow line, 20 MB takes two minutes.',
      ],
      question: 'How do you get the paper to everyone on time?',
      choices: [
        Choice(
          'random-ten-minutes',
          'Each screen asks at a random moment between 10:00 and 10:10.',
          verdict: Verdict.breaks,
          result: 'Some people start ten minutes after others.',
          because:
              'The server is calm now. But the start is the one thing here that everybody must do at the same moment.',
        ),
        Choice(
          'hidden-in-app',
          'Send the paper at sign-in, and have the app hide it until 10:00.',
          verdict: Verdict.breaks,
          result: 'Someone reads the questions at 9:15.',
          because:
              'The questions are on their computer in readable form. The app hides them only from people who use the app.',
          onlyIf: 'a candidate looks through the app\'s files',
        ),
        Choice(
          'locked-paper-first',
          'Send it encrypted at sign-in, and at 10:00 send only the key.',
          verdict: Verdict.fits,
          result: 'Everyone opens the paper at 10:00.',
          because:
              'The 1,200,000 MB go out over 45 minutes, under 450 MB a second. At 10:00 each screen needs a key of a few bytes.',
        ),
        Choice(
          'forty-cities',
          'Put the paper on servers in 40 cities, and open them all at 10:00.',
          verdict: Verdict.breaks,
          result: 'Slow lines start at 10:02.',
          because:
              'The servers cope, and most people start within seconds. But the last stretch to each home is no faster, and the exam must start at 10:00 for everybody.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Google SRE Book: distributed cron',
      'https://sre.google/sre-book/distributed-periodic-scheduling/',
    ),
    Source(
      'AWS Builders\' Library: timeouts, retries and jitter',
      'https://aws.amazon.com/builders-library/timeouts-retries-and-backoff-with-jitter/',
    ),
  ],
);
