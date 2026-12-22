import '../concepts/databases.dart';
import '../concepts/interview_fundamentals.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['You', 'Main', 'Copy'];

const replicaFailoverLag = Quest(
  title: 'Your comment vanished, then returned',
  domain: Domain.data,
  level: 1,
  concept: readReplicaLag,
  related: [databaseReplication, consistencyModels],
  scene: Scene(
    id: 'replica-failover-lag',
    story:
        'You post a comment under a recipe and see "Saved". The page reloads and your comment is gone. Ten seconds later you reload again, and there it is.',
    facts: [
      'Comments are saved on one main database. It cannot serve all the page reads, so copies of it do.',
      'A copy can fall several seconds behind. One that falls 30 seconds behind is taken out of use.',
      'Comments must keep saving when a copy stalls.',
    ],
    question: 'How do you make sure people see their own comment?',
    choices: [
      Choice(
        'read-main-after-write',
        'After someone posts, load their pages from the main database for a minute.',
        verdict: Verdict.fits,
        result: 'Your comment is there on the first reload.',
        because:
            'The main database has the comment the moment it says "Saved". Only people who just posted read from it, so the copies still carry most of the load.',
        picture: Messages(
          'Your reload goes to the main database',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Post comment'),
            Signal(1, 0, 'Saved'),
            Signal.note(2, 'Does not have it yet'),
            Signal(0, 1, 'Load the page'),
            Signal(1, 0, 'Page with your comment', tone: Tone.good),
            Signal(1, 2, 'The comment arrives'),
          ],
        ),
      ),
      Choice(
        'wait-for-every-copy',
        'Say "Saved" only once every copy can show the comment.',
        verdict: Verdict.costs,
        result: 'It shows. Every save now waits for every copy.',
        because:
            'One slow copy slows every comment, and a stalled one holds them all up. That is a high price when only the writer needs to see it at once.',
      ),
      Choice(
        'reload-after-delay',
        'Wait one second before reloading the page.',
        verdict: Verdict.breaks,
        result: 'Your comment can still be missing.',
        because:
            'A copy several seconds behind has not received it after one. It works on quiet days, which makes the fault hard to find.',
        onlyIf: 'the copy is more than a second behind',
        picture: Messages(
          'If the copy is three seconds behind',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Post comment'),
            Signal(1, 0, 'Saved'),
            Signal.note(0, 'Waits one second'),
            Signal(0, 2, 'Load the page'),
            Signal(2, 0, 'Page without it', tone: Tone.bad),
            Signal(1, 2, 'The comment arrives'),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'After someone writes, show them a source that is known to have the write.',
  limit:
      'This sends more reads to the main database. If most visitors post often, the copies stop taking much work off it.',
  alternative:
      'If everyone must see a change the moment it is saved, not just its author, waiting for the copies can be worth the cost.',
  why: [
    Explanation(
      'Why was it there ten seconds later?',
      'Nothing was lost. The main database had the comment all along. The copy that served your first reload had not received it yet.',
    ),
    Explanation(
      'How does the server know you just posted?',
      'It can set a one-minute cookie when it saves your comment. While the cookie lasts, your page loads go to the main database. A minute is longer than any copy in use can be behind.',
    ),
    Explanation(
      'Is there something better than a timer?',
      'Yes. Remember how far the main database had got when it saved your comment. Use a copy only once it has reached that point. PostgreSQL can make a copy wait for this.',
    ),
  ],
  twist: Scene(
    id: 'reply-not-there-yet',
    story:
        'Someone replies to your comment. You get a notification and tap it at once. The page comes from a copy that does not have the reply yet, so you see nothing new.',
    facts: [
      'You wrote nothing just now, so nothing marks you as special.',
      'The main database still cannot take all the reading.',
    ],
    question: 'How do you show the reply the notification promised?',
    choices: [
      Choice(
        'link-names-the-reply',
        "Put the reply's ID in the link. If the copy lacks it, ask the main database.",
        verdict: Verdict.fits,
        result: 'The reply is there.',
        because:
            'The link says what you must see. The copy answers when it can, and the main database answers only the taps that arrive too early.',
        picture: Messages(
          'The link says what to look for',
          actors: _actors,
          signals: [
            Signal(0, 2, 'Open page, reply 81'),
            Signal.note(2, 'No reply 81 here'),
            Signal(2, 1, 'Fetch reply 81'),
            Signal(1, 2, 'Reply 81', tone: Tone.good),
            Signal(2, 0, 'Page with reply 81', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'delay-the-notification',
        'Send the notification five seconds after the reply is saved.',
        verdict: Verdict.breaks,
        result: 'Some taps still find nothing new.',
        because:
            'Copies can fall further behind than that. You have also made every notification slower to protect the unlucky ones.',
        onlyIf: 'the copy is more than five seconds behind',
      ),
      Choice(
        'notification-pages-from-main',
        'Load every page opened from a notification from the main database instead.',
        verdict: Verdict.costs,
        result: 'The reply shows. The main database takes far more reads.',
        because:
            'Every tap on a notification now goes there, though most arrive after the copy already has the reply.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'class-booked-twice',
      story:
          'A gym member books a class. The "My classes" screen opens and shows nothing, so she books again. She now holds two places.',
      facts: [
        'Bookings are saved on a main database. Screens read from copies that can fall a few seconds behind.',
        'Members check their list far more often than they book. The main database cannot serve every check.',
      ],
      question: 'What do you change first?',
      choices: [
        Choice(
          'member-list-from-main',
          "Right after a booking, load that member's list from the main database.",
          verdict: Verdict.fits,
          result: 'The class is on her list. She books once.',
          because:
              'She sees her own booking at once. Everyone else browsing the timetable can keep reading from the copies.',
        ),
        Choice(
          'disable-book-button',
          'Disable the Book button for three seconds after a tap.',
          verdict: Verdict.breaks,
          result: 'The list is still empty, so she books again.',
          because:
              'The button comes back while the screen still says she has no class. She has every reason to tap it.',
          onlyIf: 'the copy is still behind when the button returns',
        ),
        Choice(
          'add-more-copies',
          "Load every member's list from the main database.",
          verdict: Verdict.breaks,
          result: 'The main database cannot keep up.',
          because:
              'She would see her class, but every check by every member now lands on the one machine that also takes bookings.',
        ),
      ],
    ),
    Scene(
      id: 'welcome-email-never-sent',
      story:
          'A new user signs up. A background job starts at once to send the welcome email. It looks up the user, finds nobody, and gives up. The email never goes.',
      facts: [
        'The job reads from a copy that can be a few seconds behind.',
        'Signups are rare compared with page views.',
        'The mail service is sometimes slow or down, and signup must still work.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'job-reads-main',
          'Have this job look up the new user on the main database.',
          verdict: Verdict.fits,
          result: 'The job finds the user and sends the email.',
          because:
              'The signup was saved there before the job started. A few extra reads for new users are a tiny load.',
        ),
        Choice(
          'sleep-before-reading',
          'Make the job wait two seconds before it looks.',
          verdict: Verdict.breaks,
          result: 'Some users still get no email.',
          because:
              'The wait is a guess about the delay. On a busy day the guess is wrong and the job gives up as before.',
          onlyIf: 'the copy is more than two seconds behind',
        ),
        Choice(
          'email-during-signup',
          'Send the email during the signup request, before replying.',
          verdict: Verdict.breaks,
          result: 'Signup stalls when the mail service does.',
          because:
              'No lookup is needed, but new users now wait at a spinner for a service that signup did not depend on before.',
          onlyIf: 'the mail service is slow or down',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL: standby servers and reading your own writes',
      'https://www.postgresql.org/docs/current/warm-standby.html',
    ),
  ],
);
