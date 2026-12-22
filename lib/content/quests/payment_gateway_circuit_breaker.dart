import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const paymentGatewayCircuitBreaker = Quest(
  title: 'Card trouble stops cash orders',
  domain: Domain.reliability,
  level: 2,
  concept: circuitBreaker,
  related: [gracefulDegradation, bulkheadPattern, retriesAndBackoff],
  scene: Scene(
    id: 'payment-gateway-circuit-breaker',
    story:
        'On a food delivery app, the company that processes cards stops answering. Within seconds, menus stop loading and cash orders fail too. The outage lasts 20 minutes.',
    facts: [
      'Menus, cash orders and card orders share 200 request slots.',
      '100 card orders arrive each second, and each waits up to 30 seconds.',
      'A healthy card company usually answers in 0.2 seconds, and always within 2.',
    ],
    question: 'What keeps menus and cash orders working next time?',
    choices: [
      Choice(
        'shorter-timeout',
        'Give up on the card company after 3 seconds, not 30.',
        verdict: Verdict.breaks,
        result: 'All 200 slots still fill.',
        because:
            '100 orders a second, each waiting 3 seconds, need 300 slots. There are 200, so menus and cash orders still find none free.',
        picture: Bars(
          'Slots needed while the card company is silent',
          unit: 'slots',
          bars: [
            Bar.amount('30 second wait', 3000, tone: Tone.bad),
            Bar.amount('3 second wait', 300, tone: Tone.bad),
          ],
          limit: Limit('Slots you have', 200),
        ),
      ),
      Choice(
        'retry-immediately',
        'Try each failed card payment twice more before giving up.',
        verdict: Verdict.breaks,
        result: 'Each card order holds a slot for 90 seconds.',
        because:
            'Three tries of 30 seconds each. The slots fill just as fast and free up three times more slowly. Every order that gets in calls the struggling card company three times.',
      ),
      Choice(
        'circuit-breaker-fail-fast',
        'Wait 3 seconds at most. After many failures, stop calling for a while.',
        verdict: Verdict.fits,
        result: 'A short stall, then menus and cash orders work.',
        because:
            'Once calls are stopped, a card order gets "cards are down, pay cash" at once and holds no slot. Now and then one real payment is let through as a test.',
        picture: Messages(
          'After enough calls have timed out',
          actors: ['Customer', 'Checkout', 'Card firm'],
          signals: [
            Signal.note(1, 'Stops calling', tone: Tone.good),
            Signal(0, 1, 'Pay by card'),
            Signal(1, 0, 'Cards down, pay cash', tone: Tone.good),
            Signal.note(1, 'Later, one test payment'),
            Signal(0, 1, 'Pay by card'),
            Signal(1, 2, 'Charge'),
            Signal(2, 1, 'Paid', tone: Tone.good),
            Signal.note(1, 'Calls again', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'When something you call keeps failing, stop calling it for a while, answer at once, and test before resuming.',
  limit:
      'Nothing trips until calls have failed. In those first seconds the slots can still fill, unless card calls may only use some of them.',
  alternative:
      'With only a few card orders a second, 3 second waits would never fill 200 slots. A short timeout alone would then be enough.',
  why: [
    Explanation(
      'Should a declined card count as a failure?',
      'No. A decline is a quick, correct answer. Count timeouts, refused connections and server errors. Otherwise a run of bad cards could switch off card payments for everyone.',
    ),
    Explanation(
      'How does it know the card company is back?',
      'After a pause it lets a few calls through. If they succeed, calls resume. If they fail, it waits again. Only those few customers have to wait to find out.',
    ),
    Explanation(
      'Why keep the 3 second wait as well?',
      'The switch stops new calls. A call already waiting keeps its slot until its own timeout ends.',
    ),
    Explanation(
      'What protects the first few seconds?',
      'A cap on how many slots card calls may hold, say 50 of the 200. Menus and cash orders then keep the other 150 whatever the card company does.',
    ),
  ],
  twist: Scene(
    id: 'card-reply-never-came',
    story:
        'During the outage, a card payment got no reply in 3 seconds, so the customer was offered cash. Afterwards, the card company\'s records show that some of those cards were charged.',
    facts: [
      'The card company can look up any payment by your order number.',
      'Lookups also fail until the outage ends.',
      'Customers cancel dinner if it is held for more than 10 minutes.',
    ],
    question: 'What should checkout do when a card payment gets no reply?',
    choices: [
      Choice(
        'mark-failed',
        'Record it as failed and ask the customer to pay cash.',
        verdict: Verdict.breaks,
        result: 'Some customers pay twice, and your records miss it.',
        because:
            'No reply does not mean no charge. Once the record says failed, nothing ever goes back to check it.',
      ),
      Choice(
        'hold-the-food',
        'Hold the food until the card company confirms either way.',
        verdict: Verdict.costs,
        result: 'No double charge, but dinners are cancelled.',
        because:
            'The answer can take 20 minutes. Customers give up after 10, and some of them had not even been charged.',
      ),
      Choice(
        'take-cash-check-later',
        'Record it as unknown, take cash, and later look it up and refund any charge.',
        verdict: Verdict.fits,
        result: 'Dinner leaves now. Double charges are refunded.',
        because:
            'The unknown record is a list of questions to ask when the card company returns. Tell the customer that any card charge will come back.',
        picture: Messages(
          'The open question is written down and closed later',
          actors: ['Customer', 'Checkout', 'Card firm'],
          signals: [
            Signal(1, 2, 'Charge order 812'),
            Signal.note(1, 'No reply: unknown'),
            Signal(1, 0, 'Pay cash for now'),
            Signal.note(2, 'Back after 20 minutes'),
            Signal(1, 2, 'Was 812 charged?'),
            Signal(2, 1, 'Yes'),
            Signal(1, 2, 'Refund 812', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'hotel-weather-box',
      story:
          'A hotel booking site shows the local weather on each room page, from another company. That company goes down for an hour, and room pages start timing out.',
      facts: [
        'Guests can book perfectly well without the weather.',
        'Each page view waits up to 10 seconds for it.',
        'There are request slots to spare for a one second wait, but guests leave slow pages.',
      ],
      question: 'What should the room page do?',
      choices: [
        Choice(
          'one-second-each-view',
          'Ask on every view, but give up after 1 second and hide the box.',
          verdict: Verdict.costs,
          result: 'Pages work, each a second slower.',
          because:
              'Every guest pays that second all hour, waiting on a company that is not answering.',
        ),
        Choice(
          'retry-weather',
          'Ask up to three more times, so fewer pages miss the weather.',
          verdict: Verdict.breaks,
          result: 'Each view can now wait 40 seconds.',
          because:
              'The company is down. Every try waits the full 10 seconds and gets nothing, while the view holds its slot.',
        ),
        Choice(
          'skip-after-failures',
          'Wait 1 second at most. After repeated failures, hide the box without asking, and test now and then.',
          verdict: Verdict.fits,
          result: 'Pages load at normal speed.',
          because:
              'Only the first failures and the odd test wait, one second at most. When a test succeeds, the box comes back without anyone touching the site.',
        ),
      ],
    ),
    Scene(
      id: 'seat-map-restart',
      story:
          'A train app gets seat maps from a small internal server. When that server is overloaded it answers with errors, restarts, and is flattened again by the calls waiting for it.',
      facts: [
        'Passengers can buy a ticket without choosing a seat.',
        'The server recovers within a minute if it gets little traffic.',
        'Nobody is at work overnight.',
      ],
      question: 'What should the app do when errors pile up?',
      choices: [
        Choice(
          'retry-five-times',
          'Retry each seat map call up to five times.',
          verdict: Verdict.breaks,
          result: 'The server gets up to six times the calls.',
          because:
              'The extra calls arrive exactly while it is trying to start, so it goes down again.',
        ),
        Choice(
          'pause-then-test',
          'Stop calling for 30 seconds, then try a few calls before resuming.',
          verdict: Verdict.fits,
          result: 'The server gets room to start, then traffic returns.',
          because:
              'During the pause passengers buy without a seat. A few successful test calls bring seat maps back, at any hour.',
        ),
        Choice(
          'pause-then-resume-all',
          'Stop calling for 30 seconds, then send all traffic back at once.',
          verdict: Verdict.breaks,
          result: 'The full load knocks it over again.',
          because:
              'Nothing checks that the server is up before everyone calls it.',
          onlyIf: 'the server is not ready after 30 seconds',
        ),
        Choice(
          'off-until-engineer',
          'Turn seat maps off until an engineer turns them back on.',
          verdict: Verdict.costs,
          result: 'The server recovers, but seat maps stay off.',
          because:
              'A failure at 2 in the morning leaves passengers without seat choice until someone arrives, long after the server is fine.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Azure Architecture Center: Circuit Breaker pattern',
      'https://learn.microsoft.com/en-us/azure/architecture/patterns/circuit-breaker',
    ),
  ],
);
