import '../concepts/observability.dart';
import '../picture.dart';
import '../quest.dart';

const twoHundredAlertsANight = Quest(
  title: 'The phone in the drawer',
  domain: Domain.reliability,
  level: 2,
  concept: alertOnSymptoms,
  related: [slisAndSlos, healthChecks],
  scene: Scene(
    id: 'two-hundred-alerts-a-night',
    story:
        'Every 15 minutes a wind farm sends the power grid a forecast of its output. One night the forecasts stopped at 1:00. Tomasz, on call, found out at 7:30. His phone rang 200 times that night. By 1:00 it was in a drawer.',
    facts: [
      'The phone rings for high CPU, disks over 70% full, slow queries and restarted programs.',
      'Most of these pass without anyone doing anything.',
      'The forecasts stopped because a password had expired. Every server kept running.',
      'Each hour without a forecast costs €2,000.',
    ],
    question: 'What should make his phone ring at night?',
    choices: [
      Choice(
        'two-serious-causes',
        'Only two things: a server that stops answering, or a disk over 90%.',
        verdict: Verdict.breaks,
        result: 'A quiet night, and no call about the forecast.',
        because:
            'He is woken far less often. But an expired password stops no server and fills no disk, so neither rule sees it.',
      ),
      Choice(
        'one-call-per-ten-minutes',
        'Everything it rings for now, gathered into one call every ten minutes at most.',
        verdict: Verdict.breaks,
        result: 'Up to six calls an hour, none about the forecast.',
        because:
            'He is woken less often for the same list. The forecast was never on it.',
        picture: Bars(
          'Calls in an eight hour night',
          unit: 'calls',
          bars: [
            Bar.amount('Before', 200, tone: Tone.bad),
            Bar.amount('Gathered, at most', 48),
            Bar.amount('About the forecast', 0, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'one-rule-more',
        'Everything it rings for now, and also a forecast that is 10 minutes late.',
        verdict: Verdict.breaks,
        result: 'The right call rings in the drawer.',
        because:
            'It comes at 1:25, as one of about 200. He had stopped listening by 1:00, and the old rules are the reason.',
      ),
      Choice(
        'late-forecast-only',
        'A forecast that is 10 minutes late, and nothing else.',
        verdict: Verdict.fits,
        result: 'One call, at 1:25.',
        because:
            'The 1:15 forecast is missing, and he is told so. The phone is by his bed, because it rings only when money is being lost.',
        picture: Messages(
          'The same night with the new rule',
          actors: ['Forecasts', 'Watcher', 'Tomasz'],
          signals: [
            Signal(0, 1, '1:00 sent'),
            Signal.note(0, 'Password expires'),
            Signal.note(1, '1:15 did not come', tone: Tone.bad),
            Signal(1, 2, '1:25, forecast late'),
            Signal(2, 0, 'New password', tone: Tone.good),
            Signal(0, 1, '1:45 sent', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Ring a phone for harm that someone feels. Put the possible causes on a screen for the person who picks up.',
  limit:
      'It rings only for harm you chose to measure. If the forecasts go out on time with wrong numbers in them, the phone stays silent.',
  alternative:
      'If a crew is awake all night anyway, a warning about a busy server costs less. Keep the list short even then, or they learn to skim it.',
  why: [
    Explanation(
      'Why not add a rule for expired passwords?',
      'You can, and it would catch this fault again. The next one will be something else that nobody listed. A late forecast is what they all have in common.',
    ),
    Explanation(
      'Where do CPU and restarts go?',
      'On a screen that Tomasz opens after he is called. They do not tell him that something is wrong. They help him find out why. What needs work goes on a list for the day.',
    ),
    Explanation(
      'How many calls a night are too many?',
      'Google\'s reliability teams aim for at most two incidents in a 12 hour shift, because each takes about six hours to deal with properly. A rule that rings every night is a rule to repair or remove.',
    ),
  ],
  twist: Scene(
    id: 'the-watcher-went-dark',
    story:
        'For three weeks the phone hardly rings. Then the power fails in the server room at 2:00. The forecasts stop, and so does the machine that watches them. Tomasz sleeps until seven.',
    facts: [
      'The forecast program and the watcher are in the same room.',
      'The watcher rings his phone over the internet.',
    ],
    question: 'How does he hear about it next time?',
    choices: [
      Choice(
        'watcher-checks-itself',
        'The watcher checks its own health, and rings when it is unwell.',
        verdict: Verdict.breaks,
        result: 'No call. A machine without power says nothing.',
        because:
            'It can report a full disk or a slow program. The one fault it can never report is that it has stopped.',
      ),
      Choice(
        'evening-test-call',
        'The watcher rings every evening at ten, to show that it works.',
        verdict: Verdict.breaks,
        result: 'It rang at ten. It died at two.',
        because:
            'The next proof that it works is due 20 hours after the power fails. Until then, a dead watcher and a calm night sound the same.',
        onlyIf: 'the watcher stops after its evening call',
      ),
      Choice(
        'outside-service-expects-ping',
        'The watcher pings an outside service each minute. That service rings when pings stop.',
        verdict: Verdict.fits,
        result: 'His phone rings a few minutes after two.',
        because:
            'Silence itself now causes the call. The service needs to know nothing about forecasts, and it does not share the room\'s power.',
        picture: Messages(
          'The power fails at 2:00',
          actors: ['Watcher', 'Outside', 'Tomasz'],
          signals: [
            Signal(0, 1, '1:59, still here'),
            Signal.note(0, 'No power', tone: Tone.bad),
            Signal.note(1, '2:00, no ping'),
            Signal.note(1, '2:03, still no ping'),
            Signal(1, 2, 'The watcher is silent', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'second-watcher-elsewhere',
        'Run a second watcher, with the same rules, on a machine in another building.',
        verdict: Verdict.costs,
        result: 'The second one rings. He now looks after two.',
        because:
            'It notices the missing 2:15 forecast. But every rule must be changed in two places, and if one watcher dies on a quiet day, nobody is told.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'four-warnings-at-two',
      story:
          "Petra looks after a planetarium's ticket site on her own. At 2 am there are four warnings. She comes in at nine, and she would like to be woken only for what cannot wait until then.",
      facts: [
        'Tickets are sold all night. One of three ticket servers has crashed, and two are enough.',
        'Order disk: 80% full, 12 GB left, filling by 3 GB an hour.',
        'Photo disk: 97% full, 20 GB left, filling by 1 GB a day.',
        'The site\'s security certificate expires in six days.',
      ],
      question: 'What should ring her phone?',
      choices: [
        Choice(
          'photo-disk-97-percent',
          'The photo disk.',
          verdict: Verdict.breaks,
          result: 'She clears photos. At 6 am orders stop.',
          because:
              '97% sounds worse than 80%. But 20 GB at 1 GB a day lasts 20 days, and the order disk has four hours.',
        ),
        Choice(
          'order-disk-and-server',
          'The order disk and the crashed server.',
          verdict: Verdict.costs,
          result: 'Orders go on. She also mends a server nobody missed.',
          because:
              'The disk cannot wait. The server can, because the other two carry the night. A call when a second one crashes would be enough.',
        ),
        Choice(
          'order-disk-80-percent',
          'The order disk.',
          verdict: Verdict.fits,
          result: 'She frees some space, and orders go on.',
          because:
              'Nobody feels it yet. But 12 GB at 3 GB an hour is gone at 6 am, three hours before she comes in, and then no order can be saved.',
        ),
        Choice(
          'certificate-six-days',
          'The certificate.',
          verdict: Verdict.breaks,
          result: 'She renews it at night. At 6 am orders stop.',
          because:
              'An expired certificate would scare visitors away, but it has six days left. The order disk has four hours, and she was not told.',
        ),
      ],
    ),
    Scene(
      id: 'bank-import-rings-each-hour',
      story:
          'A tax adviser\'s office imports its clients\' bank statements at night. The import is tried every hour from midnight to six, until one try works. Each failed try rings somebody\'s phone. On most nights the first two fail and the third works.',
      facts: [
        'The advisers need the statements at 8:00.',
        'An import takes 40 minutes. Repairing it by hand takes up to 2 hours.',
        'On some nights a try hangs, and never says that it failed.',
      ],
      question: 'When should the phone ring?',
      choices: [
        Choice(
          'at-eight-if-missing',
          'At 8:00, if the statements are not there.',
          verdict: Verdict.breaks,
          result: 'The advisers wait until as late as 10:40.',
          because:
              'It rings only when somebody feels the harm. Two hours of repair and 40 minutes of import still lie ahead.',
        ),
        Choice(
          'three-failures-in-a-row',
          'After three failed tries in a row.',
          verdict: Verdict.breaks,
          result: 'Most nights are quiet. A hanging import is too.',
          because:
              'A try that hangs never counts as failed. The night looks fine, and at 8:00 there are no statements.',
          onlyIf: 'a try hangs instead of failing',
        ),
        Choice(
          'at-one-if-not-done',
          'At 1:00, if no import has finished yet.',
          verdict: Verdict.costs,
          result: 'No bad night is missed. Most good ones wake someone.',
          because:
              'It catches a hanging try as well. But on most nights the third try would have worked with everybody asleep.',
        ),
        Choice(
          'at-five-if-not-done',
          'At 5:00, if no import has finished yet.',
          verdict: Verdict.fits,
          result: 'It rings on bad nights, with time to repair.',
          because:
              'Two hours of repair and 40 minutes of import end at 7:40. Failed and hanging tries both count, because it asks only for a finished one.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Google SRE book: Monitoring distributed systems',
      'https://sre.google/sre-book/monitoring-distributed-systems/',
    ),
    Source(
      'Google SRE book: Being on-call',
      'https://sre.google/sre-book/being-on-call/',
    ),
    Source(
      'Prometheus: Alerting',
      'https://prometheus.io/docs/practices/alerting/',
    ),
  ],
);
