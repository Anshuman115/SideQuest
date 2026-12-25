import '../../content/quest.dart';
import '../brief.dart';

const sharedDocument = Brief(
  id: 'shared-document',
  title: 'Shared document',
  look: Domain.reliability,
  story:
      "Three teachers plan a school trip in one document. Each sees the others' words appear as they type. One goes through a tunnel on the bus and keeps writing.",
  facts: [
    'At the busiest time, 500,000 people are editing 200,000 documents. A big one has 100 people in it.',
    'A quarter of them are typing at any moment, about 5 keys a second each.',
    'Others should see a change within half a second.',
    'Everyone must end up with the same text, and typed words must never be lost.',
  ],
  tasks: {
    Part.needs: Task(
      'What must editing together feel like, and what will you leave out?',
      [
        Point(
          'Your own typing shows at once, without waiting for the server.',
          'Waiting for a reply after each key makes typing feel broken on a slow connection.',
        ),
        Point(
          "Others' changes appear live, and everyone ends with the same text.",
          'If two teachers see different bus times, the document is worse than a phone call.',
        ),
        Point(
          'Says how long someone can keep editing offline and still merge.',
          'It sets how far copies can drift apart. An hour with no signal is far harder than a minute in a tunnel.',
        ),
        Point(
          'Leaves something out on purpose, such as formatting, comments or history.',
          'Plain text first keeps the attention on the hard problem, which is merging.',
        ),
      ],
    ),
    Part.numbers: Task(
      'How many changes come in and go out each second, and how fast do they pile up?',
      [
        Point(
          'About 625,000 changes a second arrive at the busiest time.',
          'A quarter of 500,000 is 125,000 people typing, times 5 keys a second.',
        ),
        Point(
          'Counts that each change is sent on to everyone else in the document.',
          'In a document of 100, 25 people typing make 125 changes a second. Sent to 99 others each, that is about 12,000 sends.',
        ),
        Point(
          'Cuts the sends in a busy document, for example by bundling changes.',
          'One bundle every 100 milliseconds is at most 10 messages a second to each person, not 125.',
        ),
        Point(
          'Estimates how fast stored changes grow if every one is kept.',
          'If a change takes 100 bytes, the peak rate is about 62 MB a second, over 200 GB an hour.',
        ),
      ],
    ),
    Part.design: Task("Follow one keystroke from one teacher's screen to the others.", [
      Point(
        'Pushes changes to other screens without them having to keep asking.',
        'Changes flow all the time. Asking often enough to see them within half a second is mostly wasted requests.',
      ),
      Point(
        'Says where changes to one document meet and get passed on.',
        'The three teachers may connect to different servers. Something has to bring their changes together.',
      ),
      Point(
        'Saves a change durably before telling its author it is saved.',
        'The device keeps a change until then. Losing a server costs a resend, not a sentence.',
      ),
      Point(
        'Saves a full copy now and then, so opening skips old changes.',
        'If an old trip plan holds 500,000 changes, replaying every one on each open is slow.',
      ),
    ]),
    Part.hardPart: Task(
      'Two teachers type at the same spot at the same moment. How do screens match?',
      [
        Point(
          'Describes edits so they still land correctly after others change the text.',
          '"Insert at position 10" points somewhere else once another person adds a word earlier.',
        ),
        Point(
          'All screens end up identical, even though they applied changes in different orders.',
          "Each person's own change shows on their screen first, so screens get changes in different orders.",
        ),
        Point(
          'Keeps what both people typed instead of letting the last save win.',
          "If each save replaces the whole document, the earlier teacher's words are erased.",
        ),
        Point(
          'Merges offline edits based on the version that person had seen.',
          'The writing from the tunnel was made on an old copy. Applying old positions to new text misplaces words.',
        ),
      ],
    ),
    Part.failure: Task(
      'The server handling the trip document crashes. What do the three teachers see?',
      [
        Point(
          'Typing keeps working, and unconfirmed changes are held on each device.',
          'A short delay in sharing is fine. A frozen keyboard or lost sentences are not.',
        ),
        Point(
          'People can tell that their changes are not yet shared.',
          'Otherwise one closes the laptop believing the others have the new bus times.',
        ),
        Point(
          'Resent changes are not applied twice after another server takes over.',
          'The old server may have saved a change and died before saying so. The resend must not repeat the words.',
        ),
        Point(
          'Two servers never end up with two different versions of the document.',
          'A stalled server can wake up and accept edits nobody else gets. Refuse its writes, or merge both sides.',
        ),
      ],
    ),
  },
);
