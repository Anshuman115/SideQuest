import '../concepts/architecture.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const distributedCronExactlyOnceIllusion = Quest(
  title: 'Billed twice, then not at all',
  domain: Domain.reliability,
  level: 3,
  concept: cronSchedulingService,
  related: [idempotency, retriesAndBackoff],
  scene: Scene(
    id: 'distributed-cron-exactly-once-illusion',
    story:
        'A gym bills 3,000 members with a job on the 1st of each month. In March every member was charged twice. In April the machine that starts the job was restarting at midnight, and nobody was charged.',
    facts: [
      'A machine can restart at any moment, even halfway through the job.',
      'The payment company charges only once for requests that carry the same key.',
      'Members may be charged at any hour on the 1st.',
    ],
    question: 'How do you charge each member once, every month?',
    choices: [
      Choice(
        'two-schedulers',
        'Start it from two machines at midnight, both using member-and-month keys.',
        verdict: Verdict.breaks,
        result: 'No double charges, but some members can be missed.',
        because:
            'The keys stop double charges. But both runs happen at the same time, and nothing runs again later.',
        onlyIf: 'both machines are down at midnight, or both runs die halfway',
        picture: Messages(
          'Both machines are restarting at midnight',
          actors: ['Machine A', 'Payments', 'Machine B'],
          signals: [
            Signal.note(0, 'Restarting', tone: Tone.bad),
            Signal.note(2, 'Restarting', tone: Tone.bad),
            Signal.note(1, 'Nothing arrives', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'done-flag',
        'Save "March billed" when the job ends. Skip if already saved.',
        verdict: Verdict.breaks,
        result: 'A second run starts again from the first member.',
        because:
            'A run that dies after 1,200 members saves nothing. The next run finds no flag and charges those 1,200 again.',
        onlyIf: 'the job dies halfway and is run again',
      ),
      Choice(
        'hourly-per-member',
        'Run it hourly, charging unpaid members with a member-and-month key.',
        verdict: Verdict.fits,
        result: 'Each member pays once, despite restarts and repeated runs.',
        because:
            'Each run marks members after they pay. A repeat sends the same key, so no new charge. Whatever one run misses, the next one picks up.',
        picture: Messages(
          'A run dies before it can mark Asha',
          actors: ['First run', 'Payments', 'Next run'],
          signals: [
            Signal(0, 1, 'Charge, key Asha-Mar'),
            Signal(1, 0, 'Paid'),
            Signal.note(0, 'Dies unmarked', tone: Tone.bad),
            Signal(2, 1, 'Charge, key Asha-Mar'),
            Signal(1, 2, 'Already paid', tone: Tone.good),
            Signal.note(2, 'Marks Asha'),
            Signal(2, 1, 'Charge, key Ben-Mar'),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'A scheduled job may run twice or not at all. Run it often, and make repeats do nothing new.',
  limit:
      'Payment companies forget keys. Stripe may drop one once it is 24 hours old, so your own paid mark must be what lasts.',
  alternative:
      'If a missed or double run does no harm, such as rebuilding a search page, one plain nightly schedule is enough.',
  why: [
    Explanation(
      'Why not make the job start exactly once?',
      'A machine can die after starting a job and before noting that it did. Whoever takes over must start it again or skip it, without knowing which is right.',
    ),
    Explanation(
      'Do real schedulers promise exactly once?',
      'Kubernetes says its CronJob can sometimes create two jobs for one scheduled time, or none, and asks for jobs that are safe to repeat.',
    ),
    Explanation(
      'Why keep a paid mark as well as the key?',
      'The payment company drops old keys. The mark is yours, lasts as long as you need, and lets a later run skip members without asking anyone.',
    ),
  ],
  twist: Scene(
    id: 'receipt-without-a-key',
    story:
        'The job now also emails a receipt after each charge. The email service has no keys, so it sends whatever it is asked to send.',
    facts: [
      'A missing receipt causes tax trouble for a member.',
      'A second copy is only a small nuisance.',
      'The email service can take a minute to answer, and the front desk uses the same database.',
    ],
    question: 'When do you mark the receipt as sent?',
    choices: [
      Choice(
        'mark-then-send',
        'Mark it as sent first, then send the email.',
        verdict: Verdict.breaks,
        result: 'A member can be left with no receipt.',
        because:
            'The next run sees the mark and skips them. Nothing is left to say the email never went.',
        onlyIf: 'the job dies between the mark and the send',
        picture: Messages(
          'The job dies after marking',
          actors: ['Job', 'Marks', 'Email'],
          signals: [
            Signal(0, 1, 'Asha: sent'),
            Signal.note(0, 'Dies', tone: Tone.bad),
            Signal.note(2, 'Never asked', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'send-then-mark',
        'Send the email first, then mark it as sent.',
        verdict: Verdict.fits,
        result: 'No receipt is lost. A copy can arrive twice.',
        because:
            'If the job dies before marking, the next run sends again. You choose the mistake that does less harm.',
      ),
      Choice(
        'send-inside-transaction',
        'Send it inside the database transaction that saves the mark.',
        verdict: Verdict.costs,
        result: 'A crash can still send two copies.',
        because:
            'A transaction can undo database rows, not an email that has left. You get no more safety, and a slow email holds a transaction open in the database the front desk needs.',
        onlyIf: 'the job dies before the transaction commits',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'field-watered-twice',
      story:
          'A farm computer opens a valve at 5 a.m. to give a field 500 litres. One morning it restarts at 5 and the field stays dry. With a second computer added, the field gets 1,000 litres.',
      facts: ["A meter reports how much water has entered the field today."],
      question: 'How should the watering work?',
      choices: [
        Choice(
          'backup-watches-main',
          'The second computer waters only if it cannot reach the first.',
          verdict: Verdict.breaks,
          result: 'Both can water the field.',
          because:
              'A broken cable between them looks the same as a dead computer. The second one waters while the first is doing the same.',
          onlyIf: 'the link breaks while both computers are running',
        ),
        Choice(
          'top-up-to-target',
          "Check often after 5, and top today's water up to 500 litres.",
          verdict: Verdict.fits,
          result: 'The field gets 500 litres, even after a restart.',
          because:
              'Each check adds only what the meter says is missing. A late or repeated check does no harm.',
          picture: Holders('What a check at 5:20 sees and does', [
            Holder('Meter', ['200 litres today']),
            Holder('Computer', [
              'Target: 500 litres',
              'Adds 300',
            ], tone: Tone.good),
          ]),
        ),
        Choice(
          'one-better-computer',
          'Replace both with one more reliable computer.',
          verdict: Verdict.breaks,
          result: 'A dry field on the next bad morning.',
          because:
              'It restarts less often, but it still restarts, and nothing makes up for the missed start.',
          onlyIf: 'it is down or restarting at five that morning',
        ),
      ],
    ),
    Scene(
      id: 'attendance-report-gap',
      story:
          "A school builds each day's attendance report at 2 a.m. After a two-day server fault, two reports are missing, and the next night's job built only yesterday's.",
      facts: [
        "Building the same day's report twice replaces the same file.",
        'Attendance records stay in the database.',
      ],
      question: 'What stops gaps like this?',
      choices: [
        Choice(
          'second-run-at-three',
          "Also build yesterday's report at 3 a.m.",
          verdict: Verdict.breaks,
          result: 'A long fault still leaves gaps.',
          because:
              'Both times fall inside the same outage, and neither run ever looks further back than one day.',
          onlyIf: 'an outage covers both runs',
        ),
        Choice(
          'build-all-missing',
          'Each run builds every past day that has no report.',
          verdict: Verdict.fits,
          result: 'The next run fills in the missing days.',
          because:
              'The job asks what is missing, not what day it is. Running it late or twice leaves the same files.',
        ),
        Choice(
          'alert-and-fix-by-hand',
          'Alert a person when a report is missing, to build it by hand.',
          verdict: Verdict.costs,
          result: 'The gaps close when someone gets to them.',
          because:
              'It works, but a person now does what the job could do itself, after every fault.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Kubernetes: CronJob limitations',
      'https://kubernetes.io/docs/concepts/workloads/controllers/cron-jobs/#cron-job-limitations',
    ),
    Source(
      'Stripe API: idempotent requests',
      'https://docs.stripe.com/api/idempotent_requests',
    ),
  ],
);
