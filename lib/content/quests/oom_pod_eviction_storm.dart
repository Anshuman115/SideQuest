import '../concepts/architecture.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const oomPodEvictionStorm = Quest(
  title: 'Twelve healthy pods, gone overnight',
  domain: Domain.reliability,
  level: 3,
  concept: memoryPressureEviction,
  related: [containerOrchestration],
  scene: Scene(
    id: 'oom-pod-eviction-storm',
    story:
        'Overnight, Kubernetes throws 12 healthy shop pods off one machine, saying it was low on memory. A graph shows one other pod there, a log shipper, climbing from 300 MB to 7 GB. The shop pods never grew.',
    facts: [
      'The machine has 8 GB. Each shop pod uses 400 MB and requests 100 MB.',
      'The log shipper requests 300 MB, its normal use, and has a higher priority.',
      'No pod has a memory limit.',
      'The shipper leaks 1 GB an hour, and nobody can fix it this week.',
    ],
    question:
        'What keeps the next leak from running this machine out of memory?',
    choices: [
      Choice(
        'shipper-limit',
        'Give the log shipper a memory limit of 1 GB.',
        verdict: Verdict.fits,
        result: 'The shipper restarts every 42 minutes. Shop pods stay.',
        because:
            'At 1 GB the kernel kills the shipper, and Kubernetes starts it again. The leak cannot take more than that, so the machine does not run short.',
        picture: Bars(
          'Memory on the 8 GB machine, with the limit',
          unit: 'GB',
          bars: [
            Bar('12 shop pods', 0, 4.8),
            Bar('Shipper, at most', 4.8, 5.8, tone: Tone.good),
          ],
          limit: Limit('The machine', 8),
        ),
      ),
      Choice(
        'shop-requests',
        "Raise each shop pod's memory request to 400 MB.",
        verdict: Verdict.breaks,
        result: 'Shop pods stay. The machine still runs short.',
        because:
            'The shop pods now use what they asked for, so the shipper is picked first. But it grows until the machine is out of room, about every 3 hours.',
      ),
      Choice(
        'bigger-node',
        'Move these pods to a machine with 16 GB of memory.',
        verdict: Verdict.breaks,
        result: 'The same evictions, after 11 hours instead of 3.',
        because:
            'The shipper keeps growing. A bigger machine holds more, then runs short the same way, and the shop pods are still first in line.',
        picture: Bars(
          'Hours until the leak fills the machine',
          unit: 'hours',
          bars: [
            Bar.amount('8 GB machine', 3),
            Bar.amount('16 GB machine', 11, tone: Tone.bad),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Cap the memory of each pod, so a leak gets that pod killed and not its neighbours.',
  limit:
      'The cap does not fix the leak. And if the caps of all pods add up to more than the machine has, it can still run short.',
  alternative:
      'If you do not yet know how much a pod needs, set honest requests first and measure. A cap set too low kills a healthy pod.',
  why: [
    Explanation(
      'Why evict pods that did nothing wrong?',
      'Kubernetes does not look for the culprit. It first takes pods that use more than they requested, lowest priority first. Each shop pod used 300 MB more than it asked for, and ranked below the shipper.',
    ),
    Explanation(
      'Is a kill at the limit the same as eviction?',
      'No. At a limit, the kernel kills the container and Kubernetes restarts it in the same pod. In an eviction, the whole pod is ended to save the machine, and a replacement has to be placed.',
    ),
    Explanation(
      'Does a request stop a pod using more?',
      'No. A request is what the scheduler counts when it picks a machine. On paper these shop pods needed 1.2 GB. In fact they used 4.8 GB.',
    ),
  ],
  twist: Scene(
    id: 'oom-evening-peak',
    story:
        'You now set a limit on every service. A checkout pod averages 400 MB and reaches 900 MB in the evening rush. Nobody can make it smaller this week.',
    facts: [
      'Each machine runs many checkout pods, and they all peak together.',
    ],
    question: 'What do you give each checkout pod?',
    choices: [
      Choice(
        'limit-near-average',
        'Request 400 MB. Limit 500 MB.',
        verdict: Verdict.breaks,
        result: 'Checkout pods are killed during the evening rush.',
        because:
            'Each one crosses 500 MB on the way to its normal peak. The limit cannot tell a rush from a leak.',
        picture: Bars(
          'One checkout pod against a 500 MB limit',
          unit: 'MB',
          bars: [
            Bar.amount('Average', 400),
            Bar.amount('Evening rush', 900, tone: Tone.bad),
          ],
          limit: Limit('Limit', 500),
        ),
      ),
      Choice(
        'request-the-peak',
        'Request 900 MB. Limit 1.2 GB.',
        verdict: Verdict.fits,
        result: 'The pods ride out the rush.',
        because:
            'The scheduler leaves room for the peak of every pod it places. A leak still stops at 1.2 GB. You pay for memory that sits idle most of the day.',
      ),
      Choice(
        'low-request-high-limit',
        'Request 100 MB. Limit 1.2 GB.',
        verdict: Verdict.breaks,
        result: 'The machine runs short and pods are evicted.',
        because:
            'The scheduler counts 100 MB for a pod that will need 900 MB, so it keeps adding pods. In the rush they all grow at once.',
        onlyIf: 'a machine gets more pods than their peaks can fit',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'oom-clinic-reminder',
      story:
          "A clinic's reminder pod keeps vanishing at month end, when billing jobs get busy on the same machine. The reminder pod uses a steady 150 MB.",
      facts: [
        'The reminder pod sets no memory request and no limit.',
        'The billing jobs use less memory than they request.',
      ],
      question: 'What keeps the reminder pod running?',
      choices: [
        Choice(
          'reminder-smaller',
          'Rewrite it so that it uses 50 MB instead of 150 MB.',
          verdict: Verdict.breaks,
          result: 'It is still first to be evicted.',
          because:
              'It requested nothing, so any use at all is more than it asked for.',
          onlyIf: 'the machine still runs short at month end',
        ),
        Choice(
          'reminder-request',
          'Give it a memory request of 200 MB.',
          verdict: Verdict.fits,
          result: 'It stays through month end.',
          because:
              'It now uses less than it asked for, like the billing jobs. Kubernetes also sets that room aside when it places pods.',
        ),
        Choice(
          'reminder-two-copies',
          'Run two copies of the reminder pod.',
          verdict: Verdict.breaks,
          result: 'Both copies can be evicted.',
          because:
              'Neither one requests any memory, so both stand first in line wherever they land.',
          onlyIf: 'both land on machines that run short',
        ),
      ],
    ),
    Scene(
      id: 'oom-train-search',
      story:
          "A train booking app's search pod restarts several times a day. The reason shown is OOMKilled. The machine it runs on has plenty of free memory.",
      facts: [
        'The pod has a memory limit of 512 MB.',
        'A big search needs 700 MB for a moment and then frees it.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'search-empty-machine',
          'Move the search pod to an emptier machine.',
          verdict: Verdict.breaks,
          result: 'The restarts carry on.',
          because:
              'The limit moves with the pod. The kernel enforces 512 MB however much memory sits free around it.',
        ),
        Choice(
          'search-evict-neighbours',
          'Run three copies of the search pod.',
          verdict: Verdict.breaks,
          result: 'Big searches still get pods killed.',
          because:
              'One search runs on one copy, and every copy stops at 512 MB.',
        ),
        Choice(
          'search-raise-limit',
          'Raise its limit and request to cover a big search.',
          verdict: Verdict.fits,
          result: 'The restarts stop.',
          because:
              'A big search now fits under the limit. The higher request tells the scheduler to leave room for it.',
          picture: Bars(
            'A big search against the old limit',
            unit: 'MB',
            bars: [Bar.amount('Big search', 700, tone: Tone.bad)],
            limit: Limit('Old limit', 512),
          ),
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Kubernetes: node-pressure eviction',
      'https://kubernetes.io/docs/concepts/scheduling-eviction/node-pressure-eviction/',
    ),
    Source(
      'Kubernetes: resource management for pods',
      'https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/',
    ),
  ],
);
