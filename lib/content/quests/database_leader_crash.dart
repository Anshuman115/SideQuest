import '../concepts/databases.dart';
import '../concepts/distributed_systems.dart';
import '../picture.dart';
import '../quest.dart';

const databaseLeaderCrash = Quest(
  title: 'Who takes over at 3 a.m.?',
  domain: Domain.data,
  level: 3,
  concept: raftLeaderElection,
  related: [consensusAlgorithms, quorumReadsWrites, databaseReplication],
  scene: Scene(
    id: 'database-leader-crash',
    story:
        'A food app keeps orders on three database servers. At 3 a.m. the main one dies. The other two are alive, but one has a poor connection and is missing the last orders.',
    facts: [
      'An order is confirmed once two of the three servers have it.',
      'Any server can be the one that falls behind.',
      'Orders arrive all night, and nobody is watching.',
    ],
    question: 'How should the new main server be chosen?',
    choices: [
      Choice(
        'majority-raft-vote',
        'By two votes. No server votes for one that is missing orders it has.',
        verdict: Verdict.fits,
        result: 'The up-to-date server takes over.',
        because:
            'The server behind cannot get the other vote. The one that is ahead can, so every confirmed order is still there.',
        picture: Messages(
          'B has orders up to 42, C up to 40',
          actors: ['Server B', 'Server C'],
          signals: [
            Signal(1, 0, 'Vote for me. I have up to 40'),
            Signal(0, 1, 'No. I have up to 42'),
            Signal(0, 1, 'Vote for me. I have up to 42'),
            Signal(1, 0, 'Yes', tone: Tone.good),
            Signal.note(0, 'Two votes. Takes over', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'first-to-notice',
        'The first server to notice the silence takes over.',
        verdict: Verdict.breaks,
        result: 'Confirmed orders disappear.',
        because:
            'It takes over with its shorter history, and the other server is made to match it.',
        onlyIf: 'the server that is behind notices first',
        picture: Holders('If the server behind notices first', [
          Holder('Server C, now main', ['Orders up to 40'], tone: Tone.bad),
          Holder('Server B', ['Drops 41 and 42 to match'], tone: Tone.bad),
        ]),
      ),
      Choice(
        'fixed-order',
        'The next server on a fixed list always takes over.',
        verdict: Verdict.breaks,
        result: 'Confirmed orders disappear.',
        because:
            'The list was written before anyone knew which server would fall behind. It says nothing about what each one holds.',
        onlyIf: 'the next server on the list is the one behind',
      ),
      Choice(
        'person-picks',
        'Wake an engineer to compare the two servers and pick one.',
        verdict: Verdict.costs,
        result: 'The right server. No orders until someone wakes.',
        because:
            'A careful person can see which one is ahead. Until they do, every hungry customer gets an error.',
      ),
    ],
  ),
  takeaway:
      'A new leader needs a majority of votes, and voters refuse anyone missing history they hold.',
  limit:
      'With two of the three servers down, nobody can get two votes and no orders are taken. That is the price of never guessing.',
  alternative:
      'For a cache that can be rebuilt, let any survivor take over. It stays open with one server left, and lost entries do not matter.',
  why: [
    Explanation(
      'Why does voting protect every confirmed order?',
      'A confirmed order is on at least two servers. A winner needs two of three votes. Those two groups always share a server, and it will not vote for anyone missing the order.',
    ),
    Explanation(
      'How does a voter judge who is missing more?',
      'Raft compares the last entry in each log. A later term, meaning a later round of leadership, wins. Within the same term, the longer log wins.',
    ),
    Explanation(
      'What if both ask for votes at once?',
      'Raft makes each server wait a random short time before asking, so usually one asks first. If nobody wins, they try again in a new round.',
    ),
  ],
  twist: Scene(
    id: 'survive-two-dead-servers',
    story:
        'The owner wants orders to keep flowing even when any two servers are down. Confirming an order and choosing a leader must still take a majority of all servers.',
    facts: ['No confirmed order may be lost.'],
    question: 'How many servers do you need?',
    choices: [
      Choice(
        'five-servers',
        'Five. The three left are still a majority.',
        verdict: Verdict.fits,
        result: 'Two die and orders keep flowing.',
        because:
            'A majority of five is three. Any three share a server with the three that confirmed an order, so the history is safe.',
        picture: Bars(
          'Servers each group can lose and keep working',
          unit: 'lost',
          bars: [
            Bar.amount('Group of 3', 1),
            Bar.amount('Group of 4', 1),
            Bar.amount('Group of 5', 2, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'four-servers',
        'Four. One extra covers the second failure.',
        verdict: Verdict.breaks,
        result: 'Two die and all orders stop.',
        because:
            'A majority of four is three. With two down only two remain. Four survives one failure, the same as three.',
      ),
      Choice(
        'three-and-lone-winner',
        'Six. Even with two dead, four are left.',
        verdict: Verdict.costs,
        result: 'Two die and orders keep flowing.',
        because:
            'A majority of six is four. You pay for one more server than five, every order waits for one more reply, and you still survive only two failures.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'voted-twice-after-restart',
      story:
          'Three servers at a car park choose which one runs the barriers. One voter restarts during a choice and votes again. Two servers both win, and drivers get the same space.',
      facts: [
        'Each server should vote only once in each round.',
        'After a restart, a server remembers only what was on disk.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'save-vote-first',
          'Write the vote to disk before sending it.',
          verdict: Verdict.fits,
          result: 'One winner, even after a restart.',
          because:
              'The restarted voter reads that it has already voted in this round and refuses the second request.',
        ),
        Choice(
          'wait-longer-to-ask',
          'Make servers wait longer before asking for votes.',
          verdict: Verdict.breaks,
          result: 'Two winners can still happen.',
          because:
              'The voter still forgets. A restart between two requests in one round lets it vote twice.',
          onlyIf: 'a voter restarts between two requests',
        ),
        Choice(
          'restarted-never-votes',
          'Bar any server that has restarted from voting again.',
          verdict: Verdict.costs,
          result: 'No double votes. Voters run out.',
          because:
              'After two of the three have restarted, only one voter is left and nobody can reach two votes.',
        ),
      ],
    ),
    Scene(
      id: 'nobody-wins-the-match',
      story:
          'A game has five match servers. The lead one dies, and the other four notice together. Each votes for itself and asks the rest. Nobody wins, again and again.',
      facts: [
        'A server votes once in each round.',
        'Winning takes three votes of five.',
        'Any server may have missed the last moves. Nobody votes for one that has less than they do.',
      ],
      question: 'What breaks the deadlock?',
      choices: [
        Choice(
          'random-wait',
          'Each server waits a random short time before asking.',
          verdict: Verdict.fits,
          result: 'Usually one asks well before the rest, and someone wins.',
          because:
              'The others still have their vote to give. A server that is behind is refused, and another gets its turn. After a tie, new times are drawn.',
        ),
        Choice(
          'two-votes-win',
          'Let two votes be enough to win.',
          verdict: Verdict.breaks,
          result: 'Still nobody wins.',
          because:
              'Each server has only its own vote. And on a night when the timing differs, the votes can split two and two, and both pairs get a leader.',
        ),
        Choice(
          'vote-for-all',
          'Only match server two asks for votes. The others just answer.',
          verdict: Verdict.breaks,
          result: 'Nobody can win.',
          because:
              'The others refuse a server that has less than they do, and no one else is allowed to ask.',
          onlyIf: 'server two is behind or down',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'The Raft paper, sections 5.2 and 5.4',
      'https://raft.github.io/raft.pdf',
    ),
  ],
);
