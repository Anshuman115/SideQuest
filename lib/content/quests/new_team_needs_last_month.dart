import '../concepts/architecture.dart';
import '../concepts/messaging.dart';
import '../concepts/storage.dart';
import '../picture.dart';
import '../quest.dart';

const newTeamNeedsLastMonth = Quest(
  title: 'Two million bag scans, none kept',
  domain: Domain.queues,
  level: 2,
  concept: kafka,
  related: [messageQueue, appendOnlyLog, eventDrivenArchitecture],
  scene: Scene(
    id: 'new-team-needs-last-month',
    story:
        'Every bag scan at an airport goes into a queue. The screens team takes scans off it to show passengers where their bags are. Now the lost bags team asks for last month\'s two million scans. The queue is empty.',
    facts: [
      'More teams will ask. Nobody knows which, or when.',
      'Nobody needs to look back more than 90 days.',
      'Every team also needs new scans within a second.',
    ],
    question: 'How should scans be sent, so the next team can look back?',
    choices: [
      Choice(
        'queue-per-team',
        'Give each team its own queue, and copy every scan into all of them.',
        verdict: Verdict.breaks,
        result: 'The next team\'s queue starts empty.',
        because:
            'Each team now gets every scan. But a queue fills only from the day it is made, so a team that joins in June gets nothing from May.',
        picture: Holders('The day a third team joins', [
          Holder('Screens queue', ['Scans from the last second']),
          Holder('Lost bags queue', ['Scans it has not handled yet']),
          Holder('New team\'s queue', [
            'Nothing from before today',
          ], tone: Tone.bad),
        ]),
      ),
      Choice(
        'longer-keep-time',
        'Set the queue to keep each scan for up to 90 days.',
        verdict: Verdict.breaks,
        result: 'The queue is still empty.',
        because:
            'That time is for scans nobody has handled. The screens program handles each scan within a second and then deletes it.',
      ),
      Choice(
        'queue-and-table',
        'Keep the queue, and also save every scan in a database table.',
        verdict: Verdict.costs,
        result: 'The next team gets its history, in two parts.',
        because:
            'It loads old scans from the table, then needs its own queue for new ones. Each team has to join the two without a gap or a repeat.',
      ),
      Choice(
        'log-with-places',
        'Write scans to a log kept for 90 days. Each team saves its own place.',
        verdict: Verdict.fits,
        result: 'The next team can read back 90 days.',
        because:
            'Reading a scan does not remove it. Start a new team at the oldest one. It catches up, then carries on with new scans from the same log.',
        picture: Holders('Three teams reading one log', [
          Holder('The log', [
            'Every scan from the last 90 days',
          ], tone: Tone.good),
          Holder('Screens', ['Place: the newest scan']),
          Holder('Lost bags', ['Place: 12 days back']),
          Holder('New team', ['Place: the oldest scan'], tone: Tone.good),
        ]),
      ),
    ],
  ),
  takeaway:
      'If someone may need past events, keep them after they are read, and let each reader hold its own place.',
  limit:
      'It is no archive. When someone asks about a bag from a year ago, its scans are deleted, even if no team ever read them.',
  alternative:
      'If each message is a job for one worker and nobody looks at it again, a queue is less to run and shares out uneven work better.',
  why: [
    Explanation(
      'Does this help the lost bags team today?',
      'No. Last month\'s scans went as the screens program handled them. The log starts on the day you switch, so it holds a full month 30 days later.',
    ),
    Explanation(
      'What is a place?',
      'A number. Each scan in a log has a position, counting up. Kafka splits a log into parts and saves one position per part for each group of readers. A group can also move back to an older position.',
    ),
    Explanation(
      'Where does a new reader begin?',
      'In Kafka, a new group starts at the newest event by default. A team that wants the old scans has to set auto.offset.reset to "earliest", or it will see only the scans that come in from then on.',
    ),
    Explanation(
      'How much disk does this take?',
      'Two million scans a month is 6 million in 90 days. At 500 bytes each that is 3 GB, times the number of copies you keep.',
    ),
  ],
  twist: Scene(
    id: 'reread-without-texts',
    story:
        'The screens team has fixed a bug that got last week\'s delay figures wrong. They must be worked out again from the log. The same program also texts passengers when a bag misses its flight. Rereading a week takes three hours.',
    facts: ['Flights land all night.'],
    question: 'How should the team reread the week?',
    choices: [
      Choice(
        'second-copy-as-it-is',
        'Run a second copy of the program with its own place and new tables.',
        verdict: Verdict.breaks,
        result: 'Passengers get texts about last week\'s bags.',
        because:
            'It is the same program. It sends a text whenever it reads that a bag missed its flight, and it is reading last week.',
      ),
      Choice(
        'second-reader-new-tables',
        'Run a second copy with texting off, its own place and new tables.',
        verdict: Verdict.fits,
        result: 'The figures are fixed. No phone buzzes.',
        because:
            'The live program keeps its own place and carries on. When the second copy has caught up, the team switches the figures over to the new tables.',
        picture: Holders('One hour into the reread', [
          Holder('Live program', [
            'Place: the newest scan',
            'Texts on',
          ], tone: Tone.good),
          Holder('Second copy', [
            'Place: about five days back',
            'Texts off',
            'Writes to new tables',
          ]),
        ]),
      ),
      Choice(
        'reread-at-night',
        'At 1 am, turn texting off, move the place back, and wait.',
        verdict: Verdict.costs,
        result: 'The figures are fixed. The screens lag three hours.',
        because:
            'There is no second copy to set up. But people landing at 2 am see old bag positions, and nobody is texted about a bag that misses its flight.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'tea-books-missing-days',
      story:
          'A tea exporter writes each shipment to a shared log. The accounts program was off for a ten-day holiday. It restarted at the oldest shipment left and showed no error. Later, three days turn out to be missing from the books.',
      facts: [
        'The log keeps shipments, and each program\'s saved place, for 7 days. The disk has room for 60.',
        'People connect test programs to the log and forget them.',
      ],
      question: 'What keeps a long stop from losing shipments?',
      choices: [
        Choice(
          'confirm-after-booking',
          'Have accounts confirm a shipment only after it is in the books.',
          verdict: Verdict.breaks,
          result: 'The same three days are missing.',
          because:
              'The log deletes by age. It never looks at what accounts has confirmed.',
        ),
        Choice(
          'delete-when-all-read',
          'Delete a shipment only once every connected program has read it.',
          verdict: Verdict.breaks,
          result: 'The disk fills up.',
          because:
              'A forgotten test program never moves on, so nothing after its place is ever deleted.',
        ),
        Choice(
          'keep-forty-days',
          'Keep shipments and saved places for 40 days, and alert at 3 days behind.',
          verdict: Verdict.fits,
          result: 'Ten days off, and nothing is lost.',
          because:
              'The program finds its place and reads on. In Kafka these are two settings. Raise only the first, and the program forgets where it was.',
        ),
        Choice(
          'leave-accounts-on',
          'Leave the accounts program running through every holiday, on a machine that stays on.',
          verdict: Verdict.breaks,
          result: 'The gap comes back.',
          because:
              'Nobody is there to restart it, and the log starts deleting what it missed after 7 days.',
          onlyIf: 'it crashes in the first days of a long holiday',
        ),
      ],
    ),
    Scene(
      id: 'scooters-on-the-new-map',
      story:
          'A new map must show where 5,000 scooters are right now. It reads the position log from the beginning, which takes six hours. It keeps the positions in memory, so each restart takes six hours again.',
      facts: [
        'The log holds 90 days, about 1.5 billion positions.',
        'A moving scooter reports every 10 seconds. A parked one is silent, sometimes for weeks.',
        'Two more programs will need the same positions.',
      ],
      question: 'How should the map get its first picture?',
      choices: [
        Choice(
          'start-at-newest',
          'Start at the newest position, and add scooters as they report.',
          verdict: Verdict.breaks,
          result: 'Parked scooters are missing, some for weeks.',
          because:
              'The map only learns about a scooter when it reports, and a parked one does not report until someone rides it.',
        ),
        Choice(
          'save-map-hourly',
          'Save the map and its place every hour, and restart from there.',
          verdict: Verdict.costs,
          result: 'Restarts are quick. The first start takes six hours.',
          because:
              'After a restart it reads an hour of positions at most. But the two other programs each have to read all 90 days once as well.',
        ),
        Choice(
          'latest-per-scooter',
          "Feed the log into a second one that drops each scooter's older positions. Start there.",
          verdict: Verdict.fits,
          result: 'The map fills in minutes instead of six hours.',
          because:
              'The copy takes six hours, once, and then follows the old log. All three programs start from it. Kafka calls this log compaction, and it always keeps at least each scooter\'s newest position.',
        ),
      ],
    ),
  ],
  sources: [
    Source('Apache Kafka: introduction', 'https://kafka.apache.org/intro/'),
    Source(
      'Apache Kafka: consumer position and log compaction',
      'https://kafka.apache.org/44/design/design/',
    ),
    Source(
      'Apache Kafka: auto.offset.reset',
      'https://kafka.apache.org/44/configuration/consumer-configs/',
    ),
    Source(
      'Apache Kafka: offsets.retention.minutes',
      'https://kafka.apache.org/44/configuration/broker-configs/',
    ),
  ],
);
