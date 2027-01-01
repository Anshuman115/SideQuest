import '../concepts/observability.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const averageSaysAllIsWell = Quest(
  title: 'Average wait: 0.9 seconds',
  domain: Domain.reliability,
  level: 2,
  concept: slisAndSlos,
  related: [tailLatency, alertOnSymptoms],
  scene: Scene(
    id: 'average-says-all-is-well',
    story:
        'Customers of a laundry chain unlock washers with their phones. Every day some write in that the door "never opens". The team\'s screen shows 0.9 seconds on average from tap to open door. Their goal is 1 second.',
    facts: [
      'Nine unlocks in ten take 0.2 seconds. The tenth takes about 7.',
      'The server answers each phone within 0.1 seconds. Then the lock starts to move.',
      'After 2 seconds people tap again or walk away.',
      'Of 40,000 unlocks a day, a few hit a washer that is unplugged.',
    ],
    question: 'Which number should the team watch, and with what goal?',
    choices: [
      Choice(
        'average-half-second',
        'The average time to an open door: at most half a second.',
        verdict: Verdict.breaks,
        result: 'Goal met. One in ten still waits 3 seconds.',
        because:
            '90 waits of 0.2 seconds and 10 of 3.2 average exactly half a second. Those ten people have already walked away.',
        onlyIf: 'slow unlocks drop from 7 seconds to about 3',
        picture: Bars(
          'If the slow locks get twice as fast',
          unit: 's',
          bars: [
            Bar.amount('90 of 100 people', 0.2),
            Bar.amount('The average', 0.5),
            Bar.amount('The other 10', 3.2, tone: Tone.bad),
          ],
          limit: Limit('People give up', 2),
        ),
      ),
      Choice(
        'server-reply-share',
        'The server\'s replies: 99 in 100 within half a second.',
        verdict: Verdict.breaks,
        result: 'The goal is met already. The letters keep coming.',
        because:
            'The server replies in 0.1 seconds, and then the lock takes 7. This number stops counting before the wait begins.',
      ),
      Choice(
        'share-open-in-two-seconds',
        'Doors that open within 2 seconds of the tap: 99 in 100.',
        verdict: Verdict.fits,
        result: 'The screen turns red, at 90 in 100.',
        because:
            'It counts people whose door opened before they gave up. Ten in a hundred did not, and making the quick unlocks quicker changes nothing.',
        picture: Bars(
          'Today, from tap to open door',
          unit: 's',
          bars: [
            Bar.amount('Counted: 90 of 100', 0.2, tone: Tone.good),
            Bar.amount('Missed: 10 of 100', 7, tone: Tone.bad),
          ],
          limit: Limit('People give up', 2),
        ),
      ),
      Choice(
        'slowest-of-the-day',
        'The slowest unlock of the day: under 2 seconds.',
        verdict: Verdict.breaks,
        result: 'Red every day, whatever the team does.',
        because:
            'One unplugged washer among 40,000 unlocks is enough to miss it. After a week of red, nobody looks at the screen.',
      ),
    ],
  ),
  takeaway:
      'Set a goal for the share of people who got a good result. An average lets the fast hide the slow.',
  limit:
      'It counts only the taps that reach you. A phone without signal in a basement laundry may never report its wait.',
  alternative:
      'An average is right when you care about a total. Average energy per wash, times the number of washes, is the electricity you pay for.',
  why: [
    Explanation(
      'Where do the 2 seconds and the 99 come from?',
      'The 2 seconds come from people, because that is when they give up. The 99 is a choice. Pick one you can defend, watch it for a month, and change it if customers complain while the goal is met.',
    ),
    Explanation(
      'Why not 100 in 100?',
      'Washers get unplugged and phones lose signal. A goal of 100 is missed every day, so it cannot tell a bad day from a normal one. At 99, a month of 1,200,000 unlocks allows 12,000 slow ones.',
    ),
    Explanation(
      'Do we have to promise this to customers?',
      'No. This is the team\'s own goal. A promise in a contract, with money attached, is a separate thing and is usually set lower.',
    ),
  ],
  twist: Scene(
    id: 'slow-unlocks-all-spent',
    story:
        'Most locks are repaired by now. The goal runs over 30 days and allows 12,000 slow unlocks. There have been 12,900. A release with a loyalty card is ready, and marketing wants it out today.',
    facts: [
      'Two of the last five releases slowed the unlocks by accident.',
      'A repair for the last slow locks is also finished.',
      'The loyalty card adds one screen and calls the same server.',
    ],
    question: 'What goes out today?',
    choices: [
      Choice(
        'both-releases',
        'Both. The loyalty card does not touch the unlock code.',
        verdict: Verdict.breaks,
        result: 'More slow unlocks, and nobody knows which release did it.',
        because:
            'The two bad releases were not meant to touch unlocking either. If this one does the same, it adds to a goal already missed.',
        onlyIf: 'the loyalty card slows the unlocks by accident',
      ),
      Choice(
        'lock-repair-only',
        'The lock repair. The card waits until the goal is met again.',
        verdict: Verdict.fits,
        result: 'Slow unlocks fall. Marketing gets its card later.',
        because:
            'With the goal missed, only work that brings it back goes out. Google\'s sample policy stops features at this point too, and still lets urgent fixes through.',
        picture: Bars(
          'The last 30 days',
          unit: 'slow unlocks',
          bars: [Bar.amount('Happened', 12900, tone: Tone.bad)],
          limit: Limit('Allowed', 12000),
        ),
      ),
      Choice(
        'nothing-at-all',
        'Nothing. Every change waits until the goal is met again.',
        verdict: Verdict.costs,
        result: 'No new faults. The slow locks stay slow.',
        because:
            'A full stop adds no risk. It also holds back the one release that makes the doors open faster.',
      ),
      Choice(
        'lower-the-goal',
        'Both, and lower the goal to 98 in 100 for now.',
        verdict: Verdict.breaks,
        result: 'The screen turns green. The same people wait.',
        because:
            '98 in 100 allows 24,000 slow unlocks, so 12,900 now counts as good. No lock opens any faster.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'turbine-map-35-minutes-old',
      story:
          'Traders sell the power of a wind farm by looking at a map of its 100 turbines. Yesterday they sold power from five turbines that had stopped. The team\'s goal was met all day: 99 in 100 maps load within a second.',
      facts: [
        '95 turbines\' readings were 10 seconds old. The other five were 35 minutes old.',
        'A reading under 2 minutes old is good enough to sell on.',
        'On most days one turbine is off for repair and sends nothing.',
      ],
      question: 'Which goal should the team add, checked every minute?',
      choices: [
        Choice(
          'map-in-half-a-second',
          '99 in 100 maps load within half a second.',
          verdict: Verdict.breaks,
          result: 'Met, as long as the map is quick.',
          because:
              'The map loaded fast, with old readings on it. A stricter goal for speed says nothing about age.',
          onlyIf: 'the map loads fast enough for the new goal',
        ),
        Choice(
          'average-age-two-minutes',
          'The readings on the map are under 2 minutes old on average.',
          verdict: Verdict.breaks,
          result: 'Met yesterday, by five seconds.',
          because:
              '95 readings of 10 seconds and 5 of 2,100 seconds average about 115 seconds. The fresh ones cover for the five that stopped.',
        ),
        Choice(
          'share-of-fresh-readings',
          '99 in 100 readings on the map are under 2 minutes old.',
          verdict: Verdict.fits,
          result: 'Missed yesterday, with 95 in 100.',
          because:
              'It counts what the traders act on. A normal day with one turbine off for repair gives exactly 99, so the goal is met.',
        ),
        Choice(
          'every-reading-fresh',
          'Every reading on the map is under 2 minutes old.',
          verdict: Verdict.costs,
          result: 'Missed yesterday, and on most other days too.',
          because:
              'It would have caught the five. It also turns red for each turbine under repair, and the traders learn to ignore it.',
        ),
      ],
    ),
    Scene(
      id: 'reporters-uploads-fail',
      story:
          'Reporters for a radio station say their sound files keep failing to upload. The team looks at its goal: 995 of every 1,000 requests to the site succeed. It is met, with plenty to spare.',
      facts: [
        'The site gets 2,000,000 requests a day, almost all from 90,000 listeners.',
        '30 reporters upload 200 files a day. About 50 fail.',
        'The site handles 60 kinds of request.',
      ],
      question: 'What would make the team see this?',
      choices: [
        Choice(
          'stricter-goal-for-all',
          'Raise the goal to 999 of every 1,000 requests.',
          verdict: Verdict.breaks,
          result: 'Still met. 2,000 failures a day are allowed.',
          because:
              'The reporters\' 50 failures are lost in that. Even 9,999 in 10,000 would allow 200.',
          onlyIf: 'other requests rarely fail',
        ),
        Choice(
          'count-people-instead',
          'Count people: 99 in 100 have no failed request that day.',
          verdict: Verdict.breaks,
          result: 'Still met. 30 reporters are too few to show.',
          because:
              'With 90,000 people, the goal allows 900 of them to have a bad day. All the reporters together are 30.',
          onlyIf: 'few listeners have a failed request',
        ),
        Choice(
          'goal-for-uploads',
          'Set a second goal, for uploads alone: 99 in 100 succeed.',
          verdict: Verdict.fits,
          result: 'Missed on the first day, with 75 in 100.',
          because:
              '150 of 200 files arrive. Uploads are few, but the station has no news without them, so they get a number of their own.',
        ),
        Choice(
          'goal-for-every-kind',
          'Set a goal for each of the 60 kinds of request.',
          verdict: Verdict.costs,
          result: 'Uploads turn red, somewhere among 60 numbers.',
          because:
              'The fault is on the screen. So are 59 goals that someone must choose, watch and explain, most of them for things nobody misses.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Google SRE book: Service level objectives',
      'https://sre.google/sre-book/service-level-objectives/',
    ),
    Source(
      'Google SRE workbook: Error budget policy',
      'https://sre.google/workbook/error-budget-policy/',
    ),
    Source(
      'Prometheus: Alerting',
      'https://prometheus.io/docs/practices/alerting/',
    ),
  ],
);
