import '../concepts/security.dart';
import '../concepts/storage.dart';
import '../picture.dart';
import '../quest.dart';

const stolenBackup = Quest(
  title: 'The backup that walked out',
  domain: Domain.security,
  level: 1,
  concept: encryptionAtRest,
  related: [objectStorage],
  scene: Scene(
    id: 'stolen-backup',
    story:
        "Someone is selling your clinic's patient records. They came from last night's database backup, copied out of a storage bucket with a leaked access key. The backup was encrypted. The backup script kept its key file in the same bucket.",
    facts: [
      'The leaked access key can read every storage bucket you have, and nothing else.',
      'The backup is for the day the database server is destroyed.',
      'Restores use their own separate login.',
    ],
    question: 'How do you make a copied backup useless?',
    choices: [
      Choice(
        'storage-default-encryption',
        "Rely on the bucket's own encryption, with keys the storage service manages.",
        verdict: Verdict.breaks,
        result: 'The thief downloads a readable backup.',
        because:
            'The storage decrypts a file for anyone allowed to read it, and the leaked key is allowed. This protects the drives in the data centre, not your login.',
        picture: Messages(
          'Who the storage decrypts for',
          actors: ['Thief', 'Storage'],
          signals: [
            Signal(0, 1, 'Give me the backup, leaked key'),
            Signal.note(1, 'Key may read. Decrypts'),
            Signal(1, 0, 'Readable backup', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'second-bucket',
        'Keep the key file in a second bucket, away from the backups.',
        verdict: Verdict.breaks,
        result: 'The thief takes both and opens the backup.',
        because:
            'The leaked key reads every bucket. A different address is not a different lock.',
      ),
      Choice(
        'key-on-database-server',
        'Keep the only copy of the key on the database server.',
        verdict: Verdict.breaks,
        result: 'On the day you need it, nothing opens it.',
        because:
            'This does stop the thief. But the backup exists for the day the server is destroyed, and the key is destroyed with it.',
      ),
      Choice(
        'key-service',
        'Use a key service that unlocks backups only for the restore login.',
        verdict: Verdict.fits,
        result: 'The copied file is useless to the thief.',
        because:
            'The main key never leaves the service, and the leaked access key cannot call it. A brand new server can still restore, using the restore login.',
        picture: Holders('After the thief copies the bucket', [
          Holder('Thief', [
            'The encrypted backup',
            'Its data key, also locked',
          ]),
          Holder('Key service', [
            'The main key, never handed out',
            'Refuses the leaked access key',
          ], tone: Tone.good),
        ]),
      ),
    ],
  ),
  takeaway:
      'Encryption protects a stolen copy only if whoever copies it cannot also get the key.',
  limit:
      'It does nothing against a thief who gets the restore login, or who reads through your running app. Both are allowed to see the data.',
  alternative:
      'With no key service, encrypt to a public key and keep the private key offline in two safe places. The server can lock backups but never open them.',
  why: [
    Explanation(
      'How does the backup job encrypt without the main key?',
      'It asks the service for a fresh data key and gets it twice, plain and locked. It encrypts with the plain one, throws that away, and stores the locked one beside the file.',
    ),
    Explanation(
      "What does the storage's own encryption protect?",
      'The hardware. A disk pulled from the data centre is noise. Some storage can also use a key from your key service, and then reading needs permission for that key too.',
    ),
    Explanation(
      'What should you test after the change?',
      'A restore onto an empty machine, with only the restore login. A missing permission on the key shows up then, and that is better found on a quiet day.',
    ),
  ],
  twist: Scene(
    id: 'restore-server-broken-into',
    story:
        'Months later, an intruder is inside your restore server. That server runs under the restore login, so it may ask the key service to unlock any backup.',
    facts: [
      'The main key never leaves the key service.',
      'The service logs every unlock, with the file it was for.',
      'After a change of main key, old backups still open for the same logins.',
    ],
    question: 'What do you do first?',
    choices: [
      Choice(
        'rotate-main-key',
        'Make the key service switch to a new main key.',
        verdict: Verdict.breaks,
        result: 'The intruder carries on unlocking backups.',
        because:
            'The intruder never had the key, only permission to ask. A new main key does not change who may ask.',
      ),
      Choice(
        're-encrypt-backups',
        'Re-encrypt every backup tonight with fresh data keys.',
        verdict: Verdict.breaks,
        result: 'The intruder can unlock the new copies too.',
        because:
            'The restore login may still unlock anything, new or old. Whatever was already copied stays as it was.',
      ),
      Choice(
        'remove-restore-permission',
        "Remove the restore login's permission, then read the unlock log.",
        verdict: Verdict.fits,
        result: 'Unlocking stops, and you see which files were opened.',
        because:
            'Control sits in who may ask, so that is what you take away. The log tells you which backups, and so whose records, to worry about.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'search-box-dumps-customers',
      story:
          "A seed shop's database sits on an encrypted disk, with the disk key in a key service. A visitor types odd text into product search and gets back every customer's record.",
      facts: [
        'The search page logs in to the database as the owner of every table.',
        'The disk encryption is working as designed.',
      ],
      question: 'What closes this hole?',
      choices: [
        Choice(
          'stronger-disk-encryption',
          'Encrypt the customer columns, and let the database decrypt them for the search login.',
          verdict: Verdict.breaks,
          result: 'The same text returns the same records.',
          because:
              'The odd text runs as the search login, so the database decrypts the records for it.',
        ),
        Choice(
          'change-disk-key-weekly',
          'Refuse search text that contains quotes or database words.',
          verdict: Verdict.breaks,
          result: 'The records still get out.',
          because:
              "The text is still run as part of the query. The filter also blocks an honest search for Gardener's Delight tomatoes.",
          onlyIf: 'the visitor finds a spelling the filter misses',
        ),
        Choice(
          'fix-query-and-limit-login',
          'Fix the search query, and let its login read only product tables.',
          verdict: Verdict.fits,
          result: 'The trick returns no customers.',
          because:
              'The typed text is no longer run as part of the query, and even another such bug could not reach the customer table.',
        ),
      ],
    ),
    Scene(
      id: 'gym-notes-in-old-backups',
      story:
          "A gym app must make a leaving member's health notes unreadable within 30 days. Nightly backups are kept for 3 years and cannot be edited. You are designing the storage now.",
      facts: [
        'There are 5,000 members, and some leave every week.',
        'The other members must stay restorable from any backup.',
      ],
      question: 'How do you meet the 30 days?',
      choices: [
        Choice(
          'delete-from-live-only',
          'Delete the member from the live database and let old backups expire.',
          verdict: Verdict.breaks,
          result: 'The notes stay readable for up to 3 years.',
          because:
              'Anyone who restores a backup from before they left gets every note back.',
        ),
        Choice(
          'key-per-member',
          "Encrypt each member's notes with their own key, and destroy it on leaving.",
          verdict: Verdict.fits,
          result: 'Every old copy of their notes turns unreadable.',
          because:
              'The bytes stay in old backups, but nothing can open them. Keep those member keys in a separate store whose own backups expire within 30 days.',
        ),
        Choice(
          'one-key-for-all-backups',
          "Encrypt all members' notes with one key, and change that key every month.",
          verdict: Verdict.breaks,
          result: "The leaver's old notes still open.",
          because:
              "To restore the others you must keep every old key, and those keys open the leaver's notes too.",
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'AWS: S3 encryption with KMS keys',
      'https://docs.aws.amazon.com/AmazonS3/latest/userguide/UsingKMSEncryption.html',
    ),
    Source(
      'AWS: S3 decrypts for anyone with access',
      'https://docs.aws.amazon.com/AmazonS3/latest/userguide/serv-side-encryption.html',
    ),
  ],
);
