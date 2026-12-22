import '../concepts/caching.dart';
import '../concepts/interview_fundamentals.dart';
import '../picture.dart';
import '../quest.dart';

const cdnVideoThumbnails = Quest(
  title: 'Grey boxes in São Paulo',
  domain: Domain.caching,
  level: 1,
  concept: cdn,
  related: [latencyVsThroughput],
  scene: Scene(
    id: 'cdn-video-thumbnails',
    story:
        'A video app runs its servers in Mumbai. There, thumbnails appear at once. In São Paulo the home screen shows grey boxes for a second or more before the pictures arrive.',
    facts: [
      'São Paulo to Mumbai and back takes 300 ms. The server needs 5 ms.',
      'Viewers are on five continents. A few thumbnails get most of the views.',
      'A thumbnail file is never edited once it is made.',
      'Your team is three people.',
    ],
    question: 'How do you get thumbnails on screen quickly everywhere?',
    choices: [
      Choice(
        'bigger-thumbnail-server',
        'Move thumbnails to a much faster server with more bandwidth in Mumbai.',
        verdict: Verdict.breaks,
        result: 'São Paulo still sees grey boxes.',
        because:
            'The server was taking 5 ms. The wait is the trip across the world, and a new connection makes that trip several times before the first picture arrives.',
        picture: Bars(
          'One round trip for a viewer in São Paulo',
          unit: 'ms',
          bars: [
            Bar.amount('Travel to Mumbai and back', 300, tone: Tone.bad),
            Bar.amount('Server work', 5),
          ],
        ),
      ),
      Choice(
        'smaller-thumbnails',
        'Compress every thumbnail to a quarter of its size.',
        verdict: Verdict.breaks,
        result: 'Smaller files, and still a slow start.',
        because:
            'Small files arrive a little sooner. But every request still travels to Mumbai and back before a single byte shows.',
      ),
      Choice(
        'own-servers-per-continent',
        'Run your own copy of the servers and files on each continent.',
        verdict: Verdict.costs,
        result: 'Much faster for viewers, much more to run.',
        because:
            'Every location needs every thumbnail copied to it, even ones nobody there opens. Three people now look after servers on five continents.',
      ),
      Choice(
        'cdn-edge-replication',
        'Use a network of caches in many cities, filled when viewers ask.',
        verdict: Verdict.fits,
        result: 'Popular thumbnails load from a nearby city.',
        because:
            'The first viewer near a cache waits for Mumbai. The cache keeps a copy, and the next viewers there get it without the long trip.',
        picture: Messages(
          'Two viewers in São Paulo, one after the other',
          actors: ['Viewers', 'Cache in SP', 'Mumbai'],
          signals: [
            Signal(0, 1, 'First: thumbnail 71'),
            Signal(1, 2, 'Thumbnail 71'),
            Signal(2, 1, 'Here it is'),
            Signal(1, 0, 'Here it is'),
            Signal.note(1, 'Keeps a copy', tone: Tone.good),
            Signal(0, 1, 'Next: thumbnail 71'),
            Signal(1, 0, 'From the copy', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'A faster server cannot shorten the distance. Keep copies of files that do not change near the people who open them.',
  limit:
      'The first viewer near each cache still waits for Mumbai, and rarely opened files get dropped. Pages with one person\'s private data must not be shared this way.',
  alternative:
      'If nearly all your viewers are close to Mumbai, serving the files straight from there is simpler and costs less.',
  why: [
    Explanation(
      'Why does distance cost so much?',
      'Signals in cables have a top speed, and the path is long and indirect. A faster server cannot change that. Only moving the file closer can.',
    ),
    Explanation(
      'Who pays for the first slow load?',
      'The first viewer near each cache. The cache has nothing yet, so it fetches from Mumbai. A popular thumbnail pays this once in each place, then thousands benefit.',
    ),
    Explanation(
      'How long should a cache keep a copy?',
      'For a file that never changes at its address, very long. A year is common. A cache with limited room may still drop files that few people open.',
    ),
    Explanation(
      'What is this network called?',
      'A content delivery network, or CDN. You rent one rather than build it. CloudFront, Cloudflare and Akamai are examples.',
    ),
  ],
  twist: Scene(
    id: 'swap-a-cached-thumbnail',
    story:
        'A creator wants a new thumbnail on their most watched video. Millions of people have already seen the old one.',
    facts: [
      'Caches and phones were told they may keep each picture for a year.',
      'The app fetches the list of videos and picture addresses fresh.',
    ],
    question: 'How do you get the new picture to everyone?',
    choices: [
      Choice(
        'overwrite-same-address',
        'Upload the new picture over the old one at the same address.',
        verdict: Verdict.breaks,
        result: 'Many viewers keep seeing the old picture.',
        because:
            'Caches and phones that hold a copy are still allowed to use it, so they do not ask Mumbai again.',
      ),
      Choice(
        'overwrite-then-purge',
        'Overwrite the file, then tell the cache network to delete its copies.',
        verdict: Verdict.breaks,
        result: 'Old pictures stay on some phones.',
        because:
            'The network fetches the new file. A phone that saved the old one never asks the network, and you cannot reach into it.',
        picture: Holders('After the network deletes its copies', [
          Holder('Mumbai', ['New picture']),
          Holder('Cache in São Paulo', ['Empty, will fetch the new one']),
          Holder('A viewer\'s phone', [
            'Old picture, allowed for a year',
          ], tone: Tone.bad),
        ]),
      ),
      Choice(
        'new-address-per-version',
        'Give the new picture a new address and list that one.',
        verdict: Verdict.fits,
        result: 'Everyone sees it at the next refresh.',
        because:
            'No cache or phone holds anything for the new address, so it must be fetched. The old copies are never asked for again.',
        picture: Messages(
          'The fresh list points somewhere new',
          actors: ['Phone', 'Cache', 'Mumbai'],
          signals: [
            Signal(0, 2, 'What videos are there?'),
            Signal(2, 0, 'Video 71, picture 71-v2'),
            Signal(0, 1, 'Picture 71-v2'),
            Signal(1, 2, 'Picture 71-v2'),
            Signal(2, 1, 'New picture'),
            Signal(1, 0, 'New picture', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'wrong-report-card',
      story:
          'A school puts a cache network in front of its whole website to speed up photos. The next day a parent opens the report card page and sees another child\'s marks.',
      facts: [
        'The network matches saved pages by address only.',
        'Every parent opens the same address, /report-card.',
        'Photos are the same for everyone.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'five-second-copies',
          'Keep every saved page for only five seconds.',
          verdict: Verdict.breaks,
          result: 'Marks can still reach the wrong parent.',
          because:
              'The network still saves one parent\'s page and hands it to the next.',
          onlyIf: 'two parents open it within five seconds',
        ),
        Choice(
          'never-store-report-card',
          'Stop caching the report card, and purge it.',
          verdict: Verdict.fits,
          result: 'Each parent gets their own marks.',
          because:
              'The old copy is gone and no new one is saved, so the page comes from the school\'s server. Photos are still saved near parents and stay fast.',
        ),
        Choice(
          'remove-cache-network',
          'Take the cache network off the whole website.',
          verdict: Verdict.costs,
          result: 'No more mix-ups, but photos are slow.',
          because:
              'It stops the leak by giving up the speed for photos too, which were safe to share.',
        ),
      ],
    ),
    Scene(
      id: 'tracking-tag-on-images',
      story:
          'A news site uses a cache network for photos. Since marketing added ?share= with a random code to every link, the site\'s own server is swamped with photo requests.',
      facts: [
        'The network saves a separate copy for each full address, code included.',
        'The code is only for counting. The photo is the same.',
        'Marketing counts codes from the network\'s request logs.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'keep-photos-longer',
          'Keep saved photos for a year, not a day.',
          verdict: Verdict.breaks,
          result: 'The server stays swamped.',
          because:
              'Each new code makes an address the network has never seen. How long it keeps old ones does not matter.',
        ),
        Choice(
          'bigger-photo-server',
          'Move to a server that can carry the whole load.',
          verdict: Verdict.costs,
          result: 'Pages recover, at a higher bill.',
          because:
              'You pay to serve the same photo again and again, when the network already has it saved under another code.',
        ),
        Choice(
          'ignore-code-in-cache-key',
          'Tell the network to ignore the code when matching saved photos.',
          verdict: Verdict.fits,
          result: 'One saved photo answers every share link.',
          because:
              'All the links now match the same copy. The logs still record the full address, so marketing keeps its counts.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Amazon CloudFront: how content is delivered',
      'https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/HowCloudFrontWorks.html',
    ),
    Source(
      'Amazon CloudFront: versioned names and invalidation',
      'https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/Invalidation.html',
    ),
  ],
);
