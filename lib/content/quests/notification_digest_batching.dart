import '../concepts/messaging.dart';
import '../picture.dart';
import '../quest.dart';

const notificationDigestBatching = Quest(
  title: 'A buzz for every like',
  domain: Domain.queues,
  level: 1,
  concept: batchWindowAggregation,
  related: [messageQueue],
  scene: Scene(
    id: 'notification-digest-batching',
    story:
        'Meera posts a photo of her new puppy. Her phone buzzes for every like. By lunch she has turned the app\'s notifications off.',
    facts: [
      'From 9:00, a new like arrives every 15 seconds for two hours.',
      'Meera wants to hear about each like within five minutes.',
      'Some of her other photos get a single like all day.',
    ],
    question: 'When should the server send a push?',
    choices: [
      Choice(
        'five-quiet-minutes',
        'After five minutes with no new like, send one summary.',
        verdict: Verdict.breaks,
        result: 'Nothing for over two hours.',
        because:
            'Each new like restarts the five minutes. With a like every 15 seconds, the quiet only comes after the last one, a little after 11:00.',
        picture: Bars(
          'Minutes until Meera gets her first push',
          unit: 'min',
          bars: [
            Bar.amount('Timer from the first like', 5, tone: Tone.good),
            Bar.amount('Waiting for quiet', 125, tone: Tone.bad),
          ],
          limit: Limit('She wants it within', 5),
        ),
      ),
      Choice(
        'window-from-first-like',
        'Start a five-minute timer at the first like, then send one summary.',
        verdict: Verdict.fits,
        result: 'One push every five minutes.',
        because:
            'Later likes join the batch but do not move the timer. A lone like on a quiet photo goes out after five minutes too.',
        picture: Messages(
          'The first two batches',
          actors: ['Friends', 'Server', 'Meera'],
          signals: [
            Signal(0, 1, 'First like, 9:00'),
            Signal.note(1, '5 minute timer starts'),
            Signal(0, 1, '19 more likes'),
            Signal(1, 2, '20 likes, at 9:05', tone: Tone.good),
            Signal(0, 1, 'Next like'),
            Signal.note(1, 'A new timer starts'),
            Signal(0, 1, '19 more likes'),
            Signal(1, 2, '20 new likes, at 9:10', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'first-like-then-mute',
        'Push the first like, then stay quiet for an hour.',
        verdict: Verdict.breaks,
        result: 'One name at 9:00. Then an hour of silence.',
        because:
            'Hundreds of likes land inside the quiet hour. It stops the buzzing, but she hears about them far later than five minutes.',
      ),
    ],
  ),
  takeaway:
      'When events keep coming, time the batch from the first one, so later ones cannot delay it.',
  limit:
      'A photo that stays popular all day still buzzes every five minutes. Then add a daily cap, or make later windows longer.',
  alternative:
      'If news only matters once activity stops, such as a search box that searches after you stop typing, waiting for quiet is right.',
  why: [
    Explanation(
      'Can the first like arrive at once?',
      'Yes. Send it straight away, then batch what follows. Knock, a notification service, offers this as a setting on its batch step.',
    ),
    Explanation(
      'Can waiting for quiet be made safe?',
      'Yes, by adding a latest send time. For example, send after five quiet minutes, or 30 minutes after the first like, whichever comes first. Without that limit, a steady stream holds the push for as long as it lasts.',
    ),
    Explanation(
      'Where do the waiting likes live?',
      'In a database or a queue, together with the time the batch closes. If they only sit in one server\'s memory, a restart loses them.',
    ),
  ],
  twist: Scene(
    id: 'likes-during-the-send',
    story:
        'The timer ends. A worker reads 20 likes and sends the push. While it is sending, one more like joins the same list.',
    facts: ['Sending a push can take a few seconds.'],
    question: 'How should the worker clear the list?',
    choices: [
      Choice(
        'empty-the-list',
        'Empty the whole list once the push is sent.',
        verdict: Verdict.breaks,
        result: 'One like is never announced.',
        because:
            'It arrived after the worker read the list. It is wiped along with the 20 that were counted.',
      ),
      Choice(
        'remove-what-was-read',
        'Remove only the 20 it read, and time the rest from the oldest one left.',
        verdict: Verdict.fits,
        result: 'Like 21 goes in the next push.',
        because:
            'The worker noted which likes it counted. Anything newer stays on the list and goes out within five minutes of arriving.',
        picture: Holders('After the first push', [
          Holder('Sent to Meera', ['Likes 1 to 20'], tone: Tone.good),
          Holder('Still on the list', ['Like 21', 'Timer running']),
        ]),
      ),
      Choice(
        'make-likes-wait',
        'Make new likes wait until the push is sent and cleared.',
        verdict: Verdict.costs,
        result: 'Friends\' taps hang during every send.',
        because:
            'No like is lost, but a tap on a heart now waits for a push service to answer. Popular photos send often.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'village-till-uploads',
      story:
          'A bakery chain\'s tills send sales to head office 100 at a time. The village shop\'s Saturday sales do not show up until Monday.',
      facts: [
        'A city shop makes 100 sales a minute. The village shop makes 10 an hour.',
        'Head office wants every sale within five minutes.',
        'Each upload costs a small fee.',
      ],
      question: 'When should a till upload?',
      choices: [
        Choice(
          'batches-of-ten',
          'Upload every 10 sales instead of every 100.',
          verdict: Verdict.breaks,
          result: 'Village sales can still wait an hour.',
          because:
              'Ten sales take an hour there. City shops now pay for ten times as many uploads.',
        ),
        Choice(
          'full-or-five-minutes',
          'At 100 sales, or five minutes after the oldest unsent one.',
          verdict: Verdict.fits,
          result: 'Every shop is on time.',
          because:
              'City shops reach 100 first and pay one fee a minute. The village shop rarely has 100 waiting, so the five-minute limit sends its sales.',
        ),
        Choice(
          'every-sale',
          'Upload every sale the moment it happens.',
          verdict: Verdict.costs,
          result: 'On time, with 100 times the city fees.',
          because:
              'A city shop goes from one upload a minute to 100, though head office is happy to wait five minutes.',
        ),
      ],
    ),
    Scene(
      id: 'wedding-album-message',
      story:
          'A photographer uploads a wedding album, one photo after another. The family get a message partway through, open it, and find half an album.',
      facts: [
        'An album has 300 to 900 photos and takes up to 40 minutes.',
        'During an upload, the next photo arrives within 20 seconds.',
        'The family want one message, once the album is complete.',
        'A few minutes of delay is fine. Nobody presses a Done button.',
      ],
      question: 'When should the message go out?',
      choices: [
        Choice(
          'ten-minutes-after-first',
          'Ten minutes after the first photo arrives.',
          verdict: Verdict.breaks,
          result: 'The family open half an album.',
          because:
              'The clock started at the first photo knows nothing about how many are still coming.',
          onlyIf: 'the upload takes more than ten minutes',
        ),
        Choice(
          'after-two-quiet-minutes',
          'After two minutes with no new photo.',
          verdict: Verdict.fits,
          result: 'One message, with the album complete.',
          because:
              'Gaps during an upload stay under 20 seconds, so two quiet minutes only happen once it has finished.',
        ),
        Choice(
          'every-hundred-photos',
          'Each time another 100 photos have arrived.',
          verdict: Verdict.breaks,
          result: 'At least three messages per album.',
          because:
              'The smallest album has 300 photos. The family wanted one message, and early ones still show part of an album.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Knock: batch function, fixed and sliding windows',
      'https://docs.knock.app/designing-workflows/batch-function',
    ),
  ],
);
