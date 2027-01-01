import '../concepts/networking.dart';
import '../concepts/reliability.dart';
import '../concepts/storage.dart';
import '../picture.dart';
import '../quest.dart';

const uploadFailsAtNinetyPercent = Quest(
  title: 'Ninety percent, then zero',
  domain: Domain.networking,
  level: 1,
  concept: resumableUploads,
  related: [retriesAndBackoff, objectStorage],
  scene: Scene(
    id: 'upload-fails-at-ninety-percent',
    story:
        'A pilot photographs farmland from the air. In the evening she uploads the day as one 6 GB file from her guesthouse. At 90% it fails and starts again from zero. This is her third night.',
    facts: [
      'The Wi-Fi sends 1 MB a second, so 6 GB takes 100 minutes.',
      'It drops for a minute about every 90 minutes.',
      'The server throws away an upload that breaks off.',
    ],
    question: 'How do you get the file through?',
    choices: [
      Choice(
        'try-ten-times',
        'The app starts the upload again by itself, up to ten times.',
        verdict: Verdict.breaks,
        result: 'It fails near 90% again and again.',
        because:
            'Each try needs 100 minutes without a drop, and the Wi-Fi gives about 90. Ten tries use up 15 hours.',
        onlyIf: 'the drops keep coming every 90 minutes',
        picture: Bars(
          'Starting from zero after each drop',
          unit: 'minutes',
          bars: [
            Bar('First try', 0, 90, tone: Tone.bad),
            Bar('Second try', 91, 181, tone: Tone.bad),
            Bar('Third try', 182, 272, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'server-waits-longer',
        'The server allows six hours for an upload instead of two.',
        verdict: Verdict.breaks,
        result: 'It still breaks off at 90%.',
        because:
            'The server was not out of patience. The connection was gone, and what had arrived went with it.',
      ),
      Choice(
        'continue-from-saved',
        'The server keeps what has arrived, and the app sends the rest.',
        verdict: Verdict.fits,
        result: 'Done after 101 minutes, with one break.',
        because:
            'After the drop, the app asks how much the server has. It hears 5.4 GB and sends the last 0.6 GB.',
        picture: Bars(
          'The same drop, with the first part kept',
          unit: 'minutes',
          bars: [
            Bar('First 5.4 GB', 0, 90),
            Bar('Wi-Fi is down', 90, 91, tone: Tone.bad),
            Bar('Last 0.6 GB', 91, 101, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'shrink-the-photos',
        'The app shrinks the photos to a third before it uploads them.',
        verdict: Verdict.costs,
        result: 'Through in 33 minutes, with less detail.',
        because:
            '2 GB fits between two drops. Whoever measures fields from these photos gets a third of the data.',
        onlyIf: 'no drop falls inside those 33 minutes',
      ),
    ],
  ),
  takeaway:
      'On a weak link, keep what has already arrived. After a break, ask how much that is and send the rest.',
  limit:
      'It works only while the server still has the first part. Once that is cleared, she has to start from zero.',
  alternative:
      'If the Wi-Fi stayed up for two hours at a known time each night, uploading then would be enough. The server would need no change.',
  why: [
    Explanation(
      'Why ask the server how much it has?',
      'The app only knows what left the laptop. The last bytes may have been lost along with the connection. What counts is what the server saved, so the app asks each time before it goes on.',
    ),
    Explanation(
      'Do I have to cut the file into parts?',
      'That depends on the server. With the tus protocol you can go on from any byte. Amazon S3 takes separate parts, and you send again only those that failed.',
    ),
    Explanation(
      'How long should the server keep half a file?',
      'Longer than people take to come back. Google Cloud Storage gives them a week. Then delete it, because half-finished files take up paid space and no list of photos shows them.',
    ),
  ],
  twist: Scene(
    id: 'photos-edited-overnight',
    story:
        'An upload breaks off at 60%. The pilot corrects the colours overnight and saves over the file. In the morning the app sends the last 40%. The finished file is part old, part new, and will not open.',
    facts: [
      'The edited file has the same name and exactly the same size.',
      'The laptop can read all 6 GB from its disk in one minute.',
      "She sometimes moves the day's file to another disk overnight.",
    ],
    question: 'How should the app handle a changed file?',
    choices: [
      Choice(
        'compare-name-and-size',
        'Before going on, compare its name and size with those from the first evening.',
        verdict: Verdict.breaks,
        result: 'Both match, and the file is a mixture again.',
        because:
            'New colours changed the bytes inside. The name and the size say nothing about them.',
      ),
      Choice(
        'compare-fingerprints',
        'Before going on, compare its fingerprint with the one from the first evening.',
        verdict: Verdict.fits,
        result: 'They differ, so the upload starts from zero.',
        because:
            'The fingerprint is worked out from every byte, so an edit changes it. A minute of reading saves her a file that will not open.',
        picture: Holders('In the morning, before the app goes on', [
          Holder('Server', ['First 60% of file A', 'Fingerprint of file A']),
          Holder('Laptop', [
            'File B, same name and size',
            'Fingerprint of file B',
          ], tone: Tone.good),
        ]),
      ),
      Choice(
        'compare-save-times',
        'Before going on, compare its last saved time with the one from the first evening.',
        verdict: Verdict.costs,
        result: 'The edit is caught. So are some unchanged files.',
        because:
            'Saving gave the file a new time. Moving it to another disk can do so too, and then an hour of upload is thrown away for nothing.',
      ),
      Choice(
        'check-when-finished',
        'Go on, and have the server check the finished file against the first fingerprint.',
        verdict: Verdict.costs,
        result: 'The mixture is caught 40 minutes later.',
        because:
            'Nobody receives a broken file. But the 40 minutes are wasted, and the full 100 still have to follow.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'lecture-videos-four-servers',
      story:
          'Lecturers at a university upload videos of their lectures to four servers. The app can go on after a break, and in tests with one server it always did. Live, about three breaks in four send the video back to zero.',
      facts: [
        'A load balancer picks a server at random for each new connection.',
        'Each server keeps unfinished videos on its own disk.',
        'Every server is replaced by a fresh one once a week.',
      ],
      question: 'How do you make every upload go on after a break?',
      choices: [
        Choice(
          'smaller-steps',
          'Have the server save after every 1 MB instead of every 50.',
          verdict: Verdict.breaks,
          result: 'Three breaks in four still go back to zero.',
          because: 'More is saved, on a disk that the next server cannot read.',
        ),
        Choice(
          'same-lecturer-same-server',
          'Have the load balancer send each lecturer to the same server every time.',
          verdict: Verdict.breaks,
          result: 'The video goes back to zero.',
          because:
              'Most connections now find the right disk. But once a week, each server takes its unfinished videos with it.',
          onlyIf: 'its server is replaced before the upload is done',
        ),
        Choice(
          'one-place-for-parts',
          'Keep unfinished videos in one store that all four servers use.',
          verdict: Verdict.fits,
          result: 'Any server can go on where another stopped.',
          because:
              'Three times in four, the new connection reached a server that had never seen the video. Now it does not matter which one answers.',
        ),
        Choice(
          'reconnect-until-found',
          'Have the app connect again until it finds the server with its video.',
          verdict: Verdict.breaks,
          result: 'It looks for a video that is gone.',
          because:
              'Each try has one chance in four of finding the right server. A replaced server took the video with it, so no try can succeed.',
          onlyIf: 'the server with its video has been replaced',
        ),
      ],
    ),
    Scene(
      id: 'forty-photos-under-the-bridge',
      story:
          'A bridge inspector takes 40 photos under a bridge. The app packs them into one 8 MB file and uploads it. It almost never gets through while she is at work.',
      facts: [
        'She gets a signal for about 20 seconds at a time.',
        'It carries 50 KB a second. A break ends the upload.',
        'Each photo is 200 KB and is useful by itself.',
      ],
      question: 'How should the app send the photos?',
      choices: [
        Choice(
          'forty-at-once',
          'As 40 separate uploads, all started at the same time.',
          verdict: Verdict.breaks,
          result: 'After 20 seconds, none of the 40 is finished.',
          because:
              'They share 50 KB a second. In 20 seconds each photo sends 25 of its 200 KB, and the break ends all 40.',
        ),
        Choice(
          'one-photo-after-another',
          'One photo after another, and again if one fails.',
          verdict: Verdict.fits,
          result: 'Four or five photos arrive with each signal.',
          because:
              'A photo takes 4 seconds. A break costs at most the one on its way, and the office can already look at the others.',
        ),
        Choice(
          'one-file-that-resumes',
          'As one file, with a way to go on after each break.',
          verdict: Verdict.costs,
          result: 'It gets through after about eight signals.',
          because:
              'Hardly anything is sent twice. But the office sees no photo until the last byte is there, and both sides have to track a half-finished file.',
        ),
        Choice(
          'ten-minute-limit',
          'As one file, with ten minutes for each upload instead of one.',
          verdict: Verdict.breaks,
          result: 'It still ends with the signal.',
          because:
              '8 MB needs 160 seconds without a break, and she gets about 20.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Google Cloud Storage: resumable uploads',
      'https://docs.cloud.google.com/storage/docs/resumable-uploads',
    ),
    Source(
      'tus: the resumable upload protocol',
      'https://tus.io/protocols/resumable-upload',
    ),
    Source(
      'Amazon S3: multipart upload',
      'https://docs.aws.amazon.com/AmazonS3/latest/userguide/mpuoverview.html',
    ),
  ],
);
