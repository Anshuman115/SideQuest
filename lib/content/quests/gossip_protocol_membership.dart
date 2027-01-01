import '../concepts/distributed_systems.dart';
import '../concepts/observability.dart';
import '../picture.dart';
import '../quest.dart';

const gossipProtocolMembership = Quest(
  title: 'Who noticed the dead server?',
  domain: Domain.networking,
  level: 3,
  concept: gossipProtocol,
  related: [healthChecks, splitBrain],
  scene: Scene(
    id: 'gossip-protocol-membership',
    story:
        'A photo sharing app spreads its cache over 500 servers, and any of them may ask any other for a photo. One dies. Many minutes later, others still send it requests, and users wait.',
    facts: [
      'Nothing may depend on one special server staying alive.',
      'Each server can spare at most 10 small messages a second for this.',
      'Every server should learn of a death within 30 seconds.',
    ],
    question: 'How should the servers find out?',
    choices: [
      Choice(
        'all-check-all',
        'Each second, every server checks all the other 499.',
        verdict: Verdict.breaks,
        result: 'Each server sends 499 messages a second.',
        because:
            'That is about 50 times the allowance. Across all 500 servers it is nearly 250,000 checks every second.',
        picture: Bars(
          'Messages one server sends each second',
          unit: 'messages',
          bars: [Bar.amount('Checking everyone', 499, tone: Tone.bad)],
          limit: Limit('Allowance', 10),
        ),
      ),
      Choice(
        'one-watcher',
        'One server checks all the others and tells them who died.',
        verdict: Verdict.breaks,
        result: 'One round of checks takes 50 seconds. Too slow.',
        because:
            'It may send 10 a second and has 499 to check. And if the watcher itself dies, nobody hears of any death.',
      ),
      Choice(
        'check-one-share-news',
        'Each second, every server checks one random server and swaps news with it.',
        verdict: Verdict.fits,
        result: 'Everyone hears, almost always within 30 seconds.',
        because:
            'Some server soon picks the dead one and gets no answer. The news then passes from server to server, using a few messages each.',
        picture: Bars(
          'If the number who know doubles each second',
          unit: 'servers',
          bars: [
            Bar.amount('After 1 second', 2),
            Bar.amount('After 3 seconds', 8),
            Bar.amount('After 5 seconds', 32),
            Bar.amount('After 7 seconds', 128),
            Bar.amount('After 9 seconds', 500, tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Let each server swap news with a few random others. Word spreads fast, and no server carries the whole load.',
  limit:
      'For some seconds, servers disagree about who is alive. In that time, a request can still go to the dead one.',
  alternative:
      'With a handful of servers, letting each check all the others is simpler. If you already run a store such as etcd, a list there is easier to reason about.',
  why: [
    Explanation(
      'What is this called?',
      'A gossip protocol, because news travels like gossip. In Apache Cassandra, every second each node swaps what it knows with another picked at random.',
    ),
    Explanation(
      'Why does news spread so fast?',
      'A server with the news passes it to the one it checks, and one without it can pick it up the same way. With swaps both ways, all 500 usually know in about 9 rounds.',
    ),
    Explanation(
      'How does a new server join?',
      'It contacts one of a few well-known servers, called seeds, and learns about the others from them. From then on it swaps news with anyone.',
    ),
    Explanation(
      'What does it cost each server?',
      'A few small messages a second, whether there are 50 servers or 5,000. Each message carries news about several servers, and the list of all of them sits in memory.',
    ),
  ],
  twist: Scene(
    id: 'one-bad-link',
    story:
        'A network fault stops server 7 from reaching server 40, though others still reach it. Server 7 declares 40 dead, the news spreads, and all 500 stop using a healthy server.',
    facts: ['A real death must still be known within 30 seconds.'],
    question: 'What should server 7 do when 40 stays silent?',
    choices: [
      Choice(
        'three-tries',
        'Try 40 three times in a row before calling it dead.',
        verdict: Verdict.breaks,
        result: 'All three fail, and 40 is still thrown out.',
        because:
            'Every try takes the same broken path. Repeating it tests the path, not server 40.',
      ),
      Choice(
        'ten-minutes',
        'Wait ten minutes of silence before telling anyone.',
        verdict: Verdict.breaks,
        result: 'Real deaths now take ten minutes to spread.',
        because:
            'The 30 second limit is gone. With the fault still there, 40 is thrown out in the end anyway.',
      ),
      Choice(
        'ask-others-first',
        'Ask others to try 40. Suspect it if all fail.',
        verdict: Verdict.fits,
        result: '40 stays in use.',
        because:
            'Server 12 reaches it by another path. If nobody could, 40 would still get a few seconds to deny the news before anyone dropped it.',
        picture: Messages(
          'A second path answers the question',
          actors: ['Server 7', 'Server 12', 'Server 40'],
          signals: [
            Signal.lost(0, 2, 'Are you there?'),
            Signal(0, 1, 'Please try 40'),
            Signal(1, 2, 'Are you there?'),
            Signal(2, 1, 'Yes', tone: Tone.good),
            Signal(1, 0, '40 answered me', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'two-billing-servers',
      story:
          "A gym chain's servers learn who is alive by passing news around. The lowest-numbered live one sends the monthly bills. One night, two servers each believed they were lowest, and members were billed twice.",
      facts: [
        "Any server's list can be a few seconds out of date.",
        'Last month a network fault cut the servers into two groups for an hour.',
      ],
      question: 'How should the billing server be chosen?',
      choices: [
        Choice(
          'news-faster',
          'Pass the news around ten times as often.',
          verdict: Verdict.breaks,
          result: 'Double billing gets rarer, not impossible.',
          because:
              'News still takes time to arrive, so two lists can disagree at the wrong moment.',
          onlyIf: 'the lists disagree when the billing starts',
        ),
        Choice(
          'wait-a-minute',
          'Have the chosen server wait a minute before sending.',
          verdict: Verdict.breaks,
          result: 'Two servers can still both send.',
          because:
              'If two groups of servers cannot hear each other, each keeps its own lowest number however long it waits.',
          onlyIf: 'a network fault splits the servers again',
        ),
        Choice(
          'majority-lock',
          "Have a majority record this month's run before billing.",
          verdict: Verdict.fits,
          result: 'Only one server gets the run.',
          because:
              'A second server is refused, even hours later, and a cut-off minority cannot record anything. To finish a half-done run, also record who was charged.',
        ),
      ],
    ),
    Scene(
      id: 'price-list-on-tills',
      story:
          "A festival has 80 drink tills on short-range radio. Each reaches only a few nearby tills, and which ones changes as staff move. A price is changed on the manager's till, and all must get it.",
      facts: [
        'There is no office server and no internet.',
        "Only the manager's till can change prices.",
        "Some tills never come within reach of the manager's till. News can still reach every till through other tills.",
      ],
      question: 'How should the new price travel?',
      choices: [
        Choice(
          'first-till-sends',
          'The changed till sends the list to the other 79 itself.',
          verdict: Verdict.breaks,
          result: 'Some tills never get it.',
          because:
              "Nobody else passes the list on, and some tills never come near the manager's.",
        ),
        Choice(
          'last-heard-wins',
          'Tills pass lists around and keep whichever they heard last.',
          verdict: Verdict.breaks,
          result: 'Old prices come back over new ones.',
          because:
              'A till with the old list passes it to one with the new list, which accepts it because it arrived later.',
          onlyIf: 'an old list arrives after the new one',
        ),
        Choice(
          'pass-on-by-version',
          'Tills pass lists around and keep the highest version number.',
          verdict: Verdict.fits,
          result: 'The new price works its way to every till.',
          because:
              'Every till that has it becomes a new source. The version number stops an older list from replacing a newer one.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Apache Cassandra: gossip',
      'https://cassandra.apache.org/doc/latest/cassandra/architecture/dynamo.html',
    ),
    Source(
      'SWIM paper: how servers learn who is alive',
      'https://www.cs.cornell.edu/projects/Quicksilver/public_pdfs/SWIM.pdf',
    ),
  ],
);
