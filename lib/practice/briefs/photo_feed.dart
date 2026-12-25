import '../../content/quest.dart';
import '../brief.dart';

const photoFeed = Brief(
  id: 'photo-feed',
  title: 'Photo feed',
  look: Domain.data,
  story:
      'Priya opens the app on the bus and scrolls through new photos from friends and a few famous people. She posts a picture of her lunch and expects her followers to see it soon.',
  facts: [
    '100 million people a day, each opening their feed about 10 times. The feed should show within a second.',
    '20 million new photos a day, about 2 MB each.',
    'A typical account has 200 followers. A few have 50 million.',
    'A photo shared only with followers must never be shown to anyone else.',
  ],
  tasks: {
    Part.needs: Task('What must the app do first, and what can wait?', [
      Point(
        'Posting a photo, following people and reading a home feed are the core.',
        'Likes, comments and search build on these three. Naming the core keeps the design small.',
      ),
      Point(
        'Says how the feed is ordered, such as newest first or ranked.',
        'Newest first is cheaper to build. Ranking needs a score for each post and each reader.',
      ),
      Point(
        'Followers may get a new photo a bit late, but you see yours at once.',
        'Followers do not know when you posted. You do, and if it is missing you post it again.',
      ),
      Point(
        'Leaves something out on purpose, such as comments, stories or video.',
        'Each one adds its own storage and traffic. Say what the first version does without.',
      ),
    ]),
    Part.numbers: Task(
      'How many feed opens and posts a second, and how much new storage a year?',
      [
        Point(
          'About 11,600 feed opens a second on average, more at peak.',
          '100 million times 10 is 1 billion a day, divided by 86,400 seconds.',
        ),
        Point(
          'About 230 posts a second, so feeds are read 50 times more often.',
          '20 million divided by 86,400 is about 230. 11,600 divided by 230 is about 50.',
        ),
        Point(
          'About 15 PB of new photos a year, before copies and smaller versions.',
          '20 million times 2 MB is 40 TB a day. Times 365 is 14,600 TB.',
        ),
        Point(
          "Works out what copying each post into every follower's feed would cost.",
          '230 posts a second times 200 followers is about 46,000 writes a second. The typical number hides the accounts with millions.',
        ),
      ],
    ),
    Part.design: Task("Follow one photo from Priya's phone to a follower's screen.", [
      Point(
        'Keeps photo files apart from post details, in storage made for large files.',
        '40 TB a day would swamp a database. It only needs the owner, time, caption and where the file is.',
      ),
      Point(
        "Says how the list of posts in a follower's feed is put together.",
        'Building it before the reader arrives makes opening fast. Building it on opening wastes no work on people who never come back.',
      ),
      Point(
        'Sends smaller versions that fit the screen, from copies near the viewer.',
        'If one screen of the feed holds ten photos, the originals are 20 MB. Most phones cannot load that within a second.',
      ),
      Point(
        'Checks who may see a followers-only photo, including its file.',
        "If anyone with the file's address can load it, one forwarded link makes a private photo public. A link that expires soon narrows the gap, and checking every request closes it.",
      ),
    ]),
    Part.hardPart: Task(
      'An account with 50 million followers posts a photo. What happens?',
      [
        Point(
          'Works out what that one post costs with the chosen feed design.',
          'If you can write 100,000 feed entries a second, copying it to 50 million feeds takes over eight minutes. Fetching it on opening moves the cost to readers.',
        ),
        Point(
          'Says how followers see it soon despite that cost.',
          'One way is to copy ordinary posts ahead of time and add famous ones when the feed opens.',
        ),
        Point(
          "Ordinary people's posts are not delayed behind a famous account's post.",
          "If they share one line of work, a friend's photo waits behind millions of copies.",
        ),
        Point(
          'Serves the popular post and photo from caches that many readers share.',
          'Millions ask for the same thing within minutes. One database row or one stored file cannot answer them all.',
        ),
      ],
    ),
    Part.failure: Task(
      'New posts stop reaching feeds for an hour. What do people see?',
      [
        Point(
          'People still see a feed, perhaps an older one, not an error.',
          'Photos from an hour ago are far better than a blank screen.',
        ),
        Point(
          'Posting still works, and your own new photo shows on your profile.',
          'Saving a post should not depend on building feeds. Otherwise one stopped part blocks every upload.',
        ),
        Point(
          'Posts made during the outage reach feeds after it recovers.',
          'That is about 830,000 posts in an hour. They need to wait somewhere that survives a restart.',
        ),
        Point(
          'Says how you would notice that feeds are falling behind.',
          'Watch how long a new post takes to reach followers. Feeds can open fine while showing nothing new.',
        ),
      ],
    ),
  },
);
