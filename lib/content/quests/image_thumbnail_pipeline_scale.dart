import '../concepts/caching.dart';
import '../concepts/storage.dart';
import '../picture.dart';
import '../quest.dart';

const imageThumbnailPipelineScale = Quest(
  title: 'Tiny squares, huge downloads',
  domain: Domain.caching,
  level: 1,
  concept: derivedThumbnailGeneration,
  related: [cdn, objectStorage],
  scene: Scene(
    id: 'image-thumbnail-pipeline-scale',
    story:
        "A recipe app lists dishes with a small square photo beside each. On the train the squares take half a minute to appear. Every square is the cook's original 4 MB photo, squeezed to fit on screen.",
    facts: [
      'A list shows 10 squares at once. A square-sized file is about 30 KB.',
      'The app needs three sizes: square, card and full screen.',
      'Each photo is viewed about 2,000 times. One resize takes a second.',
      'A new recipe may take a few seconds to show its photo.',
    ],
    question: 'How should phones get small pictures?',
    choices: [
      Choice(
        'originals-from-nearby',
        'Serve the originals from a network of servers close to readers.',
        verdict: Verdict.breaks,
        result: 'The squares still crawl in on the train.',
        because:
            'The phone still pulls 40 MB through its own weak signal. A nearer server does not make any file smaller.',
        picture: Messages(
          'Closer, and still the same size',
          actors: ['Phone', 'Near server'],
          signals: [
            Signal(0, 1, 'Square for dish 1'),
            Signal(1, 0, '4 MB original', tone: Tone.bad),
            Signal(0, 1, 'Square for dish 2'),
            Signal(1, 0, '4 MB original', tone: Tone.bad),
            Signal.note(0, '8 more like these'),
          ],
        ),
      ),
      Choice(
        'load-on-scroll',
        'Download each original only when the reader scrolls near it.',
        verdict: Verdict.breaks,
        result: 'The first screen still needs 40 MB.',
        because:
            'The 10 squares on screen are needed at once, and each is still 4 MB. It only saves the ones further down.',
      ),
      Choice(
        'resize-every-request',
        'Have the server shrink the original each time a phone asks.',
        verdict: Verdict.costs,
        result: 'Small downloads, and 2,000 resizes of each photo.',
        because:
            'The list is light now. But each square waits a second while the server repeats work it has already done many times.',
        picture: Bars(
          'Resizes of one photo',
          unit: 'resizes',
          bars: [
            Bar.amount('On every view', 2000, tone: Tone.bad),
            Bar.amount('Three sizes, once each', 3, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'make-sizes-after-upload',
        'Make the three sizes once after upload, and serve those files.',
        verdict: Verdict.fits,
        result: 'A list downloads 0.3 MB instead of 40.',
        because:
            'Each photo costs 3 seconds of work, one time. After that every view is a file sent as it is.',
        picture: Bars(
          'Downloaded for one list of 10',
          unit: 'MB',
          bars: [
            Bar.amount('Originals', 40, tone: Tone.bad),
            Bar.amount('Small squares', 0.3, tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Make the sizes you know you need once, from the kept original, and serve them as ready files.',
  limit:
      'It covers only the sizes you chose ahead. A new screen needs a new size, and old photos do not have it.',
  alternative:
      'If the upload itself is slow, let the phone shrink the photo before sending. You then have no large original to make other sizes from.',
  why: [
    Explanation(
      'Should the cook wait while the sizes are made?',
      'No. Save the original, reply, and resize in the background. For the few seconds before the square exists, the list shows a blank tile.',
    ),
    Explanation(
      'Why keep the original?',
      'Every size is made from it. When a new phone needs a sharper card you can make one. A picture stretched up from a small copy looks blurred.',
    ),
    Explanation(
      'What if the resize job runs twice?',
      'Nothing bad. The same original and the same size give a file with the same name, so the second run replaces it with an equal copy.',
    ),
  ],
  twist: Scene(
    id: 'new-card-size-old-photos',
    story:
        'A redesign needs a new, wider card picture. You already hold 500,000 photos, and most have not been opened in months. The redesign is due out tomorrow.',
    facts: [
      'One resize takes a second, and one processor is free for this.',
      'About 1 old photo in 20 is opened again within a year.',
      'One slow first view of an old photo is fine.',
    ],
    question: 'How do you provide the new size?',
    choices: [
      Choice(
        'resize-all-first',
        'Resize all 500,000 photos before the redesign goes out.',
        verdict: Verdict.breaks,
        result: 'The redesign is about five days late.',
        because:
            '500,000 seconds of work on one processor. And 19 in 20 of the new files will not be opened that year.',
      ),
      Choice(
        'resize-on-each-view',
        'Make the new card on every view, and never save it.',
        verdict: Verdict.breaks,
        result: 'Every view of an old photo is slow.',
        because:
            'One slow view was allowed, not all of them. A popular old recipe is resized again for each reader.',
      ),
      Choice(
        'make-on-first-request',
        'Make it the first time it is asked for, then save it.',
        verdict: Verdict.fits,
        result: 'The redesign goes out on time.',
        because:
            'Only photos that someone opens cost any work. New uploads get the wider card along with the other sizes.',
        picture: Bars(
          'Old photos resized in the first year',
          unit: 'photos',
          bars: [
            Bar.amount('All of them up front', 500000),
            Bar.amount('Only those opened', 25000, tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'old-square-after-photo-change',
      story:
          "A shop owner replaces a wrong product photo. On a new laptop she sees the right one. A week later, regular customers still see the old small picture in the shop's search list.",
      facts: [
        'The small copy is remade on each change, always as product-42-small.jpg.',
        'Browsers are told to keep pictures for 30 days.',
      ],
      question: 'How do you make changes show?',
      choices: [
        Choice(
          'delete-old-copy-first',
          'Delete the old small copy before saving the new one.',
          verdict: Verdict.breaks,
          result: 'Customers still see the old picture.',
          because:
              'Their browsers hold a saved copy and will not ask your server again until its 30 days are up.',
        ),
        Choice(
          'new-name-each-change',
          'Put a version number in the file name, and raise it per change.',
          verdict: Verdict.fits,
          result: 'Customers see the new picture on their next visit.',
          because:
              'Pages now ask for a name that no browser has saved, so an old copy cannot answer.',
        ),
        Choice(
          'keep-nothing',
          'Tell browsers from now on not to keep any picture.',
          verdict: Verdict.breaks,
          result: 'Browsers that already saved it keep the old one.',
          because:
              'A browser reads the new rule only when it asks again, and it will not ask until its 30 days are up. Later visits also download everything.',
          onlyIf: 'the customer saved the picture less than 30 days ago',
        ),
      ],
    ),
    Scene(
      id: 'tractor-upload-looks-frozen',
      story:
          'A farm market app takes 12 seconds to accept a photo of a tractor. Farmers think it has frozen and press upload again.',
      facts: [
        'The server makes six sizes, 2 seconds each, before it replies.',
        'The next screen must show the small square.',
        'The other five sizes are first needed when buyers browse, minutes later.',
      ],
      question: 'What should the upload wait for?',
      choices: [
        Choice(
          'progress-bar',
          'All six, with a progress bar that shows each one finishing.',
          verdict: Verdict.costs,
          result: 'It no longer looks frozen, and still takes 12 seconds.',
          because:
              'The farmer now knows it is working, and still stands in a field waiting for files that nobody needs yet.',
        ),
        Choice(
          'nothing-reply-at-once',
          'None of them. Reply at once and make all six afterwards.',
          verdict: Verdict.breaks,
          result: 'The next screen has no square to show.',
          because:
              'The reply is now quick, but the screen that follows asks for a file that is still being made.',
          onlyIf: 'the next screen opens before the square is made',
        ),
        Choice(
          'square-only',
          'Only the square. Make the other five after replying.',
          verdict: Verdict.fits,
          result: 'The farmer waits about 2 seconds.',
          because:
              'The one size needed next is ready. The rest are made in the background, well before a buyer asks.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'AWS Lambda: create thumbnails when images are uploaded',
      'https://docs.aws.amazon.com/lambda/latest/dg/with-s3-tutorial.html',
    ),
    Source(
      'Amazon CloudFront: updating files',
      'https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/UpdatingExistingObjects.html',
    ),
  ],
);
