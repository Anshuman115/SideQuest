import '../concepts/architecture.dart';
import '../concepts/messaging.dart';
import '../picture.dart';
import '../quest.dart';

const whatsappGroup = Quest(
  title: 'One chat, 100,000 fans',
  domain: Domain.queues,
  level: 2,
  concept: fanOutOnRead,
  related: [fanOutOnWrite, messageQueue],
  scene: Scene(
    id: 'whatsapp-group',
    story:
        'A football club is building one chat for all its fans. In the match day test, messages about a goal arrive long after the final whistle.',
    facts: [
      'The chat has 100,000 members and gets 500 messages in a match hour.',
      'About 3,000 members open it that day.',
      'The database takes 5,000 writes a second.',
      'Members who open it later can scroll back through what they missed.',
    ],
    question: 'Where should each new message be written?',
    choices: [
      Choice(
        'inbox-copies-from-queue',
        'Into every member\'s inbox, by workers reading from a queue.',
        verdict: Verdict.breaks,
        result: 'The last message arrives almost two hours late.',
        because:
            '500 messages make 50 million copies. At 5,000 writes a second that is nearly three hours of work for one hour of chat.',
        picture: Bars(
          'Writes needed for one hour of match chat',
          unit: 'writes',
          bars: [
            Bar.amount('A copy in every inbox', 50000000, tone: Tone.bad),
            Bar.amount('Stored once', 500, tone: Tone.good),
          ],
          limit: Limit('Database limit in an hour', 18000000),
        ),
      ),
      Choice(
        'inbox-copies-if-online',
        'Into the inboxes of members who are connected right now.',
        verdict: Verdict.breaks,
        result: 'Everyone else finds a hole in the chat.',
        because:
            'A member who opens it later has no copy of anything sent while they were away.',
      ),
      Choice(
        'store-once-read-from-list',
        'Once, in the chat\'s own list, which every member reads from.',
        verdict: Verdict.fits,
        result: '500 writes an hour. Messages arrive on time.',
        because:
            'The number of members no longer changes the writing. Each of the 3,000 who open the chat reads the same list.',
        picture: Holders('One copy of each message', [
          Holder('The chat\'s list', ['Messages 1 to 500'], tone: Tone.good),
          Holder('Asha, watching', ['Sees each one as it comes']),
          Holder('Ben, away all day', ['Fetches them when he opens']),
        ]),
      ),
      Choice(
        'inbox-copies-bigger-database',
        'Into every inbox, using databases that take 20,000 writes a second.',
        verdict: Verdict.costs,
        result: 'It keeps up, with four times the database.',
        because:
            '50 million copies an hour is about 13,900 writes a second, and a rush after a goal can still queue. At least 97,000 members never open their copies that day.',
      ),
    ],
  ),
  takeaway:
      'When far more people receive a message than read it, store it once.',
  limit:
      'Every reader now hits the same list. A very busy chat needs its newest messages held in memory, or that list becomes the slow part.',
  alternative:
      "If the club posts only a few messages a day, each one's 100,000 copies are written in 20 seconds. The inbox design is then good enough.",
  why: [
    Explanation(
      'Does a queue not absorb the rush?',
      'It holds the work safely, but the work stays the same size. A queue helps with a short burst the database can catch up on. Here each hour of chat adds almost three hours of copying.',
    ),
    Explanation(
      'How do open phones hear about new messages?',
      'The server still sends each new message to every phone that has the chat open. That is sending, and nothing is saved for each member.',
    ),
    Explanation(
      'What does a member who opens at full time see?',
      'The newest page of the chat\'s list, then older pages as they scroll up.',
    ),
  ],
  twist: Scene(
    id: 'unread-badge-big-chat',
    story:
        'Fans now want a badge showing how many unread messages each chat has. The app\'s first screen lists 40 chats, some with thousands unread.',
    facts: [
      'Each message is stored once, in its chat\'s list.',
      'Counting 1,000 messages takes 100 ms.',
      'A fan back from a week away has 10,000 unread in the club chat.',
      'The screen should open within half a second, with full numbers, not "99+".',
    ],
    question: 'How do you get the unread counts?',
    choices: [
      Choice(
        'counter-for-each-member',
        'Keep a counter for every member, and add one on every message.',
        verdict: Verdict.breaks,
        result: 'The late messages are back.',
        because:
            'Each message in the club chat now updates 100,000 counters. That is the same 50 million writes an hour.',
      ),
      Choice(
        'count-rows-on-open',
        'Count the newer messages in each chat when the screen opens.',
        verdict: Verdict.breaks,
        result: 'Right counts, on a screen that opens late.',
        because:
            'Nothing extra is written. But for the fan back from a week away, counting the club chat alone takes a full second.',
      ),
      Choice(
        'number-messages-subtract',
        'Number each chat\'s messages, and subtract the last number each fan read.',
        verdict: Verdict.fits,
        result: 'Each badge is one subtraction.',
        because:
            'A new message moves one number for the whole chat. A deleted message leaves a gap, so correct for that if exact counts matter.',
        picture: Holders('Asha opens the app', [
          Holder('Club chat', ['Latest message is number 8,512']),
          Holder('Asha', ['Last read number 8,200', 'Badge shows 312']),
        ]),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'snow-closure-notice',
      story:
          'At 6:00 a school district posts that snow has closed every school. Some parents see nothing in the app until 6:20, after driving to a locked gate.',
      facts: [
        'The app saves one copy of a notice for each of 80,000 parents.',
        'Saving all the copies takes 20 minutes.',
        'A phone alert reaches every parent within one minute. It only says there is a new notice.',
      ],
      question: 'How should a district notice be saved?',
      choices: [
        Choice(
          'save-copies-then-alert',
          'Save all 80,000 copies first, then send the alert.',
          verdict: Verdict.breaks,
          result: 'Nobody gets an alert until 6:20.',
          because:
              'The alert and the notice now agree, but both wait for the last copy.',
        ),
        Choice(
          'save-once-for-district',
          'Once for the district, read by every parent\'s screen, then send the alert.',
          verdict: Verdict.fits,
          result: 'By 6:01 every parent is alerted and can read it.',
          because:
              'One write replaces 80,000. The app shows district notices together with each parent\'s own.',
        ),
        Choice(
          'alert-then-save-copies',
          'Send the alert at once, and save the copies afterwards as before.',
          verdict: Verdict.breaks,
          result: 'A parent taps the alert and finds nothing.',
          because:
              'The alert is quick, but the notice it points to is still waiting to be copied.',
          onlyIf: 'the parent opens the app before their copy is saved',
        ),
      ],
    ),
    Scene(
      id: 'nurse-patient-notes',
      story:
          'A hospital app shows a nurse new notes about all her patients in one list. It takes eight seconds to open, and nurses open it constantly.',
      facts: [
        'A nurse follows 300 patients. Each patient has three nurses.',
        'Opening asks for each patient\'s notes, one by one, from a database near its limit.',
        'A nurse opens it 80 times a shift. A patient gets two notes a shift.',
        'A new note must show within a minute.',
      ],
      question: 'How should the list be built?',
      choices: [
        Choice(
          'save-list-ten-minutes',
          'Save each nurse\'s list for ten minutes after building it.',
          verdict: Verdict.breaks,
          result: 'New notes stay hidden for up to ten minutes.',
          because:
              'The second opening is quick because it shows the old list. A note must show within one minute.',
        ),
        Choice(
          'ask-all-at-once',
          'Send the 300 lookups side by side, not one after another.',
          verdict: Verdict.costs,
          result: 'Quicker, but still 300 lookups for each opening.',
          because:
              'The waiting overlaps, but the busy database does all the same work, 24,000 lookups for each nurse every shift.',
        ),
        Choice(
          'add-to-nurse-lists',
          'When a note is saved, add it to its three nurses\' lists.',
          verdict: Verdict.fits,
          result: 'The list opens with one lookup.',
          because:
              'Each nurse\'s list gains 600 notes a shift. That is far less work than 24,000 lookups to rebuild it again and again.',
        ),
      ],
    ),
  ],
);
