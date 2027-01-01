import '../concepts/data_handling.dart';
import '../concepts/databases.dart';
import '../concepts/interview_fundamentals.dart';
import '../concepts/storage.dart';
import '../picture.dart';
import '../quest.dart';

const howManyDifferentPeople = Quest(
  title: '8.4 million players, 5 million adults',
  domain: Domain.data,
  level: 3,
  concept: distinctCounting,
  related: [timeSeriesDownsampling, bloomFilter, backOfEnvelopeEstimation],
  scene: Scene(
    id: 'how-many-different-people',
    story:
        'A lottery app tells sponsors how many people played. Each day\'s count is exact. For last week it added seven days and reported 8.4 million people. The country has 5 million adults.',
    facts: [
      'Sponsors pick any of 40 games and any days in the past year, and wait for the answer.',
      'Up to 2 million phones play one game in one day.',
      'A phone is known by a random 8 byte ID.',
      'Being 3% off is fine.',
    ],
    question: 'What should you keep for each game and day?',
    choices: [
      Choice(
        'count-and-new',
        'The exact count, and how many were new since the day before.',
        verdict: Verdict.breaks,
        result: 'A Monday and Wednesday player counts twice.',
        because:
            'Comparing with the day before catches only people who play two days running. Skip Tuesday, and you look new on Wednesday. Two games on one day have the same problem.',
        onlyIf: 'some players skip a day',
      ),
      Choice(
        'full-id-lists',
        'The full list of phone IDs that played.',
        verdict: Verdict.costs,
        result: 'Exact, from up to 234 GB of lists.',
        because:
            'Two million IDs take 16 MB, and 40 games over 365 days make 14,600 lists. For a question about the whole year, the sponsor waits while you read them all.',
        picture: Bars(
          'One year, 40 games, at most',
          unit: 'GB',
          bars: [
            Bar.amount('Full lists', 234, tone: Tone.bad),
            Bar.amount('12 KB summaries', 0.18, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'random-one-percent',
        'The IDs of 1 player in 100, picked afresh at random each day.',
        verdict: Verdict.breaks,
        result: 'Regular players are counted several times over.',
        because:
            'Someone who plays all seven days gets seven chances to be picked. Multiply the different IDs by 100, and on average that person counts for almost seven.',
      ),
      Choice(
        'mergeable-summary',
        'A small summary that estimates the count and merges with others.',
        verdict: Verdict.fits,
        result: 'About 2.6 million people, nearly always within 2%.',
        because:
            'A phone leaves the same trace in every summary, so merging does not count it again. At 12 KB each, a year of them is about 180 MB.',
        picture: Bars(
          'The same week, counted two ways',
          unit: 'million people',
          bars: [
            Bar.amount('Seven counts added', 8.4, tone: Tone.bad),
            Bar.amount('Seven summaries merged', 2.6, tone: Tone.good),
          ],
          limit: Limit('Adults in the country', 5),
        ),
      ),
    ],
  ),
  takeaway:
      'Counts of different people do not add up. Keep something you can merge: the lists, or a small summary of each.',
  limit:
      'A summary cannot say who played, and you cannot take one person back out. If a player deletes their account, the count does not drop.',
  alternative:
      'If accounts are numbered from 1 to 5 million, one bit per account is exact. Each game and day takes 625 KB, and they merge just as well.',
  why: [
    Explanation(
      'How can 12 KB count two million phones?',
      'It scrambles each ID into random looking bits and keeps only the longest run of zeros seen in each of 16,384 groups. Long runs are rare, so seeing one means many IDs went by. The name is HyperLogLog.',
    ),
    Explanation(
      'Why does merging not count people twice?',
      'The same ID always gives the same bits, so it always leaves the same mark. To merge, keep the longer run in each group. A mark made on Monday and again on Tuesday is still one mark.',
    ),
    Explanation(
      'How wrong can it be?',
      'Redis states a standard error of 0.81%. About two answers in three are closer than that, and nearly all are within 2%.',
    ),
    Explanation(
      'Could the 1 in 100 sample be saved?',
      'Yes, if the ID decides and chance does not. Scramble each ID to a number and keep those that end in 00. A phone is then in every day\'s sample or in none, and samples can be merged.',
    ),
  ],
  twist: Scene(
    id: 'players-of-both-games',
    story:
        'A sponsor asks how many people played both Bingo and Keno last week. The summaries say 2 million for Bingo, 2 million for Keno and 3.99 million for the two merged. That leaves 10,000 who played both.',
    facts: [
      'Each of the three numbers can easily be 1% off.',
      'The raw plays, with phone IDs, are kept for 30 days.',
      'The sponsor pays for each phone that played both.',
    ],
    question: 'How do you answer?',
    choices: [
      Choice(
        'report-ten-thousand',
        'Report 10,000, worked out as 2 plus 2 minus 3.99 million.',
        verdict: Verdict.breaks,
        result: 'The bill is a guess.',
        because:
            '1% of 3.99 million is about 40,000 people. The true overlap could be 1,000 or 50,000, and the three numbers would look the same.',
        picture: Bars(
          'The answer beside the possible error',
          unit: 'people',
          bars: [
            Bar.amount('Played both, by the sum', 10000),
            Bar.amount('1% of 3.99 million', 39900, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'four-times-larger',
        'Use summaries four times the size from now on.',
        verdict: Verdict.breaks,
        result: 'Still a guess, and only from next week.',
        because:
            'Four times the memory halves the error. Half of 40,000 is 20,000, still twice the answer. Last week\'s summaries stay as they are.',
      ),
      Choice(
        'count-raw-plays',
        'Count phone IDs found in both games\' raw plays.',
        verdict: Verdict.fits,
        result: 'An exact number, after a slow query.',
        because:
            'The IDs are still there for 30 days. One query over a week of plays is worth the wait when money depends on it.',
        picture: Holders('What can answer the question', [
          Holder('Summaries', ['Sizes, each about 1% off', 'No phone IDs']),
          Holder('Raw plays, 30 days', [
            'Every phone ID',
            'Every game',
          ], tone: Tone.good),
        ]),
      ),
      Choice(
        'say-under-hundred-thousand',
        'Say "fewer than 100,000" and explain the error.',
        verdict: Verdict.breaks,
        result: 'Nobody can be billed for that.',
        because:
            'It is very likely true. But the sponsor pays per phone, so a bill needs a number, and the raw plays that hold it go unused.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'birds-caught-twice',
      story:
          'Forty ringing stations each report how many different birds they caught this season. The national report adds them up to 61,000. A ringer objects: her own station caught 300 birds that others had caught too.',
      facts: [
        'The season had 90,000 catches, and each bird wears a numbered ring.',
        'The figure goes into a nature protection ruling and must be exact.',
        'Many stations have no phone signal.',
      ],
      question: 'What should the stations report?',
      choices: [
        Choice(
          'station-summaries',
          'A 12 KB summary each, merged into one estimate.',
          verdict: Verdict.breaks,
          result: 'Close, but not exact.',
          because:
              'An estimate is usually within 1 or 2%. With tens of thousands of birds, that can be hundreds of birds. The ruling needs the exact figure.',
        ),
        Choice(
          'ring-number-lists',
          'Their lists of ring numbers, to be counted together.',
          verdict: Verdict.fits,
          result: 'The exact number, from about 1 MB.',
          because:
              'A number seen at three stations is counted once. Even 90,000 numbers of about 10 characters are only 900 KB, so an estimate would save very little.',
        ),
        Choice(
          'only-new-rings',
          'Only the birds they gave a ring to this season, which nobody else can claim.',
          verdict: Verdict.breaks,
          result: 'Older birds go missing.',
          because:
              'Nobody counts a bird that got its ring last year, even if five stations caught it this season.',
        ),
        Choice(
          'ask-before-counting',
          'Birds that a central server confirms are new this season.',
          verdict: Verdict.costs,
          result: 'Exact, once every hut has a satellite link.',
          because:
              'Each catch has to ask before it counts. For a figure needed once a year, the lists can come by post.',
        ),
      ],
    ),
    Scene(
      id: 'circus-week-equals-sum',
      story:
          'A circus counts visitors by their phones and keeps a small mergeable summary for each night. Regulars come four nights a week. Yet the merged week always comes out about the same as the seven nights added up.',
      facts: [
        'Each phone ID is scrambled with a secret before it is counted.',
        'A new secret is made every night, and the old one is destroyed.',
        'The circus promises to follow nobody for more than seven days.',
      ],
      question: 'How do you get a true weekly number?',
      choices: [
        Choice(
          'larger-circus-summary',
          'Use a larger summary with a smaller error.',
          verdict: Verdict.breaks,
          result: 'The same wrong number, more precisely.',
          because:
              'With a new secret each night, a regular\'s phone looks like four phones. The summary can only count the IDs it is given.',
        ),
        Choice(
          'secret-for-a-week',
          'Change the secret every Monday, and destroy the old one.',
          verdict: Verdict.fits,
          result: 'A regular counts once a week.',
          because:
              'The same phone now gives the same scrambled ID all week, so the merge can see it is one phone. Once the old secret is gone, nobody can link it to next week.',
        ),
        Choice(
          'raw-ids-for-a-week',
          'Keep the phone IDs unscrambled, and delete them all every Sunday.',
          verdict: Verdict.costs,
          result: 'Right, with a list worth stealing.',
          because:
              'The week can be counted exactly. But if the list leaks, it shows which phones came on which nights.',
        ),
        Choice(
          'ask-at-the-gate',
          'Ask 500 visitors how often they come, and divide.',
          verdict: Verdict.breaks,
          result: 'A rough figure that soon goes stale.',
          because:
              'It rests on what 500 people remember. A rainy week or a new town changes how often people come back.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Redis: PFCOUNT, error and memory',
      'https://redis.io/docs/latest/commands/pfcount/',
    ),
    Source(
      'Salvatore Sanfilippo: Redis HyperLogLog',
      'https://antirez.com/news/75',
    ),
  ],
);
