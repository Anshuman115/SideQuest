import '../concepts/architecture.dart';
import '../concepts/data_handling.dart';
import '../concepts/distributed_systems.dart';
import '../picture.dart';
import '../quest.dart';

const alarmAnHourEarly = Quest(
  title: 'Monday, 06:00, every phone rings',
  domain: Domain.data,
  level: 1,
  concept: storingFutureTimes,
  related: [cronSchedulingService, clockSkew],
  scene: Scene(
    id: 'alarm-an-hour-early',
    story:
        'A crane hire firm in Madrid has an app that wakes its drivers at 07:00 every working day. It was right all summer. On Monday 26 October every phone rang at 06:00.',
    facts: [
      'The app saved the alarm in July, as 05:00 UTC every working day.',
      'Madrid is two hours ahead of UTC in summer, and one hour ahead in winter.',
      'Drivers want 07:00 on the clock in their kitchen, all year.',
    ],
    question: 'What should the app save?',
    choices: [
      Choice(
        'time-with-offset',
        '07:00, and that Madrid is two hours ahead of UTC.',
        verdict: Verdict.breaks,
        result: '06:00 again.',
        because:
            'Two hours ahead was true in July. In winter, 07:00 minus two hours is still 05:00 UTC, and that is 06:00 in Madrid.',
        picture: Bars(
          'The same saved alarm, on Madrid\'s clock',
          unit: 'o\'clock',
          bars: [
            Bar.amount('Friday 23 October', 7),
            Bar.amount('Monday 26 October', 6, tone: Tone.bad),
          ],
          limit: Limit('Drivers want', 7),
        ),
      ),
      Choice(
        'server-clock',
        '07:00, read by the clock of the app\'s server.',
        verdict: Verdict.breaks,
        result: 'Drivers wake at 08:00 in winter.',
        because:
            'A bare 07:00 does not say whose. On a UTC server it means 07:00 UTC, which is 08:00 in Madrid in winter and 09:00 in summer.',
        onlyIf: 'the server\'s clock is set to UTC',
      ),
      Choice(
        'time-and-place',
        '07:00, and the place: Europe/Madrid.',
        verdict: Verdict.fits,
        result: '07:00 in July, and 07:00 in October.',
        because:
            'Each day the app asks what 07:00 in Madrid is in UTC. The rules for that name include the dates when the clocks change.',
        picture: Messages(
          'The app works out each alarm afresh',
          actors: ['App', 'Zone rules'],
          signals: [
            Signal(0, 1, 'Fri 23 Oct, 07:00 in Madrid?'),
            Signal(1, 0, '05:00 UTC'),
            Signal(0, 1, 'Mon 26 Oct, 07:00 in Madrid?'),
            Signal(1, 0, '06:00 UTC', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'shift-twice-a-year',
        '05:00 UTC, with a job that moves every alarm on clock change day.',
        verdict: Verdict.costs,
        result: 'It works, as long as the job runs both nights.',
        because:
            'The job has to run on the right two nights, and only once each. A driver in New York needs other dates, because clocks there change on other Sundays.',
      ),
    ],
  ),
  takeaway:
      'When people mean a time on the wall clock, save that time and the place. Work out UTC when you need it.',
  limit:
      'Where clocks change, one hour a year is skipped and another comes twice. An alarm set inside either hour needs a rule of its own.',
  alternative:
      'For something that has already happened, such as a payment, save UTC. No later clock change can move it.',
  why: [
    Explanation(
      'Is "store everything in UTC" bad advice?',
      'It is good advice for the past. An alarm is a promise about a clock on a wall, and in Madrid that clock moves twice a year.',
    ),
    Explanation(
      'Where do names like Europe/Madrid come from?',
      'From the IANA time zone database. It records each region\'s offsets and clock changes, past and planned. Phones, programming languages and databases carry a copy.',
    ),
    Explanation(
      'Does the database keep the zone for me?',
      'Often it does not. PostgreSQL\'s "timestamp with time zone" turns what you give it into UTC and forgets the zone. Save the zone name in a column of its own.',
    ),
    Explanation(
      'What about 02:30 on the night the clocks change?',
      'In spring that time may not exist, and in autumn it happens twice. The calendar standard, RFC 5545, takes the first of the two. For the missing one, it uses the offset from before the change.',
    ),
  ],
  twist: Scene(
    id: 'calgary-stops-changing-clocks',
    story:
        'The firm opens in Calgary. In January 2026 a builder books a crane for 08:00 on 7 December, when the street will be closed. In June the province stops changing its clocks for good.',
    facts: [
      'In January, 08:00 on that date was due to be 15:00 UTC.',
      'Under the new law, 08:00 on that date is 14:00 UTC.',
      'The street closes at 08:00 by Calgary\'s clocks, under either law.',
    ],
    question: 'What should have been saved in January?',
    choices: [
      Choice(
        'utc-and-zone',
        '15:00 UTC, worked out for that date, and the zone name.',
        verdict: Verdict.breaks,
        result: 'The crane is booked for 09:00.',
        because:
            'The sum was right in January. With the new rules, 15:00 UTC shows as 09:00 in Calgary. The street has been shut for an hour with no crane.',
        picture: Messages(
          'The booking is turned into UTC too early',
          actors: ['Builder', 'App', 'Driver'],
          signals: [
            Signal(0, 1, '08:00 on 7 December'),
            Signal.note(1, 'Saves 15:00 UTC'),
            Signal.note(1, 'June: rules change'),
            Signal(1, 2, 'Be there at 09:00', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'watch-the-news',
        '15:00 UTC, and staff correct bookings when a law changes.',
        verdict: Verdict.costs,
        result: 'Right, if somebody hears about it.',
        because:
            'Someone has to follow every region\'s clock laws. Then they must find each booking worked out with the old rules, including those made before your servers were updated.',
      ),
      Choice(
        'wall-time-and-rules',
        '08:00 and the zone name. Redo the UTC time when zone rules update.',
        verdict: Verdict.fits,
        result: 'The crane is there at 08:00.',
        because:
            'The builder\'s own words were kept. After the update, the app works out 14:00 UTC from them.',
        picture: Messages(
          'The builder\'s own time is kept',
          actors: ['Builder', 'App', 'Driver'],
          signals: [
            Signal(0, 1, '08:00 on 7 December'),
            Signal.note(1, 'Saves 08:00, Calgary'),
            Signal.note(1, 'June: rules change'),
            Signal.note(1, 'Now 14:00 UTC', tone: Tone.good),
            Signal(1, 2, 'Be there at 08:00', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'locker-ends-an-hour-short',
      story:
          'A laundry in Lisbon rents lockers for three hours. One night in March a customer paid at 00:30. After two hours the locker charged her for being late.',
      facts: [
        'The app saved the end as 03:30, Europe/Lisbon.',
        'That night at 01:00, Lisbon\'s clocks jumped to 02:00.',
        'The price is for three hours, whatever the clock on the wall does.',
      ],
      question: 'What should the app save as the end?',
      choices: [
        Choice(
          'end-in-utc',
          'The UTC moment three hours after she paid.',
          verdict: Verdict.fits,
          result: 'She gets her three hours.',
          because:
              'Clock changes do not touch UTC. The app shows the end as 04:30 in Lisbon, which is three hours after 00:30 that night.',
        ),
        Choice(
          'newer-zone-rules',
          '03:30, Europe/Lisbon, after updating the time zone rules.',
          verdict: Verdict.breaks,
          result: 'Late after two hours again.',
          because:
              'The rules already knew about that night. The hour from 01:00 to 02:00 was skipped, so 03:30 came two hours after 00:30.',
        ),
        Choice(
          'timer-in-locker',
          'Nothing. Start a three hour timer inside the locker.',
          verdict: Verdict.costs,
          result: 'Three hours exactly, until the power fails.',
          because:
              'A timer ignores clock changes. But the end is known only to the locker. After a power cut, nobody can say who has paid until when.',
        ),
      ],
    ),
    Scene(
      id: 'diary-bell-in-nepal',
      story:
          'An expedition diary app rings a bell at 21:00 so nobody forgets to write. It works at home in Oslo. In April, on a trek in Nepal, the bell rings at 00:45 and wakes the whole tent.',
      facts: [
        'The alarm is saved as 21:00, Europe/Oslo.',
        'Members want the bell at 21:00 wherever they are sleeping.',
      ],
      question: 'What should be saved for the bell?',
      choices: [
        Choice(
          'nepal-zone',
          '21:00, Asia/Kathmandu, changed again at the end of the trek.',
          verdict: Verdict.costs,
          result: 'Right in Nepal, wrong on the way home.',
          because:
              'It needs an edit at every change of time zone. Someone who flies home early hears the bell at 17:15.',
        ),
        Choice(
          'bell-in-utc',
          '15:15 UTC, which is 21:00 in Nepal.',
          verdict: Verdict.breaks,
          result: 'At home the bell rings at 17:15.',
          because:
              'It is one fixed moment for the whole world, and 21:00 comes at a different moment in each place.',
        ),
        Choice(
          'floating-nine',
          '21:00 with no place, read by each phone\'s own clock.',
          verdict: Verdict.fits,
          result: '21:00 in the tent, and 21:00 at home.',
          because:
              'The place is meant to change, so it is left out. Calendar software calls this a floating time.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'IANA: theory of the time zone database',
      'https://data.iana.org/time-zones/theory.html',
    ),
    Source(
      'IANA: time zone database news, release 2026c',
      'https://data.iana.org/time-zones/tzdb/NEWS',
    ),
    Source(
      'PostgreSQL: date and time types',
      'https://www.postgresql.org/docs/current/datatype-datetime.html',
    ),
    Source(
      'RFC 5545: calendar dates and times',
      'https://www.rfc-editor.org/rfc/rfc5545#section-3.3.5',
    ),
  ],
);
