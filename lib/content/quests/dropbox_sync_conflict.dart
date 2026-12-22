import '../concepts/databases.dart';
import '../concepts/distributed_systems.dart';
import '../picture.dart';
import '../quest.dart';

const dropboxSyncConflict = Quest(
  title: 'Two edits and no signal',
  domain: Domain.realTime,
  level: 1,
  concept: syncConflictDetection,
  related: [optimisticConcurrencyControl, clockSkew],
  scene: Scene(
    id: 'dropbox-sync-conflict',
    story:
        'Meera and Arjun share a budget file in a synced folder. Both laptops have the same copy. With no signal, she adds venue costs and he changes food costs. Her laptop reconnects and uploads first. Then his does.',
    facts: [
      'The sync app cannot combine two edits of this file.',
      'Most laptops that reconnect have not changed the file.',
      'Both need to work when there is no signal.',
    ],
    question: 'What rule should the sync app follow?',
    choices: [
      Choice(
        'last-writer-silent',
        'Let the last upload replace the file on the server.',
        verdict: Verdict.breaks,
        result: 'Meera\'s venue costs are gone.',
        because:
            'Arjun\'s file never had them. His upload arrived last and replaced hers, and nothing told either of them.',
        picture: Holders('The server, before and after his upload', [
          Holder('After Meera', ['New venue costs', 'Old food costs']),
          Holder('After Arjun', [
            'No venue costs',
            'New food costs',
          ], tone: Tone.bad),
        ]),
      ),
      Choice(
        'read-only-offline',
        'Make shared files read-only while a laptop has no signal.',
        verdict: Verdict.breaks,
        result: 'Nothing clashes, and neither of them can work.',
        because:
            'It stops every clash by stopping the edits. They lose all their time without signal, even on days when only one of them wants the file.',
      ),
      Choice(
        'keep-both-if-different',
        'When a laptop reconnects, keep both files if its copy and the server\'s differ.',
        verdict: Verdict.costs,
        result: 'Nothing is lost, but false copies pile up.',
        because:
            'Even Meera\'s ordinary edit gets a second copy. So does a laptop that changed nothing and is just behind.',
        picture: Holders('A laptop that changed nothing reconnects', [
          Holder('Server', ['Version 5']),
          Holder('That laptop', ['Version 4, untouched']),
          Holder('Result', [
            'Different, so keep both',
            'A useless second file',
          ], tone: Tone.bad),
        ]),
      ),
      Choice(
        'revision-conflict-copy',
        'Keep both only if the edit began from an outdated version.',
        verdict: Verdict.fits,
        result: 'Two files. Both sets of costs survive.',
        because:
            'Both edits began at version 4. Her upload moved the server to version 5, so his file is saved beside hers. An untouched laptop would just download version 5.',
        picture: Messages(
          'His upload says where it started',
          actors: ['Meera', 'Server', 'Arjun'],
          signals: [
            Signal(0, 1, 'Edit made on v4'),
            Signal.note(1, 'Saved as v5'),
            Signal(2, 1, 'Edit made on v4'),
            Signal.note(1, 'v4 is outdated', tone: Tone.good),
            Signal(1, 2, 'Both kept, two files', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Send the version each edit started from. If the shared copy has moved on, keep both instead of overwriting.',
  limit:
      'This finds the clash but does not settle it. A person still has to open both files and put them together.',
  alternative:
      'If the app understands the format, as a shared document editor does, it can combine the edits and skip the second file.',
  why: [
    Explanation(
      'Why not compare save times?',
      'A later time does not mean the writer saw the earlier work. Arjun can save after Meera and never have seen her venue costs. Laptop clocks can also be wrong.',
    ),
    Explanation(
      'How does a laptop know what it started from?',
      'After each download or upload, the sync app writes down the version number. It also keeps a fingerprint of the contents, so it can tell whether anyone here changed the file.',
    ),
    Explanation(
      'What does Dropbox do?',
      'When people edit a file at the same time, or offline, Dropbox keeps a second file called a conflicted copy, named with the editor and date. The last version saved becomes that copy.',
    ),
  ],
  twist: Scene(
    id: 'edited-file-deleted',
    story:
        'A week later the budget is one file again. Meera updates it on the train. Arjun, who has not seen her changes, deletes it at the office to tidy up. Her upload reaches the server first, then his delete.',
    facts: ['Meera needs the budget for a meeting tomorrow.'],
    question: 'What should happen to the file?',
    choices: [
      Choice(
        'delete-wins',
        'Delete it, because the delete is the last thing that arrived.',
        verdict: Verdict.breaks,
        result: 'Meera\'s new work disappears.',
        because:
            'Arjun chose to delete the file he could see. He never saw what she added, so he never chose to delete that.',
      ),
      Choice(
        'keep-the-edited-file',
        'Keep her new version and show it to Arjun again.',
        verdict: Verdict.fits,
        result: 'The file stays. Arjun can delete it again.',
        because:
            'A delete is a change too, and his started from an old version. He gets her file back and can decide with all of it in front of him.',
        picture: Messages(
          'The delete is checked like any edit',
          actors: ['Meera', 'Server', 'Arjun'],
          signals: [
            Signal(0, 1, 'Edit made on v6'),
            Signal.note(1, 'Saved as v7'),
            Signal(2, 1, 'Delete v6'),
            Signal.note(1, 'v6 is outdated', tone: Tone.good),
            Signal(1, 2, 'Here is v7', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'delete-and-keep-history',
        'Delete it, but keep old versions for 30 days.',
        verdict: Verdict.costs,
        result: 'Her file disappears. It can be restored for 30 days.',
        because:
            'Nothing is destroyed yet, but her file vanishes without a word. She has to notice, find the old version and restore it.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'handheld-and-console-saves',
      story:
          'A player clears two chapters on a handheld during a flight. That evening their child, on the home console, collects rare items in the older save. Neither machine has been online. Now both connect.',
      facts: [
        'The game cannot combine two save files.',
        'On most days, only one of the machines is used.',
      ],
      question: 'What should the cloud save do?',
      choices: [
        Choice(
          'furthest-in-story',
          'Keep the save that is furthest through the story.',
          verdict: Verdict.breaks,
          result: 'The rare items are gone.',
          because:
              'The handheld wins, and the evening on the console is overwritten without anyone being asked.',
        ),
        Choice(
          'latest-played',
          'Keep the save that was played most recently.',
          verdict: Verdict.breaks,
          result: 'The two chapters are gone.',
          because:
              'The child played last, so a save from before the flight replaces everything done on it.',
        ),
        Choice(
          'ask-whenever-different',
          'Ask the player to choose whenever the two saves differ.',
          verdict: Verdict.costs,
          result: 'Nothing lost, but a question most days.',
          because:
              'On a normal day one save is just old, yet the game still stops to ask. Sooner or later someone picks the old one.',
        ),
        Choice(
          'ask-when-both-changed',
          'Ask only if both saves changed since they last matched.',
          verdict: Verdict.fits,
          result: 'A question today, and none on a normal day.',
          because:
              'Both moved on from the same save, so only a person can choose. When just one has changed, it is copied over quietly.',
        ),
      ],
    ),
    Scene(
      id: 'school-bus-list',
      story:
          'Ravi and Sana manage a school bus list on a web page. Both open it at 9:00. At 9:02 Sana moves a child to bus 2 and saves. At 9:10 Ravi adds a new child and saves. Her move is gone.',
      facts: [
        'Saving sends the whole list as that page shows it.',
        'Staff often leave the page open over lunch.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'one-editor-at-a-time',
          'Let only one person have the list open at a time.',
          verdict: Verdict.costs,
          result: 'Nothing lost, but lunch blocks everyone else.',
          because:
              'The list stays locked while a page sits open. Nobody can move a child until that person comes back.',
        ),
        Choice(
          'refuse-close-saves',
          'Refuse a save made within 15 minutes of another.',
          verdict: Verdict.breaks,
          result: 'After lunch, changes still vanish.',
          because:
              'It would have stopped Ravi, eight minutes after her. A page that saves an hour later gets through with the old list inside.',
          onlyIf: 'an old page saves over 15 minutes after the last save',
        ),
        Choice(
          'save-only-if-unchanged',
          'Save only if the list has not changed since that page loaded.',
          verdict: Verdict.fits,
          result: 'Ravi is asked to reload. The move stays.',
          because:
              'His page was built before her change. The server refuses the save, and he adds the child to the current list.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Dropbox Help: what is a conflicted copy?',
      'https://help.dropbox.com/organize/conflicted-copy',
    ),
  ],
);
