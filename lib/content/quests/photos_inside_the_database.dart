import '../concepts/databases.dart';
import '../concepts/storage.dart';
import '../picture.dart';
import '../quest.dart';

const photosInsideTheDatabase = Quest(
  title: '903 GB to find one ring',
  domain: Domain.data,
  level: 1,
  concept: objectStorage,
  related: [databaseReplication, acidTransactions],
  scene: Scene(
    id: 'photos-inside-the-database',
    story:
        'Bird ringers look up ring numbers on their phones. On Saturday the database disk died. The backup was good, but loading it took nine hours. All that time, nobody in the marsh could look up a ring.',
    facts: [
      'The database holds 3 GB of ring records and 900 GB of wing photos.',
      'A photo is never changed after it is saved.',
      'A backup loads at about 100 GB an hour.',
      'Next time, lookups must be back within an hour. Money is tight.',
    ],
    question: 'What do you change?',
    choices: [
      Choice(
        'smaller-photos',
        'Shrink every photo to a third of its size.',
        verdict: Verdict.breaks,
        result: 'Three hours without lookups.',
        because:
            'The photos still take 300 GB, and at 100 GB an hour that is three hours. Each season adds more.',
        picture: Bars(
          'Loading the backup at 100 GB an hour',
          unit: 'h',
          bars: [
            Bar('Today', 0, 9, tone: Tone.bad),
            Bar('With smaller photos', 0, 3, tone: Tone.bad),
          ],
          limit: Limit('Lookups must be back', 1),
        ),
      ),
      Choice(
        'nightly-changes',
        'Back up only what changed since the last full backup.',
        verdict: Verdict.breaks,
        result: 'Quick backups. The restore still takes nine hours.',
        because:
            'An empty disk needs the full backup first, all 903 GB of it. The nightly changes are loaded on top.',
        picture: Bars(
          'If the nightly changes add up to 20 GB',
          unit: 'h',
          bars: [
            Bar('Full backup', 0, 9, tone: Tone.bad),
            Bar('Nightly changes', 9, 9.2),
          ],
          limit: Limit('Lookups must be back', 1),
        ),
      ),
      Choice(
        'second-server',
        'Keep a second database server that copies every change.',
        verdict: Verdict.costs,
        result: 'Back in minutes. You pay for two 903 GB databases.',
        because:
            'When a disk dies, you switch to the second server. If someone deletes records by mistake, both servers delete them, and you are back to the nine hour restore.',
      ),
      Choice(
        'photos-in-file-store',
        'Move photos to a file storage service, and keep their names in the records.',
        verdict: Verdict.fits,
        result: 'Lookups are back in about two minutes.',
        because:
            'Only 3 GB has to load. The photos were not on the dead disk, so there is nothing to restore there.',
        picture: Holders('After the photos have moved', [
          Holder('Database', [
            'Ring records, 3 GB',
            'The name of each photo',
          ], tone: Tone.good),
          Holder('File storage', ['Photos, 900 GB']),
          Holder('Restore', ['3 GB, about 2 minutes'], tone: Tone.good),
        ]),
      ),
    ],
  ),
  takeaway:
      'Keep big files that never change outside the database. Store their names in it, and restores stay as small as the records.',
  limit:
      'File storage survives broken disks, but not every mistake. In Amazon S3, a deleted photo is gone unless you turned on versions or kept a copy.',
  alternative:
      'If a day without lookups does no harm, leave the photos where they are. One backup then covers everything, and there is no second service to look after.',
  why: [
    Explanation(
      'What happens if a disk dies in the file storage?',
      'You should not notice. Amazon S3 keeps its standard objects on several devices in at least three separate data centre groups, and repairs lost copies itself.',
    ),
    Explanation(
      'Could you load the ring records first and the photos later?',
      'Yes, if the photos sit in a table of their own. PostgreSQL\'s pg_restore can follow a list you put in order, so the ring records and their indexes load first. Every full backup still has 903 GB to write.',
    ),
    Explanation(
      'What do you give up?',
      'One save now touches two places, and a database transaction covers only one of them. You also have two sets of access rules to get right.',
    ),
  ],
  twist: Scene(
    id: 'ring-record-without-photo',
    story:
        'Photos now go to file storage, and records to the database. Ringers in the marsh lose signal halfway through saving. The lab opens some records and finds an empty frame where the wing should be.',
    facts: [
      'The lab can use a record only if its photo is there.',
      'A ringer whose save failed will press Save again.',
    ],
    question: 'In what order should a catch be saved?',
    choices: [
      Choice(
        'record-then-photo',
        'Save the record, then upload the photo.',
        verdict: Verdict.breaks,
        result: 'The lab still finds empty frames.',
        because:
            'The record is already visible when the signal drops, and it names a photo that never arrived.',
        onlyIf: 'the signal drops between the two steps',
      ),
      Choice(
        'both-at-once',
        'Send both at once, to make the most of a weak signal.',
        verdict: Verdict.breaks,
        result: 'Records arrive. Some photos do not.',
        because:
            'A record is a few hundred bytes and gets through in an instant. The photo is still on its way when the signal drops.',
        onlyIf: 'the signal drops before the photo is through',
      ),
      Choice(
        'photo-then-record',
        'Upload the photo, wait for the reply, then save the record.',
        verdict: Verdict.fits,
        result: 'Every record has its photo.',
        because:
            'If the signal drops early, a photo is left that no record names. Nobody sees it, and a weekly job deletes leftovers more than a day old.',
        picture: Messages(
          'The signal drops after the upload',
          actors: ['Phone', 'File storage', 'Server'],
          signals: [
            Signal(0, 1, 'Photo W1'),
            Signal(1, 0, 'Stored', tone: Tone.good),
            Signal.lost(0, 2, 'Record, photo W1'),
            Signal.note(0, 'Ringer presses Save again'),
            Signal(0, 1, 'Photo W2'),
            Signal(1, 0, 'Stored', tone: Tone.good),
            Signal(0, 2, 'Record, photo W2', tone: Tone.good),
            Signal.note(1, 'W1 is swept up later'),
          ],
        ),
      ),
      Choice(
        'waiting-mark',
        'Save the record marked "photo on its way", and clear the mark later.',
        verdict: Verdict.costs,
        result: 'It works if every screen respects the mark.',
        because:
            'Each list, count and export must now leave out marked records. If a phone falls in the water before uploading, its record stays marked and someone has to deal with it.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'syndicate-missing-signature',
      story:
          'Members of a lottery syndicate sign on the screen to join a draw. The entry goes to the database, and the signature picture to file storage. Twice this month an entry had no signature, and its prize was refused.',
      facts: [
        'A signature is 2 KB. There are 200,000 of them, about 400 MB.',
        'An entry without a signature is worth nothing.',
      ],
      question: 'Where should the signature go?',
      choices: [
        Choice(
          'signature-in-row',
          'In the entry\'s own row, saved in one transaction.',
          verdict: Verdict.fits,
          result: 'No entry without a signature.',
          because:
              'Both are saved or neither is. A restore grows by only 400 MB. In a 2006 Microsoft study, files under 256 KB did better in a database than as ordinary files.',
        ),
        Choice(
          'signature-first',
          'In file storage, uploaded before the entry is saved.',
          verdict: Verdict.costs,
          result: 'No gaps. You run two stores for 400 MB.',
          because:
              'Every entry has its signature. But you keep a second service, its access rules and a job for stray files, all for pictures that fit in a row.',
        ),
        Choice(
          'nightly-signature-check',
          'In file storage, with a nightly check for entries that lack one.',
          verdict: Verdict.breaks,
          result: 'The check finds it after the draw.',
          because:
              'The member has closed the app, and nobody can sign for a draw that is over.',
          onlyIf: 'the draw is held before the check runs',
        ),
      ],
    ),
    Scene(
      id: 'print-files-stall-website',
      story:
          'A cookbook publisher keeps print files in file storage. Printing firms fetch them through the publisher\'s website. The week before a book fair, the website\'s own pages take a minute to open.',
      facts: [
        'A file is 400 MB, and 30 firms are downloading at once.',
        'All of it passes through the website\'s one network link.',
        'A firm may open only its own books, which are secret until the fair.',
      ],
      question: 'How should a firm get its file?',
      choices: [
        Choice(
          'random-public-name',
          'From a public link in storage, with a random name nobody can guess.',
          verdict: Verdict.breaks,
          result: 'The website recovers. A secret book gets out.',
          because:
              'The link works for anyone, for as long as the file stays public. One forwarded email is enough.',
          onlyIf: 'someone passes the link on',
        ),
        Choice(
          'ten-minute-link',
          'From a ten minute link to storage, given out after a login check.',
          verdict: Verdict.fits,
          result: 'The files no longer touch the website.',
          because:
              'The website sends a few hundred bytes, and storage sends the 400 MB. A link that leaks stops working ten minutes later.',
        ),
        Choice(
          'download-server',
          'From a second website server, which checks logins and handles only downloads.',
          verdict: Verdict.costs,
          result: 'Pages are fast. You run a server that copies.',
          because:
              'It pulls each file from storage and passes it on. You pay for the machine and patch it, and its own link is the next to fill up.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'To BLOB or Not To BLOB, Sears, van Ingen and Gray',
      'https://arxiv.org/abs/cs/0701168',
    ),
    Source(
      'Amazon S3: data protection',
      'https://docs.aws.amazon.com/AmazonS3/latest/userguide/DataDurability.html',
    ),
    Source(
      'Amazon S3: versioning',
      'https://docs.aws.amazon.com/AmazonS3/latest/userguide/Versioning.html',
    ),
  ],
);
