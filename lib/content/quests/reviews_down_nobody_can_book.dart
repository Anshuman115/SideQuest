import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const reviewsDownNobodyCanBook = Quest(
  title: 'Five hours without a ticket',
  domain: Domain.reliability,
  level: 1,
  concept: gracefulDegradation,
  related: [circuitBreaker, bulkheadPattern],
  scene: Scene(
    id: 'reviews-down-nobody-can-book',
    story:
        'A planetarium sells tickets on one page. It shows the price, the free seats and what visitors thought of the show. One Saturday the page says "Something went wrong" for five hours, and nobody can buy.',
    facts: [
      'The page asks three services: prices, seats and reviews. Only reviews was down.',
      'The page sells for as long as its seat count is above zero. Nothing checks again later.',
      'Weekend shows sell out.',
    ],
    question: 'What should the page do when a service does not answer?',
    choices: [
      Choice(
        'ask-again-then-error',
        'Ask that service twice more, then show the error.',
        verdict: Verdict.breaks,
        result: 'Five hours without a ticket, again.',
        because:
            'Asking again helps when a service stumbles for a moment. This one was down for five hours, and the page still refuses to open without it.',
      ),
      Choice(
        'last-answer-kept',
        'Keep the last answer from each service, and show that.',
        verdict: Verdict.breaks,
        result: 'Fine today. Another day, a full show keeps selling.',
        because:
            'This morning\'s reviews hurt nobody. This morning\'s seat count does, because the page goes on selling seats that have gone.',
        onlyIf: 'the seats service is the one that goes down',
        picture: Holders('If the seats service goes down at 9:00', [
          Holder('Page', [
            'Saved at 9:00: 12 seats free',
            'Still selling at 14:00',
          ], tone: Tone.bad),
          Holder('Hall', ['Sold out since 11:00']),
        ]),
      ),
      Choice(
        'skip-what-failed',
        'Leave out whichever part failed, keep the page open, and sell with the rest.',
        verdict: Verdict.breaks,
        result: 'Works today. Without a seat count, it oversells.',
        because:
            'A page without reviews can sell. A page without a seat count does not know when to stop, and people arrive to find no chair.',
        onlyIf: 'the page loses its seat count',
      ),
      Choice(
        'needed-or-extra',
        'Open without reviews. Without prices or seats, stop selling and say so.',
        verdict: Verdict.fits,
        result: 'Tickets sell all Saturday, without reviews.',
        because:
            'Someone decided beforehand which part a sale can do without. The other two are never guessed.',
        picture: Messages(
          'Saturday, with reviews down',
          actors: ['Page', 'Prices', 'Seats', 'Reviews'],
          signals: [
            Signal(0, 1, 'Price?'),
            Signal(1, 0, '€14'),
            Signal(0, 2, 'Free seats?'),
            Signal(2, 0, '9'),
            Signal(0, 3, 'Reviews?'),
            Signal(3, 0, 'Error', tone: Tone.bad),
            Signal.note(0, 'Sells: €14, 9 seats', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Decide beforehand which parts a page can lose. Drop those, and never guess the ones a sale depends on.',
  limit:
      'If the page waits for reviews and they hang for 30 seconds, so does the sale. Stop waiting after a moment.',
  alternative:
      'Old reviews do no harm. If many visitors read them before buying, show this morning\'s copy instead of an empty space.',
  why: [
    Explanation(
      'How do I sort the parts?',
      'Ask what happens if the visitor never sees it. Without reviews, a few people hesitate. Without a seat count, two families get the same chair.',
    ),
    Explanation(
      'Is it not enough to make reviews more reliable?',
      'It helps, but the sum works against you. Say each service works 99% of the time and they fail independently. A page that needs all three works about 97% of the time. Needing only prices and seats makes it about 98%.',
    ),
    Explanation(
      'How do I know it will work on the day?',
      'Switch reviews off in a test and buy a ticket. Code that runs only during an outage is easy to forget, and a mistake in it can sit there for months.',
    ),
  ],
  twist: Scene(
    id: 'price-service-down-a-morning',
    story:
        'In November the prices service is down for a whole morning. The page says "Sales are paused", as planned. The planetarium asks whether it really had to lose that morning.',
    facts: [
      'The prices service sends an end date with every price.',
      'New prices start on the first of a month.',
      'The seats service worked all morning.',
    ],
    question: 'What should the page do when prices do not answer?',
    choices: [
      Choice(
        'last-price-seen',
        'Sell at the last price it saw, however old that is.',
        verdict: Verdict.breaks,
        result: 'On 1 December it still sells at November\'s price.',
        because:
            'On most mornings the saved price is right. On the first of the month it is wrong, and the page has no way to notice.',
        onlyIf: 'the outage runs into the first of a month',
      ),
      Choice(
        'price-until-its-last-day',
        'Keep a copy of each price, and sell at it until it expires.',
        verdict: Verdict.fits,
        result: 'The morning\'s tickets sell at the right price.',
        because:
            'A price that is valid until 30 November is known to be right on the 12th, whoever is down. After that day, the page pauses sales again.',
        picture: Holders('The page on 12 November', [
          Holder('Saved price', ['€14, ends 30 November'], tone: Tone.good),
          Holder('Prices service', ['Does not answer'], tone: Tone.bad),
          Holder('Seats service', ['9 free']),
        ]),
      ),
      Choice(
        'reserve-price-later',
        'Reserve seats now, and email buyers the price once the service is back.',
        verdict: Verdict.costs,
        result: 'Seats are held. Some are given back unpaid.',
        because:
            'Nobody is charged a wrong price. But the page cannot name one yet, so a seat can be held all morning for someone who then says no.',
        onlyIf: 'some buyers drop out when they see the price',
      ),
      Choice(
        'stay-paused',
        'Stay paused. A price is something you must not guess.',
        verdict: Verdict.costs,
        result: 'No wrong price, and no tickets.',
        because:
            'It is safe, and it gives up a morning of sales. The page already had the right price and knew how long it would stay right.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'volume-stuck-at-account-check',
      story:
          'People set the volume of their hearing aids in a phone app. The maker\'s account server goes down for an afternoon, and the app stops at "Checking your account". In a loud restaurant, nobody can turn the sound down.',
      facts: [
        'The phone reaches the hearing aid over Bluetooth, without the internet.',
        'The account check is there for one paid extra, a wind filter.',
        'Owners already swap tips for getting the filter free.',
      ],
      question: 'What should the app do when it opens?',
      choices: [
        Choice(
          'three-seconds-then-later',
          'Wait 3 seconds for the check, then say "Please try later".',
          verdict: Verdict.breaks,
          result: 'The volume is still out of reach.',
          because:
              'The app gives up sooner on a question it did not need to ask. Changing the volume needs no account.',
        ),
        Choice(
          'unlock-everything',
          'If the check gets no answer, unlock everything, the filter too.',
          verdict: Verdict.costs,
          result: 'Volume works. The filter is free in flight mode.',
          because:
              'Nobody is stuck with the noise. But switching off the internet now unlocks the extra, and that tip will spread.',
        ),
        Choice(
          'two-account-servers',
          'Run the account server in two buildings.',
          verdict: Verdict.breaks,
          result: 'Someone in a cellar bar is still stuck.',
          because:
              'The servers fail less often. A phone without signal cannot reach either of them, and the app still insists.',
          onlyIf: 'the phone is offline or both buildings fail',
        ),
        Choice(
          'volume-first',
          'Open the volume at once. For the filter, trust the last check for 30 days.',
          verdict: Verdict.fits,
          result:
              'The volume goes down. Recent checks still unlock the filter.',
          because:
              'The volume no longer depends on a server. A check from the last 30 days keeps the filter on. Without one, the filter has to wait.',
        ),
      ],
    ),
    Scene(
      id: 'house-with-no-claims',
      story:
          'Before a house is sold, a notary opens a screen with everything registered against it: loans, rights of way, court claims. She tells a buyer that there are no court claims. There is one, for €60,000.',
      facts: [
        'Claims come from the court\'s server, which was down. The screen then leaves that section out.',
        'She works with the other sections all day.',
        'New claims arrive every day. A sale can wait a day.',
      ],
      question: 'What should the screen do when claims cannot be fetched?',
      choices: [
        Choice(
          'last-weeks-claims',
          'Fill the section with the claims saved last week.',
          verdict: Verdict.breaks,
          result: 'A claim from yesterday is missing.',
          because:
              'The section looks complete, so she trusts it. A claim made since last week costs the buyer €60,000.',
          onlyIf: 'the claim was made after the copy was saved',
        ),
        Choice(
          'marked-not-checked',
          'Show the section as "not checked", and block the sale until it is.',
          verdict: Verdict.fits,
          result: 'She keeps working. The sale waits for the court\'s answer.',
          because:
              'An empty space looked like "no claims". Now the screen says what it does not know, and only the step that needs it has to wait.',
        ),
        Choice(
          'whole-screen-error',
          'Show an error in place of the whole screen.',
          verdict: Verdict.costs,
          result: 'No wrong answer, and no work gets done.',
          because:
              'Nobody is misled. But loans and rights of way were fine, and she loses them for as long as the court\'s server is down.',
        ),
        Choice(
          'banner-at-the-top',
          'Show a banner at the top: "Some information may be missing".',
          verdict: Verdict.breaks,
          result: 'She sees a banner, and still says "no claims".',
          because:
              'The banner does not say what is missing. She has no reason to think of claims, because the screen never mentions them.',
          onlyIf: 'she does not guess which part is missing',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'AWS Well-Architected: graceful degradation',
      'https://docs.aws.amazon.com/wellarchitected/latest/reliability-pillar/rel_mitigate_interaction_failure_graceful_degradation.html',
    ),
    Source(
      'Amazon: Avoiding fallback in distributed systems',
      'https://builder.aws.com/content/3EuS9Sakq7L3VLQIF3qzfMfke1Y/avoiding-fallback-in-distributed-systems',
    ),
  ],
);
