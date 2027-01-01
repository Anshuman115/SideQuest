import '../concepts/security.dart';
import '../picture.dart';
import '../quest.dart';

const leakedPasswordTable = Quest(
  title: '10 billion guesses a second',
  domain: Domain.security,
  level: 1,
  concept: passwordHashing,
  related: [encryptionAtRest],
  scene: Scene(
    id: 'leaked-password-table',
    story:
        'Someone posts a national choir society\'s member table online. It holds 4,000 names, emails and SHA-256 hashes, which are one-way codes of the passwords. By evening, strangers are inside dozens of members\' email accounts.',
    facts: [
      'Many members use one password for the choir and for email.',
      'A graphics card makes 10 billion SHA-256 guesses a second, or 1,000 with a heavy Argon2id setting.',
      'At rehearsals, members sign in on a shared tablet, where opening their own email is awkward.',
    ],
    question: 'What should the site store for sign-in from now on?',
    choices: [
      Choice(
        'sha256-thousand-rounds',
        'The password\'s SHA-256 hash, repeated 1,000 times, with a random value for each member.',
        verdict: Verdict.breaks,
        result: 'A billion guesses at every member take under five days.',
        because:
            '1,000 rounds cut 10 billion guesses a second to 10 million. That is 100 seconds for each member, and 400,000 seconds for all 4,000.',
        onlyIf: 'the new table is copied too',
        picture: Holders('What a thief with one graphics card can do', [
          Holder('Stolen table', [
            '4,000 SHA-256 hashes',
            '4,000 random values',
          ]),
          Holder('One member', ['1 billion guesses: 100 seconds']),
          Holder('All 4,000 members', [
            '1 billion guesses each: under 5 days',
          ], tone: Tone.bad),
        ]),
      ),
      Choice(
        'encrypted-password',
        'The password, encrypted with a key kept on the web server.',
        verdict: Verdict.breaks,
        result: 'All 4,000 passwords are readable at once.',
        because:
            'Encryption can be undone, and no guessing is needed. The web server uses the key at every login, so whoever breaks into that server has it.',
        onlyIf: 'the thief gets the key as well as the table',
      ),
      Choice(
        'argon2id-with-salt',
        'The password\'s Argon2id hash, on a heavy setting, with a random value for each member.',
        verdict: Verdict.fits,
        result: 'A billion guesses take over 11 days for each member.',
        because:
            'The thief must do the slow work for each guess and each member. Your server does it once per login, where nobody notices.',
        picture: Holders('What a thief with one graphics card can do', [
          Holder('Stolen table', [
            '4,000 Argon2id hashes',
            '4,000 random values',
          ]),
          Holder('One member', [
            '1 billion guesses: over 11 days',
          ], tone: Tone.good),
          Holder('All 4,000 members', [
            '1 billion guesses each: over 126 years',
          ], tone: Tone.good),
        ]),
      ),
      Choice(
        'email-link-each-time',
        'No password at all. Email a sign-in link each time.',
        verdict: Verdict.costs,
        result: 'Nothing to steal. Signing in at rehearsals becomes a chore.',
        because:
            'A table without passwords gives a thief nothing to guess. But at the shared tablet, each singer has to get into their own email first.',
      ),
    ],
  ),
  takeaway:
      'Store a slow hash with a random value for each person, so a thief pays for every guess at every person.',
  limit:
      'Slow does not mean impossible. "password1" is among the first thousand guesses, and at 1,000 a second that is one second of work.',
  alternative:
      'If you must pass the password on to an old service that accepts nothing else, a hash is useless. Then encrypt it, and work on removing the need.',
  why: [
    Explanation(
      'What does the random value do?',
      'It is called a salt. Without it, two members with the same password have the same hash, and one guess tests all 4,000 members at once. It does not need to be secret.',
    ),
    Explanation(
      'Which slow hash, and how slow?',
      'OWASP puts Argon2id first. One of its minimum settings is 19 MiB of memory with two passes. A heavier one slows the thief more. OWASP\'s rule of thumb is under one second for each hash on your own server.',
    ),
    Explanation(
      'Does it slow down your own server?',
      'Yes. If a login needs 0.1 seconds of processor time, 100 logins arriving together need 10 seconds of it. Limit how many tries one visitor may make, or a flood of logins can tie the server up.',
    ),
    Explanation(
      'Why does memory matter as well as time?',
      'A graphics card runs thousands of small calculations side by side. If each guess needs its own block of memory, far fewer fit on the card at once.',
    ),
  ],
  twist: Scene(
    id: 'old-hashes-unused-accounts',
    story:
        'Another choir society hears the news and checks its own table. Nobody has stolen it, but it holds 9,000 SHA-256 hashes. New passwords now get Argon2id. The old hashes are still there.',
    facts: [
      'About half the members sign in only before the Christmas concert, eleven months away.',
      'One Argon2id hash takes the server 0.1 seconds.',
      'Around 700 members no longer use the email address on file.',
    ],
    question: 'What do you do about the 9,000 old hashes?',
    choices: [
      Choice(
        'replace-at-next-login',
        'Replace each one when its owner next signs in.',
        verdict: Verdict.breaks,
        result: 'About 4,500 fast hashes sit there until December.',
        because:
            'You see a password only when its owner types it. If the table is copied before then, half the members are as exposed as before.',
      ),
      Choice(
        'hash-the-old-hashes',
        'Tonight, feed each old hash into Argon2id and keep only the result.',
        verdict: Verdict.fits,
        result: 'Every hash is slow in about 15 minutes.',
        because:
            '9,000 times 0.1 seconds is 900 seconds, and no password is needed. At login, apply SHA-256 first and then Argon2id. After that login, store a plain Argon2id hash of the password.',
      ),
      Choice(
        'delete-and-reset',
        'Delete the old hashes, and make everyone set a new password by email.',
        verdict: Verdict.costs,
        result: 'Nothing old to steal. About 700 members are locked out.',
        because:
            'The fast hashes are gone today. The members with dead email addresses have to phone someone, who must work out that they are who they say.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'test-result-code-copied',
      story:
          'A driving test centre plans to print a six-digit code on each letter. The candidate number and the code will open the result online. Codes will be stored as slow hashes with random values. An auditor asks what happens if that table is copied.',
      facts: [
        'One graphics card can try 1,000 codes a second against this hash.',
        'The table holds candidate numbers and code hashes. Results are kept elsewhere.',
        'The website and the table are on the same machine.',
      ],
      question: 'What keeps results private after someone copies the table?',
      choices: [
        Choice(
          'lock-after-five',
          'Lock a result after five wrong codes.',
          verdict: Verdict.breaks,
          result: 'Each code falls within 17 minutes.',
          because:
              'The thief never visits your page. They try all 1,000,000 codes on their own machine, at 1,000 a second, and there is nobody there to lock them out.',
        ),
        Choice(
          'ten-times-slower',
          'Make the hash ten times slower.',
          verdict: Verdict.breaks,
          result: 'Each code falls within three hours.',
          because:
              'At 100 a second, 1,000,000 codes take 10,000 seconds. The candidate waits longer too, every time.',
        ),
        Choice(
          'twelve-random-characters',
          'Print twelve random letters and digits instead of six digits.',
          verdict: Verdict.fits,
          result: 'Trying them all takes longer than anyone has.',
          because:
              'Twelve characters from 36 give over a billion billion codes. A slow hash multiplies the work of guessing, and six digits left too little to multiply.',
        ),
        Choice(
          'secret-mixed-in',
          'Mix a secret key into each hash, and keep it in the website\'s settings.',
          verdict: Verdict.costs,
          result: 'Safe until someone copies the settings too.',
          because:
              'Without the key, guesses cannot be checked. But the settings sit on the same machine as the table, and with both, each code falls within 17 minutes.',
        ),
      ],
    ),
    Scene(
      id: 'api-key-hash-slow',
      story:
          'Publishers send new sheet music to a shop through its API, with a key in every request. The keys were hashed "like passwords, to be safe". Now the server is flat out and uploads crawl.',
      facts: [
        'Each key is 32 random bytes, made by your server.',
        'The slow hash takes 0.1 seconds of processor time, and 40 requests arrive each second.',
        'When publishers cancel a key, they expect it to stop at once.',
      ],
      question: 'How should the server store and check keys?',
      choices: [
        Choice(
          'fast-hash-key',
          'Store a SHA-256 hash of each key, and compare that.',
          verdict: Verdict.fits,
          result: 'Checking costs almost nothing. A copied table is useless.',
          because:
              'Nobody can guess 32 random bytes, however fast the hash. The slow hash kept four processors busy to protect keys that needed no such help.',
        ),
        Choice(
          'remember-checked-keys',
          'Keep the slow hash, and remember checked keys for five minutes.',
          verdict: Verdict.costs,
          result: 'Fast again. A cancelled key can work five more minutes.',
          because:
              'Most requests skip the slow work. But the server trusts its memory, and does not look up whether the key was cancelled.',
        ),
        Choice(
          'store-keys-as-they-are',
          'Store the keys as they are, since nobody can guess them.',
          verdict: Verdict.breaks,
          result: 'The thief can upload as any publisher.',
          because:
              'No guessing is needed when the table holds the keys themselves. A hash of any speed would have left the thief with nothing to send.',
          onlyIf: 'the table is copied',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'OWASP: password storage',
      'https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html',
    ),
    Source(
      'hashcat 7.0.0: measured Argon2id speeds',
      'https://github.com/hashcat/hashcat/blob/master/docs/releases_notes_v7.0.0.md',
    ),
    Source(
      'NIST SP 800-63B: storing long random secrets',
      'https://pages.nist.gov/800-63-4/sp800-63b.html',
    ),
  ],
);
