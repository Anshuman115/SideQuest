import '../concepts/networking.dart';
import '../picture.dart';
import '../quest.dart';

const areWeThereYetEverySecond = Quest(
  title: 'Case 14, courtroom 3',
  domain: Domain.realTime,
  level: 1,
  concept: serverSentEvents,
  related: [websocketProtocol, idleTimeouts],
  scene: Scene(
    id: 'are-we-there-yet-every-second',
    story:
        'A court has a web page that shows which case is called next, and in which room. People keep it open all morning. The servers struggle with 3,000 requests a second, and almost every answer is "no change".',
    facts: [
      '3,000 people have the page open. Each page asks once a second.',
      'The list changes about twice an hour.',
      'People must see a change within 10 seconds.',
      'Your servers can hold 10,000 quiet connections.',
    ],
    question: 'How should the page learn of a change?',
    choices: [
      Choice(
        'ask-every-five-seconds',
        'It asks every 5 seconds instead of every second.',
        verdict: Verdict.costs,
        result: '600 requests a second, almost all for nothing.',
        because:
            'You change one number and the servers cope. They still answer over 2 million times an hour to pass on two changes.',
        picture: Bars(
          'Requests with 3,000 pages open',
          unit: 'a second',
          bars: [
            Bar.amount('Asking every second', 3000, tone: Tone.bad),
            Bar.amount('Asking every 5 seconds', 600),
          ],
        ),
      ),
      Choice(
        'ask-every-minute',
        'It asks once a minute, and shows the time of its last answer.',
        verdict: Verdict.breaks,
        result: 'Most people see a call too late.',
        because:
            'A page learns of a change up to a minute after it happens, and half a minute on average. The rule is 10 seconds.',
      ),
      Choice(
        'one-long-answer',
        'It asks once. The server never ends its answer, and adds each change.',
        verdict: Verdict.fits,
        result: 'Each change reaches every page at once.',
        because:
            'When case 14 is called, the server writes one line to each page. In between, a short comment every 15 seconds stops the connection being closed as quiet.',
        picture: Messages(
          'One request, and an answer that stays open',
          actors: ['Page', 'Server'],
          signals: [
            Signal(0, 1, 'Show me the list'),
            Signal(1, 0, 'Case 13, courtroom 1'),
            Signal(1, 0, 'Comment, every 15 seconds'),
            Signal(1, 0, 'Case 14, courtroom 3', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'two-way-connection',
        'It opens a WebSocket, and the server sends each change over it.',
        verdict: Verdict.costs,
        result: 'Changes arrive at once, with more code to write.',
        because:
            'It is just as quick. But the page has nothing to send back, and a browser does not reopen a broken WebSocket for you.',
      ),
    ],
  ),
  takeaway:
      'When changes are rare and only go to the page, keep one answer open and write to it when something happens.',
  limit:
      'Every open page holds a connection. Over HTTP/1.1, a browser allows about six to one site, so a seventh tab gets nothing.',
  alternative:
      'If people can wait a minute, ask once a minute. Those are ordinary requests, so no proxy needs special settings.',
  why: [
    Explanation(
      'What does the browser do for me?',
      'Its EventSource makes the request and hands you each message. If the connection breaks, it connects again by itself after a few seconds. With a WebSocket, you write that part.',
    ),
    Explanation(
      'Are the comments not as bad as asking?',
      'They cost far less. 3,000 pages with a comment every 15 seconds make 200 tiny writes a second. No request comes in and nothing is looked up. The HTML standard suggests this rhythm, and browsers ignore the comments.',
    ),
    Explanation(
      'Why does it work on my laptop and stall in production?',
      'A proxy may collect the answer and pass it on in large blocks. nginx does this by default, so each change waits there until a block is full. Turn off proxy_buffering for that address.',
    ),
  ],
  twist: Scene(
    id: 'phone-in-the-court-archive',
    story:
        'A woman goes down to the court archive in the basement and loses her signal for a minute. Case 14 is called while she is there. Her phone connects again, and the page still says case 13.',
    facts: [
      'The full list is about 2 KB.',
      'People only care about the list as it is now.',
      'A change still has to show within 10 seconds.',
    ],
    question: 'What should happen when a page connects again?',
    choices: [
      Choice(
        'carry-on-with-next',
        'The server carries on with the next change, as on any open stream.',
        verdict: Verdict.breaks,
        result: 'She reads "case 13" until the next change.',
        because:
            'The next change may be half an hour away. The server does not know that she missed one.',
        picture: Messages(
          'Case 14 is called while she is in the basement',
          actors: ['Page', 'Server'],
          signals: [
            Signal(1, 0, 'Case 13, courtroom 1'),
            Signal.lost(1, 0, 'Case 14, courtroom 3'),
            Signal(0, 1, 'I am back'),
            Signal.note(0, 'Still shows case 13', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'full-list-on-connect',
        'The server sends the full list first, then any later changes.',
        verdict: Verdict.fits,
        result: 'She sees case 14 as soon as it connects.',
        because:
            'It does not matter what she missed or for how long. 2 KB puts every page right, and a new page starts the same way.',
      ),
      Choice(
        'replay-missed-changes',
        'The server keeps numbered changes, and sends the ones she missed.',
        verdict: Verdict.costs,
        result: 'She is up to date, after more work.',
        because:
            'The server must store old changes, and the page must apply them in turn. All that work rebuilds a list of 2 KB.',
      ),
      Choice(
        'also-ask-each-minute',
        'The page also asks for the full list once a minute.',
        verdict: Verdict.breaks,
        result: 'She can be a minute behind.',
        because:
            'A page that has just come back may have to wait for its next question. That is too long for the 10 second rule.',
        onlyIf: 'her phone connects just after its last question',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'crane-faults-unsigned',
      story:
          'Staff at a container port watch a page that shows each crane fault as the server streams it. Someone must sign off every fault. After a short Wi-Fi failure, two faults were never signed.',
      facts: [
        'The page connects again by itself. Then only new faults arrive.',
        'A night shift has about 400 faults.',
        'The server keeps them all in its database.',
      ],
      question: 'What should the server send when a page connects again?',
      choices: [
        Choice(
          'newest-fault-first',
          'The newest fault, so the page shows the latest state.',
          verdict: Verdict.breaks,
          result: 'One of the two faults is still missing.',
          because:
              'Two faults came while the page was offline, and only one of them is the newest. Both need a signature.',
        ),
        Choice(
          'faults-after-last-number',
          'Every fault after the last number that page received.',
          verdict: Verdict.fits,
          result: 'Both faults appear, and nothing twice.',
          because:
              'Give each fault its number as the message ID. The browser sends the last one back when it reconnects, and the server reads on from there.',
        ),
        Choice(
          'whole-night-again',
          "The whole night's faults, from the first one.",
          verdict: Verdict.costs,
          result: 'Nothing is missed. Hundreds of faults arrive again.',
          because:
              'Every short failure sends up to 400 faults again, and the page has to work out which ones it already shows.',
        ),
        Choice(
          'gap-warning',
          'A warning that the page was offline for a while.',
          verdict: Verdict.breaks,
          result: 'Staff know of a gap. The faults stay unsigned.',
          because:
              'Someone would still have to search the database by hand for what happened in those minutes.',
        ),
      ],
    ),
    Scene(
      id: 'two-pens-one-worksheet',
      story:
          "In an online maths lesson, teacher and pupil draw on the same worksheet. The teacher's marks reach the pupil smoothly, down a stream that his page keeps open. His own go up only when he lifts the pen, and the teacher wants to see them grow.",
      facts: [
        'A moving pen gives 30 positions a second.',
        'A mark should show on the other side within 200 ms.',
        'Both often draw at the same time.',
      ],
      question: "How should the pupil's marks travel?",
      choices: [
        Choice(
          'one-request-each-second',
          'In one request a second, with 30 positions in it.',
          verdict: Verdict.breaks,
          result: 'His lines grow in jumps, up to a second late.',
          because:
              'The first position in each request has already waited a whole second. The limit is 200 ms.',
        ),
        Choice(
          'ten-requests-each-second',
          'In ten requests a second, with three positions in each.',
          verdict: Verdict.costs,
          result: 'Smooth enough, once you sort the requests.',
          because:
              'It meets the 200 ms on a quick link. Requests sent this close together can arrive out of order, so you must number them and put them right.',
        ),
        Choice(
          'second-open-stream',
          'Through a second open stream, like the one his page receives on.',
          verdict: Verdict.breaks,
          result: 'Nothing goes up.',
          because:
              'That kind of stream only carries messages from the server to the browser. His browser would be listening twice.',
        ),
        Choice(
          'socket-for-both-pens',
          'Over one WebSocket that carries both pens.',
          verdict: Verdict.fits,
          result: 'Each position goes out as he draws it.',
          because:
              'Both sides send all the time here. One connection carries both directions, and his positions arrive in the order he drew them.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'HTML standard: server-sent events',
      'https://html.spec.whatwg.org/multipage/server-sent-events.html',
    ),
    Source(
      'nginx: proxy_buffering holds answers back',
      'https://nginx.org/en/docs/http/ngx_http_proxy_module.html#proxy_buffering',
    ),
    Source(
      'MDN: EventSource and its connection limit',
      'https://developer.mozilla.org/en-US/docs/Web/API/EventSource',
    ),
  ],
);
