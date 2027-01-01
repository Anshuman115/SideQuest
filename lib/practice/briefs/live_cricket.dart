import '../../content/quest.dart';
import '../brief.dart';

const liveCricket = Brief(
  id: 'live-cricket',
  title: 'Live cricket scores',
  look: Domain.realTime,
  story:
      'Four runs needed, two balls left. Dilani is on a train and follows the match on her phone. At the ground, one person with a tablet enters what happens after every ball. The whole carriage is waiting for the next one.',
  facts: [
    'At the end of a close match, 20 million phones are following it.',
    'One scorer enters each ball, about every 40 seconds. Umpires sometimes change the result of an earlier ball.',
    'A ball should be on every phone within 3 seconds of being entered. One update is about 1 KB.',
    'A phone must never replace a newer score with an older one.',
  ],
  tasks: {
    Part.needs: Task(
      'What must Dilani see while the match is on, and what will you leave out?',
      [
        Point(
          'The score and the latest ball appear without her doing anything.',
          'With two balls left, nobody wants to pull down to refresh and wonder if it worked.',
        ),
        Point(
          'Someone who opens the app in the middle gets the current score at once.',
          'Waiting for the next ball means an empty screen for about 40 seconds, and longer after a wicket.',
        ),
        Point(
          'Says how a changed decision is shown.',
          'A catch is overturned and six wickets become five. Without a word about why, it looks like a mistake.',
        ),
        Point(
          'Leaves something out on purpose, such as video, comments or old matches.',
          'Comments would let 20 million people write. In this design, only one person does.',
        ),
      ],
    ),
    Part.numbers: Task(
      'How much goes out when one ball is entered, and what does it cost to keep phones up to date?',
      [
        Point(
          'About 6.7 million sends a second after each ball, or 53 Gbit a second.',
          '20 million phones in 3 seconds, at 1 KB each, is 6.7 GB a second. In the rest of the 40 seconds there is little to send.',
        ),
        Point(
          'Sees that taking scores in is tiny and copying them out is the work.',
          'One update of 1 KB arrives every 40 seconds. It leaves 20 million times.',
        ),
        Point(
          'Estimates the cost of phones asking again and again, or of keeping them connected.',
          'Asking every 2 seconds is 10 million requests a second, and 19 of 20 find nothing new. If a server holds 100,000 connections, staying connected takes 200 servers.',
        ),
      ],
    ),
    Part.design: Task("Follow one ball from the scorer's tablet to Dilani's phone.", [
      Point(
        'A ball entered while the ground is offline still arrives, and counts once.',
        'There is one scorer for 20 million readers. The tablet keeps the ball and sends it again, and the repeat must not become a second four.',
      ),
      Point(
        'Copies each update out through many machines, in steps or from caches.',
        'If one machine can serve 100,000 phones, you need 200 of them. One source feeds those 200, and they feed the phones.',
      ),
      Point(
        'Only the scorer can add or change a ball.',
        'If anyone else can send one, a false wicket is on 20 million phones 3 seconds later.',
      ),
    ]),
    Part.hardPart: Task(
      'A wicket is overturned after everyone has seen it, and updates arrive in the wrong order. What does each phone show?',
      [
        Point(
          'Gives every change a number in one place, so a phone can tell newer from older.',
          'After a correction, a lower score can be the right one. "Keep the highest" would hold on to the mistake.',
        ),
        Point(
          'Changing one ball also changes every total that counted it.',
          'If a four becomes a six two balls later, the team, the batter and the runs still needed all move by two.',
        ),
        Point(
          'A phone that missed balls or changes still ends up right.',
          'If updates only say "plus 4", one lost in a tunnel leaves her 4 runs short. If she only asks for balls after 100, a change to ball 98 never arrives.',
        ),
      ],
    ),
    Part.failure: Task(
      'With one ball left, a third of the machines that feed phones go down. What do people see?',
      [
        Point(
          'The last score stays on screen, with a sign that it is no longer live.',
          'A frozen score looks the same as a pause between balls. Dilani should know that the match may have moved on.',
        ),
        Point(
          'Phones move to other machines on their own, spread over a few seconds.',
          'That is almost 7 million phones. If all of them come back in the same second, they can take down the machines that still work.',
        ),
        Point(
          'Has planned enough room on the machines that are left.',
          'If 200 servers are full at 100,000 phones each, there is nowhere to go. Losing a third is only safe if you start with at least 300.',
        ),
        Point(
          'Says how you would notice that phones are getting the score late.',
          "Time it from the scorer's tap to a real phone. Every server can report that it sent the ball while phones still show the last one.",
        ),
      ],
    ),
  },
);
