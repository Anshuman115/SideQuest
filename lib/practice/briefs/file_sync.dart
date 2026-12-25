import '../../content/quest.dart';
import '../brief.dart';

const fileSync = Brief(
  id: 'file-sync',
  title: 'File sync',
  look: Domain.releases,
  story:
      'Sam edits a budget on a laptop and later opens the same folder on the office desktop. The change should be there. Some days both machines were edited with no internet.',
  facts: [
    '10 million people, each with 3 devices, 10,000 files and 10 GB.',
    'Each person changes 20 files a day. A file can be up to 5 GB.',
    'A change should reach another online device within 10 seconds.',
    "Nobody's work must ever be silently overwritten or lost.",
  ],
  tasks: {
    Part.needs: Task('What must syncing do between devices, and what will you leave out?', [
      Point(
        'New, changed, renamed and deleted files show up on the other devices.',
        'Renames and deletes are where plain copying goes wrong. A rename can look like a delete and a new file.',
      ),
      Point(
        'Devices can work offline and catch up later.',
        'Laptops go on planes. The folder has to stay usable, and the differences get settled afterwards.',
      ),
      Point(
        'Says whether old versions and deleted files can be brought back.',
        'Syncing copies mistakes too. A folder deleted by accident disappears from every device.',
      ),
      Point(
        'Leaves something out on purpose, such as shared folders or file previews.',
        'Sharing with other people brings permissions and many more conflicts. Say if it can wait.',
      ),
    ]),
    Part.numbers: Task(
      'How much file data and file information is there, and how much traffic?',
      [
        Point(
          'About 100 PB of files, before extra copies.',
          '10 million people times 10 GB each.',
        ),
        Point(
          'About 100 billion file records, tens of terabytes of information alone.',
          '10 million times 10,000 files. If a record takes 500 bytes, that is 50 TB, a lot for one database machine.',
        ),
        Point(
          'About 2,300 file changes a second on average.',
          '10 million times 20 is 200 million a day, divided by 86,400 seconds.',
        ),
        Point(
          'Estimates what it costs to tell 30 million devices about changes.',
          'If all 30 million ask every 10 seconds, that is 3 million requests a second for 2,300 real changes.',
        ),
      ],
    ),
    Part.design: Task('Follow one saved change from the laptop to the desktop.', [
      Point(
        'Keeps file contents apart from the record of names, folders and versions.',
        'Contents are large and fetched only when they change. Records are small and checked all the time.',
      ),
      Point(
        'Splits large files into pieces and sends only the changed ones.',
        'Changing a few bytes in a 5 GB file should not send 5 GB again.',
      ),
      Point(
        'Announces a new version only after all of its content has arrived.',
        'Otherwise the desktop hears of a version it cannot download, or gets half a file.',
      ),
      Point(
        'Tells the desktop there is news, and it fetches all changes since its last visit.',
        'A connection held open meets the 10 seconds without constant asking. A desktop off for a week catches up without comparing 10,000 files.',
      ),
    ]),
    Part.hardPart: Task(
      'Both machines edit the budget offline, then reconnect. What happens?',
      [
        Point(
          'Each change records which version of the file it started from.',
          'If both edits started from version 7, the second to arrive never saw the first.',
        ),
        Point(
          'Spots the conflict without relying on the clocks of devices.',
          'With "newest time wins", a laptop whose clock is an hour fast beats later edits.',
        ),
        Point(
          'Keeps both edits, for example as a second copy Sam can see.',
          'The service cannot know how to merge a spreadsheet. Picking one quietly throws away work.',
        ),
        Point(
          'Says what happens when one device deletes a file the other edited.',
          'If the delete wins, an afternoon of edits vanishes. Keeping the edited file is the safer surprise.',
        ),
      ],
    ),
    Part.failure: Task(
      'The sync service is down for an hour on a workday. What does Sam see?',
      [
        Point(
          'Files stay usable, with a clear sign that they are not syncing.',
          'If Sam believes it synced, he opens an old budget at home and edits the wrong one.',
        ),
        Point(
          'Remembers unsent changes, even through a restart, and sends them later.',
          'Closing the laptop during the outage must not drop the edit from the list of things to send.',
        ),
        Point(
          'A transfer cut off halfway never replaces a good file.',
          "Fetch into a temporary file, check it, then swap it in. Half a budget is worse than yesterday's.",
        ),
        Point(
          'Devices do not all rush back at once when the service returns.',
          '30 million devices retrying together can push it straight down again. Random waits spread them out.',
        ),
      ],
    ),
  },
);
