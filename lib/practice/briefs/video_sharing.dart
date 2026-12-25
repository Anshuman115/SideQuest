import '../../content/quest.dart';
import '../brief.dart';

const videoSharing = Brief(
  id: 'video-sharing',
  title: 'Video sharing',
  look: Domain.networking,
  story:
      'Meera films her dance class and uploads it from her phone. Later her aunt watches it on a weak village connection, and her cousin puts it on the TV.',
  facts: [
    '100,000 uploads a day. An average one is 10 minutes long and 1 GB.',
    '200 million views a day, 5 minutes each on average, at about 2 Mbit a second.',
    'Videos are kept until the owner deletes them. Playing should start within 2 seconds.',
    'A video the app says is uploaded must never be lost.',
  ],
  tasks: {
    Part.needs: Task('What must uploading and watching do, and what will you leave out?', [
      Point(
        'Uploading, preparing the video for playback, and watching are the core.',
        'Everything else sits on these three. Naming them keeps the design small.',
      ),
      Point(
        'Watching works on different screens and connection speeds.',
        "The aunt's weak link and the cousin's TV cannot be served well by one file.",
      ),
      Point(
        'Says how soon after upload a video can be watched.',
        'Preparing it takes minutes. Meera needs to know it is in progress, not broken.',
      ),
      Point(
        'Leaves something out on purpose, such as live streams, comments or suggestions.',
        'Live video in particular needs a different design. Say it is not part of this one.',
      ),
    ]),
    Part.numbers: Task(
      'How much video comes in, how much goes out, and how much converting is there?',
      [
        Point(
          'About 100 TB of new originals a day, over 36 PB a year.',
          '100,000 uploads times 1 GB is 100 TB. Times 365 is 36,500 TB, before any other versions.',
        ),
        Point(
          'About 15 PB a day goes out to viewers.',
          '300 seconds at 2 Mbit a second is 75 MB a view. Times 200 million views is 15 PB, about 1.4 Tbit every second.',
        ),
        Point(
          'Sees that sending video out is far bigger than taking it in.',
          '15 PB out against 100 TB in is 150 to 1. Delivery is likely the biggest bill.',
        ),
        Point(
          'Estimates the computing needed to convert uploads into other versions.',
          '1 million minutes of video arrive a day. If each takes 2 machine minutes, about 1,400 machines stay busy.',
        ),
      ],
    ),
    Part.design: Task("Follow one video from Meera's phone to her aunt's screen.", [
      Point(
        'Uploads in pieces, so a dropped connection resumes instead of starting over.',
        'If her phone sends 10 Mbit a second, 1 GB takes over 13 minutes. Failing at 90 percent should not cost all of it.',
      ),
      Point(
        'Says "uploaded" only after the whole original is stored safely.',
        'Meera may delete it from her phone right away. A copy on one machine that can die is not enough.',
      ),
      Point(
        'Converts the upload in the background into several sizes and quality levels.',
        'No request should wait minutes for this, and a phone and a TV need different versions.',
      ),
      Point(
        'Sends short segments, fetched as the player goes, from copies close to viewers.',
        'Playing can start within 2 seconds, after the first segment. 15 PB a day from one place would be slow for far away viewers.',
      ),
    ]),
    Part.hardPart: Task(
      'Converting and sending video costs a lot. How do you keep it affordable and smooth?',
      [
        Point(
          'Splits conversion into chunks that many machines work on at once.',
          'At 2 machine minutes per video minute, a 10 minute video takes 20 minutes on one machine. Twenty machines can take about 1, plus splitting and joining.',
        ),
        Point(
          'Spends extra conversion effort mainly on videos that get watched a lot.',
          'Better compression costs computing. A view is 75 MB, so if it halves that, a million views save about 37 TB.',
        ),
        Point(
          'The player switches quality as the connection gets better or worse.',
          "The aunt's signal dips in the evening. A lower quality segment keeps playing where a sharp one would stall.",
        ),
        Point(
          'Moves rarely watched files to cheaper storage, or remakes versions on demand.',
          'Originals alone grow by 100 TB a day. Keeping every version of every video on fast storage adds up.',
        ),
      ],
    ),
    Part.failure: Task(
      'The machines that convert video stop for two hours. What do people see?',
      [
        Point(
          'Videos already converted keep playing as before.',
          'Watching should not depend on the conversion machines at all.',
        ),
        Point(
          'New uploads are still accepted, kept safe and converted later.',
          'Two hours is about 8,300 videos. Each must be saved and waiting in line, not dropped.',
        ),
        Point(
          'Uploaders see that their video is processing, not missing or failed.',
          'A video that seems gone gets uploaded again, which makes the line even longer.',
        ),
        Point(
          'Plans how fast the backlog clears, and notices when waits grow.',
          'If the machines have only 10 percent spare, a two hour backlog takes 20 hours to clear.',
        ),
      ],
    ),
  },
);
