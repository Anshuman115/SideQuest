import '../concepts/caching.dart';
import '../concepts/real_time.dart';
import '../concepts/reliability.dart';
import '../concepts/storage.dart';
import '../picture.dart';
import '../quest.dart';

const pictureFreezesEveryTenSeconds = Quest(
  title: 'The crocodile stops mid-bite',
  domain: Domain.realTime,
  level: 1,
  concept: adaptiveBitrate,
  related: [cdn, derivedThumbnailGeneration, gracefulDegradation],
  scene: Scene(
    id: 'picture-freezes-every-ten-seconds',
    story:
        'A puppet theatre streams its show. Viewers in town can count the puppets\' strings. Viewers in the hills watch the crocodile stop mid-bite every ten seconds, while a little wheel turns.',
    facts: [
      'There is one version of the video. It needs 5 Mbit/s.',
      'Homes in the hills get about 2 Mbit/s, and some evenings more.',
      'Many people in town watch on a big television.',
    ],
    question: 'What should the theatre change?',
    choices: [
      Choice(
        'one-smaller-version',
        'Send everyone a smaller version that needs 1.6 Mbit/s.',
        verdict: Verdict.costs,
        result: 'No freezing. Big televisions turn blurry.',
        because:
            'It fits through the links in the hills. In town the same soft picture is stretched over a big screen, although those homes could take three times as much.',
      ),
      Choice(
        'save-up-first',
        'Have the player save up 30 seconds of video before the show starts playing.',
        verdict: Verdict.breaks,
        result: 'It freezes after 50 seconds.',
        because:
            'In the hills, each second brings only 0.4 seconds of video. The show uses it up faster than it arrives, so 30 saved seconds last for 50.',
        picture: Bars(
          'Saved video on a 2 Mbit/s link',
          unit: 's',
          bars: [
            Bar.amount('At the start', 30),
            Bar.amount('After 25 seconds', 15),
            Bar.amount('After 50 seconds', 0, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'servers-near-the-hills',
        'Keep copies of the video on servers close to the hills.',
        verdict: Verdict.breaks,
        result: 'The crocodile still stops.',
        because:
            'The narrow part is the last stretch into each home. A server next door would still have to push 5 Mbit/s through a 2 Mbit/s link.',
      ),
      Choice(
        'pieces-in-three-sizes',
        'Cut it into short pieces in three sizes. The player picks for each.',
        verdict: Verdict.fits,
        result: 'The hills get a softer picture that keeps moving.',
        because:
            'Six seconds at 5 Mbit/s take 15 seconds to reach the hills. At 1.6 they take 4.8. The town keeps the large size, and anyone can change at the next piece.',
        picture: Bars(
          'Fetching a six-second piece at 2 Mbit/s',
          unit: 's',
          bars: [
            Bar.amount('Large, 5 Mbit/s', 15, tone: Tone.bad),
            Bar.amount('Middle, 1.6 Mbit/s', 4.8, tone: Tone.good),
            Bar.amount('Small, 0.8 Mbit/s', 2.4),
          ],
          limit: Limit('Next piece needed', 6),
        ),
      ),
    ],
  ),
  takeaway:
      'Offer one video in several sizes, in short pieces, and let each player choose again as its link changes.',
  limit:
      'A link slower than the smallest size still freezes. During a live show, every extra size is also more work for the machine that makes them.',
  alternative:
      "On a network you know, such as the screens in the theatre's own foyer, send one version that fits.",
  why: [
    Explanation(
      'How does the player know which size to pick?',
      'It can measure how fast the last pieces arrived. In HLS, a common way to stream video, a list names every size and its bit rate. The standard leaves the choosing to the player.',
    ),
    Explanation(
      'Why pieces of six seconds?',
      "It is what Apple's HLS rules ask for. Shorter pieces let the player change sooner, but each one is another request. Each piece also starts with a full picture, so that playing can begin there.",
    ),
    Explanation(
      'How many sizes do you need?',
      "Apple's example for ordinary H.264 video has nine, from 145 to 7,800 kbit/s. A small theatre can start with three: one for a weak phone signal, one for the hills, one for the town.",
    ),
  ],
  twist: Scene(
    id: 'sharp-then-blurry-then-sharp',
    story:
        'The wheel is gone. But for Femi, a viewer, the picture goes sharp, blurry, sharp, blurry, all evening. He says he liked the wheel better.',
    facts: [
      'His link swings between 9 and 2 Mbit/s, about ten seconds of each.',
      'The sizes need 5, 1.6 and 0.8 Mbit/s.',
      'The player can keep 30 seconds of video saved up.',
    ],
    question: 'When should his player change size?',
    choices: [
      Choice(
        'follow-the-last-piece',
        'After every piece, to the largest that the last speed allows.',
        verdict: Verdict.breaks,
        result: 'Sharp, blurry, sharp, blurry.',
        because:
            'The last piece came at 9, so it asks for 5. The next comes at 2, so it asks for 1.6. It copies every swing onto the screen.',
      ),
      Choice(
        'stay-small-after-a-drop',
        'Once it has dropped, it stays small until the show ends.',
        verdict: Verdict.costs,
        result: 'Steady, and blurry for the evening.',
        because:
            'One bad moment in the first minute decides the whole show. His link could carry the large size for most of it.',
      ),
      Choice(
        'watch-the-saved-video',
        'Go up above 25 saved seconds, and down below 10.',
        verdict: Verdict.fits,
        result: 'The picture stays sharp through the slow spells.',
        because:
            'Ten slow seconds at the large size cost him six saved seconds, and the next ten win them back. Only a slow spell of over half a minute would bring the picture down.',
        picture: Bars(
          'Saved video while he watches the large size',
          unit: 's',
          bars: [
            Bar.amount('Full', 30),
            Bar.amount('After ten slow seconds', 24),
            Bar.amount('After ten quick ones', 30, tone: Tone.good),
          ],
          limit: Limit('Size drops below', 10),
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'everyone-freezes-in-round-four',
      story:
          'A dance contest streams from a sports hall. A server turns the video into three sizes. In round four the picture freezes for every viewer in the same second, even for those on fast fibre.',
      facts: [
        'The camera sends 6 Mbit/s to the server.',
        "The hall's own link has dropped to 4 Mbit/s and will stay there for weeks.",
        'The next event is on Saturday.',
      ],
      question: 'What do you change before Saturday?',
      choices: [
        Choice(
          'fourth-smaller-size',
          'Add a fourth, much smaller size for viewers on slow links.',
          verdict: Verdict.breaks,
          result: 'All four sizes freeze.',
          because:
              'The server can only shrink video that it has. A third of it cannot get out of the hall in time.',
        ),
        Choice(
          'viewers-save-a-minute',
          'Have every player save up 60 seconds before it starts.',
          verdict: Verdict.breaks,
          result: 'Everyone freezes after three minutes.',
          because:
              'Each second brings only two thirds of a second of video. A minute in hand is used up in three.',
        ),
        Choice(
          'camera-sends-less',
          'Set the camera to send 3 Mbit/s.',
          verdict: Verdict.fits,
          result: 'A little softer, and it keeps playing.',
          because:
              "It now fits through the hall's link with room to spare. The three sizes are made from that, and players choose among them as before.",
        ),
        Choice(
          'hire-a-satellite-truck',
          'Hire a satellite truck to send the full 6 Mbit/s.',
          verdict: Verdict.costs,
          result: 'Full quality, and a large bill.',
          because:
              "It goes around the hall's link altogether. The organisers pay for a truck and its crew at every event.",
        ),
      ],
    ),
    Scene(
      id: 'subtitles-nobody-can-read',
      story:
          'A live cookery show adds subtitles for deaf viewers. On a slow link the player switches to its smallest picture. The cooking goes on, but the words turn into grey smudges.',
      facts: [
        'The words are drawn into the picture before the sizes are made.',
        'The smallest picture is 234 lines tall, for links too slow for anything bigger.',
      ],
      question: 'How do you keep the words readable?',
      choices: [
        Choice(
          'drop-the-smallest',
          'Remove the smallest size, so that words are never that small.',
          verdict: Verdict.breaks,
          result: 'Readable words, on a picture that keeps freezing.',
          because:
              'The viewers who were on the smallest size have links that cannot carry the next one. They can read the line, and miss what the cook does.',
        ),
        Choice(
          'words-as-text',
          'Send the words separately, as text, and let the player draw them.',
          verdict: Verdict.fits,
          result: 'Sharp words over a soft picture.',
          because:
              'A line of text is about a hundred bytes, so it gets through almost any link. The words no longer shrink when the picture does.',
        ),
        Choice(
          'three-times-larger',
          'Draw the words three times larger before the sizes are made.',
          verdict: Verdict.costs,
          result: 'Readable, and in the way.',
          because:
              'Large letters survive the shrinking. They also cover the pan for everyone, on every size.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'RFC 8216: HTTP Live Streaming',
      'https://www.rfc-editor.org/rfc/rfc8216',
    ),
    Source(
      'Apple: HLS authoring specification',
      'https://developer.apple.com/streaming/hls-authoring-specification-for-apple-devices.html',
    ),
    Source(
      'Huang and others: choosing the size from the saved video',
      'https://yuba.stanford.edu/~nickm/papers/sigcomm2014-video.pdf',
    ),
  ],
);
