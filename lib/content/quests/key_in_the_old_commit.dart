import '../concepts/access.dart';
import '../picture.dart';
import '../quest.dart';

const keyInTheOldCommit = Quest(
  title: 'Deleted six minutes later',
  domain: Domain.security,
  level: 1,
  concept: secretRotation,
  related: [leastPrivilege],
  scene: Scene(
    id: 'key-in-the-old-commit',
    story:
        'An astronomy club keeps its sky photos in paid online storage. On Tuesday, Ioana pushed the storage key to the club\'s public code project. She saw it and deleted it six minutes later. By Thursday, strangers had put 900 films in the club\'s storage.',
    facts: [
      'The project was downloaded 14 times this week.',
      'The key can add, read and delete files.',
      'The club\'s website uses the key to show photos. An hour without photos bothers nobody.',
    ],
    question: 'What do you do first?',
    choices: [
      Choice(
        'rewrite-history',
        'Rewrite the project\'s history so that no commit contains the key.',
        verdict: Verdict.breaks,
        result: 'The project is clean. The films keep coming.',
        because:
            'The strangers have their own copy of the key. The storage company accepts it whatever the project looks like now.',
        picture: Holders('After the history is rewritten', [
          Holder('Club project', ['No key in any commit']),
          Holder('A stranger', ['Key 1, copied on Tuesday'], tone: Tone.bad),
          Holder('Storage company', ['Accepts key 1'], tone: Tone.bad),
        ]),
      ),
      Choice(
        'change-account-password',
        'Change the password of the club\'s storage account, and sign everyone out.',
        verdict: Verdict.breaks,
        result: 'The films keep coming.',
        because:
            'The key works without the password. The storage company accepts it until somebody cancels the key itself.',
      ),
      Choice(
        'cancel-and-replace',
        'Cancel the key at the storage company, then give the website a new one.',
        verdict: Verdict.fits,
        result: 'Every copy of the old key is useless.',
        because:
            'You cannot find all the copies, and now you do not have to. The website shows no photos until it has the new key.',
        picture: Messages(
          'Key 1 is cancelled, the website gets key 2',
          actors: ['Stranger', 'Storage', 'Website'],
          signals: [
            Signal(0, 1, 'Add a film, key 1'),
            Signal.note(1, 'Key 1 is cancelled', tone: Tone.good),
            Signal(0, 1, 'Add a film, key 1'),
            Signal(1, 0, 'Refused', tone: Tone.good),
            Signal(2, 1, 'Show photos, key 2'),
            Signal(1, 2, 'Photos', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'delete-films-set-limit',
        'Delete the 900 films, and cap how much the club may store.',
        verdict: Verdict.breaks,
        result: 'A smaller bill, and the strangers stay.',
        because:
            'They can fill the space again up to the cap. They can also delete the club\'s photos, because the key still allows it.',
      ),
    ],
  ),
  takeaway:
      'Once a key has been public, treat it as copied. Cancel it at the service that accepts it, then clean up.',
  limit:
      'A cancelled key does not take back what was copied while it worked. If some of the photos were private, a stranger may still have them.',
  alternative:
      'Some things cannot be cancelled, such as a list of members\' addresses. Then rewriting history and asking GitHub Support to clear its stored copies is worth the trouble.',
  why: [
    Explanation(
      'Why does deleting the line not help?',
      'Git keeps every version. The commit from Tuesday still holds the line, and cloning the project brings the whole history along.',
    ),
    Explanation(
      'Should you rewrite the history as well?',
      'Usually no. GitHub says a cancelled key can stay where it is. Rewriting changes the ID of every later commit, and a colleague with an old copy can push the key straight back.',
    ),
    Explanation(
      'Can a push with a key be stopped?',
      'Often. For public projects, GitHub blocks pushes with key formats it recognises, unless you turn that off. The person pushing can usually still get past the block. A plain password has no special format, so it may not be caught at all.',
    ),
    Explanation(
      'Where should the key live?',
      'Outside the code, in a setting on the server or a secret store. Then a new key is one edit and a restart, and you can do it at midnight without a release.',
    ),
  ],
  twist: Scene(
    id: 'leaked-key-in-eleven-telescopes',
    story:
        'Picture the same leak, but the key also sits in eleven hilltop telescopes. Volunteers need 24 hours to reach them all. And the strangers have started deleting photos, about 40 an hour.',
    facts: [
      'A telescope that cannot upload keeps its photos on its own disk for a week.',
      'The club has no second copy of the stored photos.',
      'The website already has a new key.',
    ],
    question: 'When do you cancel the leaked key?',
    choices: [
      Choice(
        'after-all-telescopes',
        'Tomorrow, once all eleven telescopes have the new key.',
        verdict: Verdict.breaks,
        result: 'About 960 photos are deleted by then.',
        because:
            'The telescopes miss no upload, but their photos were safe on disk anyway. 24 hours at 40 an hour is 960 photos nobody can restore.',
        picture: Bars(
          'Photos deleted before the key stops working',
          unit: 'photos',
          bars: [
            Bar.amount('Cancel now', 0, tone: Tone.good),
            Bar.amount('Cancel after 24 hours', 960, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'cancel-now',
        'Now, before any of the telescopes has the new key.',
        verdict: Verdict.fits,
        result: 'The deleting stops. Uploads arrive a day late.',
        because:
            'Each telescope holds its photos until a volunteer brings the new key. A late photo still arrives. A deleted one is gone for good.',
        picture: Bars(
          'A week of disk against a day of visits',
          unit: 'hours',
          bars: [
            Bar('Disks can hold photos', 0, 168, tone: Tone.good),
            Bar('All eleven get the key', 0, 24),
          ],
        ),
      ),
      Choice(
        'remove-delete-right',
        'Take the right to delete away from the leaked key now, and cancel it tomorrow.',
        verdict: Verdict.breaks,
        result: 'No more deletes. Films replace photos instead.',
        because:
            'A key that can still add files can write over a photo with the same name. There is no second copy, so that photo is gone.',
        onlyIf: 'the strangers save a file under a photo\'s name',
      ),
      Choice(
        'suspend-account',
        'Tomorrow. Until then, suspend the whole storage account.',
        verdict: Verdict.costs,
        result: 'No deleting, and no photos on the website.',
        because:
            'A suspended account refuses everyone. The website already has a good key, and now it is dark for a day too.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'court-login-after-leaving',
      story:
          'A clerk leaves a law firm on Friday, and his own account is closed that afternoon. On Monday, the court\'s filing site shows the firm\'s login was used at 2 a.m. on Sunday.',
      facts: [
        'The court gives each firm one login. Nine clerks shared it.',
        'The firm files papers every day before noon.',
        'The court emails password resets to a shared mailbox. All nine know its password.',
      ],
      question: 'What do you do about the court login?',
      choices: [
        Choice(
          'password-vault',
          'Move its password to a vault that only current staff can open.',
          verdict: Verdict.breaks,
          result: 'Whoever knew it on Friday still knows it.',
          because:
              'A vault controls who can look the password up from today. It does nothing about the one in someone\'s head.',
        ),
        Choice(
          'new-password-for-eight',
          'Set a new password on it, and tell the eight who stay.',
          verdict: Verdict.breaks,
          result: 'The visitor asks for a reset and reads the email.',
          because:
              'The Friday password is dead. But the mailbox still opens for all nine, and it hands out the next one.',
          onlyIf: 'the visitor knows the mailbox password',
        ),
        Choice(
          'mailbox-then-login',
          'Change the mailbox password first, then the court password.',
          verdict: Verdict.fits,
          result: 'The old password fails, and so does a reset.',
          because:
              'Closing his account touched neither shared password. Now tell the court about Sunday, and check what was opened or filed that night.',
        ),
        Choice(
          'freeze-court-login',
          'Ask the court to freeze it until Sunday\'s visit is explained.',
          verdict: Verdict.costs,
          result: 'Nobody gets in. Today\'s papers miss noon.',
          because:
              'The visitor is locked out together with eight clerks who have filings due this morning.',
        ),
      ],
    ),
    Scene(
      id: 'station-servers-keep-coming',
      story:
          'A radio station\'s cloud key leaked at 9:00 on Monday. By 9:10 it was cancelled and replaced. On Friday, 40 rented servers are running that nobody at the station started, and more appear every hour.',
      facts: [
        'The leaked key could do anything in the station\'s account.',
        'The new key is on one server, and nobody else has used it.',
      ],
      question: 'What gets the stranger out?',
      choices: [
        Choice(
          'third-key',
          'Cancel the new key too, and give the server a third one.',
          verdict: Verdict.breaks,
          result: 'New servers still appear every hour.',
          because:
              'The stranger never had the second key. Changing it again closes a door they are not using.',
        ),
        Choice(
          'delete-servers-alarm',
          'Delete the 40 servers, and set an alarm on spending.',
          verdict: Verdict.breaks,
          result: 'The alarm rings an hour later.',
          because:
              'You removed what they rented. They can still rent more, so tomorrow you delete another batch.',
        ),
        Choice(
          'remove-what-it-made',
          'Go through the account\'s log, and undo each change that staff did not make.',
          verdict: Verdict.fits,
          result: 'The stranger\'s own way in goes. The servers stop.',
          because:
              'Ten minutes was enough to add a login, change a role or schedule a job. None of those ends with the key that made it.',
        ),
        Choice(
          'fresh-account',
          'Open a new cloud account, move the station into it, and close the old one for good.',
          verdict: Verdict.costs,
          result: 'The stranger is left behind. Moving takes weeks.',
          because:
              'Rebuild from your own code, and nothing of theirs comes along. Meanwhile more servers start in the old account, and you pay for them.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'GitHub Docs: removing sensitive data from a repository',
      'https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository',
    ),
    Source(
      'GitHub Docs: push protection',
      'https://docs.github.com/en/code-security/concepts/secret-security/push-protection',
    ),
    Source(
      'AWS: what to do when you suspect a break-in',
      'https://aws.amazon.com/blogs/security/what-to-do-when-you-suspect-a-security-event-in-your-aws-account/',
    ),
  ],
);
