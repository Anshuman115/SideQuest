import '../concepts/architecture.dart';
import '../concepts/messaging.dart';
import '../picture.dart';
import '../quest.dart';

const signupWaitsForSixServices = Quest(
  title: 'Nine seconds to enter a film',
  domain: Domain.queues,
  level: 2,
  concept: eventDrivenArchitecture,
  related: [transactionalOutbox, messageQueue, microservices],
  scene: Scene(
    id: 'signup-waits-for-six-services',
    story:
        'A filmmaker submits a film to a festival. One after another, the server charges £30, saves the entry, emails a receipt, updates search, tells the jury app and fills a sponsor report. That takes nine seconds. On Sunday the jury app was down, and every filmmaker got an error.',
    facts: [
      'Charging and saving take one second together.',
      'The page only has to say "Entered". The other four steps may take an hour.',
      'Two more teams want to hear about entries next month.',
    ],
    question: 'What should happen when someone taps Submit?',
    choices: [
      Choice(
        'call-all-at-once',
        'Charge and save, then call the other four at the same time.',
        verdict: Verdict.breaks,
        result: 'Faster, but one service can still stop entries.',
        because:
            'The page now waits for the slowest of the four instead of all in turn. It still waits for every one of them to answer.',
        onlyIf: 'one of the four is down',
        picture: Messages(
          'Another Sunday with the jury app down',
          actors: ['Page', 'Server', 'Jury app'],
          signals: [
            Signal(0, 1, 'Submit'),
            Signal.note(1, 'Charges £30 and saves'),
            Signal.lost(1, 2, 'New entry'),
            Signal.note(1, 'Waits, then gives up', tone: Tone.bad),
            Signal(1, 0, 'Something went wrong', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'reply-before-all',
        'Show "Entered" at once, and do all six steps afterwards.',
        verdict: Verdict.breaks,
        result: 'It says "Entered", and the card was refused.',
        because:
            'By the time the bank answers, the filmmaker has closed the page and believes the film is in.',
        onlyIf: 'the bank refuses the card',
      ),
      Choice(
        'one-job-per-service',
        'Charge, save and reply. Put a job in a queue for each of the four.',
        verdict: Verdict.costs,
        result: 'One second. Each new team means a code change.',
        because:
            'Jobs for the jury app wait until it is back. But the submit code names every service, and next month it has to name two more.',
      ),
      Choice(
        'announce-the-entry',
        'Charge, save and reply. Announce the entry once, for any service to pick up.',
        verdict: Verdict.fits,
        result: 'One second, and Sunday\'s entries go through.',
        because:
            'The jury app catches up when it is back. The two new teams listen for the same announcement, and the submit code does not change.',
        picture: Messages(
          'The same Sunday, with one announcement',
          actors: ['Page', 'Server', 'Broker', 'Jury app'],
          signals: [
            Signal(0, 1, 'Submit'),
            Signal.note(1, 'Charges £30 and saves'),
            Signal(1, 2, 'New entry 4417'),
            Signal(1, 0, 'Entered', tone: Tone.good),
            Signal.note(2, 'Holds it, app is down'),
            Signal.note(3, 'Is back on Monday'),
            Signal(2, 3, 'New entry 4417', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Before you reply, do only what the reply promises. Announce what happened, and let the rest react later.',
  limit:
      'If the server crashes after saving and before announcing, nobody reacts. Save the announcement in the same transaction as the entry, and send it from there.',
  alternative:
      'With one or two quick services and no new teams coming, call them in turn. The code shows every step in order, and there is no broker to run.',
  why: [
    Explanation(
      'How do I choose what comes before the reply?',
      'Read the page as a promise. "Entered" promises that the money is taken and the entry is stored. A receipt that comes two minutes later breaks no promise.',
    ),
    Explanation(
      'What gets harder?',
      'No single file lists what happens after an entry. Martin Fowler warns that you may only find out by watching it run. Put the entry number in every service\'s logs, so you can follow one film.',
    ),
    Explanation(
      'Can a filmmaker get two receipts?',
      'Yes. Most brokers can deliver a message again after a crash. The receipt service should remember which entry numbers it has handled.',
    ),
  ],
  twist: Scene(
    id: 'film-too-long',
    story:
        'A short film may last 40 minutes at most. The jury app checks this when it picks up an entry, sometimes an hour later. This week 25 filmmakers paid, saw "Entered", and were then turned away.',
    facts: [
      'The film file is uploaded before Submit. Reading its length takes a tenth of a second.',
      'Many people enter in the last hour before the deadline.',
    ],
    question: 'How should films that are too long be stopped?',
    choices: [
      Choice(
        'refund-too-long',
        'Keep the check in the jury app, and refund the £30 for films that fail.',
        verdict: Verdict.breaks,
        result: 'Paid, told "Entered", and turned away, as before.',
        because:
            'The £30 comes back up to an hour later. For anyone who entered in the last hour, there is no time left to send a shorter cut.',
      ),
      Choice(
        'submit-calls-jury',
        'Have Submit wait for the jury app\'s check before it charges the card.',
        verdict: Verdict.breaks,
        result: 'The next Sunday like that one stops all entries.',
        because:
            'The answer comes in time, but the page depends on the jury app again.',
        onlyIf: 'the jury app is down',
      ),
      Choice(
        'read-length-in-submit',
        'Have the submit code read the file before it charges the card.',
        verdict: Verdict.fits,
        result: '"Too long", at once and with no charge.',
        because:
            'This check decides if the entry may exist, so it belongs before the reply. The file is already there, and no other service has to be up.',
      ),
      Choice(
        'show-checking',
        'Show "Checking" until the jury app has looked, then email the answer.',
        verdict: Verdict.costs,
        result: 'No false promise, and up to an hour of waiting.',
        because:
            'The page is honest now. A filmmaker whose film is too long still learns it when the deadline may be gone.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'rescue-callout-not-ringing',
      story:
          'A mountain rescue leader taps Call Out. The app announces the callout, and an alert service picks it up and rings 30 volunteers. The screen says "Sent". Last night the alert service was down, and for 20 minutes nobody knew.',
      facts: [
        'If the phones cannot ring, she can call the team by radio.',
        'She has to know within ten seconds.',
        'The weather and map services also react to a callout, and may be late.',
      ],
      question: 'How should Call Out start the ringing?',
      choices: [
        Choice(
          'standby-alert-service',
          'Keep a standby alert service in another building, ready to take over from the first.',
          verdict: Verdict.breaks,
          result: 'It fails less often. The screen still says "Sent".',
          because:
              'The screen knows only that the announcement left. It cannot tell her that nothing is ringing.',
          onlyIf: 'both are down or cannot reach the phone network',
        ),
        Choice(
          'wait-for-ringing',
          'Have the alert service announce "ringing", and warn her if that is late.',
          verdict: Verdict.costs,
          result: 'She knows within ten seconds.',
          because:
              'The app now sends, starts a timer, listens and matches the answer to the callout. That is a direct call rebuilt from two announcements.',
        ),
        Choice(
          'call-alert-directly',
          'Call the alert service and show its answer. Announce the callout for the others.',
          verdict: Verdict.fits,
          result: '"Ringing", or "Use the radio".',
          because:
              'She needs this answer to choose her next step, so the app asks for it. If nothing comes back in ten seconds, it tells her to use the radio.',
        ),
        Choice(
          'repeat-announcement',
          'Repeat the announcement every minute until a volunteer accepts.',
          verdict: Verdict.breaks,
          result: 'Nothing rings, and she is not told.',
          because:
              'Each repeat waits for the same service that is down. She reaches for the radio only when she starts to wonder.',
        ),
      ],
    ),
    Scene(
      id: 'auction-night-questions',
      story:
          'An auction house announces "lot 212 sold", with only the lot number. Nine services hear it, and each asks the sales service for the price and buyer. At 9 pm 3,000 online lots close together, and the sales service is swamped for over two minutes.',
      facts: [
        'The sales service can handle 200 calls a second, in or out.',
        'A closed lot\'s price and buyer never change.',
        'Buyers are promised an invoice within a minute.',
      ],
      question: 'What takes the load off the sales service?',
      choices: [
        Choice(
          'random-wait',
          'Have each service wait a random time, up to five minutes, before it asks.',
          verdict: Verdict.breaks,
          result: 'Sales copes. Four invoices in five are late.',
          because:
              '27,000 questions over 300 seconds is 90 a second, well within 200. But only a fifth of the waits are under a minute.',
        ),
        Choice(
          'sales-calls-nine',
          'Have the sales service call each of the nine with the price and buyer.',
          verdict: Verdict.breaks,
          result: 'Sales makes 27,000 calls instead.',
          because:
              'At 200 a second, that takes the same two minutes. Sales also has to try again whenever one of the nine is down.',
        ),
        Choice(
          'details-in-announcement',
          'Put the price and the buyer in the announcement, next to the lot number.',
          verdict: Verdict.fits,
          result: 'Nobody has to ask.',
          because:
              'Each service gets what it needs in the message. A closed lot does not change, so no copy goes out of date.',
        ),
        Choice(
          'three-times-sales',
          'Run three times as many sales servers on auction nights.',
          verdict: Verdict.costs,
          result: 'All answered in 45 seconds, at triple the price.',
          because:
              '27,000 questions at 600 a second takes 45 seconds. A tenth service would add 3,000 more.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Martin Fowler: What do you mean by "Event-Driven"?',
      'https://martinfowler.com/articles/201701-event-driven.html',
    ),
    Source(
      'Microsoft: event-driven architecture style',
      'https://learn.microsoft.com/en-us/azure/architecture/guide/architecture-styles/event-driven',
    ),
    Source(
      'Chris Richardson: transactional outbox',
      'https://microservices.io/patterns/data/transactional-outbox.html',
    ),
  ],
);
