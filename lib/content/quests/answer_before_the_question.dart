import '../concepts/distributed_systems.dart';
import '../concepts/interview_fundamentals.dart';
import '../concepts/messaging.dart';
import '../picture.dart';
import '../quest.dart';

const _cities = ['Oslo', 'Lima', 'Seoul'];

const answerBeforeTheQuestion = Quest(
  title: 'They took out the wrong wall',
  domain: Domain.realTime,
  level: 3,
  concept: consistencyModels,
  related: [vectorClocks, messageOrdering],
  scene: Scene(
    id: 'answer-before-the-question',
    story:
        'Architects in Oslo, Lima and Seoul comment on one drawing. In Seoul, "Yes, take it out" from Lima appears under a chat about the lift wall, so they delete the lift wall. Forty seconds later the question arrives from Oslo. It was about the stair wall.',
    facts: [
      'Each city saves a comment on its own server at once, then copies it to the other two.',
      'Copies travel separately. Some take a minute.',
      'Most weeks a link between cities drops for a while, and people keep commenting.',
    ],
    question: 'How do you stop an answer showing before its question?',
    choices: [
      Choice(
        'sort-by-time-written',
        'Show them as they arrive, sorted by the time they were written.',
        verdict: Verdict.breaks,
        result: 'The answer still stands alone for 40 seconds.',
        because:
            'Sorting puts the question in its place once it is there. When the answer came in, there was no question to sort.',
        picture: Messages(
          'The answer overtakes the question',
          actors: _cities,
          signals: [
            Signal(0, 1, 'Remove the stair wall?'),
            Signal(1, 2, 'Yes, take it out'),
            Signal.note(2, 'Shows the answer alone', tone: Tone.bad),
            Signal.note(2, 'Deletes the lift wall', tone: Tone.bad),
            Signal(0, 2, 'Remove the stair wall?'),
          ],
        ),
      ),
      Choice(
        'hold-ten-seconds',
        'Hold each one for ten seconds, then show them in order.',
        verdict: Verdict.breaks,
        result: 'The answer still comes first, ten seconds later.',
        because:
            'This question was 40 seconds behind. A wait long enough for the worst day would slow down every comment on every day.',
      ),
      Choice(
        'oslo-numbers-all',
        'Send all comments through Oslo, which numbers them. Show them with no gaps.',
        verdict: Verdict.costs,
        result: 'Right order. Cut off from Oslo, nobody can comment.',
        because:
            'A gap in the numbers shows that something is still on its way. But when the link to Oslo drops, Lima and Seoul have nobody to give them a number.',
      ),
      Choice(
        'name-what-was-seen',
        'Each comment names those its writer had seen. Hold it until those are showing.',
        verdict: Verdict.fits,
        result: 'Seoul sees the question, then the answer.',
        because:
            'The answer names the question. Seoul does not have that yet, so it holds the answer back. Comments that do not depend on it appear as usual.',
        picture: Messages(
          'Seoul waits for what the answer names',
          actors: _cities,
          signals: [
            Signal(0, 1, 'Q1: remove stair wall?'),
            Signal(1, 2, 'A1: yes. Had seen Q1'),
            Signal.note(2, 'No Q1 yet, holds A1', tone: Tone.good),
            Signal(0, 2, 'Q1: remove stair wall?'),
            Signal.note(2, 'Shows Q1, then A1', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Show a message only after the messages its writer had seen. Unrelated messages need not wait for each other.',
  limit:
      'If the question is stuck somewhere, the answer stays hidden too, however urgent it is. The screen should at least say that a reply is waiting.',
  alternative:
      'If one server takes every comment, let it number them. The order is settled there, and you need none of this.',
  why: [
    Explanation(
      'Do all three cities now show the same order?',
      'Not always. Two comments whose writers had not seen each other can appear either way round. If every screen must match, give each comment a number higher than any its writer had seen. Sort by that number, and break ties by city.',
    ),
    Explanation(
      'Must a comment list everything its writer had seen?',
      'Only the newest ones. Each of those names the ones before it, so the chain reaches back to the start. A city that is showing the newest already has the rest.',
    ),
    Explanation(
      'What if the question never arrives?',
      'Seoul knows exactly which comment is missing. It can ask Lima, which has it, because the answer was written there.',
    ),
  ],
  twist: Scene(
    id: 'note-the-client-read',
    story:
        'Ingrid in Oslo removes the client, Mr Osei, from the drawing. Then she writes: "He will hate this price." Mr Osei connects to the Seoul server, and he reads her note there.',
    facts: [
      'The member list and the comments are copied separately.',
      'Either can take a minute to reach Seoul.',
    ],
    question: 'What keeps her note from Mr Osei?',
    choices: [
      Choice(
        'check-list-on-open',
        'Seoul checks its member list each time someone opens a comment.',
        verdict: Verdict.breaks,
        result: 'He passes the check.',
        because:
            "Seoul's list is as late as the news of his removal. It still has his name, so the check says yes.",
        onlyIf: 'the note reaches Seoul before the removal does',
      ),
      Choice(
        'all-cities-first',
        'Ingrid cannot comment until all three cities have the new list.',
        verdict: Verdict.costs,
        result: 'He sees nothing. She waits up to a minute.',
        because:
            'By the time she can write, he is gone everywhere. If a link is down, she cannot write until it is back.',
      ),
      Choice(
        'name-the-list-version',
        "Seoul holds the note until its member list is as new as Ingrid's.",
        verdict: Verdict.fits,
        result: 'Seoul removes him, then shows the note.',
        because:
            "Her note says it was written with list 31. Seoul has list 30, so nobody there sees it yet. When 31 arrives, he is out. Google's Zanzibar uses a token on each document in much the same way.",
        picture: Messages(
          'The note overtakes the removal',
          actors: ['Oslo', 'Seoul', 'Mr Osei'],
          signals: [
            Signal(0, 1, 'Note, needs list 31'),
            Signal(2, 1, 'Anything new?'),
            Signal.note(1, 'Has list 30, holds it', tone: Tone.good),
            Signal(1, 2, 'Nothing new'),
            Signal(0, 1, 'List 31: he is out'),
            Signal.note(1, 'Shows it to the rest', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'round-six-then-round-five',
      story:
          'Fans follow a boxing bout on a page that fetches the results every five seconds. It shows round 6, then goes back to round 5, then shows round 6 again.',
      facts: [
        'Five copies of the database answer the fans. A busy one can be 20 seconds behind.',
        'There are 90,000 fans. A result half a minute late is fine.',
        'Every result or correction gets the next number.',
        'A busy copy is sometimes restarted in the middle of a bout.',
      ],
      question: 'How do you stop the bout going backwards?',
      choices: [
        Choice(
          'read-the-main-one',
          'Fetch the results from the main database every time.',
          verdict: Verdict.costs,
          result: 'It stops, at 18,000 reads a second.',
          because:
              'The main database always has the newest result. It now has to take every read by itself, and no fan asked for results that fresh.',
        ),
        Choice(
          'fetch-less-often',
          'Fetch every ten seconds, to give the copies time to catch up.',
          verdict: Verdict.breaks,
          result: 'Round 5 still comes back, less often.',
          because:
              'A page that has just shown round 6 can meet the copy that is 20 seconds late. Ten seconds are too few for it to catch up.',
          onlyIf: 'the next copy is more than ten seconds behind',
        ),
        Choice(
          'one-copy-per-fan',
          'Send each fan to the same copy every time.',
          verdict: Verdict.costs,
          result: 'Steady, until that copy goes down.',
          because:
              'One copy only moves forward. When it restarts, its fans move to another that may be behind it, and round 5 is back.',
          onlyIf: 'the copy a fan is on gets restarted',
        ),
        Choice(
          'keep-the-newest-seen',
          'The page keeps its newest result, and ignores lower numbers.',
          verdict: Verdict.fits,
          result: 'Round 6 stays until something newer comes.',
          because:
              'A lower number only means that this copy is behind. The page leaves the screen alone and asks again five seconds later.',
        ),
      ],
    ),
    Scene(
      id: 'answer-read-out-loud',
      story:
          "A company's offices in Cardiff and Osaka play one quiz over a video call. Each city has its own server. The host in Cardiff closes question 9 and reads out the answer. Three teams in Osaka then lock it in, and score.",
      facts: [
        'The "closed" message usually reaches Osaka in a second. Tonight it took eight.',
        'Both servers have to be up for a quiz to run at all.',
      ],
      question: 'How do you stop this next time?',
      choices: [
        Choice(
          'hold-until-seen-arrives',
          'Each answer names the messages its phone had seen, and waits for those.',
          verdict: Verdict.breaks,
          result: 'The three answers count.',
          because:
              'Those phones had seen nothing that was missing. The teams heard the answer on the video call, and the servers know nothing about the call.',
        ),
        Choice(
          'pause-five-seconds',
          'The host waits five seconds before reading the answer.',
          verdict: Verdict.breaks,
          result: 'Tonight Osaka has three seconds left to cheat.',
          because:
              'Five seconds is plenty on most nights. The message took eight, and the host could not know that.',
        ),
        Choice(
          'wait-for-osaka',
          'Tell the host "closed" only after Osaka\'s server confirms it.',
          verdict: Verdict.fits,
          result: 'Tonight the host waits at least eight seconds, then reads.',
          because:
              'By then neither server takes answers, so it does not matter what anyone hears. On a normal night the wait is a second or two.',
        ),
        Choice(
          'cancel-late-questions',
          'Cancel a question if "closed" took over two seconds to arrive.',
          verdict: Verdict.costs,
          result: 'Fair, and question 9 is wasted.',
          because:
              'Nobody gains from a late answer. Teams that knew it honestly lose their points as well.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Lloyd and others: a short primer on causal consistency',
      'https://www.usenix.org/system/files/login/articles/08_lloyd_41-43_online.pdf',
    ),
    Source(
      "Zanzibar: Google's authorization system",
      'https://www.usenix.org/system/files/atc19-pang.pdf',
    ),
  ],
);
