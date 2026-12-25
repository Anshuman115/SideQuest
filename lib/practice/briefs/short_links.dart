import '../../content/quest.dart';
import '../brief.dart';

const shortLinks = Brief(
  id: 'short-links',
  title: 'Short links',
  look: Domain.caching,
  story:
      'Marketing teams paste a long web address and get a short one to print on posters. People scan it and land on the right page.',
  facts: [
    '10 million new links a day. Each is opened about 100 times.',
    'Links are kept for five years. One link takes about 500 bytes.',
    'A printed link must never lead to the wrong page.',
    'Opening a link should add less than 100 milliseconds.',
  ],
  tasks: {
    Part.needs: Task('What must it do, and what will you leave out for now?', [
      Point(
        'Creating and opening links are the core, and opening matters most.',
        'Links are opened 100 times as often as they are made, and a person is waiting with a phone in hand.',
      ),
      Point(
        'Says whether a link can be changed after it is made.',
        'If it can, old copies in caches and browsers become a problem.',
      ),
      Point(
        'Leaves something out on purpose, such as custom names or click statistics.',
        'Each adds its own rules and storage. The first version only has to get people to the right page.',
      ),
    ]),
    Part.numbers: Task(
      'How many requests a second, how much storage, and how long must a code be?',
      [
        Point(
          'About 116 new links and 11,600 opens a second on average.',
          '10 million divided by 86,400 seconds, then times 100. Busy hours will be higher.',
        ),
        Point(
          'About 9 TB after five years, before copies.',
          '10 million times 365 times 5 is 18 billion links. At 500 bytes each that is 9 TB.',
        ),
        Point(
          'Picks a code length with plenty of room, such as seven letters and digits.',
          'With 62 characters, six give 57 billion codes, and 18 billion links would fill a third of them. Seven give 3.5 trillion.',
        ),
      ],
    ),
    Part.design: Task(
      'Follow one link from the moment it is made to the moment it is opened.',
      [
        Point(
          'Saves the code and its address safely before handing out the short link.',
          'The link may go straight to the printer. If the only copy was on a machine that died, the poster is waste.',
        ),
        Point(
          'Opens a link with a single read by its code.',
          'Nothing needs joining or searching. A key and value store fits, and so does an indexed table, split up if 9 TB is too much for one machine.',
        ),
        Point(
          'Answers popular links from a cache, even when one link gets most of the traffic.',
          'A poster shown on television can send all its scans to one cache server. A copy in each web server spreads them out.',
        ),
        Point(
          'Chooses between a permanent and a temporary redirect, and says why.',
          'With a permanent one, browsers may skip you next time. That is faster, but you cannot count those visits or change where they go.',
        ),
      ],
    ),
    Part.hardPart: Task(
      'Many servers make links at once, for years. How does one code never lead to two pages?',
      [
        Point(
          'Gives every new link a code that no other link has.',
          'A random code can clash, so the store itself must refuse one it already holds. Counted codes need a counter, or a separate range for each server.',
        ),
        Point(
          'Never gives an old code to a new page, even after its link is gone.',
          'Posters can stay on a wall longer than five years. A reused code sends those scans to a stranger.',
        ),
        Point(
          'Says whether codes can be guessed, and whether that matters.',
          "Codes counted in order let anyone walk through other people's links. Random or scrambled codes make that hard.",
        ),
      ],
    ),
    Part.failure: Task(
      'What do people see when the cache is down, or the main database is?',
      [
        Point(
          'Existing links keep opening when creating is down.',
          'Copies of the database can answer reads. Printed links are the promise.',
        ),
        Point(
          'Says if the database can carry the load without the cache.',
          '11,600 reads a second on average is possible with copies, but only if somebody planned for it.',
        ),
        Point(
          'Says what happens to links made just before the main database died.',
          'If the copy that takes over is missing them, their posters lead nowhere, and their codes may be given out again.',
        ),
        Point(
          'Says how you would notice that opening is failing or slow.',
          'Time it from outside, as a phone sees it. The servers can report success while people wait.',
        ),
      ],
    ),
  },
);
