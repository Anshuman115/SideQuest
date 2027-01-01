import '../concepts/databases.dart';
import '../picture.dart';
import '../quest.dart';

const indexInTheWrongOrder = Quest(
  title: 'Ines retired in 2019',
  domain: Domain.data,
  level: 2,
  concept: compositeIndex,
  related: [databaseIndexing, cursorPagination],
  scene: Scene(
    id: 'index-in-the-wrong-order',
    story:
        'A translation agency shows each translator their latest jobs. For people with several jobs a day, the page is instant. Ines retired in 2019. When she looks up her last jobs, she waits 20 seconds.',
    facts: [
      'The page shows one translator\'s 20 latest jobs.',
      'There are 40 million jobs. 30 million of them are newer than her last one.',
      'One index covers the table. It sorts jobs by finishing time, then by translator.',
      'The busiest translators have 60,000 jobs each.',
    ],
    question: 'What makes the page quick for everyone?',
    choices: [
      Choice(
        'translator-alone',
        'Add a second index on translator alone.',
        verdict: Verdict.costs,
        result: 'Quick for Ines. Extra work for the busiest.',
        because:
            'It finds one person\'s jobs at once, in no useful order. For someone with 60,000 jobs, the database then fetches and sorts them all to show 20.',
        onlyIf: 'the database picks the new index for a busy translator',
        picture: Bars(
          'Jobs read for one of the busiest translators',
          unit: 'jobs',
          bars: [
            Bar.amount('Index on translator alone', 60000, tone: Tone.bad),
            Bar.amount('Jobs on the page', 20),
          ],
        ),
      ),
      Choice(
        'index-in-memory',
        'Buy enough memory to hold the whole index.',
        verdict: Verdict.breaks,
        result: 'Faster, but still 30 million entries for Ines.',
        because:
            'The database starts at the newest job and walks back until it has 20 of hers. Memory makes each step quicker and leaves the number of steps as it was.',
      ),
      Choice(
        'last-two-years',
        'Search only the last two years of jobs on this page.',
        verdict: Verdict.breaks,
        result: 'Ines gets an empty page.',
        because:
            'Her last job is from 2019. The search now stops early, before it reaches anything she did.',
      ),
      Choice(
        'translator-then-time',
        'Add an index sorted by translator, then by finishing time.',
        verdict: Verdict.fits,
        result: '20 entries read, for Ines and everyone else.',
        because:
            'All jobs of one translator sit together, already in order of time. The database goes to the end of her group and reads 20 entries backwards.',
        picture: Holders('Reading each index from the newest end', [
          Holder('Time, translator', [
            'Today, 16:02, Bo',
            '30 million other entries',
            '4 June 2019, Ines',
          ], tone: Tone.bad),
          Holder('Translator, time', [
            'Ines, 4 June 2019',
            'Ines, 3 June 2019',
            'Ines, 28 May 2019',
          ], tone: Tone.good),
        ]),
      ),
    ],
  ),
  takeaway:
      'In an index, put the column you match exactly first. Then all the rows you want lie side by side.',
  limit:
      'The new index does not help a list of everyone\'s newest jobs, because it starts with a translator. Every new job also has one more index to update.',
  alternative:
      'If only people with several jobs a day could open the page, the old index would be enough, and a second one would be waste.',
  why: [
    Explanation(
      'Why was the old index quick for active translators?',
      'The database starts at the newest job and walks back until it has 20 matches. Someone with several jobs a day has 20 within a week or two of entries. For Ines it finds nothing until it reaches 2019.',
    ),
    Explanation(
      'Why can it not jump straight to Ines?',
      'Her jobs are scattered through the older part of the index, one here and one there. A phone book has the same problem. It is sorted by surname, so everyone called Ines is spread over all its pages.',
    ),
    Explanation(
      'Does newer PostgreSQL solve this by itself?',
      'Not here. Since version 18 it can search an index once for each value of the first column and skip the rest. That pays when there are few values. Here almost every job has its own finishing time.',
    ),
  ],
  twist: Scene(
    id: 'newest-long-finnish-jobs',
    story:
        'Project managers want their own page: the 20 newest jobs from Finnish that are longer than 1,000 words. You may add one index for it, over all three columns.',
    facts: [
      'Of 40 million jobs, 2 million are from Finnish.',
      'Half of the Finnish jobs are longer than 1,000 words, old and new alike.',
      'The same page must work for every language, also one with only 100 jobs.',
    ],
    question: 'In which order should the index sort?',
    choices: [
      Choice(
        'language-words-time',
        'By language, then by word count, then by finishing time.',
        verdict: Verdict.breaks,
        result: 'A million entries read and sorted for 20 lines.',
        because:
            'It jumps to the long Finnish jobs. But they lie in order of length, so the newest could be anywhere among them.',
      ),
      Choice(
        'language-time-words',
        'By language, then by finishing time, then by word count.',
        verdict: Verdict.fits,
        result: 'About 40 entries read.',
        because:
            'Finnish jobs come newest first, and about every second one is long enough. The database checks the length inside the index and stops at 20.',
        picture: Bars(
          'Entries read to show 20 Finnish jobs',
          unit: 'entries',
          bars: [
            Bar.amount('Language, words, time', 1000000, tone: Tone.bad),
            Bar.amount('Time, language, words', 800),
            Bar.amount('Language, time, words', 40, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'time-language-words',
        'By finishing time, then by language, then by word count.',
        verdict: Verdict.breaks,
        result: 'About 800 entries for Finnish. Millions for a small language.',
        because:
            'One job in 20 is from Finnish and half are long, so 20 matches take about 800 steps. A language with 100 jobs sends it back through years of other people\'s work.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'gate-log-spare-index',
      story:
          'The gates of a storage company log every visit. Each visit is added to four indexes, and on Saturdays the log falls behind. You can drop one index.',
      facts: [
        'They sort by visit number (unique), by customer, by customer then time, and by time.',
        'There are 300 million visits from 120,000 customers.',
        'The front desk counts one customer\'s visits, or lists the latest 20.',
        'A guard lists all visits in one hour of the night.',
      ],
      question: 'Which index do you drop?',
      choices: [
        Choice(
          'drop-time',
          'The one that sorts by time.',
          verdict: Verdict.breaks,
          result: 'The guard\'s list gets far slower.',
          because:
              'The index on customer then time has the times, but split into 120,000 groups. The database has to look into every group, or read every visit.',
        ),
        Choice(
          'drop-customer-alone',
          'The one that sorts by customer.',
          verdict: Verdict.fits,
          result: 'One index less to update. Every list stays quick.',
          because:
              'The index on customer then time also starts with the customer. It finds and counts one customer\'s visits just as well.',
        ),
        Choice(
          'drop-customer-time',
          'The one that sorts by customer, then time.',
          verdict: Verdict.costs,
          result: '2,500 visits sorted to list 20.',
          because:
              'The index on customer still finds the visits. An average customer has 2,500, and each has to be fetched and sorted before the front desk sees the newest.',
        ),
        Choice(
          'drop-visit-number',
          'The one that sorts by visit number.',
          verdict: Verdict.breaks,
          result: 'Nothing stops two visits sharing a number.',
          because:
              'The database uses that index to refuse a number it already has. It is also the only quick way to find a single visit.',
          onlyIf: 'a gate sends the same visit twice',
        ),
      ],
    ),
    Scene(
      id: 'race-page-rider-page',
      story:
          'A cycling federation keeps race results. The page of a race opens at once. The page of a rider, with every race they finished, takes 40 seconds.',
      facts: [
        'There are 90 million results from 60,000 races.',
        'One index sorts the results by race, then by rider.',
        'Race pages are opened all day. Rider pages are too.',
        'New results are loaded once a week, at night.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'turn-index-around',
          'Replace the index with one sorted by rider, then by race.',
          verdict: Verdict.breaks,
          result: 'Rider pages are quick. Now race pages crawl.',
          because:
              'The riders of one race are now scattered over the whole index, as the races of one rider were before.',
        ),
        Choice(
          'one-index-each-way',
          'Keep it, and add one sorted by rider, then by race.',
          verdict: Verdict.fits,
          result: 'Both pages open at once.',
          because:
              'Each page finds its results side by side in one of the two. You pay with disk space and a longer load once a week.',
        ),
        Choice(
          'search-each-race',
          'Keep it, and look for the rider in each race in turn.',
          verdict: Verdict.costs,
          result: '60,000 short searches for each rider page.',
          because:
              'It beats reading 90 million results, and some databases do it on their own. Most of the searches find nothing, and pages are opened all day.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL: multicolumn indexes',
      'https://www.postgresql.org/docs/current/indexes-multicolumn.html',
    ),
    Source(
      'PostgreSQL: indexes and ORDER BY',
      'https://www.postgresql.org/docs/current/indexes-ordering.html',
    ),
    Source(
      'PostgreSQL 18: release notes',
      'https://www.postgresql.org/docs/release/18.0/',
    ),
  ],
);
