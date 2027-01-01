import '../concepts/architecture.dart';
import '../concepts/observability.dart';
import '../picture.dart';
import '../quest.dart';

const restartedEveryFortySeconds = Quest(
  title: 'Dead after forty seconds',
  domain: Domain.releases,
  level: 2,
  concept: containerOrchestration,
  related: [healthChecks, coldStartLatency],
  scene: Scene(
    id: 'restarted-every-forty-seconds',
    story:
        'An observatory releases its star map with a bigger catalogue. An hour later, visitors still see the old one. Each new copy of the program is killed 40 seconds after it starts. Its log has no errors, only "loading catalogue".',
    facts: [
      'Loading now takes about 90 seconds. It used to take 15.',
      'Kubernetes asks each copy for a page at second 20, then every 10 seconds. Three misses bring a restart.',
      'A copy gets visitors once it answers that page.',
      'Every few weeks a running copy freezes, and a restart cures it.',
    ],
    question: 'How do you get the new catalogue out?',
    choices: [
      Choice(
        'twelve-misses',
        'Restart a copy only after twelve misses in a row.',
        verdict: Verdict.costs,
        result: 'It goes out. Frozen copies now stay for two minutes.',
        because:
            'Twelve misses end at second 130, so a 90 second start fits. But the same rule applies to a running copy. A freeze that used to last half a minute now lasts four times as long.',
        picture: Bars(
          'How long a frozen copy stays, at most',
          unit: 's',
          bars: [
            Bar.amount('Three misses', 30),
            Bar.amount('Twelve misses', 120, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'answer-while-loading',
        'Answer the page at once, and load the catalogue in the background.',
        verdict: Verdict.breaks,
        result: 'It goes out. Some visitors get an empty map.',
        because:
            'Answering the page also tells Kubernetes to send visitors. For 90 seconds the new copy has no stars to show them.',
      ),
      Choice(
        'own-starting-limit',
        'Allow 150 seconds for starting. After that, three misses as before.',
        verdict: Verdict.fits,
        result: 'It goes out. Frozen copies are still caught fast.',
        because:
            'The three-miss rule waits until the copy has answered once, at about second 90. No visitors are sent before that either.',
        picture: Bars(
          'One new copy, from its start',
          unit: 's',
          bars: [
            Bar('Before: killed at 40', 0, 40, tone: Tone.bad),
            Bar('Loading', 0, 90),
            Bar('Allowed for starting', 0, 150, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'no-restart-check',
        'Stop restarting on misses. A program that crashes is restarted anyway.',
        verdict: Verdict.breaks,
        result: 'It goes out. The next frozen copy stays frozen.',
        because:
            'A frozen program has not crashed. It is still running, so Kubernetes sees nothing to restart.',
      ),
    ],
  ),
  takeaway:
      'Give a slow start its own time limit, so the check on a running copy can stay quick.',
  limit:
      'The catalogue will keep growing. When loading passes 150 seconds, the restarts come back. Record how long each start takes.',
  alternative:
      'If every start takes nearly the same time, a fixed delay before the first check does almost as well, with one check fewer to set up.',
  why: [
    Explanation(
      'Why did this work with the old catalogue?',
      'It loaded in 15 seconds, before the first check at second 20. At 90 seconds, a copy misses the checks at 20, 30 and 40. That is three.',
    ),
    Explanation(
      'What does Kubernetes call this?',
      'A startup probe. Until it passes once, the liveness probe, which restarts copies, does not run. Neither does the readiness probe, which decides who gets visitors.',
    ),
    Explanation(
      'Where does 150 seconds come from?',
      'One check every 10 seconds, with 15 misses allowed. The Kubernetes docs say to cover the slowest start you expect. A copy that is still loading after that is killed.',
    ),
    Explanation(
      'Why was the site still up?',
      'By default, a Kubernetes Deployment keeps at least three quarters of its copies available during a release. The new ones never became ready, so old ones went on serving.',
    ),
  ],
  twist: Scene(
    id: 'meteor-shower-restarts',
    story:
        'A meteor shower brings ten times the usual visitors, and every copy slows down. Kubernetes restarts one, then two more. Ten minutes later no copy is left to show the map.',
    facts: [
      'On such a night every page takes about 4 seconds, the checked page too.',
      'A check that waits longer than 1 second counts as a miss.',
      'In a freeze, the threads that serve visitors get stuck. Other threads still run.',
    ],
    question: 'How do you keep slow copies from being restarted?',
    choices: [
      Choice(
        'separate-thread',
        'Answer the check from a separate thread that visitors cannot slow down.',
        verdict: Verdict.breaks,
        result: 'Busy copies stay up. Frozen ones pass the check too.',
        because:
            'The separate thread is not stuck in a freeze, so it goes on answering while visitors get nothing.',
      ),
      Choice(
        'wait-eight-seconds',
        'Let each check wait 8 seconds before it counts as a miss.',
        verdict: Verdict.fits,
        result: 'The map is slow that night, and stays up.',
        because:
            'An answer after 4 seconds now passes. A frozen copy never answers, so it still misses three checks in a row, in about half a minute.',
        picture: Bars(
          'One check on a busy copy',
          unit: 's',
          bars: [
            Bar.amount('Old wait', 1, tone: Tone.bad),
            Bar.amount('Answer arrives', 4),
            Bar.amount('New wait', 8, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'thirty-misses',
        'Allow thirty misses in a row before a restart, up from three.',
        verdict: Verdict.breaks,
        result: 'Copies are still restarted, about five minutes later.',
        because:
            'Every answer takes 4 seconds and is allowed 1, so every check is a miss. At one check every 10 seconds, thirty misses take five minutes.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'book-never-finishes',
      story:
          'At a printing house, a worker program turns book files into printing plates. Short books come out fine. One 900-page book has started again from page 1 five times today.',
      facts: [
        'A page takes between 5 and 20 seconds.',
        'The worker is restarted if it finishes no book for 30 minutes.',
        'It sometimes hangs on a page. After a restart the same page works.',
        'One worker makes book after book, all week.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'five-hours-unchecked',
          'Switch the check off for five hours, while this book finishes.',
          verdict: Verdict.breaks,
          result: 'This book finishes. The next long one does not.',
          because:
              'The check comes back with the same rule. A 900-page book needs far more than 30 minutes, so it is restarted again and again.',
          onlyIf: 'the next long book comes after the check is back',
        ),
        Choice(
          'two-minutes-per-page',
          'Restart it when no page has been finished for two minutes.',
          verdict: Verdict.fits,
          result: 'Long books finish. A hang lasts two minutes.',
          because:
              'A healthy worker finishes a page at least every 20 seconds, so only a stuck one goes quiet that long. After a hang, the book still starts again from page 1.',
        ),
        Choice(
          'six-hours-per-book',
          'Restart it when no book has been finished for six hours.',
          verdict: Verdict.costs,
          result: 'Long books finish. A hang can take all afternoon.',
          because:
              '900 pages at 20 seconds is five hours, so the book fits. But a worker that hangs on page 3 is left alone for up to six hours.',
        ),
      ],
    ),
    Scene(
      id: 'ice-alarm-never-returned',
      story:
          'An ice rink runs its programs on three machines with Kubernetes. One machine dies on Saturday. Bookings and tickets are soon running elsewhere. The program that texts the engineer when the ice warms never comes back. By morning the ice has melted.',
      facts: [
        'The ice program was started a year ago, by hand, with the command "kubectl run".',
        'The dead machine needs a new part, which takes three days.',
      ],
      question: 'What brings the ice program back next time?',
      choices: [
        Choice(
          'restart-policy-always',
          'Set its restart policy to "Always", so any stop leads to a restart.',
          verdict: Verdict.breaks,
          result: 'It survives a crash, but not a dead machine.',
          because:
              '"Always" is already the default. It starts the container again on the machine it was on, and that machine is gone.',
        ),
        Choice(
          'second-pod-by-hand',
          'Start a second one by hand on another machine.',
          verdict: Verdict.costs,
          result: 'The warning goes out, and usually goes out twice.',
          because:
              'One of the two survives a dead machine. On every other day the engineer gets two texts. Nobody replaces a lost one, so someone has to notice.',
        ),
        Choice(
          'file-with-one-copy',
          'Write a file for it that asks for one copy.',
          verdict: Verdict.fits,
          result: 'A new one starts on a machine that works.',
          because:
              'Bookings and tickets were set up this way. Kubernetes now knows there should be one. When it counts none, it makes another. The rink goes without an alarm for some minutes.',
        ),
        Choice(
          'phone-when-silent',
          'Phone the engineer if the ice program is silent for ten minutes.',
          verdict: Verdict.costs,
          result: 'Someone gets up at night to start it.',
          because:
              'The ice is saved, by a person doing what the machines did for bookings and tickets.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Kubernetes: liveness, readiness and startup probes',
      'https://kubernetes.io/docs/concepts/workloads/pods/probes/',
    ),
    Source(
      'Kubernetes: how to set a startup probe',
      'https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/',
    ),
    Source(
      'Kubernetes: Deployments and rolling updates',
      'https://kubernetes.io/docs/concepts/workloads/controllers/deployment/',
    ),
    Source(
      'Kubernetes: ReplicaSet and bare pods',
      'https://kubernetes.io/docs/concepts/workloads/controllers/replicaset/',
    ),
  ],
);
