import '../concepts/caching.dart';
import '../concepts/scalability.dart';
import '../picture.dart';
import '../quest.dart';

const cacheClusterResize = Quest(
  title: 'Adding a fifth cache server',
  domain: Domain.caching,
  level: 2,
  concept: consistentHashing,
  related: [horizontalScaling, cacheStampede],
  scene: Scene(
    id: 'cache-cluster-resize',
    story:
        'A ticket app goes live next month with four cache servers. On a big sale day you may have to add a fifth, while traffic is at its peak.',
    facts: [
      'The cache answers nearly every read. The database can take a third of all reads.',
      'There are millions of keys, all read about equally often.',
      'Loading the cache from the database takes an hour.',
      'You learn that you need the fifth server only minutes before.',
    ],
    question: 'How should the app pick a server for each key?',
    choices: [
      Choice(
        'modulo-hashing-cold',
        'Hash the key, divide by the server count, and use the remainder.',
        verdict: Verdict.breaks,
        result: 'Four keys in five move. The database fails.',
        because:
            'A key stays only if dividing by 4 and by 5 leaves the same remainder. That is true for 4 hash values in every 20.',
        picture: Holders('Two keys when the server count goes from 4 to 5', [
          Holder('Key with hash 10', [
            'By 4: remainder 2, server 2',
            'By 5: remainder 0, server 0',
            'Moved, so it misses',
          ], tone: Tone.bad),
          Holder('Key with hash 11', [
            'By 4: remainder 3, server 3',
            'By 5: remainder 1, server 1',
            'Moved, so it misses',
          ], tone: Tone.bad),
        ]),
      ),
      Choice(
        'consistent-hashing-ring',
        'Put each server at many points on a circle. Keys use the next point.',
        verdict: Verdict.fits,
        result: 'About one key in five moves. The database copes.',
        because:
            'The new server takes small arcs from all four old ones. Every other key stays where it was, so only about a fifth of reads miss.',
        picture: Bars(
          'Keys that move when the fifth server joins',
          unit: 'of 100 keys',
          bars: [
            Bar.amount('Remainder rule', 80, tone: Tone.bad),
            Bar.amount('Points on a circle, about', 20, tone: Tone.good),
          ],
          limit: Limit('Database can take about', 33),
        ),
      ),
      Choice(
        're-cache-all-keys',
        'Use the remainder, and load moved keys before switching to five servers.',
        verdict: Verdict.breaks,
        result: 'The server arrives too late.',
        because:
            'Four keys in five must be loaded into their new place first. That is most of an hour, and the sale gives you minutes.',
      ),
    ],
  ),
  takeaway:
      'When a server joins, only its share of keys should move. Dividing by the server count moves most of them.',
  limit:
      'Some keys still move and miss once. It also does nothing for one key with huge traffic, which still lands on a single server.',
  alternative:
      'If the server count almost never changes, or an empty cache would not hurt the database, the remainder rule is simpler to write and to debug.',
  why: [
    Explanation(
      'Why does the remainder rule move so much?',
      'The answer depends on the number of servers. Change that number and most answers change, even for keys that have nothing to do with the new server.',
    ),
    Explanation(
      'How does the circle decide?',
      'Server names and keys are both hashed to spots on a circle. A key belongs to the next server point going round. A new server takes only the keys just before its own points.',
    ),
    Explanation(
      'Why many points for each server?',
      'With one point each, the gaps are uneven and one server can own far more than another. With a hundred or more, the shares even out, and a new server takes a little from everyone.',
    ),
    Explanation(
      'Do I have to write this myself?',
      'Usually not. Many cache clients have it as a setting. The memcached project says adding an eleventh server this way should move under 10% of keys, against 40% or more otherwise.',
    ),
  ],
  twist: Scene(
    id: 'resize-on-a-busy-night',
    story:
        'Sale night. The database is already busy and can take only 5% of reads. The four cache servers are full, so you need the fifth now.',
    facts: [
      'You can change the server list and each server\'s number of points.',
      'Writing and testing new code takes days.',
    ],
    question: 'How do you add it without a flood?',
    choices: [
      Choice(
        'two-servers-at-once',
        'Add two servers together, so each one takes a smaller share.',
        verdict: Verdict.breaks,
        result: 'About a third of keys miss at once.',
        because:
            'Each new server takes less than one alone would, but two of six now own a third of the circle.',
      ),
      Choice(
        'copy-keys-across',
        'Write a tool that copies the moving keys across first.',
        verdict: Verdict.breaks,
        result: 'The sale is over before the tool is ready.',
        because:
            'Copying would avoid the flood, but the tool takes days to write and test. You need the server tonight.',
      ),
      Choice(
        'points-a-few-at-a-time',
        'Give it a tenth of its points, let those fill, then add more.',
        verdict: Verdict.fits,
        result: 'About 2% of keys miss at each step.',
        because:
            'Each batch of points takes a small slice of the circle. Once those keys are cached again, add the next batch. The new server takes longer to carry its share.',
        picture: Bars(
          'Keys that miss at once',
          unit: 'of 100 keys',
          bars: [
            Bar.amount('Two servers at once', 33, tone: Tone.bad),
            Bar.amount('One server, all points', 20, tone: Tone.bad),
            Bar.amount('Each batch of a tenth', 2, tone: Tone.good),
          ],
          limit: Limit('Database can take', 5),
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'remainder-rule-you-cannot-change',
      story:
          'A game keeps player profiles in four cache servers, picked by the remainder after dividing by the server count. That rule sits in a vendor library you cannot change. You need more cache memory this week.',
      facts: [
        'During the change, the database can take 60% of reads.',
        'There is money for up to four extra servers.',
      ],
      question: 'How many servers do you go to?',
      choices: [
        Choice(
          'go-to-five',
          'Five servers.',
          verdict: Verdict.breaks,
          result: '80% of keys miss. The database fails.',
          because:
              'A key stays only if both remainders match. That happens for 4 hash values in every 20.',
        ),
        Choice(
          'go-to-six',
          'Six servers.',
          verdict: Verdict.breaks,
          result: '67% of keys miss. The database fails.',
          because:
              'Going from 4 to 6, only 4 hash values in every 12 keep their server.',
        ),
        Choice(
          'go-to-eight',
          'Eight servers.',
          verdict: Verdict.fits,
          result: 'Half the keys miss. The database copes.',
          because:
              'With double the servers, each key either keeps its number or moves up by four. Half stay put. You pay for more servers than you need.',
        ),
      ],
    ),
    Scene(
      id: 'one-cache-server-overfull',
      story:
          'Your five identical cache servers sit on a circle, one point each. One is full and keeps throwing keys out. Another is almost empty.',
      facts: [
        'Keys are read about equally often.',
        'Several times a month a server is added or removed at short notice, often at busy hours.',
        'One big reshuffle late at night would be fine.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'bigger-full-server',
          'Give the full server twice the memory.',
          verdict: Verdict.costs,
          result: 'It stops throwing keys out, for now.',
          because:
              'That server still owns a large part of the circle, and of the reads. The next server change can make another uneven split.',
        ),
        Choice(
          'back-to-remainder',
          'Switch to dividing by the server count.',
          verdict: Verdict.breaks,
          result: 'Even shares, then a flood at each change.',
          because:
              'The keys spread well, but several times a month most of them would move at once.',
        ),
        Choice(
          'many-points-each',
          'Give each server a few hundred points on the circle.',
          verdict: Verdict.fits,
          result: 'Each server holds close to a fifth.',
          because:
              'Many small gaps average out. Moving from one point to hundreds moves many keys once, so do it on the quiet night.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'memcached: configuring a client, consistent hashing',
      'https://github.com/memcached/memcached/wiki/ConfiguringClient',
    ),
    Source(
      'Dynamo paper: partitioning with virtual nodes',
      'https://www.allthingsdistributed.com/files/amazon-dynamo-sosp2007.pdf',
    ),
  ],
);
