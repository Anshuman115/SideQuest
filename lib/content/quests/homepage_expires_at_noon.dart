import '../concepts/caching.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const homepageExpiresAtNoon = Quest(
  title: 'Every ten minutes, the page hangs',
  domain: Domain.caching,
  level: 2,
  concept: cacheStampede,
  related: [cacheAside, thunderingHerd],
  scene: Scene(
    id: 'homepage-expires-at-noon',
    story:
        "A recipe site's front page opens at once. But at 12:00, 12:10 and 12:20 it leaves people waiting for up to 45 seconds, and the database is flat out. In between, the database is almost idle.",
    facts: [
      'The page is built from the database, then cached for ten minutes.',
      'A build takes 3 seconds. The database can run 100 at once.',
      'About 500 people open the page every second.',
      'Nobody minds a front page that is a few minutes old.',
    ],
    question: 'How do you stop the page hanging?',
    choices: [
      Choice(
        'cache-for-an-hour',
        'Cache the page for an hour instead of ten minutes.',
        verdict: Verdict.breaks,
        result: 'The same hang, once an hour.',
        because:
            'When the hour is up, 500 people a second still find nothing cached, and each of them starts a build.',
      ),
      Choice(
        'random-lifetime',
        'Give the page a random lifetime, between 8 and 12 minutes.',
        verdict: Verdict.breaks,
        result: 'The same hang, at a time nobody can predict.',
        because:
            'There is only one page. Whenever it expires, the whole crowd finds it gone.',
        picture: Bars(
          'Builds started in the first 3 seconds after it expires',
          unit: 'builds',
          bars: [
            Bar.amount('Ten minutes exactly', 1500, tone: Tone.bad),
            Bar.amount('Random, 8 to 12 minutes', 1500, tone: Tone.bad),
          ],
          limit: Limit('Database can run at once', 100),
        ),
      ),
      Choice(
        'one-builds-rest-wait',
        'Let one request build the new page, and make everyone else wait for it.',
        verdict: Verdict.costs,
        result: 'One build. 1,500 people wait up to 3 seconds.',
        because:
            'The database stays calm. But 500 people a second arrive during a 3 second build, and this happens six times an hour.',
        picture: Bars(
          'Three visitors who arrive during the build',
          unit: 's',
          bars: [
            Bar('The build', 0, 3),
            Bar('Visitor at 0 s waits', 0, 3, tone: Tone.bad),
            Bar('Visitor at 1 s waits', 0, 2, tone: Tone.bad),
            Bar('Visitor at 2 s waits', 0, 1, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'one-builds-rest-get-old',
        'Let one request build the new page, and show everyone else the previous one.',
        verdict: Verdict.fits,
        result: 'One build. The crowd notices nothing.',
        because:
            'The cache keeps the old page a little past its ten minutes. For 3 seconds people get that copy, and then the new one takes over.',
        picture: Messages(
          'Two requests just after the page expires',
          actors: ['Request 1', 'Cache', 'Request 2', 'Database'],
          signals: [
            Signal(0, 1, 'Front page?'),
            Signal(1, 0, 'Expired. You rebuild it'),
            Signal(0, 3, 'Build queries'),
            Signal(2, 1, 'Front page?'),
            Signal(1, 2, 'Here is the old one', tone: Tone.good),
            Signal(3, 0, 'Results'),
            Signal(0, 1, 'Keep the new page', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'When a busy entry expires, let one request rebuild it and give everyone else the old copy meanwhile.',
  limit:
      'If the cache restarts empty, there is no old copy, and people have to wait for the first build. If builds keep failing, the old page also needs a maximum age.',
  alternative:
      'If people open the page day and night, a job can rebuild it every nine minutes, before it ever expires. That job then needs watching.',
  why: [
    Explanation(
      'Why 1,500 builds for one page?',
      'A build takes 3 seconds, and 500 people arrive in each of them. Nobody has finished yet, so every one of them finds nothing and starts a build. The database runs 100 at a time, so the last ones wait 45 seconds.',
    ),
    Explanation(
      'How is the one request chosen?',
      'The first request puts a small marker in the cache, with a command that fails if the marker is already there. The others see the marker and leave the build alone. The marker expires by itself, in case the builder dies.',
    ),
    Explanation(
      'Do I have to write this myself?',
      'Often not. nginx can do it, but you have to switch it on. proxy_cache_use_stale with "updating" serves the old copy while one request fetches a new one. proxy_cache_lock covers the very first build, when there is no copy yet.',
    ),
    Explanation(
      'Does it make a real difference?',
      'Facebook measured keys that were prone to this for a week. Queries to the database peaked at 17,000 a second. With a rule that let one request per key through every ten seconds, the peak was 1,300.',
    ),
  ],
  twist: Scene(
    id: 'corrected-recipe-deletes-page',
    story:
        'The hangs are gone. Then the front page carries a bean recipe that makes people ill. An editor corrects it, and her tool deletes the cached page. At once the database is flat out again.',
    facts: [
      'A correction must be on the page within ten seconds.',
      'A build still takes 3 seconds.',
      'The owner wants no more complaints about a slow front page.',
    ],
    question: 'What should her tool do after a correction?',
    choices: [
      Choice(
        'delete-and-wait',
        'Delete the page, and make everyone wait while one request rebuilds it.',
        verdict: Verdict.costs,
        result: 'No flood. 1,500 people wait for the page.',
        because:
            'Nobody sees the bad recipe again. But every correction makes 1,500 people wait, only to hide the old page for 3 seconds the rule would allow.',
      ),
      Choice(
        'mark-as-expired',
        'Mark the page as expired, and leave it there until the new one is built.',
        verdict: Verdict.fits,
        result: 'The correction is up in about 3 seconds.',
        because:
            'The old page is still there to hand out, so one request builds and the rest do not wait. They see the old recipe for 3 more seconds.',
        picture: Bars(
          'After the editor presses Save at second 0',
          unit: 's',
          bars: [
            Bar('Others see the old page', 0, 3),
            Bar('New page is out', 0, 3, tone: Tone.good),
          ],
          limit: Limit('Correction must be up', 10),
        ),
      ),
      Choice(
        'wait-for-expiry',
        'Leave the cached page alone, since it expires within ten minutes.',
        verdict: Verdict.breaks,
        result: 'The bad recipe stays up for too long.',
        because:
            'There is no flood. But a page that was built just before the correction keeps the bad recipe for almost ten minutes.',
        onlyIf: 'the page has more than seven seconds left to live',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'euro-rate-refused-calls',
      story:
          'A chain of currency desks has 400 tills. Your server keeps the euro rate for one minute, then asks a rate company for a new one. Once a minute, that company blocks you for calling too often.',
      facts: [
        'Tills ask your server 200 times a second. The company takes 0.2 seconds to answer.',
        'It allows ten calls a minute.',
        'A deal on a rate more than a minute old loses money.',
      ],
      question: 'What should your server do when the minute is up?',
      choices: [
        Choice(
          'last-rate-meanwhile',
          'Make one call, and give the other tills the last rate until it returns.',
          verdict: Verdict.breaks,
          result: 'About 40 tills sell at an expired rate.',
          because:
              'That is one call, as it should be. But 200 requests a second for 0.2 seconds is 40 tills, every minute, that get a rate too old to sell at.',
        ),
        Choice(
          'share-one-call',
          'Make one call, and let the other tills wait for its answer.',
          verdict: Verdict.fits,
          result: 'One call a minute. 40 tills wait 0.2 seconds.',
          because:
              'Nobody at a till notices a fifth of a second, and no deal uses an old rate.',
        ),
        Choice(
          'five-minute-rate',
          'Keep each rate for five minutes, so you call a fifth as often.',
          verdict: Verdict.breaks,
          result: 'Still blocked, and selling at old rates.',
          because:
              'When the five minutes are up, about 40 calls still go out together. For the four minutes before that, every deal loses money.',
        ),
      ],
    ),
    Scene(
      id: 'job-pages-rush-at-nine',
      story:
          "Every morning from 9:00 to 9:10, a job board's database is overloaded and employers cannot post jobs. It began when the cache server restarted, empty, on Monday at 9:00.",
      facts: [
        'The cache holds 60,000 job pages, each for exactly 24 hours.',
        'Each page gets about one visit a minute.',
        'The database can build 100 pages a second.',
      ],
      question: 'How do you stop the morning rush?',
      choices: [
        Choice(
          'old-job-page-meanwhile',
          'Show the expired page while one request rebuilds it in the background.',
          verdict: Verdict.breaks,
          result: 'Visitors are fine. Employers still cannot post.',
          because:
              'No page has a crowd waiting for it. The rush is 60,000 different pages that all need a build in the same few minutes.',
        ),
        Choice(
          'lifetime-20-to-28-hours',
          'Cache each page for a random time between 20 and 28 hours.',
          verdict: Verdict.fits,
          result: 'One more bad morning. Then two builds a second.',
          because:
              'Tomorrow at 9:00 the old pages still expire together. Each new copy gets its own lifetime, so after that the 60,000 builds are spread over eight hours.',
        ),
        Choice(
          'cache-two-days',
          'Cache each page for 48 hours instead of 24.',
          verdict: Verdict.breaks,
          result: 'The same rush, every second morning.',
          because: 'The pages still expire together, only half as often.',
        ),
        Choice(
          'database-for-the-rush',
          'Move to a database that can build 1,000 pages a second.',
          verdict: Verdict.costs,
          result: 'It copes. You pay for it all day.',
          because:
              '60,000 pages with a visit a minute is 1,000 visits a second. At 9:00 nearly every one needs a build. A few minutes later the bigger machine has nothing to do.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Scaling Memcache at Facebook (section 3.2.1, leases)',
      'https://www.usenix.org/system/files/conference/nsdi13/nsdi13-final170_update.pdf',
    ),
    Source(
      'nginx: proxy_cache_lock and proxy_cache_use_stale',
      'https://nginx.org/en/docs/http/ngx_http_proxy_module.html',
    ),
  ],
);
