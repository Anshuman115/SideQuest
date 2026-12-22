import '../concepts/architecture.dart';
import '../concepts/messaging.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const chatReadReceiptsAtScale = Quest(
  title: 'Who read the school notice?',
  domain: Domain.realTime,
  level: 2,
  concept: readReceiptFanOut,
  related: [messageOrdering, writeHeavyIngestion, idempotency],
  scene: Scene(
    id: 'chat-read-receipts-at-scale',
    story:
        'A school chat has 500 parents and teachers. Each evening everyone opens it and reads about 40 new messages. Teachers can check who has read any message. The app runs 2,000 chats like this, evenings are slow, and saving who read what is the database\'s biggest job.',
    facts: [
      'Messages in the chat are numbered 1, 2, 3 and so on.',
      'People always read in order, starting where they stopped.',
      'The app can wait until scrolling stops before it saves.',
    ],
    question: 'What should the server save?',
    choices: [
      Choice(
        'row-per-message-reader',
        'One row for each message that each person has read.',
        verdict: Verdict.breaks,
        result: '40 million new rows every evening.',
        because:
            '500 people times 40 messages is 20,000 rows, in each of 2,000 chats. Saving them in batches means fewer calls, but every row is still written, indexed and kept.',
        picture: Bars(
          'Rows added in one evening by one chat',
          unit: 'rows',
          bars: [
            Bar.amount('One message, 500 readers', 500),
            Bar.amount('All 40 messages', 20000, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'last-read-marker',
        'For each person, the number of the last message they have read.',
        verdict: Verdict.fits,
        result: 'About 500 small updates per chat each evening.',
        because:
            'Reading is in order, so "read up to 1,240" covers every earlier message. To list who read message 1,215, take everyone whose number is 1,215 or higher.',
        picture: Holders('Who has read message 1,215?', [
          Holder('Asha', ['Read up to 1,240', 'Yes'], tone: Tone.good),
          Holder('Ben', ['Read up to 1,210', 'Not yet']),
          Holder('Chitra', ['Read up to 1,215', 'Yes'], tone: Tone.good),
        ]),
      ),
      Choice(
        'count-per-message',
        'A count on each message that goes up when someone reads it.',
        verdict: Verdict.breaks,
        result: 'Teachers see a number, with no names.',
        because:
            'A count cannot say who. It also still takes 20,000 updates per chat each evening, and 500 people are now updating the same few messages.',
      ),
    ],
  ),
  takeaway:
      'When people read in order, save how far each person got, not every message they passed.',
  limit:
      'One number cannot show a gap. If someone jumps to the newest message, everything they skipped is marked as read too.',
  alternative:
      'If people open items in any order, such as emails in an inbox, save one row for each item a person has opened.',
  why: [
    Explanation(
      'Do real chat systems do this?',
      'The Matrix chat standard does. A read receipt means read "up to and including" one message, because sending a receipt for every message can create a lot of traffic.',
    ),
    Explanation(
      'Is listing the readers slow?',
      'It is one search over at most 500 markers in this chat, and it runs only when a teacher asks. A row for each read pays for every message, whether anyone asks or not.',
    ),
    Explanation(
      'Why number the messages instead of using times?',
      'Two messages can carry the same time, and phone clocks can be wrong. A number given by the server says which messages came before, with no ties.',
    ),
  ],
  twist: Scene(
    id: 'old-phone-older-marker',
    story:
        'Ben reads up to message 1,240 on his laptop. Later his old phone gets signal again and sends its saved update: 1,210. Thirty messages turn unread.',
    facts: [
      'The phone read up to 1,210 while offline, and saved that for later.',
      'Phone clocks are sometimes wrong.',
    ],
    question: 'How should the server treat an update?',
    choices: [
      Choice(
        'keep-larger-number',
        'Save it only if its number is larger than the saved one.',
        verdict: Verdict.fits,
        result: 'Ben stays at 1,240.',
        because:
            'Nothing in this chat marks a message unread again, so the marker only moves forward. Updates can now arrive late, twice or in any order.',
        picture: Messages(
          'The late update changes nothing',
          actors: ['Laptop', 'Server', 'Phone'],
          signals: [
            Signal(0, 1, 'Read up to 1,240'),
            Signal(2, 1, 'Read up to 1,210'),
            Signal.note(1, 'Keeps 1,240', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'newest-device-time',
        'Stamp each update with the device clock, and keep the latest stamp.',
        verdict: Verdict.breaks,
        result: '1,210 can still win.',
        because:
            'The server now trusts the phone to say when it happened. A fast clock makes old news look newest.',
        onlyIf: 'the phone\'s clock runs ahead of the laptop\'s',
      ),
      Choice(
        'drop-offline-updates',
        'Throw away any update that was saved while the device was offline.',
        verdict: Verdict.breaks,
        result: 'Real reading goes missing.',
        because:
            'Someone who reads on the train with no signal shows as not having read, though the server could have been told.',
        onlyIf: 'he read some messages only on that phone, offline',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'lesson-progress-skips',
      story:
          'A driving school app has 60 video lessons. It saves the highest lesson number a student has watched. A student opens lesson 60 first, and the app marks the whole course done.',
      facts: [
        'Students watch lessons in any order.',
        'The certificate needs every lesson watched.',
      ],
      question: 'What should the app save instead?',
      choices: [
        Choice(
          'latest-lesson-watched',
          'The number of the latest lesson watched, replacing the old one.',
          verdict: Verdict.breaks,
          result: 'Progress jumps up and down.',
          because:
              'It records where the student was last, and nothing about which other lessons they have seen.',
        ),
        Choice(
          'row-per-lesson-watched',
          'One row for each lesson that each student has finished.',
          verdict: Verdict.fits,
          result: 'Lesson 60 done. 59 still to go.',
          because:
              'Order no longer matters. It costs at most 60 rows a student. A highest number or a count cannot say which lessons are missing.',
        ),
        Choice(
          'count-of-lessons-watched',
          'A count that goes up each time a lesson is finished.',
          verdict: Verdict.breaks,
          result: 'One lesson watched 60 times passes.',
          because: 'A count cannot tell a new lesson from a repeat.',
          onlyIf: 'the student rewatches lessons',
        ),
      ],
    ),
    Scene(
      id: 'staff-notice-unread',
      story:
          'A company notice board shows 80,000 staff how many notices they have not read. Each new notice writes 80,000 "unread" rows. Posting one takes several minutes.',
      facts: [
        'Notices are numbered, and everyone gets every notice.',
        'Opening the board shows the new ones and marks them all read.',
      ],
      question: 'How do you count a person\'s unread notices?',
      choices: [
        Choice(
          'last-seen-notice',
          'Save the last notice number each person saw, and count newer ones.',
          verdict: Verdict.fits,
          result: 'Posting writes one row.',
          because:
              'Someone who last saw notice 90, when the newest is 93, has three unread. Nothing is written for people until they open the board.',
        ),
        Choice(
          'rows-in-background',
          'Keep the unread rows, but write them in the background after posting.',
          verdict: Verdict.costs,
          result: 'Posting is quick. 80,000 rows remain.',
          because:
              'The author stops waiting, but the database does the same work, and badges are wrong until it finishes.',
        ),
        Choice(
          'counter-per-person',
          'Keep an unread counter for each person, and add one on each post.',
          verdict: Verdict.breaks,
          result: 'Posting is still slow.',
          because:
              '80,000 updates replace 80,000 new rows. Every post still touches every person.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Matrix specification: receipts',
      'https://spec.matrix.org/latest/client-server-api/#receipts',
    ),
  ],
);
