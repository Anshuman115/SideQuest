import '../concepts/interview_fundamentals.dart';
import '../concepts/storage.dart';
import '../picture.dart';
import '../quest.dart';

const photoStorageEstimate = Quest(
  title: 'Three years of dog photos',
  domain: Domain.reliability,
  level: 1,
  concept: backOfEnvelopeEstimation,
  related: [derivedThumbnailGeneration, objectStorage],
  scene: Scene(
    id: 'photo-storage-estimate',
    story:
        "A dog walking app sends owners a photo after each walk. It is about to promise that every photo stays for three years. The photos sit on one server's disk.",
    facts: [
      'Walkers upload 5,000 photos a day, 4 MB each.',
      'The disk holds 10 TB, and backups are handled elsewhere.',
      'Owners only look on their phones, where a 1 MB copy looks the same.',
      'The team will not take on a new monthly bill.',
    ],
    question: 'Which plan lasts the three years?',
    choices: [
      Choice(
        'second-disk',
        'Add a second 10 TB disk and save photos as they arrive.',
        verdict: Verdict.breaks,
        result: 'Both disks are full after 1,000 days.',
        because:
            'Each day adds 20 GB. Three years is about 1,100 days, so you need about 22 TB and have 20.',
        picture: Bars(
          'Photos saved as they arrive, over three years',
          unit: 'TB',
          bars: [Bar.amount('Needed', 22, tone: Tone.bad)],
          limit: Limit('Two disks', 20),
        ),
      ),
      Choice(
        'shrink-before-saving',
        'Shrink each photo to 1 MB, then save it on the same disk.',
        verdict: Verdict.fits,
        result: 'About 5.5 TB after three years.',
        because:
            'Each day now adds 5 GB. Even with 1,100 days of photos, the one disk is little more than half full.',
        picture: Bars(
          'Disk used after three years',
          unit: 'TB',
          bars: [
            Bar.amount('4 MB photos', 22, tone: Tone.bad),
            Bar.amount('1 MB copies', 5.5, tone: Tone.good),
          ],
          limit: Limit('The disk', 10),
        ),
      ),
      Choice(
        'storage-service',
        'Move the full photos to a storage service that grows as needed.',
        verdict: Verdict.costs,
        result: 'Nothing runs out. You pay to keep 22 TB.',
        because:
            'It lasts, but it adds the monthly bill the team ruled out. Three quarters of what you pay for is detail no owner can see.',
      ),
    ],
  ),
  takeaway:
      'Multiply size by count by time before you choose. A few lines of sums show which plan runs out.',
  limit:
      'The sum is only as good as its inputs. If walks double or walkers start sending video, do it again.',
  alternative:
      'If owners may one day want to print a photo, and the team can pay monthly, keep the full files in storage that can grow.',
  why: [
    Explanation(
      'How do you work this out quickly?',
      '5,000 photos of 4 MB is 20 GB a day. Call three years 1,100 days. That gives 22,000 GB, which is 22 TB.',
    ),
    Explanation(
      'Why are rough numbers good enough?',
      'The question is whether about 22 TB fits in 10 or 20. Being a few percent out does not change the answer.',
    ),
    Explanation(
      'What did this sum leave out?',
      'Growth. It assumes 5,000 walks every day for three years. If the company plans to grow, put that in before choosing.',
    ),
  ],
  twist: Scene(
    id: 'dog-feed-evening',
    story:
        'The app adds a feed of dogs nearby. On the first evening it crawls, and photos take many seconds to appear.',
    facts: [
      "A visit loads twenty 1 MB photos. The server's network link can send 125 MB a second.",
      'There are 50,000 visits a day, 25,000 of them between 6 and 7 p.m.',
      'A 50 KB preview looks sharp enough in the feed.',
    ],
    question: 'How do you get the feed through the evening?',
    choices: [
      Choice(
        'trust-the-average',
        'Speed up the database, as the feed averages only 12 MB a second.',
        verdict: Verdict.breaks,
        result: 'Every evening, the feed crawls again.',
        because:
            'Half the day falls into one hour. 25,000 visits of 20 MB is 500 GB, or about 140 MB a second, more than the link can send.',
        picture: Bars(
          'What the server must send each second',
          unit: 'MB',
          bars: [
            Bar.amount('Daily average', 12),
            Bar.amount('6 to 7 p.m.', 140, tone: Tone.bad),
          ],
          limit: Limit('The link can send', 125),
        ),
      ),
      Choice(
        'preview-in-feed',
        'Show 50 KB previews, and load the 1 MB photo on tap.',
        verdict: Verdict.fits,
        result: 'The busy hour needs about 7 MB a second.',
        because:
            'Each visit now loads 1 MB instead of 20. Even with some taps, there is plenty of room.',
      ),
      Choice(
        'faster-link',
        'Pay for a network link that sends 250 MB a second.',
        verdict: Verdict.costs,
        result: 'The server keeps up again, at a higher price.',
        because:
            '140 MB a second now fits. But every visit still downloads 20 MB to show small pictures, on the owner\'s data plan.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'lesson-recordings-upload',
      story:
          'A school records its lessons and uploads them overnight. Each morning a few from the day before are still missing, and the backlog grows all week.',
      facts: [
        'Each school day makes 200 recordings of 1 GB each.',
        'The line sends 5 MB a second and is free for 10 hours a night.',
        'At 250 MB, a recording is still clear enough to watch.',
        'The school cannot take on any new monthly fee.',
      ],
      question: 'What clears each day before morning?',
      choices: [
        Choice(
          'upload-many-at-once',
          'Upload twenty recordings at a time instead of one.',
          verdict: Verdict.breaks,
          result: 'The backlog still grows.',
          because:
              'The line sends 5 MB a second however you share it. Ten hours moves 180 GB, and each day makes 200.',
        ),
        Choice(
          'compress-first',
          'Shrink each recording to 250 MB before uploading.',
          verdict: Verdict.fits,
          result: 'The day is uploaded in under 3 hours.',
          because:
              'A day is now 50 GB. At 5 MB a second that takes about 10,000 seconds.',
          picture: Bars(
            'One night of uploading',
            unit: 'GB',
            bars: [
              Bar.amount('A day as recorded', 200, tone: Tone.bad),
              Bar.amount('A day shrunk', 50, tone: Tone.good),
            ],
            limit: Limit('One night can send', 180),
          ),
        ),
        Choice(
          'second-line',
          'Rent a second line of the same speed for the recordings.',
          verdict: Verdict.costs,
          result: 'Each night clears, for a monthly fee.',
          because:
              'Two lines move 360 GB a night, which is enough. But the school cannot take on the fee, and shrinking the files needs none.',
        ),
      ],
    ),
    Scene(
      id: 'chess-profiles-memory',
      story:
          "A chess site's profile pages are slow because each view reads from a busy database. Someone proposes a group of six cache servers to hold the profiles.",
      facts: [
        'There are 2 million players, with 5 KB of profile each.',
        'One server with 64 GB of memory can handle all the views.',
        'If the cache restarts, the database can carry the load while it refills.',
      ],
      question: 'What do you set up?',
      choices: [
        Choice(
          'six-servers',
          'Build the six servers and share the profiles between them.',
          verdict: Verdict.costs,
          result: 'Pages are fast. You run six machines for 10 GB.',
          because:
              'It works, but you now place and watch profiles across six machines when one had room for six times the data.',
        ),
        Choice(
          'one-cache-server',
          'Put every profile in the memory of one 64 GB server.',
          verdict: Verdict.fits,
          result: 'Fast pages from one machine.',
          because:
              '2 million profiles of 5 KB is 10 GB. It fits many times over, with space for years of new players.',
          picture: Bars(
            'Memory needed and memory on offer',
            unit: 'GB',
            bars: [Bar.amount('All profiles', 10, tone: Tone.good)],
            limit: Limit('One server', 64),
          ),
        ),
        Choice(
          'inside-web-servers',
          'Load all profiles into each web server, which has 4 GB free.',
          verdict: Verdict.breaks,
          result: 'The web servers run out of memory.',
          because: 'The profiles need 10 GB, and each server has 4.',
        ),
      ],
    ),
  ],
);
