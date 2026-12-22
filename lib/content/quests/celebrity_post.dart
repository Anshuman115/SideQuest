import '../concepts/caching.dart';
import '../concepts/scalability.dart';
import '../picture.dart';
import '../quest.dart';

const celebrityPost = Quest(
  title: 'The post everyone opens',
  domain: Domain.caching,
  level: 2,
  concept: hotPartition,
  related: [cacheStampede, horizontalScaling],
  scene: Scene(
    id: 'celebrity-post',
    story:
        'A singer posts her tour dates. Millions open the post, and it starts timing out. Most other posts load fine. One of your ten cache servers is at full load. The other nine are nearly idle.',
    facts: [
      'The post is read 400,000 times a second. One cache server can answer 100,000.',
      'Each key is stored on one cache server.',
      '200 app servers read the cache. An edit may take a few seconds to show.',
    ],
    question: 'How do you get the post loading again?',
    choices: [
      Choice(
        'more-cache-servers',
        'Add ten more cache servers.',
        verdict: Verdict.breaks,
        result: 'One server still gets all 400,000 reads.',
        because:
            'The post is one key, and a key lives on one server. The new servers take other keys, which were never the problem.',
        picture: Holders('After the cache is doubled', [
          Holder('The post\'s server', [
            'Holds the post',
            '400,000 reads a second',
          ], tone: Tone.bad),
          Holder('9 old servers', ['Other keys', 'Nearly idle']),
          Holder('10 new servers', ['Other keys', 'Nearly idle']),
        ]),
      ),
      Choice(
        'longer-expiry',
        'Keep the post in the cache for a day, not an hour.',
        verdict: Verdict.breaks,
        result: 'The same 400,000 reads hit the same server.',
        because:
            'The reads were not missing the cache. They were finding the post, all on one server, faster than it can answer.',
      ),
      Choice(
        'fifty-copies',
        'Store this post under 50 keys, and let each read pick one.',
        verdict: Verdict.costs,
        result: 'The load spreads. Each edit now writes 50 keys.',
        because:
            'The keys spread over the ten servers, about 40,000 reads a second each. But someone has to spot the hot post first, and a missed key keeps showing the old text.',
      ),
      Choice(
        'copy-in-app-memory',
        'Each app server keeps posts in its own memory for one second.',
        verdict: Verdict.fits,
        result: 'The busy server gets about 200 reads a second.',
        because:
            'Each of the 200 app servers asks once a second and answers everyone else from memory. The next post that takes off gets the same help, with nobody watching.',
        picture: Bars(
          'Reads of the post reaching its cache server',
          unit: 'reads a second',
          bars: [
            Bar.amount('Today', 400000, tone: Tone.bad),
            Bar.amount('With one-second copies', 200, tone: Tone.good),
          ],
          limit: Limit('One server can answer', 100000),
        ),
      ),
    ],
  ),
  takeaway:
      'More servers spread many keys, not one. When one key is too popular, put copies of it closer to the readers.',
  limit:
      'Copies help reads, not writes. A value that must be right the instant it changes, like the last seat left, cannot sit in 200 memories for a second.',
  alternative:
      'If your app servers have no memory to spare, or start and stop for each request, store the hot key under several names in the cache instead.',
  why: [
    Explanation(
      'Why does one key stay on one server?',
      'The server is worked out from the key\'s name. The same name always gives the same answer, so every read of this post goes to the same place.',
    ),
    Explanation(
      'Why only one second?',
      'It turns thousands of reads into one, and an edit still shows almost at once. Each app server gets about 2,000 reads of this post a second and sends one of them on.',
    ),
    Explanation(
      'What happens at the moment a copy runs out?',
      'Requests that arrive before the new copy is back would all ask the cache. Let the first one fetch and make the rest wait for it.',
    ),
    Explanation(
      'Do I have to build this myself?',
      'Not always. Redis calls it client-side caching. The app keeps popular values in its own memory, and the server can tell it when one of them changes.',
    ),
  ],
  twist: Scene(
    id: 'celebrity-post-likes',
    story:
        'The post loads again. Now the likes pour in. Each one adds 1 to the same database row, and likes start to fail.',
    facts: [
      'Likes arrive 50,000 a second. One row takes about 5,000 updates a second.',
      'The database as a whole has room to spare.',
      'A like the app has accepted must not be lost.',
      'The count on screen may be a few seconds old.',
    ],
    question: 'How do you keep counting?',
    choices: [
      Choice(
        'read-copies-for-likes',
        'Add three read copies of the database.',
        verdict: Verdict.breaks,
        result: 'Likes keep failing.',
        because:
            'Read copies only answer reads. Every like still updates the one row on the main database.',
      ),
      Choice(
        'batch-likes-in-memory',
        'Each app server adds up likes in memory and writes the total every second.',
        verdict: Verdict.breaks,
        result: 'Accepted likes disappear.',
        because:
            '200 servers make only about 200 updates a second. But until it is written, an accepted like exists only in memory, and the crash takes it.',
        onlyIf: 'a server crashes before it writes',
      ),
      Choice(
        'fifty-counter-rows',
        'Keep 50 count rows, add each like to a random one, and sum them.',
        verdict: Verdict.fits,
        result: 'Each row takes about 1,000 updates a second.',
        because:
            'Every like is saved at once, well under the row limit. Reading the total means adding 50 rows, so do that every few seconds and cache the number.',
        picture: Bars(
          'Updates a second landing on one row',
          unit: 'updates a second',
          bars: [
            Bar.amount('With a single row', 50000, tone: Tone.bad),
            Bar.amount('With 50 rows, each', 1000, tone: Tone.good),
          ],
          limit: Limit('One row can take', 5000),
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'price-list-full-link',
      story:
          'A farm market app shows one price list to every seller. Each morning the pages crawl. One cache server has an idle processor but a full network link. The other cache servers are quiet.',
      facts: [
        'The list is one 3 MB value, read 500 times a second in the morning.',
        'That server\'s link carries 1.25 GB a second.',
        'Prices change once a day, and a new price may take a few minutes to show.',
        '30 web servers read the list.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'more-memory',
          'Double the memory on that cache server.',
          verdict: Verdict.breaks,
          result: 'The pages still crawl.',
          because:
              'The list already fits. Sending 3 MB 500 times a second needs 1.5 GB a second, more than the link can carry.',
        ),
        Choice(
          'extra-cache-servers',
          'Add three more cache servers.',
          verdict: Verdict.breaks,
          result: 'The same link stays full.',
          because:
              'The list is still one value on one server, and that server still has to send every read of it.',
        ),
        Choice(
          'web-server-copies',
          'Keep a one-minute copy on each web server.',
          verdict: Verdict.fits,
          result: 'The link goes quiet.',
          because:
              '30 web servers each fetch 3 MB once a minute. That is about 1.5 MB a second in place of 1.5 GB.',
        ),
      ],
    ),
    Scene(
      id: 'one-seller-queue-lag',
      story:
          'A shop sends order events through a queue with six partitions, keyed by seller ID. During one seller\'s big sale, their orders run 20 minutes late. Five of the six workers are idle.',
      facts: [
        'Events for one order must stay in order. Different orders do not affect each other.',
        'One partition is read by one worker at a time.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'more-workers',
          'Start six more workers.',
          verdict: Verdict.breaks,
          result: 'The new workers sit idle.',
          because:
              'All six partitions already have a worker. This seller\'s events are still one long line in one partition.',
        ),
        Choice(
          'more-partitions',
          'Grow the queue from six partitions to 60.',
          verdict: Verdict.breaks,
          result: 'The seller still has one line.',
          because:
              'Every event from this seller carries the same key, so all of them still go to one partition and one worker.',
        ),
        Choice(
          'key-by-order',
          'Key the events by order ID instead of seller ID.',
          verdict: Verdict.fits,
          result: 'The sale spreads over all six workers.',
          because:
              'Events of one order still share a key and stay in order. When you switch, finish the old backlog before reading the new keys, or a later event can overtake an earlier one.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Redis Cluster specification: keys and hash slots',
      'https://redis.io/docs/latest/operate/oss_and_stack/reference/cluster-spec/',
    ),
    Source(
      'Redis: client-side caching',
      'https://redis.io/docs/latest/develop/reference/client-side-caching/',
    ),
  ],
);
