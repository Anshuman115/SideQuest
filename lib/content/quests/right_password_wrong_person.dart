import '../concepts/access.dart';
import '../concepts/scalability.dart';
import '../picture.dart';
import '../quest.dart';

const rightPasswordWrongPerson = Quest(
  title: 'Right password, first try',
  domain: Domain.security,
  level: 2,
  concept: credentialStuffing,
  related: [rateLimiting, secretRotation],
  scene: Scene(
    id: 'right-password-wrong-person',
    story:
        'On Monday, 1,900 members of a sports federation find that a stranger has been in their account. In the log, each of those accounts got one login attempt on Sunday night. The password was right the first time.',
    facts: [
      'That night 300,000 accounts were tried, once each, from 90,000 internet addresses.',
      'Nobody has broken into the federation\'s own servers.',
      'The federation has a mobile number for every member.',
    ],
    question: 'What would have kept the stranger out?',
    choices: [
      Choice(
        'lock-after-five',
        'Lock an account for an hour after five wrong passwords.',
        verdict: Verdict.breaks,
        result: 'No account is locked. 1,900 still open.',
        because:
            'This stops someone who guesses at one account all night. Here every account saw one attempt, and nobody got near five.',
        picture: Slots('Attempts on Sunday night', [
          SlotRow(
            'One account',
            used: 1,
            of: 5,
            note: 'No lock',
            tone: Tone.bad,
          ),
          SlotRow(
            'One internet address',
            used: 4,
            of: 20,
            note: 'No block',
            tone: Tone.bad,
          ),
        ]),
      ),
      Choice(
        'block-busy-addresses',
        'Block an internet address for a day after 20 wrong passwords.',
        verdict: Verdict.breaks,
        result: 'Almost no address is blocked.',
        because:
            '300,000 attempts over 90,000 addresses is three or four each. That looks like a family sharing one router.',
        onlyIf: 'the attempts are spread evenly over the addresses',
      ),
      Choice(
        'random-passwords',
        'Replace every member\'s password with a random one the federation picks.',
        verdict: Verdict.costs,
        result: 'The stranger is out. So are members who lose it.',
        because:
            'A password used on no other site cannot leak from one. But members must find it again for every login, and the phones ring all week.',
      ),
      Choice(
        'code-on-new-device',
        'On a device the member has not used before, also ask for a phone code.',
        verdict: Verdict.fits,
        result: 'The passwords are right, and no account opens.',
        because:
            'The stranger\'s computers are new to all 1,900 accounts. Members on their usual phone notice nothing.',
        picture: Messages(
          'One of the 1,900 accounts',
          actors: ['Stranger', 'Website', 'Member'],
          signals: [
            Signal(0, 1, 'The right password'),
            Signal.note(1, 'Never seen this device'),
            Signal(1, 0, 'Enter the code'),
            Signal(1, 2, 'Your code is 402 771'),
            Signal.note(0, 'Has no code', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Passwords leak from other sites. A right password does not show who typed it. On a new device, ask for more.',
  limit:
      'A member can be tricked into typing the code on a fake page, which passes it on. A passkey resists that, because it works only on the site it was made for.',
  alternative:
      'Offer passkeys in place of passwords. Then the member has no password here that another site could lose. Keep the code for members whose devices cannot use one.',
  why: [
    Explanation(
      'How did they know the passwords?',
      'Most likely another site lost its list of emails and passwords, and a program tried each pair here once. 1,900 of 300,000 is about six in a thousand. The rest use a different password here, or changed it.',
    ),
    Explanation(
      'Would a rule about symbols and capitals help?',
      'Not with this. "Tr0mso!Winter88" has both, and is just as known once the other site loses it. NIST, which writes password rules for US government sites, says not to demand such mixes.',
    ),
    Explanation(
      'Are limits on wrong passwords useless then?',
      'No. They stop somebody who tries a thousand passwords on one account. Keep them, and add the second proof for this.',
    ),
  ],
  twist: Scene(
    id: 'members-without-a-code',
    story:
        'The board makes the phone code optional, and half of the members leave it off. Their accounts are open to the same trick next Sunday.',
    facts: [
      'Clubs enter their teams for Saturday through these accounts.',
      'Each account has an email address that was confirmed at sign-up.',
    ],
    question: 'How do you protect the half without a code?',
    choices: [
      Choice(
        'refuse-until-code',
        'Lock their accounts until each sets up the code through an emailed link.',
        verdict: Verdict.costs,
        result: 'They are safe. Some teams miss Saturday.',
        because:
            'The link goes to the member\'s mailbox, so a stranger cannot add his own phone. But it stops club secretaries who need to enter a team, and the board wanted a choice.',
      ),
      Choice(
        'maiden-name-question',
        'On a new device, ask for their mother\'s maiden name.',
        verdict: Verdict.breaks,
        result: 'The stranger looks it up and gets in.',
        because:
            'Some leaks hold these answers too, and family pages give others away. Unlike a password, it can never be changed.',
        onlyIf: 'the answer has leaked or can be found online',
      ),
      Choice(
        'new-password-each-quarter',
        'Make them choose a new password every 90 days, different from the last ten.',
        verdict: Verdict.breaks,
        result: 'Some choose one they already use elsewhere.',
        because:
            'Each quarter asks for one more thing to remember, so people add a digit or reuse another. The next leaked list fits again.',
        onlyIf: 'the reused password is in a leaked list',
      ),
      Choice(
        'compare-with-leaked-lists',
        'Compare each typed password with leaked lists, and confirm a match by email.',
        verdict: Verdict.fits,
        result: 'The stranger is stopped at the email step.',
        because:
            'The stranger types what leaked, so it is on the list. A member with such a password confirms once and picks a new one. The rest notice nothing.',
        onlyIf:
            'the leak is on a list you check and the member\'s mailbox is safe',
        picture: Messages(
          'The stranger tries a leaked password',
          actors: ['Stranger', 'Website', 'Leaked list'],
          signals: [
            Signal(0, 1, 'The right password'),
            Signal(1, 2, 'Start of its hash'),
            Signal(2, 1, 'Hashes that start so'),
            Signal.note(1, 'It is on the list', tone: Tone.bad),
            Signal(1, 0, 'Confirm by email first', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'sunday-looked-ordinary',
      story:
          'Ten readers of a newspaper find that a stranger opened their account on Sunday. No alarm went off. No account and no internet address had more than two failed logins.',
      facts: [
        'A usual day has 10,000 logins, of which 800 fail.',
        'Some days have 2,000 logins more or less than that.',
        'On Sunday there were 11,000 logins, and 1,790 failed.',
      ],
      question: 'Which alarm do you add after this?',
      choices: [
        Choice(
          'five-failures-one-account',
          'Five failed logins on the same account within one hour.',
          verdict: Verdict.breaks,
          result: 'Sunday passes without a sound.',
          because:
              'No account had more than two. A stranger with one password for each name has no reason to try again.',
        ),
        Choice(
          'more-logins-than-usual',
          'More than 12,500 logins in a day.',
          verdict: Verdict.breaks,
          result: '11,000 is an ordinary Sunday.',
          because:
              'The attempts are hidden in the usual ups and downs. Set the alarm at 10,500, and it rings on most busy days.',
        ),
        Choice(
          'share-of-failures',
          'More than 12 failed logins in every 100.',
          verdict: Verdict.fits,
          result: 'It rings. Sunday had 16 in 100.',
          because:
              'A usual day has 8. The stranger made about 1,000 attempts, and 990 failed. Each looks normal alone, and together they double the share.',
        ),
        Choice(
          'any-unknown-device',
          'Any login from a device the reader has not used before.',
          verdict: Verdict.costs,
          result: 'It rings on Sunday, and on every other day.',
          because:
              'The ten logins are in there. So is each reader with a new phone, and somebody has to look at them all.',
        ),
      ],
    ),
    Scene(
      id: 'weather-stations-cannot-type-codes',
      story:
          'After a break-in, a network of amateur weather watchers asks for a phone code at every login. The next morning, 200 back-garden weather stations have stopped sending readings. Each one logs in with its owner\'s password.',
      facts: [
        'Stations restart and log in again on most nights, often around 3 a.m.',
        'They get a new internet address whenever they reconnect.',
      ],
      question: 'How should the stations get in?',
      choices: [
        Choice(
          'skip-code-for-stations',
          'Skip the code when the login says it comes from a weather station.',
          verdict: Verdict.breaks,
          result: 'Readings arrive. The stranger says "station" too.',
          because:
              'Any program can send that word. A leaked password then opens the whole account again, without a code.',
          onlyIf: 'the stranger notices the exception',
        ),
        Choice(
          'key-per-station',
          'Let the owner create a key per station that can only send readings.',
          verdict: Verdict.fits,
          result: 'Readings arrive. Passwords alone open nothing.',
          because:
              'The owner makes the key once, after entering a code. If a station is stolen, its key can add readings and nothing else until the owner cancels it.',
        ),
        Choice(
          'owner-types-code',
          'Send the owner a code whenever a station restarts.',
          verdict: Verdict.breaks,
          result: 'The station waits until its owner wakes up.',
          because:
              'This is close to what just failed. After a restart at 3 a.m., the rest of the night\'s readings is lost.',
          onlyIf: 'the owner sleeps through the message',
        ),
        Choice(
          'known-addresses-skip',
          'Skip the code for internet addresses the owner used before.',
          verdict: Verdict.breaks,
          result: 'Stations go silent after the next reconnect.',
          because:
              'A new address counts as a stranger. The station is asked for a code, and nobody is there to type it.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'OWASP: credential stuffing prevention',
      'https://cheatsheetseries.owasp.org/cheatsheets/Credential_Stuffing_Prevention_Cheat_Sheet.html',
    ),
    Source(
      'NIST SP 800-63B: passwords and authenticators',
      'https://pages.nist.gov/800-63-4/sp800-63b.html',
    ),
    Source(
      'Have I Been Pwned: checking a password against leaked lists',
      'https://haveibeenpwned.com/API/v3',
    ),
  ],
);
