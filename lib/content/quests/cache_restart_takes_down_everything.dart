import '../concepts/caching.dart';
import '../concepts/interview_fundamentals.dart';
import '../picture.dart';
import '../quest.dart';

const cacheRestartTakesDownEverything = Quest(
  title: 'Back in 20 seconds, still down',
  domain: Domain.caching,
  level: 3,
  concept: cacheWarming,
  related: [cacheStampede, backOfEnvelopeEstimation],
  scene: Scene(
    id: 'cache-restart-takes-down-everything',
    story:
        "A job board's cache server restarts at 14:02. It is back in 20 seconds, with nothing in it. An hour later, pages still time out, and the cache is still almost empty.",
    facts: [
      'People read 20,000 job pages a second. Normally the cache answers 19 of every 20.',
      'The database can answer 3,000 reads a second. Above that, most of them time out.',
      'The reads are spread over 400,000 pages. Nobody has a list of the busy ones.',
    ],
    question: 'How do you get the site back?',
    choices: [
      Choice(
        'one-rebuild-per-page',
        'Let everyone in, but let only one request at a time rebuild each page.',
        verdict: Verdict.breaks,
        result: 'Still far more than 3,000 reads a second.',
        because:
            'That helps when a crowd wants one page. Here 20,000 people a second want thousands of different pages, and each page needs its own read.',
      ),
      Choice(
        'one-in-ten-visitors',
        'Let in one visitor in ten, and more of them as the cache fills.',
        verdict: Verdict.fits,
        result: '2,000 reads a second. The database can answer.',
        because:
            'Each answer stays in the cache, so the next group sends fewer reads to the database. Until then, nine in ten visitors see a "please come back soon" page.',
        picture: Bars(
          'Reads a second that reach the database',
          unit: 'reads',
          bars: [
            Bar.amount('Everyone, cache empty', 20000, tone: Tone.bad),
            Bar.amount('1 in 10, cache empty', 2000, tone: Tone.good),
            Bar.amount('1 in 4, half in cache', 2500, tone: Tone.good),
            Bar.amount('Everyone, 19 of 20 in cache', 1000, tone: Tone.good),
          ],
          limit: Limit('Database can answer', 3000),
        ),
      ),
      Choice(
        'six-more-copies',
        'Add six more copies of the database, and share the reads between all seven.',
        verdict: Verdict.costs,
        result: 'It works, once six copies have been made.',
        because:
            'Seven can answer 21,000 reads a second. But the copies have to be read from the database that is overloaded now. Afterwards you pay for seven to do the work of one.',
        picture: Bars(
          'Seven databases, before and after the cache fills',
          unit: 'reads',
          bars: [
            Bar.amount('Asked for, cache empty', 20000),
            Bar.amount('Asked for, cache full', 1000),
          ],
          limit: Limit('Seven can answer', 21000),
        ),
      ),
      Choice(
        'restart-the-database',
        'Restart the database, to clear out the reads that are stuck.',
        verdict: Verdict.breaks,
        result: 'It is overloaded again within a second.',
        because:
            'The stuck reads are gone. The cache is as empty as before, and the next second brings 20,000 new ones.',
      ),
    ],
  ),
  takeaway:
      'Work out what the database gets when the cache is empty. If that is too much, let people back in slowly.',
  limit:
      'You need a switch that turns visitors away, and it has to exist before the bad day. Without one, you have to build it while the site is down.',
  alternative:
      'If the cache has room for every page, close the site and load all 400,000. At 3,000 a second, that takes a little over two minutes.',
  why: [
    Explanation(
      'How does 19 in 20 turn into an outage?',
      'Look at the reads that the cache does not answer. Normally that is 1 in 20, or 1,000 a second. With nothing cached it is all 20,000. The database gets twenty times its usual load in one step.',
    ),
    Explanation(
      'Why did the cache not fill up by itself?',
      'A page goes into the cache only after the database has answered. An overloaded database answers too late, when the request has already given up. So hardly anything gets stored, and the next request finds nothing again.',
    ),
    Explanation(
      'Can I know this before it happens?',
      'Yes, with the same sum. Google\'s book on running services has names for the two results. Lose a latency cache, and the service gets slower. Lose a capacity cache, and the service cannot carry its normal traffic.',
    ),
  ],
  twist: Scene(
    id: 'move-to-a-bigger-cache',
    story:
        'The site is back. Next month you have to move to a bigger cache server, and that one also starts out empty. This time you can plan it, and nobody should notice.',
    facts: [
      'At four in the morning, people read 4,000 pages a second. By day it is 20,000.',
      'When a job is filled, the app deletes its page from the cache.',
      'The old cache server can keep running as long as you like.',
    ],
    question: 'How do you move?',
    choices: [
      Choice(
        'switch-at-four',
        'Switch to the new server at four in the morning.',
        verdict: Verdict.breaks,
        result: '4,000 reads a second. The database answers 3,000.',
        because:
            'It is the quietest hour, and it is still too much for the database with an empty cache.',
      ),
      Choice(
        'copy-the-night-before',
        'Copy everything to the new server the evening before, then switch.',
        verdict: Verdict.breaks,
        result: 'Filled jobs show as open again.',
        because:
            'The app went on deleting pages from the old server only. The copy still has them.',
        onlyIf: 'a job is filled between the copy and the switch',
      ),
      Choice(
        'ask-the-old-cache-first',
        'Switch, delete on both, and ask the old one for pages the new one lacks.',
        verdict: Verdict.fits,
        result: 'The database stays near 1,000 reads a second.',
        because:
            'The old server still answers 19 of every 20 reads, and each answer fills the new one. Do not copy a page deleted seconds ago. A copy already on its way could bring it back.',
        picture: Messages(
          'A page that the new server does not have yet',
          actors: ['App', 'New cache', 'Old cache', 'Database'],
          signals: [
            Signal(0, 1, 'Job 88?'),
            Signal(1, 0, 'Nothing here'),
            Signal(0, 2, 'Job 88?'),
            Signal(2, 0, 'Here it is', tone: Tone.good),
            Signal(0, 1, 'Keep job 88', tone: Tone.good),
            Signal.note(3, 'Not asked'),
          ],
        ),
      ),
      Choice(
        'a-tenth-each-hour',
        'Move a tenth of the pages to the new server each hour, over ten hours.',
        verdict: Verdict.costs,
        result: 'It holds, at 2,900 reads out of 3,000.',
        because:
            'Each tenth brings 2,000 reads a second that find nothing at first. The rest of the site adds 900. That leaves only 100 reads a second to spare, for ten hours.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'smaller-database-for-sailors',
      story:
          'A weather site for sailors put a cache in front of its database last year. Even in a storm, the database now uses only 8% of what it can do. Finance wants to move it to a smaller machine.',
      facts: [
        'In a storm the site gets 10,000 reads a second, and the cache answers 9 of every 10.',
        'The database can answer 12,000 a second. The smaller one could answer 4,000.',
        'Twice last year, someone emptied the cache by mistake.',
        'Sailors must be able to open the site in a storm.',
      ],
      question: 'What do you tell finance?',
      choices: [
        Choice(
          'third-is-plenty',
          'Yes. The smaller one still has room for four times what the database gets.',
          verdict: Verdict.breaks,
          result: 'The database gets more than twice what it can answer.',
          because:
              'With an empty cache, all 10,000 reads a second go to a machine that can answer 4,000. Most sailors get an error.',
          onlyIf: 'someone empties the cache again during a storm',
        ),
        Choice(
          'second-cache-and-smaller',
          'Yes, if we also run a second cache server with the same contents.',
          verdict: Verdict.breaks,
          result: 'Both caches are empty, and the site is down.',
          because:
              'The second server helps when a machine fails. A command to delete everything is passed on to it like any other change.',
          onlyIf: 'someone empties the cache again during a storm',
        ),
        Choice(
          'keep-the-size',
          'No. At this size, the database can carry the site by itself.',
          verdict: Verdict.fits,
          result: 'An empty cache means slower pages, no outage.',
          because:
              'It can answer 12,000 reads a second and would get 10,000. The 92% that looks unused is there for the day the cache is empty.',
        ),
      ],
    ),
    Scene(
      id: 'definitions-in-a-new-format',
      story:
          'A dictionary app changes the format in which it caches definitions. New servers cannot use the old entries, so they treat them as missing. The release goes to all 40 servers, and the database stops answering.',
      facts: [
        'The servers share one cache, and each reads 1,000 definitions a second.',
        'Normally the cache answers 97 of every 100. The database can answer 5,000 a second.',
        'New entries are stored next to the old ones.',
      ],
      question: 'How should the next release like this go out?',
      choices: [
        Choice(
          'ten-servers-at-a-time',
          'To ten servers at a time, ten minutes apart.',
          verdict: Verdict.breaks,
          result: 'The first ten already send 10,000 reads a second.',
          because:
              'That is twice what the database can answer. It stops answering, as it did last time, and an answer that never comes cannot be stored for the next ten.',
        ),
        Choice(
          'bigger-database-first',
          'To all 40 servers, after moving to a database ten times the size.',
          verdict: Verdict.costs,
          result: 'It holds. You need that size for minutes.',
          because:
              '40,000 reads a second fit in 50,000. Soon the new entries are there, and the database is back to about 1,200.',
        ),
        Choice(
          'two-servers-first',
          'To two servers, and to more as the new entries build up.',
          verdict: Verdict.fits,
          result: 'About 3,100 reads a second at the start.',
          because:
              'Two servers send 2,000, and the other 38 their usual 1,140. The entries those two store serve all the servers that follow. If the new code could read old entries too, nothing would be missing.',
        ),
        Choice(
          'retry-failed-reads',
          'To all 40 servers, each trying a failed read again after a second.',
          verdict: Verdict.breaks,
          result: '40,000 reads a second, and then the retries too.',
          because:
              'The database was already getting eight times what it can answer. Every retry adds to that.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Google SRE book: slow startup and cold caching',
      'https://sre.google/sre-book/addressing-cascading-failures/',
    ),
    Source(
      'Scaling Memcache at Facebook (section 4.3, cold cluster warmup)',
      'https://www.usenix.org/system/files/conference/nsdi13/nsdi13-final170_update.pdf',
    ),
  ],
);
