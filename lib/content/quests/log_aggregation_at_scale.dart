import '../concepts/messaging.dart';
import '../concepts/observability.dart';
import '../picture.dart';
import '../quest.dart';

const logAggregationAtScale = Quest(
  title: 'The log store goes quiet',
  domain: Domain.queues,
  level: 2,
  concept: logAggregationPipeline,
  related: [backpressure, atLeastOnceDelivery],
  scene: Scene(
    id: 'log-aggregation-at-scale',
    story:
        'The central log store is down for twenty minutes. Checkout starts failing on all 300 servers, although nothing is wrong with checkout itself.',
    facts: [
      'Each server sends a log line to the store before it answers a customer.',
      'That log call gives up after 30 seconds.',
      'Each server writes 2 MB of logs a minute and has 10 GB of free disk.',
      'Lines may reach search late, but should not be lost.',
    ],
    question: 'How should logs travel from the servers?',
    choices: [
      Choice(
        'send-after-reply',
        'Answer the customer first, then send the line without waiting.',
        verdict: Verdict.breaks,
        result: 'Checkout works. Logs from the outage are lost.',
        because:
            'Memory is the only place a waiting line can sit. A failed send, a full buffer or a restart throws it away.',
        onlyIf: 'memory fills, the server restarts or nothing retries',
      ),
      Choice(
        'file-and-agent',
        'Write to a local file, and have an agent ship it from there.',
        verdict: Verdict.fits,
        result: 'Checkout works, and every line arrives later.',
        because:
            'Checkout only writes to disk. The agent remembers how far it got, and carries on when the store returns.',
        picture: Messages(
          'The store is down for twenty minutes',
          actors: ['Checkout', 'File', 'Agent', 'Store'],
          signals: [
            Signal(0, 1, 'Write line'),
            Signal(1, 2, 'Read line'),
            Signal(2, 3, 'Ship', tone: Tone.bad),
            Signal.note(2, 'Keeps place', tone: Tone.good),
            Signal(0, 1, 'More lines'),
            Signal.note(3, 'Back again'),
            Signal(2, 3, 'Ship all', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'shorter-log-timeout',
        'Cut the log call\'s time limit from 30 seconds to one.',
        verdict: Verdict.breaks,
        result: 'Checkout takes a second longer, and lines vanish.',
        because:
            'Every request now waits one second, gives up and moves on. That line was never stored anywhere.',
        picture: Messages(
          'The store is down',
          actors: ['Customer', 'Checkout', 'Store'],
          signals: [
            Signal(0, 1, 'Pay'),
            Signal(1, 2, 'Log line'),
            Signal.note(1, 'Waits 1 s, gives up', tone: Tone.bad),
            Signal(1, 0, 'Done, a second late'),
          ],
        ),
      ),
      Choice(
        'second-log-store',
        'Run a second log store, and switch to it when one fails.',
        verdict: Verdict.costs,
        result: 'Checkout keeps working while one store is healthy.',
        because:
            'You pay to run a second store, and checkout still depends on the network and a remote machine to answer.',
        onlyIf: 'at least one store stays up and quick',
      ),
    ],
  ),
  takeaway:
      'Write logs to local disk, and let a separate process ship them at whatever pace the store allows.',
  limit:
      'The disk is finite, and a server that is destroyed takes its unshipped lines with it.',
  alternative:
      'For an audit record that must survive losing the server, confirm it elsewhere before answering, and accept the wait.',
  why: [
    Explanation(
      'How long can the store be down here?',
      '10 GB at 2 MB a minute is about 5,000 minutes, a little over three days. That is at today\'s rate. A burst of errors fills it much sooner.',
    ),
    Explanation(
      'Can a line arrive twice?',
      'Yes. Filebeat, one such agent, sends again whatever the store has not confirmed, so give each line an ID if repeats would matter.',
    ),
    Explanation(
      'What can still lose lines?',
      'Files that are rotated away or deleted before the agent has read them. Keep old log files around for longer than the outage you plan for.',
    ),
  ],
  twist: Scene(
    id: 'error-flood-fills-pipeline',
    story:
        'The payment provider fails and every checkout logs the same error. Other teams now see their own logs arrive an hour late.',
    facts: [
      'All logs go through one shared queue into the store.',
      'Checkout now writes 100 times its usual lines, nearly all identical.',
      'Other teams need their logs within five minutes.',
      'A few copies of an error, and a count, are enough to debug it.',
    ],
    question: 'What do you change?',
    choices: [
      Choice(
        'drop-newest-when-full',
        'Drop new lines from any service once its disk buffer is full.',
        verdict: Verdict.breaks,
        result: 'Other teams still wait an hour.',
        because:
            'Agents keep shipping the flood into the shared queue, so buffers rarely fill. When one does, rare lines are lost too.',
      ),
      Choice(
        'cap-each-service',
        'Give each service its own limit, and count what is left out.',
        verdict: Verdict.fits,
        result: 'Once the backlog drains, other teams\' logs arrive on time.',
        because:
            'Checkout stops at its limit, so search gets some copies of the error and a count of the rest. A rare checkout line can be cut too.',
        picture: Holders('During the flood', [
          Holder('Checkout', [
            'Sends up to its limit',
            'Counts the lines left out',
          ]),
          Holder('Other services', [
            'Send everything, on time',
          ], tone: Tone.good),
        ]),
      ),
      Choice(
        'enlarge-shared-queue',
        'Keep every line, and give the shared queue far more room.',
        verdict: Verdict.breaks,
        result: 'Nothing is lost. Other logs stay an hour late.',
        because:
            'A longer queue holds more of the flood, and everyone else\'s lines still stand behind it.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'train-doors-wait-depot',
      story:
          'At stations inside a long tunnel, train doors stay shut for ten seconds at the platform, then open.',
      facts: [
        'Each door event is sent to the depot before the door moves.',
        'There is no signal in the tunnel. The train has a large disk.',
        'The depot reviews door events at the end of the day.',
      ],
      question: 'What should the train do with a door event?',
      choices: [
        Choice(
          'save-on-train-send-later',
          'Save it on board, open the door, and send it when connected.',
          verdict: Verdict.fits,
          result: 'Doors open at once. The depot gets everything.',
          because:
              'Saving to the train\'s own disk needs no signal, and the depot does not look until evening.',
        ),
        Choice(
          'send-without-waiting',
          'Send it in the background, and open the door at once.',
          verdict: Verdict.breaks,
          result: 'Tunnel door events never reach the depot.',
          because: 'The door moves on time, but a send with no signal fails.',
          onlyIf: 'nothing keeps a copy to send again',
        ),
        Choice(
          'wait-one-second',
          'Wait one second for the depot, then open anyway.',
          verdict: Verdict.breaks,
          result: 'Still late, and events still go missing.',
          because:
              'Every door in the tunnel now waits the full second, and nothing holds the event for later.',
        ),
      ],
    ),
    Scene(
      id: 'autoscaled-worker-logs-gone',
      story:
          'A photo printing service had failed jobs on Saturday night. On Monday, the machines that ran them no longer exist, and neither do their logs.',
      facts: [
        'Extra machines are added for busy hours and destroyed afterwards.',
        'A machine with failing jobs often freezes, and is destroyed without shutting down.',
        'Each writes logs to its own disk, which is destroyed with it.',
        'Losing the last few seconds is acceptable.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'copy-logs-at-shutdown',
          'Copy the log files away when a machine shuts down.',
          verdict: Verdict.breaks,
          result: 'A frozen machine leaves nothing.',
          because:
              'The copy only happens on a clean shutdown, and a stuck machine never reaches that step.',
          onlyIf: 'the machine freezes before it can shut down',
        ),
        Choice(
          'ship-logs-continuously',
          'Run an agent that ships new lines off each machine within seconds.',
          verdict: Verdict.fits,
          result: 'Logs outlive the machine.',
          because:
              'By the time it is destroyed, all but the last few seconds are already elsewhere.',
        ),
        Choice(
          'keep-machines-a-week',
          'Keep the extra machines for a week before destroying them.',
          verdict: Verdict.costs,
          result: 'Logs survive, and you pay for idle machines.',
          because:
              'But you now pay all week for machines you added so you would only pay when busy.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Filebeat: how it keeps its place and resends',
      'https://www.elastic.co/docs/reference/beats/filebeat/how-filebeat-works',
    ),
  ],
);
