import '../concepts/messaging.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const pushNotificationFanoutStorm = Quest(
  title: 'Fifty million alerts, one minute',
  domain: Domain.queues,
  level: 2,
  concept: messageQueue,
  related: [backpressure, retriesAndBackoff],
  scene: Scene(
    id: 'push-notification-fanout-storm',
    story:
        'A shopping app opens its big sale at 8 pm. Marketing wants all 50 million phones told within one minute. In a rehearsal the servers sent as fast as they could, and most sends came back refused.',
    facts: [
      'The push service accepts 600,000 messages a minute from your app.',
      'It copies a group message to about 10,000 phones a second.',
      'The sale is tomorrow, too soon to get a much higher limit.',
      'Phones may get the alert early if it says "Sale opens at 8 pm".',
    ],
    question: 'How do you get everyone told?',
    choices: [
      Choice(
        'ten-times-servers',
        'Run ten times more servers, and start sending at 7:30.',
        verdict: Verdict.breaks,
        result: 'Only 18 million are accepted by 8.',
        because:
            'The limit belongs to your app, not to each server. Thirty minutes at 600,000 is 18 million, however many servers send.',
        picture: Bars(
          'Alerts accepted between 7:30 and 8',
          unit: 'million',
          bars: [Bar.amount('Ten times the servers', 18, tone: Tone.bad)],
          limit: Limit('Phones to tell', 50),
        ),
      ),
      Choice(
        'retry-at-once',
        'At 8 pm send everything, and retry each refusal at once until accepted.',
        verdict: Verdict.breaks,
        result: 'A storm of refusals. The last hear after 9.',
        because:
            'Retrying does not raise the limit. 50 million at 600,000 a minute takes at least 83 minutes, and hammering the service only adds refused calls.',
      ),
      Choice(
        'one-group-message',
        'At 8 pm, send one message to a group every phone has joined.',
        verdict: Verdict.breaks,
        result: 'The last phones hear around 9:20.',
        because:
            'One request is not one delivery. Copying it to 50 million phones takes 83 minutes, and you cannot raise the pace.',
        picture: Bars(
          'One request, still 50 million deliveries',
          unit: 'min after 8 pm',
          bars: [Bar('Copying to every phone', 0, 83, tone: Tone.bad)],
          limit: Limit('Marketing wants', 1),
        ),
      ),
      Choice(
        'queue-from-six',
        'Queue all the sends, and release them steadily from 6 pm.',
        verdict: Verdict.fits,
        result: 'All 50 million are handed over by 8.',
        because:
            'Two hours means about 420,000 a minute, safely under the limit. A refused send goes back in the queue and waits its turn.',
        picture: Bars(
          'Sending spread across two hours',
          unit: 'min after 6 pm',
          bars: [Bar('About 420,000 a minute', 0, 120, tone: Tone.good)],
          limit: Limit('Sale opens', 120),
        ),
      ),
    ],
  ),
  takeaway:
      'When the receiver sets the speed, work out how long the job takes, then queue it and start early enough.',
  limit:
      'A send the service accepts is not an alert anyone has seen. A phone that is off or out of signal gets it later, or never.',
  alternative:
      'If you never need to resend to single phones, one group message sent at 6 pm is less work. The last phones hear by about 7:30.',
  why: [
    Explanation(
      'Can you not ask for a higher limit?',
      'Sometimes. Firebase allows ordinary requests of up to 25% more. For a big event it wants 15 days of notice, or 30 above 18 million a minute, and may still say no. One minute would need 50 million a minute.',
    ),
    Explanation(
      'Why put the sends in a queue at all?',
      'A loop in one program loses its place when it crashes. Here each batch stays in the queue until it is accepted, so another server carries on. A few phones in a half-done batch may hear twice.',
    ),
    Explanation(
      'Why not run at the full 600,000?',
      'Order updates and sign-in codes share that limit, and retries need room too. Firebase also asks senders not to use up each minute\'s allowance the moment it opens.',
    ),
  ],
  twist: Scene(
    id: 'rider-alert-behind-the-sale',
    story:
        'At 6 pm you put all 50 million sale alerts in one queue. At 6:30, a customer\'s "Your rider is outside" alert joins the back of it. Her food waits at the door.',
    facts: [
      'All alerts share the limit of 600,000 a minute.',
      'The sale alerts leave at 420,000 a minute.',
      'Rider and sign-in alerts number a few thousand a minute.',
    ],
    question: 'How do you get urgent alerts out on time?',
    choices: [
      Choice(
        'faster-sale',
        'Send the sale queue at the full 600,000 a minute to empty it sooner.',
        verdict: Verdict.breaks,
        result: 'Her alert still takes about an hour.',
        because:
            'About 37 million sale alerts are ahead of hers. Even at full speed that is an hour, and there is no room left for retries.',
      ),
      Choice(
        'own-queue',
        'Give urgent alerts their own queue, and keep part of the limit free.',
        verdict: Verdict.fits,
        result: 'Her alert leaves within seconds.',
        because:
            'Nothing urgent waits behind the sale. The sale leaves 180,000 a minute spare, far more than urgent alerts need.',
        picture: Holders('Two queues sharing one limit', [
          Holder('Sale queue', ['Millions waiting', '420,000 a minute']),
          Holder('Urgent queue', [
            'A few thousand a minute',
            'Sent straight away',
          ], tone: Tone.good),
        ]),
      ),
      Choice(
        'send-directly',
        'Send urgent alerts straight from the order server, with no queue.',
        verdict: Verdict.costs,
        result: 'Fast, until a failed send is lost.',
        because:
            'There is room under the limit, so most arrive at once. But nothing holds on to a failed send for another try.',
        onlyIf: 'a send is refused or the server crashes',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'clinic-reminders-half-sent',
      story:
          'A clinic texts 30,000 appointment reminders each evening from a program on one computer. Tonight the computer restarted halfway. Nobody knows who was texted.',
      facts: [
        'The text service accepts 10 messages a second.',
        'Reminders may take up to two hours to go out.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'run-from-start',
          'After a restart, run the program again from the start.',
          verdict: Verdict.breaks,
          result: 'Thousands of patients get two texts.',
          because:
              'The program has no record of what it sent, so it begins with patients who already have their reminder.',
        ),
        Choice(
          'faster-computer',
          'Use a bigger computer that sends 100 texts a second.',
          verdict: Verdict.breaks,
          result: 'Nine texts in ten are refused.',
          because:
              'The service sets the speed at 10 a second. A shorter run is also not a safe one, since it can still stop halfway.',
        ),
        Choice(
          'queue-each-reminder',
          'Queue the reminders on disk, and delete each once accepted.',
          verdict: Verdict.fits,
          result: 'After a restart, sending carries on.',
          because:
              'What is left in the queue is what is left to send. At 10 a second the job takes 50 minutes. A text in flight during a crash may go twice.',
        ),
      ],
    ),
    Scene(
      id: 'recipe-photo-rush',
      story:
          'A recipe site shrinks each uploaded photo before replying. Every Sunday just after 6 pm, uploads fail. The rest of the week the two servers are almost idle.',
      facts: [
        'From 6:00 to 6:10, 300 uploads arrive each minute. The servers can shrink 100 a minute.',
        'A photo may appear on the page half an hour late.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'wait-five-minutes',
          'Let each upload wait up to five minutes for its reply.',
          verdict: Verdict.breaks,
          result: 'Uploads still fail, only later.',
          because:
              'Photos arrive three times as fast as they are shrunk. From about 6:03 a new photo would wait more than five minutes, so its upload fails.',
        ),
        Choice(
          'save-then-shrink',
          'Save the photo, reply at once, and shrink it from a queue.',
          verdict: Verdict.fits,
          result: 'No failures. Every photo is done by 6:30.',
          because:
              'The rush ends, so the queue can empty. The 2,000 extra photos take the two servers 20 minutes after 6:10.',
        ),
        Choice(
          'six-servers',
          'Run six servers all week instead of two.',
          verdict: Verdict.costs,
          result: 'No failures. You pay for idle machines.',
          because:
              'Six servers shrink 300 a minute, enough for the rush. Four of them have nothing to do for the rest of the week.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Firebase Cloud Messaging: throttling and quotas',
      'https://firebase.google.com/docs/cloud-messaging/throttling-and-quotas',
    ),
    Source(
      'Firebase Cloud Messaging: topic messaging limits',
      'https://firebase.google.com/docs/cloud-messaging/topic-messaging',
    ),
  ],
);
