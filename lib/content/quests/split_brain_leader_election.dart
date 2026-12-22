import '../concepts/distributed_systems.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Building A', 'Referee', 'Building B'];

const splitBrainLeaderElection = Quest(
  title: 'Seat F7, sold twice',
  domain: Domain.data,
  level: 3,
  concept: splitBrain,
  related: [raftLeaderElection, fencingToken, consensusAlgorithms],
  scene: Scene(
    id: 'split-brain-leader-election',
    story:
        'A cinema books seats on a server in building A, with a standby in building B. One evening seat F7 is sold twice. Both servers had been selling for an hour, and neither had crashed.',
    facts: [
      'The standby takes over when it stops hearing from the first server.',
      'Customers can still reach both buildings if the cable between them is cut.',
      'Tickets sell all night, and nobody is on duty.',
    ],
    question: 'What rule stops two servers selling the same seats?',
    choices: [
      Choice(
        'third-server-vote',
        'Add a referee elsewhere. A server sells only while the referee backs it.',
        verdict: Verdict.fits,
        result: 'One building sells. The other stops.',
        because:
            'The referee backs one server at a time. That server has two votes of three, its own and the referee\'s. The other has one and must not sell.',
        picture: Messages(
          'The cable between the buildings is cut',
          actors: _actors,
          signals: [
            Signal.lost(0, 2, 'Still alive'),
            Signal(0, 1, 'May I keep selling?'),
            Signal(1, 0, 'Yes', tone: Tone.good),
            Signal(2, 1, 'May I take over?'),
            Signal(1, 2, 'No, A has my vote'),
            Signal.note(2, 'Does not sell', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'longer-silence',
        'The standby waits for five minutes of silence before taking over.',
        verdict: Verdict.breaks,
        result: 'Two sellers again, five minutes later.',
        because:
            'Waiting longer does not show whether the first server is dead or only out of reach.',
        onlyIf: 'the cable stays cut for more than five minutes',
        picture: Bars(
          'If the cable is cut for an hour',
          unit: 'minutes',
          bars: [
            Bar('Cable cut', 0, 60),
            Bar('Only A sells', 0, 5),
            Bar('A and B both sell', 5, 60, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'compare-later',
        'Let both sell, and compare bookings when the cable returns.',
        verdict: Verdict.breaks,
        result: 'Two people hold F7. You learn it later.',
        because:
            'Comparing finds the double sale after both tickets are paid for. Someone still loses the seat.',
        onlyIf: 'both sides sell the same seat meanwhile',
      ),
      Choice(
        'person-confirms',
        'The standby takes over only after a person checks the first is off.',
        verdict: Verdict.costs,
        result: 'Never two sellers. A night failure stops sales.',
        because:
            'A person can tell a dead server from a cut cable. But nobody is there at night, so sales wait until morning.',
      ),
    ],
  ),
  takeaway:
      'Silence does not prove the other server is dead. Let one act only while a majority backs it.',
  limit:
      'A server cut off from both others stops selling, even when healthy. A server that freezes and wakes late needs one more guard.',
  alternative:
      'If a double sale costs little, as with unnumbered lawn seats, letting both sides sell and sorting it out later keeps you open.',
  why: [
    Explanation(
      'Why can the standby not tell what happened?',
      'From building B, a dead server and a cut cable look exactly alike. No messages arrive. Waiting longer does not change that.',
    ),
    Explanation(
      'Why does a third voter help?',
      'With three voters, winning takes two. Two winners would need four votes, and there are only three. etcd works this way: the side without a majority cannot make changes.',
    ),
    Explanation(
      'When does the old server stop?',
      'Its vote is a short lease that it must keep renewing. It stops when the lease runs out, and the referee backs nobody else until then.',
    ),
  ],
  twist: Scene(
    id: 'frozen-server-wakes-up',
    story:
        'The first server freezes mid-sale for thirty seconds. The referee gives its vote to the standby, which starts selling. The old server wakes, thinks it still leads, and finishes its sale.',
    facts: [
      'A ticket is issued only after a second server accepts the booking.',
    ],
    question: 'How do you stop that late sale?',
    choices: [
      Choice(
        'numbered-votes',
        'Number every vote. Other servers refuse bookings carrying an old number.',
        verdict: Verdict.fits,
        result: 'The late booking is refused. No ticket.',
        because:
            'The standby and referee have seen vote 8. It does not matter what the old server believes, because it cannot finish a sale alone.',
        picture: Messages(
          'The old server still holds vote 7',
          actors: _actors,
          signals: [
            Signal.note(0, 'Freezes', tone: Tone.bad),
            Signal(1, 2, 'You have vote 8'),
            Signal.note(0, 'Wakes up'),
            Signal(0, 2, 'Book F7, vote 7'),
            Signal(2, 0, 'Refused, 8 is newer', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'check-before-booking',
        'Have the server check it holds the vote before each booking.',
        verdict: Verdict.breaks,
        result: 'A late booking can still slip through.',
        because:
            'A server can freeze after the check and before the send. It wakes and sends with a check that is out of date.',
        onlyIf: 'the freeze falls between the check and the send',
      ),
      Choice(
        'restart-old-server',
        'The standby must restart the old server before it starts selling.',
        verdict: Verdict.costs,
        result: 'No late sale. Sometimes nobody can sell.',
        because:
            'A restarted server forgets the half-done sale. But if the standby cannot reach it to restart it, the standby has to wait.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'greenhouse-double-dose',
      story:
          'Two controllers feed a greenhouse. Each takes over if it cannot hear the other. After a wiring fault both ran, and the seedlings got twice the fertiliser.',
      facts: [
        'Plants need feeding daily, even when a controller breaks.',
        'A double dose kills seedlings.',
        'A third small controller can be added.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'two-of-three-feed',
          'Add the third. A controller feeds only with two votes of three.',
          verdict: Verdict.fits,
          result: 'One controller feeds, even with one broken.',
          because:
              'The third backs only one controller at a time, so two can never both hold two votes.',
        ),
        Choice(
          'controller-one-wins',
          'When they lose contact, only controller one keeps feeding.',
          verdict: Verdict.breaks,
          result: 'Nothing gets fed.',
          because:
              'A broken controller one also looks like lost contact, and controller two has been told to stand still.',
          onlyIf: 'controller one is the one that breaks',
        ),
        Choice(
          'second-cable',
          'Run a second cable between the two controllers.',
          verdict: Verdict.breaks,
          result: 'Rarer, but the double dose can return.',
          because: 'Each still takes silence to mean the other is gone.',
          onlyIf: 'both cables fail or a controller stalls',
        ),
      ],
    ),
    Scene(
      id: 'school-records-two-rooms',
      story:
          "A school keeps records on four servers, two in each of two rooms. A change needs two to agree. The rooms lose contact, both keep saving, and pupils' records no longer match.",
      facts: [
        'Saving must carry on if the cable between the rooms fails, or if either room loses power.',
        'Staff can connect to either room or the office.',
        'The office has its own cable to each room, and there is a spare server.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'fifth-in-office',
          'Add the spare in the office, backing one room. Require three of five.',
          verdict: Verdict.fits,
          result: 'One side saves. Records stay matched.',
          because:
              'The office picks room A, making three. Room B asks, is refused, and stops.',
        ),
        Choice(
          'four-need-three',
          'Keep four servers, and require three of them to agree on changes.',
          verdict: Verdict.breaks,
          result: 'Nobody can save while the cable is down.',
          because:
              'Each room has only two. The records stay matched, but staff cannot work.',
        ),
        Choice(
          'room-a-breaks-ties',
          'Keep four servers, and let room A carry on when rooms lose contact.',
          verdict: Verdict.breaks,
          result: 'Nobody can save if room A goes dark.',
          because:
              'Room B cannot tell a dark room A from a cut cable, so it must stay stopped either way.',
          onlyIf: 'room A loses power',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'etcd FAQ: majorities and network partitions',
      'https://etcd.io/docs/v3.5/faq/',
    ),
  ],
);
