import '../concepts/distributed_systems.dart';
import '../concepts/messaging.dart';
import '../picture.dart';
import '../quest.dart';

const ridesThatArriveLate = Quest(
  title: 'The 45 missing rides',
  domain: Domain.queues,
  level: 3,
  concept: eventTime,
  related: [clockSkew, batchWindowAggregation, kafka],
  scene: Scene(
    id: 'rides-that-arrive-late',
    story:
        'A city pays a scooter company for each ride that starts between 8 and 9. On Tuesday there were 1,000. The company\'s program, which counts rides hour by hour as they come in, reported 955.',
    facts: [
      'A scooter without signal sends its ride later, with the time it started.',
      'By 9:15, 960 of the 1,000 had come in. The last one came on Thursday.',
      'The city plans its buses at 9:15, and pays on Friday from the newest number it has.',
    ],
    question: 'How should the program count the 8 to 9 rides?',
    choices: [
      Choice(
        'correct-by-arrival',
        'Go by the time of arrival, report at 9:15, and send corrections until Friday.',
        verdict: Verdict.breaks,
        result: 'The number stays at 955.',
        because:
            'A ride from 8:40 that comes in at 10:05 is added to the 10 o\'clock hour. The 8 to 9 number never gets it, so there is nothing to correct.',
      ),
      Choice(
        'drop-after-quarter-past',
        'Go by the start time, report at 9:15, and leave out later ones.',
        verdict: Verdict.breaks,
        result: '960 reported. 40 rides are never paid.',
        because:
            'Every ride is in the right hour, but the count closes for good at 9:15. The city pays on Friday from that number.',
        picture: Bars(
          'What the city has on Friday',
          unit: 'rides',
          bars: [
            Bar.amount('Rides that started', 1000),
            Bar.amount('Reported at 9:15', 960, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'wait-until-friday',
        'Go by the start time, and report once, early on Friday.',
        verdict: Verdict.breaks,
        result: 'The payment is right. The buses had no number.',
        because:
            'By Friday all 1,000 rides are in. But at 9:15 on Tuesday the city had to plan its buses blind.',
      ),
      Choice(
        'report-then-correct',
        'Go by the start time, report at 9:15, and send corrections until Friday.',
        verdict: Verdict.fits,
        result: '960 at 9:15, and 1,000 by Thursday.',
        because:
            'The buses are planned on 96% of the rides, and the payment covers all of them. The program has to keep each hour open until Friday.',
        picture: Bars(
          'The number the city has',
          unit: 'rides',
          bars: [
            Bar.amount('Tuesday at 9:15', 960),
            Bar.amount('Thursday evening', 1000, tone: Tone.good),
          ],
          limit: Limit('Rides that started', 1000),
        ),
      ),
    ],
  ),
  takeaway:
      'Count each event in the hour it happened. Report when most are in, and correct the number while it still matters.',
  limit:
      'It trusts the scooter\'s clock. A clock that runs an hour slow puts a ride in the wrong hour, even if it comes in at once.',
  alternative:
      'If the question is how busy your own servers are, count by arrival. A late ride is work for the hour in which it comes in.',
  why: [
    Explanation(
      'Where does 955 come from?',
      '60 of the 1,000 rides came in after 9:00 and were counted in the next hour. 15 rides that started before 8:00 came in after it, and were counted here. 1,000 minus 60 plus 15 is 955.',
    ),
    Explanation(
      'Why report at 9:15 and not at 9:00?',
      'At 9:00 the program has 940, and at 9:15 it has 960. Tools such as Flink and Beam use a watermark for this, an estimate that an hour is probably complete. By default both drop events that come after it, so tell them to allow late ones.',
    ),
    Explanation(
      'What must the city do with a correction?',
      'Replace the old number. If it adds 960 and 1,000, it pays for 1,960 rides. Send the hour with each number, so the city can see which one to replace.',
    ),
    Explanation(
      'What does an open hour cost?',
      'The program keeps its total, and the ride IDs too if a scooter can send a ride twice. Keeping each hour open for three days means about 72 open at once.',
    ),
  ],
  twist: Scene(
    id: 'silent-scooter-holds-the-hour',
    story:
        'The city would like its number before 9:15. So you change the rule: the hour ends once all 800 scooters have sent something stamped after 9:00. On Wednesday, the first day, no number comes out at all. Scooter 212 is in the canal.',
    facts: [
      'Every scooter sends a signal each minute, even when parked.',
      'On any day, a few are broken or have no signal.',
      'Late rides still correct the number.',
    ],
    question: 'When should the hour end?',
    choices: [
      Choice(
        'first-scooter-past-nine',
        'When the first scooter has sent something stamped after 9:00.',
        verdict: Verdict.breaks,
        result: 'The first number is out too soon.',
        because:
            'One scooter with good signal says nothing about the other 799. Rides that are seconds behind it are left for corrections.',
        onlyIf: 'other scooters are still sending 8 o\'clock rides',
      ),
      Choice(
        'all-or-quarter-past',
        'When all 800 have reported, or at 9:15 if some have not.',
        verdict: Verdict.costs,
        result: 'A number every day, at 9:15.',
        because:
            'Someone is silent every day, so the first half of the rule is never met. The city waits as long as it did before.',
      ),
      Choice(
        'skip-silent-scooters',
        'When all have reported, not counting those silent for five minutes.',
        verdict: Verdict.fits,
        result: 'The number is out by about 9:05.',
        because:
            'Scooter 212 no longer holds up the rest. If it comes back with rides from before 9:00, they are late rides and correct the number.',
        picture: Holders('Wednesday at 9:02', [
          Holder('Scooters in touch', [
            'Last stamp after 9:00',
          ], tone: Tone.good),
          Holder('Scooter 212', [
            'Last stamp 7:40',
            'Silent for over an hour, so left out',
          ]),
          Holder('8 to 9', ['Finished, number sent'], tone: Tone.good),
        ]),
      ),
      Choice(
        'find-the-silent-one',
        'When all 800 have reported, with an alarm so staff can fetch silent ones.',
        verdict: Verdict.breaks,
        result: 'No number until 212 is out of the canal.',
        because:
            'The alarm gets it found sooner. Until then, one broken scooter still decides when the city gets its number.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'basement-cinema-votes',
      story:
          'A film festival\'s audience has until 19:30 to vote in an app, and then the votes are counted. One cinema is in a basement without signal. Its phones send their votes when people come upstairs. The basement film comes last every night.',
      facts: [
        'Everyone is upstairs by 20:00. The prize is given at 21:00.',
        'At 19:30 every screen shows the jury\'s favourite. The app stays open for votes.',
        'The winner is told as soon as a name is chosen.',
        'The app stamps each vote with a clock that the phone\'s owner cannot change.',
      ],
      question: 'How should the votes be counted?',
      choices: [
        Choice(
          'name-then-correct',
          'By the time of voting. Name a winner at 19:30, and correct it by 20:15.',
          verdict: Verdict.breaks,
          result: 'Two directors are told they won.',
          because:
              'A number in a report can be replaced. A director who has heard "you won" cannot be corrected so easily.',
          onlyIf: 'the basement votes change the winner',
        ),
        Choice(
          'cast-in-time-wait',
          'By the time of voting. Wait until 20:15, then name one winner.',
          verdict: Verdict.fits,
          result: 'The basement counts. One director gets the call.',
          because:
              'Votes cast by 19:30 are all in by 20:15, and later ones are left out by their stamp. The prize is not until 21:00.',
        ),
        Choice(
          'any-vote-by-quarter-past',
          'By the time of arrival. Count each vote that is in by 20:15.',
          verdict: Verdict.breaks,
          result: 'People vote after seeing the jury\'s favourite.',
          because:
              'The basement votes are in, but so are votes from people who had already seen the screens.',
          onlyIf: 'someone votes between 19:30 and 20:15',
        ),
        Choice(
          'signal-in-basement',
          'By the time of arrival, at 19:30, with Wi-Fi put into the basement.',
          verdict: Verdict.costs,
          result: 'Most votes are in by 19:30.',
          because:
              'The festival pays to wire the basement. A phone in flight mode still sends its vote too late.',
        ),
      ],
    ),
    Scene(
      id: 'august-power-in-september',
      story:
          'An electricity seller bills each home on the 1st. One home\'s meter lost its connection on 30 August. Its last 14 units for that month arrive on 12 September, after the August bill was paid.',
      facts: [
        'A unit cost 20 cents in August and costs 30 cents in September.',
        'Each reading carries the hour in which it was measured.',
        'The August accounts are closed.',
      ],
      question: 'What should happen to the 14 units?',
      choices: [
        Choice(
          'count-in-september',
          'Add them to September\'s use, since that is when they arrived.',
          verdict: Verdict.breaks,
          result: '€4.20 for power that cost €2.80.',
          because:
              '14 units at 30 cents is €4.20. At the August price they are €2.80.',
        ),
        Choice(
          'reopen-august',
          'Work out the August bill again, and send a new one.',
          verdict: Verdict.costs,
          result: 'The right sum, and two bills for August.',
          because:
              'The customer has paid the first and must work out what to do with the second. The accounts have to be opened again for €2.80.',
        ),
        Choice(
          'august-line-in-september',
          'Add a line for August, at August\'s price, to the September bill.',
          verdict: Verdict.fits,
          result: '€2.80 more, marked as August.',
          because:
              'The units keep the month in which they were used. The bill that was paid stays as it is.',
        ),
        Choice(
          'leave-them-out',
          'Leave them out, because a paid bill is final.',
          verdict: Verdict.breaks,
          result: 'The seller gives away €2.80.',
          because:
              'It is little for one home. The same rule gives away the power of every home whose meter drops out near the end of a month.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Apache Beam: watermarks and late data',
      'https://beam.apache.org/documentation/programming-guide/',
    ),
    Source(
      'Apache Flink: event time and watermarks',
      'https://nightlies.apache.org/flink/flink-docs-stable/docs/concepts/time/',
    ),
    Source(
      'Apache Flink: allowed lateness',
      'https://nightlies.apache.org/flink/flink-docs-stable/docs/dev/datastream/operators/windows/',
    ),
    Source(
      'Apache Flink: idle sources',
      'https://nightlies.apache.org/flink/flink-docs-stable/docs/dev/datastream/event-time/generating_watermarks/',
    ),
  ],
);
