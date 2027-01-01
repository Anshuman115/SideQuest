import '../concepts/messaging.dart';
import '../concepts/scalability.dart';
import '../picture.dart';
import '../quest.dart';

const moreServersSameQueue = Quest(
  title: 'Eight percent busy, twenty minutes late',
  domain: Domain.reliability,
  level: 2,
  concept: autoscaling,
  related: [horizontalScaling, messageQueue, backpressure],
  scene: Scene(
    id: 'more-servers-same-queue',
    story:
        'A passport photo site has each photo checked against the official rules. One Saturday, people wait 20 minutes for an answer that usually takes five seconds. The site is set to add servers when they get busy. It stayed at four.',
    facts: [
      'The rule adds servers above 60% CPU. All Saturday CPU sat at 8%, or 40% in the hourly virus scan.',
      'A photo takes 5 seconds, nearly all of it waiting for a government service.',
      'That service takes at most 10 photos at a time from each server.',
      'On Saturdays 20 photos arrive a second. On other days four servers are plenty.',
    ],
    question: 'What do you change?',
    choices: [
      Choice(
        'lower-cpu-line',
        'Add servers above 6% CPU instead of 60%.',
        verdict: Verdict.costs,
        result: 'The queue clears. The virus scan adds servers too.',
        because:
            'CPU passes 6% in the rush. It also passes 6% in every hourly scan, all through the night, when nobody is waiting.',
        picture: Bars(
          'What the CPU number shows',
          unit: '% CPU',
          bars: [
            Bar.amount('Saturday, 20 minutes late', 8),
            Bar.amount('Virus scan, nobody waiting', 40, tone: Tone.bad),
          ],
          limit: Limit('Adds servers above', 6),
        ),
      ),
      Choice(
        'forty-photos-each',
        'Let each server work on 40 photos at once instead of 10.',
        verdict: Verdict.breaks,
        result: 'The service refuses 30 of every 40.',
        because:
            'It takes 10 at a time from each server. Four servers still finish 8 photos a second while 20 arrive.',
      ),
      Choice(
        'waiting-per-server',
        'Add servers when more than 120 photos are waiting for each one.',
        verdict: Verdict.fits,
        result: 'New servers are on their way within a minute.',
        because:
            'A server finishes 2 photos a second, so 120 waiting means one minute. With 20 arriving and 8 leaving, the queue gets there in 40 seconds.',
        picture: Bars(
          'After the Saturday rush begins, with four servers',
          unit: 'waiting for each',
          bars: [
            Bar.amount('After 10 seconds', 30),
            Bar.amount('After 20 seconds', 60),
            Bar.amount('After 40 seconds', 120, tone: Tone.good),
          ],
          limit: Limit('Adds servers above', 120),
        ),
      ),
      Choice(
        'always-twelve',
        'Turn the rule off and run 12 servers every day.',
        verdict: Verdict.costs,
        result: 'No queue. Eight servers idle six days a week.',
        because:
            '12 servers finish 24 photos a second, enough for Saturday. You pay three times the bill on every other day.',
      ),
    ],
  ),
  takeaway:
      'Add servers by the work waiting for each one. A server that is only waiting looks idle on a CPU graph.',
  limit:
      'New servers take time to start. If the rush is over before they are up, they help nobody.',
  alternative:
      'If the service had no limit for each server, you would first let every server take more photos at once. At 8% CPU that is cheaper than new servers, as long as memory allows it.',
  why: [
    Explanation(
      'How can a server be full at 8% CPU?',
      'It has ten places, and all ten hold a photo that is waiting for an answer. Waiting uses almost no CPU. Slow databases and payment companies have the same effect.',
    ),
    Explanation(
      'Where does 120 come from?',
      'You decide how long people may wait. Say one minute. One server finishes 2 photos a second, and 60 times 2 is 120. AWS describes the same sum for servers that work through a queue.',
    ),
    Explanation(
      'Why divide by the number of servers?',
      '480 photos waiting is a minute of work for four servers and 20 seconds of work for twelve. The total alone cannot tell the two apart, so the rule would keep adding servers.',
    ),
  ],
  twist: Scene(
    id: 'forty-servers-no-photos',
    story:
        'The new rule works for weeks. On the last Saturday before the holidays, 60 photos arrive a second. The site keeps adding servers. Soon it has 40, and not one photo is being checked.',
    facts: [
      'The service also limits each company to 200 photos in progress. Above that, it blocks you for ten minutes.',
      'Each server still has 10 photos in progress, for 5 seconds each.',
      'The rush lasts about an hour.',
      'Most people do not mind if the answer comes an hour later.',
    ],
    question: 'What do you change?',
    choices: [
      Choice(
        'retry-when-blocked',
        'Have servers wait out the ten minutes, then carry on.',
        verdict: Verdict.breaks,
        result: 'Blocked again, seconds after it ends.',
        because:
            '40 servers put 400 photos in progress again. By then the queue is longer, so the rule asks for even more servers.',
      ),
      Choice(
        'stop-at-twenty',
        'Never go above 20 servers, and email each person when their photo is done.',
        verdict: Verdict.fits,
        result: '40 photos a second, without a block.',
        because:
            '20 servers have 200 photos in progress, the most allowed. When the rush ends after an hour, 72,000 are waiting. They clear in 30 minutes.',
        picture: Bars(
          'Photos in progress at the service',
          unit: 'photos',
          bars: [
            Bar.amount('4 servers', 40),
            Bar.amount('20 servers', 200, tone: Tone.good),
            Bar.amount('40 servers', 400, tone: Tone.bad),
          ],
          limit: Limit('Blocked above', 200),
        ),
      ),
      Choice(
        'five-photos-each',
        'Never go above 40 servers, and have each work on 5 photos at once.',
        verdict: Verdict.costs,
        result: '40 photos a second, from twice the servers.',
        because:
            '40 times 5 is 200, so you are not blocked. 20 servers with 10 photos each do the same work for half the bill.',
      ),
      Choice(
        'turn-photos-away',
        'Stop at 20 servers, and refuse new photos while the queue is long.',
        verdict: Verdict.costs,
        result: 'No block. One customer in three is sent away.',
        because:
            '60 arrive and 40 can be checked, so 20 people a second must try again later. Most of them would have waited for an email.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'puzzle-event-saw-teeth',
      story:
          'A puzzle game runs an all-day event with a new puzzle every ten minutes. The first three minutes of every puzzle are slow. A graph of running servers looks like the teeth of a saw.',
      facts: [
        'Players are busy for five minutes after each new puzzle, then it goes quiet.',
        'A new server takes three minutes to start.',
        'The site adds servers above 60% CPU. It removes any that the last minute did not need.',
        'The event ends at 22:00. Nights are quiet.',
      ],
      question: 'How do you stop the slow starts?',
      choices: [
        Choice(
          'add-at-forty',
          'Add servers above 40% CPU instead of 60%.',
          verdict: Verdict.breaks,
          result: 'Each puzzle still opens slowly.',
          because:
              'The rule fires a little sooner, but a server still needs three minutes. By the next puzzle it has been removed again.',
        ),
        Choice(
          'look-back-fifteen',
          'Remove only servers that the last 15 minutes did not need.',
          verdict: Verdict.fits,
          result: 'Only the first puzzle of the day is slow.',
          because:
              'The last 15 minutes always hold a rush while the event runs, so its servers stay for the next one. After 22:00 they go.',
        ),
        Choice(
          'check-every-ten-seconds',
          'Check CPU every ten seconds instead of once a minute.',
          verdict: Verdict.breaks,
          result: 'It saves less than a minute.',
          because:
              'Seeing the rush sooner does not make a server start sooner. Players still wait three minutes for it.',
        ),
        Choice(
          'largest-count-always',
          'Switch the rule off, and keep the peak number of servers running.',
          verdict: Verdict.costs,
          result: 'Every puzzle is fast. The nights are paid for.',
          because:
              'It fixes the event. Unless somebody remembers to undo it, all those servers also run through every quiet night.',
        ),
      ],
    ),
    Scene(
      id: 'customs-papers-miss-ferry',
      story:
          'A ferry company has software read the customs papers of each truck. It starts one server for every 50 documents waiting. Last night 40 documents waited, one server ran, and trucks missed the boat.',
      facts: [
        'Last night\'s documents had 800 pages each. Two is normal.',
        'A server reads 100 pages a minute. Several can share a document.',
        'Papers must be read within 30 minutes. A new server takes two minutes to start.',
        'Once started, servers run until nothing is waiting.',
      ],
      question: 'How should the number of servers be set?',
      choices: [
        Choice(
          'one-for-ten-documents',
          'One server for every 10 documents waiting.',
          verdict: Verdict.breaks,
          result: 'Four servers. They need 80 minutes.',
          because:
              '40 documents of 800 pages are 32,000 pages. Four servers read 400 a minute.',
        ),
        Choice(
          'one-more-each-five-minutes',
          'One more server every five minutes, for as long as anything is waiting.',
          verdict: Verdict.breaks,
          result: 'It takes about 55 minutes.',
          because:
              'After half an hour, six servers are running and about a third of the pages are read. The boat has left.',
        ),
        Choice(
          'one-for-pages',
          'One server for every 2,500 pages waiting.',
          verdict: Verdict.fits,
          result: '13 servers. Everything is read in 27 minutes.',
          because:
              '32,000 pages divided by 2,500 is just under 13. Together they read 1,300 pages a minute, which takes 25 minutes, plus two to start.',
        ),
        Choice(
          'thirty-every-night',
          'Thirty servers every night, whatever is waiting.',
          verdict: Verdict.costs,
          result: 'Trucks board. Most nights 29 servers do nothing.',
          because:
              'Last night they would have needed 11 minutes. A normal night has 80 pages in 40 documents, which one server reads in under a minute.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'AWS: scaling on the backlog for each server',
      'https://docs.aws.amazon.com/autoscaling/ec2/userguide/as-using-sqs-queue.html',
    ),
    Source(
      'Kubernetes: horizontal pod autoscaling',
      'https://kubernetes.io/docs/concepts/workloads/autoscaling/horizontal-pod-autoscale/',
    ),
  ],
);
