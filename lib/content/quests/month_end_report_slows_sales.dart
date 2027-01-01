import '../concepts/databases.dart';
import '../picture.dart';
import '../quest.dart';

const monthEndReportSlowsSales = Quest(
  title: 'Month end at the tool counter',
  domain: Domain.data,
  level: 2,
  concept: columnStorage,
  related: [databaseReplication, databaseIndexing],
  scene: Scene(
    id: 'month-end-report-slows-sales',
    story:
        'A tool rental chain runs its tills on one database. On the 1st, finance adds up five years of income by branch. That takes 50 minutes, and customers queue at every counter while the tills hang.',
    facts: [
      'Each run reads 300 million rentals of 400 bytes, 120 GB in all.',
      'A report uses two or three columns, about 12 bytes of each rental.',
      'Finance asks about forty questions, each after reading the last, in three working days.',
      'Figures up to last night are recent enough.',
    ],
    question: 'Where should finance run its reports?',
    choices: [
      Choice(
        'index-two-columns',
        'On the same database, with a new index holding only branch and price.',
        verdict: Verdict.breaks,
        result: 'Quick for one question. The next stops the tills again.',
        because:
            'The first report reads the small index and skips the wide rows. Then finance asks by tool type, which is not in it, and the database reads all 120 GB.',
      ),
      Choice(
        'live-second-copy',
        'On a second live copy of the same database.',
        verdict: Verdict.breaks,
        result: 'The tills recover. The books close before finance is done.',
        because:
            'The copy stores whole rentals too, so each report still reads 120 GB. Forty runs of 50 minutes take 33 hours. Three working days have about 24.',
      ),
      Choice(
        'three-in-the-morning',
        'On the same database, at three in the morning.',
        verdict: Verdict.breaks,
        result: 'Three answers before the books close. Finance needs forty.',
        because:
            'The shops are shut, so nobody queues. But finance reads each answer in the morning, and only then knows what to ask next.',
        picture: Bars(
          'With one answer each night',
          unit: 'answers',
          bars: [Bar.amount('After three nights', 3, tone: Tone.bad)],
          limit: Limit('Finance needs', 40),
        ),
      ),
      Choice(
        'values-kept-together',
        'On a nightly copy that stores all prices together, then all branches.',
        verdict: Verdict.fits,
        result: 'About 90 seconds a question. The tills keep working.',
        because:
            'A report reads only the values it needs: 300 million times 12 bytes is 3.6 GB. That is a 33rd of 120 GB, so at the same disk speed 50 minutes becomes about 90 seconds.',
        picture: Bars(
          'What one report reads from disk',
          unit: 'GB',
          bars: [
            Bar.amount('Whole rentals', 120, tone: Tone.bad),
            Bar.amount('Only branch and price', 3.6, tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'When reports use a few columns of a huge table, give them a copy that keeps each column together.',
  limit:
      'The copy knows nothing about today. It is also a second kind of database, which someone has to load, watch and pay for.',
  alternative:
      'With three million rentals, a plain second copy answers in about 30 seconds, and you have one kind of database to look after.',
  why: [
    Explanation(
      'Why does adding up prices read everything else?',
      'A till database such as PostgreSQL stores a rental in one piece: customer, tool, deposit, notes, price. It reads tables in pages, usually of 8 kB. One page holds about 20 whole rentals, and the report wants 12 bytes from each.',
    ),
    Explanation(
      'How does the copy get filled?',
      'The first load reads all 120 GB once. After that, a job runs each night and brings over the rentals added since the night before. That is a tiny part of the table, so it is done in minutes.',
    ),
    Explanation(
      'Is 3.6 GB the least it can read?',
      'Often it reads less. Values from one column look alike, so they compress well. The branch column is the same short list of branch numbers, repeated 300 million times.',
    ),
  ],
  twist: Scene(
    id: 'late-fees-in-the-copy',
    story:
        'Late fees and refunds change old rentals. The nightly job sends each change to the copy as its own update. Finance arrives at eight, and the job is still running.',
    facts: [
      'About 30,000 older rentals change each day, spread over all 60 months.',
      'In the copy, any update rewrites that column for the whole month.',
      'One month of prices is 40 MB.',
      'Finance writes its own queries. Online orders reach the tills\' database all night.',
    ],
    question: 'How should the job bring the changes over?',
    choices: [
      Choice(
        'twenty-at-once',
        'Keep one update per rental, and run twenty of them at once.',
        verdict: Verdict.breaks,
        result: 'The disk still has 1,200 GB to write.',
        because:
            'Each update writes 40 MB to change one price, and there are 30,000 of them. Twenty at once share the same disk.',
      ),
      Choice(
        'once-per-month-file',
        'Gather the day\'s changes, and update each month once.',
        verdict: Verdict.fits,
        result: '60 rewrites, 2.4 GB. Finished in minutes.',
        because:
            'About 500 changes share each rewrite. Finance still sees one row per rental, so its queries stay as they are.',
        picture: Bars(
          'What the job writes each night',
          unit: 'GB',
          bars: [
            Bar.amount('One update per rental', 1200, tone: Tone.bad),
            Bar.amount('One update per month', 2.4, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'add-newer-version',
        'Add each changed rental as a new row with a higher version number.',
        verdict: Verdict.costs,
        result: 'Quick to save. Every query must skip old versions.',
        because:
            'Finance writes the queries by hand. One that forgets to pick the newest version counts the same rental twice.',
      ),
      Choice(
        'reload-everything',
        'Empty the copy each night and load all 300 million rentals again.',
        verdict: Verdict.costs,
        result: 'Correct every morning, after reading 120 GB each night.',
        because:
            'That is 50 minutes of heavy reading while online orders come in, and the table grows every year.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'licence-check-on-the-riverbank',
      story:
          'A fishing authority moved its licences to a new database, and its reports got 30 times faster. On the first day of trout season, wardens on the riverbank type a licence number and wait eight seconds.',
      facts: [
        'The new database keeps each of the 60 columns in its own compressed files.',
        'A warden opens one licence, all 60 columns, and rarely the same one twice.',
        'On opening day, wardens open 400 licences a second.',
        'Reports cover all 90 million licences and run every day.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'three-more-servers',
          'Add three more servers of the same kind, and share the lookups between them.',
          verdict: Verdict.costs,
          result: 'Shorter waits, and three more servers to pay for.',
          because:
              'Each lookup still goes to 60 columns and unpacks a block of values from each to keep one. You pay four machines to do that.',
        ),
        Choice(
          'cache-opened-licences',
          'Keep every licence a warden opens in a cache, so a second look is instant.',
          verdict: Verdict.breaks,
          result: 'The eight second waits stay.',
          because:
              'Wardens rarely open the same licence twice, so the cache almost never has the one they type.',
        ),
        Choice(
          'whole-licences-for-wardens',
          'Look licences up in a database that stores each one whole. Keep reports here.',
          verdict: Verdict.fits,
          result: 'One short read per licence. Reports stay fast.',
          because:
              'All 60 columns of a licence sit side by side there, and an index on the number finds them. Changes must now reach two databases.',
        ),
        Choice(
          'move-everything-back',
          'Move everything back to the old database, reports included.',
          verdict: Verdict.costs,
          result: 'Wardens are happy. Reports are 30 times slower.',
          because:
              'Every daily report again reads 60 columns of 90 million licences to use a few.',
        ),
      ],
    ),
    Scene(
      id: 'archive-catalogue-half-hour',
      story:
          'A city archive publishes its photo catalogue as one 24 GB text file. Researchers count photos by year, street or photographer. Each count reads the file over the reading room network and takes half an hour.',
      facts: [
        'Each of the 80 million lines describes one photo in 50 fields of similar size.',
        'A count uses two or three fields, and every researcher picks different ones.',
        'The researchers\' tools can fetch part of a file.',
      ],
      question: 'How should the archive publish the catalogue?',
      choices: [
        Choice(
          'zip-the-text',
          'As the same text file, compressed to a quarter of its size.',
          verdict: Verdict.costs,
          result: 'Every count now takes over seven minutes.',
          because:
              'It is the least work for the archive. But 6 GB still has to arrive each time, and most of it is fields nobody asked for.',
        ),
        Choice(
          'file-per-year',
          'As one text file for each year, so a count opens fewer files.',
          verdict: Verdict.breaks,
          result: 'Counts by street still take half an hour.',
          because:
              'Photos of one street are spread over every year, so that count reads all the files. Only questions about a few years get faster.',
        ),
        Choice(
          'ready-made-counts',
          'As ready-made counts by year, by street and by photographer.',
          verdict: Verdict.costs,
          result: 'Instant, until someone asks something new.',
          because:
              'A researcher who wants photos by camera and decade goes back to the 24 GB file and the half hour.',
        ),
        Choice(
          'fields-side-by-side',
          'As one file that is grouped by field instead of by photo.',
          verdict: Verdict.fits,
          result: 'Under two minutes for each count.',
          because:
              'A tool fetches only its fields. Three of 50 are about 1.4 GB, which this network carries in under two minutes. Parquet files do this in large blocks of rows.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'ClickHouse: what is a columnar database?',
      'https://clickhouse.com/docs/resources/support-center/knowledge-base/general-faqs/columnar-database',
    ),
    Source(
      'Apache Parquet: file format',
      'https://parquet.apache.org/docs/file-format/',
    ),
  ],
);
