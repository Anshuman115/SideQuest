import '../concepts/apis.dart';
import '../concepts/messaging.dart';
import '../picture.dart';
import '../quest.dart';

const exportDiesAtSixtySeconds = Quest(
  title: 'Cut off at sixty seconds',
  domain: Domain.networking,
  level: 1,
  concept: asynchronousJobs,
  related: [messageQueue, atLeastOnceDelivery],
  scene: Scene(
    id: 'export-dies-at-sixty-seconds',
    story:
        "Once a year, the secretary of a beekeepers' association exports every hive for the ministry. This spring she gets \"504 Gateway Timeout\" after a minute, each time she tries. The server's log shows a finished file two minutes after every error.",
    facts: [
      'The file needs 9,000 maps, drawn one at a time. That takes 3 minutes.',
      'The hosting company closes a request after 60 seconds without data. You cannot change that.',
      'The number of maps grows by a third each year.',
      'She works on a train, with patchy signal.',
    ],
    question: 'How do you get her the file?',
    choices: [
      Choice(
        'page-tries-again',
        'When the error appears, have the page press Export again by itself.',
        verdict: Verdict.breaks,
        result: 'Another minute, another error.',
        because:
            'Each try starts the 3 minutes from the beginning. After five tries the server has made five files, and she has none.',
      ),
      Choice(
        'progress-lines',
        'Send the page a line of progress every 20 seconds, then the file.',
        verdict: Verdict.costs,
        result: 'She gets the file.',
        onlyIf: 'the signal holds for all 3 minutes',
        because:
            'The host never sees 60 silent seconds, so it leaves the request open. One tunnel breaks it, and the 3 minutes start again.',
      ),
      Choice(
        'four-processors',
        'Draw the maps on four processors at once.',
        verdict: Verdict.costs,
        result: '45 seconds, so it works this year.',
        because:
            '180 seconds split four ways is 45. Next year there are 12,000 maps, which take the full 60 seconds, and the error is back.',
        picture: Bars(
          'The same export, this year and next',
          unit: 's',
          bars: [
            Bar.amount('Now, one at a time', 180, tone: Tone.bad),
            Bar.amount('Now, four at once', 45, tone: Tone.good),
            Bar.amount('Next year, four at once', 60, tone: Tone.bad),
          ],
          limit: Limit('Host closes the request', 60),
        ),
      ),
      Choice(
        'export-number',
        'Give her an export number at once. The page asks about it later.',
        verdict: Verdict.fits,
        result: 'The file waits for her, tunnel or not.',
        because:
            'No request lasts longer than a moment, so there is nothing for the host to close. If a question gets lost, the page asks about export 41 again.',
        picture: Messages(
          'The train enters a tunnel halfway',
          actors: ['Browser', 'Server', 'Worker'],
          signals: [
            Signal(0, 1, 'Export the hives'),
            Signal(1, 2, 'Make export 41'),
            Signal(1, 0, 'Your number is 41'),
            Signal.lost(0, 1, 'Is 41 ready?'),
            Signal(2, 1, 'File 41 is done'),
            Signal(0, 1, 'Is 41 ready?'),
            Signal(1, 0, 'Yes, here it is', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'When work outlasts the request, hand back a number at once and let the caller come back for the result.',
  limit:
      'The server has to remember every number. If export 41 is known only in its memory, a restart forgets it, and the page keeps asking about something that no longer exists.',
  alternative:
      'With a limit you can raise, a steady connection and only a few minutes of work, one long request is less to build.',
  why: [
    Explanation(
      'Who decided on 60 seconds?',
      'Whatever stands in front of your server. An AWS Application Load Balancer closes a connection after 60 idle seconds unless you change it. nginx also waits 60 seconds by default for the server behind it to send something.',
    ),
    Explanation(
      'Why did the server finish the file anyway?',
      'Nobody told it to stop. The machine in front gave up and sent the error page. Your program often finds out only when it tries to reply.',
    ),
    Explanation(
      'How often should the page ask?',
      'Every ten seconds is enough for work that takes 3 minutes. The server can suggest the wait in a Retry-After header, and make it longer on a busy day.',
    ),
    Explanation(
      'What if she presses Export twice?',
      'You get two jobs for one file. Before starting a job, look for an unfinished export of hers. If there is one, hand back its number.',
    ),
  ],
  twist: Scene(
    id: 'export-refused-next-morning',
    story:
        'Exports now run at night, when the server is quiet. The secretary asks at noon and gets number 57. Next morning, export 57 says "Failed. You have no access to the northern region". The ministry wants the file by ten.',
    facts: [
      'Looking up her access takes a few milliseconds. Getting it changed takes a few office hours.',
      "An export drawn by day makes the members' pages crawl.",
      'The map service is down for a minute on some nights.',
    ],
    question: 'When should she hear that an export cannot work?',
    choices: [
      Choice(
        'note-in-the-file',
        'When she opens the file, which lists the regions left out.',
        verdict: Verdict.breaks,
        result: 'A file by morning, with the north missing.',
        because:
            'She has something to send, but the ministry asked for every hive. It is too late to get access before ten.',
      ),
      Choice(
        'run-exports-now',
        'Within minutes, by running every export as soon as it is asked for.',
        verdict: Verdict.costs,
        result: 'She hears by 12:03. Members wait for their pages.',
        because:
            'Every kind of failure shows up quickly. Each good export now draws its 9,000 maps at noon, on the server that members are using.',
      ),
      Choice(
        'mail-when-failed',
        'The moment the night job fails, by email.',
        verdict: Verdict.breaks,
        result: 'She reads it at breakfast, too late.',
        because:
            'Getting access takes a few office hours, and the file is due at ten. The email tells her sooner than the page did, and the deadline is still lost.',
      ),
      Choice(
        'access-before-number',
        'Before she gets a number, if her access is missing.',
        verdict: Verdict.fits,
        result: 'She hears at noon and can fix it that afternoon.',
        because:
            'The lookup is quick enough to do while she waits. A map can still fail at night, so the job must try again and be able to say "failed".',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'waffles-left-at-the-stall',
      story:
          'At a food festival, a volunteer asks a tablet which stall still has waffles. The answer takes about a second. A developer wants to give each question a number, and have the tablet ask for the answer every 2 seconds.',
      facts: [
        'The slowest answer this season took 3 seconds.',
        'Nothing between tablet and server gives up before 30 seconds.',
        'The visitor is standing there, waiting.',
      ],
      question: 'How should the answer reach the tablet?',
      choices: [
        Choice(
          'number-every-question',
          'Give each question a number, and have the tablet ask every 2 seconds.',
          verdict: Verdict.costs,
          result: 'A one second answer now takes two.',
          because:
              'The answer is ready after a second, but the tablet first asks at second 2. Each question also turns into at least two requests.',
        ),
        Choice(
          'one-request-short-wait',
          'In the reply to the one request it sends now.',
          verdict: Verdict.fits,
          result: 'Most answers in a second, and nothing new to build.',
          because:
              'Even the slowest answer arrives 27 seconds before anything would cut it off. Let the tablet give up at 10 seconds, in case it has lost its signal.',
        ),
        Choice(
          'minute-old-list',
          'From a list on the tablet, refreshed once a minute.',
          verdict: Verdict.breaks,
          result: 'The visitor walks to a stall with no waffles.',
          because:
              'The tablet answers at once, from a count that can be a minute old. At lunchtime a minute sells a lot of waffles.',
          onlyIf: 'the last waffles went after the last refresh',
        ),
      ],
    ),
    Scene(
      id: 'subtitles-ready-yet',
      story:
          'Film studios send clips to your company for subtitles. Each studio\'s server gets a job number and asks "Is it ready?" once a minute. Those questions are now most of the requests you get.',
      facts: [
        '30,000 clips are in progress at any time. Each takes 2 to 9 hours.',
        'Studios want a clip within five minutes of it being done.',
        'Every studio has a server that can receive calls. Some restart at night.',
      ],
      question: 'How should a studio learn that a clip is ready?',
      choices: [
        Choice(
          'ask-once-an-hour',
          'Its server asks once an hour instead of once a minute.',
          verdict: Verdict.breaks,
          result: 'Clips lie finished for up to an hour.',
          because:
              'The questions drop from 500 a second to about 8. A clip done at 14:01 may be noticed at 15:00, and studios want it by 14:06.',
        ),
        Choice(
          'one-call-to-studio',
          'You call its server once, when the clip is done, and close the job.',
          verdict: Verdict.breaks,
          result: 'The studio never hears about that clip.',
          because:
              'The call fails and the job is closed all the same. The studio has stopped asking, so nothing brings that clip up again.',
          onlyIf: 'its server is restarting when you call',
        ),
        Choice(
          'servers-for-questions',
          'It keeps asking every minute, and you add enough servers to answer all the questions.',
          verdict: Verdict.costs,
          result: '500 answers a second, nearly all "not yet".',
          because:
              '30,000 questions a minute is 500 a second. A clip that takes 5 hours is asked about 300 times. Studios are served on time, and you pay for it.',
        ),
        Choice(
          'call-until-heard',
          'You call its server when the clip is done, and again until it answers.',
          verdict: Verdict.fits,
          result: 'Usually one call for each clip, on time.',
          because:
              'The 500 questions a second stop. A studio that was restarting gets the next call. It can hear twice about a clip, and the job number tells it so.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Azure: asynchronous request-reply pattern',
      'https://learn.microsoft.com/en-us/azure/architecture/patterns/asynchronous-request-reply',
    ),
    Source(
      'AWS: load balancer idle timeout',
      'https://docs.aws.amazon.com/elasticloadbalancing/latest/application/edit-load-balancer-attributes.html#connection-idle-timeout',
    ),
    Source(
      'nginx: proxy_read_timeout',
      'https://nginx.org/en/docs/http/ngx_http_proxy_module.html#proxy_read_timeout',
    ),
  ],
);
