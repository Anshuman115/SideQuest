import '../concepts/architecture.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const adAuctionLatencyBudget = Quest(
  title: 'The bid that arrives late',
  domain: Domain.realTime,
  level: 3,
  concept: sealedBidAuction,
  related: [deadlinePropagation, tailLatency],
  scene: Scene(
    id: 'ad-auction-latency-budget',
    story:
        'A reader opens an article in your news app. Your server asks five advertisers at once what they will bid to show an ad. Four answer within 60 ms. The fifth usually does too, but one time in ten takes 900 ms.',
    facts: [
      'The app leaves the space empty if your server takes over 100 ms.',
      'Picking a winner and sending its ad back takes 10 ms.',
      'The fifth advertiser often bids the most.',
      'A bid is for one reader and one page view.',
    ],
    question: 'How do you run each sale?',
    choices: [
      Choice(
        'wait-for-all-bidders',
        'Wait for all five, so the highest bid always wins.',
        verdict: Verdict.breaks,
        result: 'One page view in ten gets no ad.',
        because:
            'Your server holds four bids and keeps waiting for the fifth. At 100 ms the app gives up. The winner you pick after that is never shown.',
        picture: Bars(
          'A page view where the fifth is slow',
          unit: 'ms',
          bars: [
            Bar.amount('Four bids are in', 60),
            Bar.amount('Fifth bid is in', 900, tone: Tone.bad),
          ],
          limit: Limit('App gives up', 100),
        ),
      ),
      Choice(
        'parallel-fanout-timeout',
        'Close bidding at 80 ms and choose from the bids in hand.',
        verdict: Verdict.fits,
        result: 'Every page view gets its ad within 90 ms.',
        because:
            'At least four bids are always in by then. When the fifth is slow it loses, even if it would have paid more. Its bid is ignored when it lands.',
        picture: Messages(
          'When the fifth advertiser is slow',
          actors: ['App', 'Your server', 'Advertisers'],
          signals: [
            Signal(0, 1, 'An ad for this reader?'),
            Signal(1, 2, 'Bid? Sent to all five'),
            Signal(2, 1, 'Four bids, by 60 ms'),
            Signal.note(1, '80 ms: bidding closed', tone: Tone.good),
            Signal(1, 0, 'Winning ad, by 90 ms', tone: Tone.good),
            Signal(2, 1, 'Fifth bid, at 900 ms', tone: Tone.bad),
            Signal.note(1, 'Too late, ignored'),
          ],
        ),
      ),
      Choice(
        'reuse-last-bid',
        'If the fifth is late, count what it bid last time.',
        verdict: Verdict.breaks,
        result: 'An advertiser is billed for a bid it never made.',
        because:
            'The old bid was for another reader and another page view. The advertiser never agreed to pay it for this one, and may refuse.',
        onlyIf: 'the old bid beats the four new ones',
      ),
      Choice(
        'drop-slow-bidder',
        'Stop asking the fifth, so it never holds up a sale.',
        verdict: Verdict.costs,
        result: 'Always on time, without your strongest bidder.',
        because:
            'It answers in time on nine page views in ten and often bids the most. You give up all nine to fix the tenth.',
      ),
    ],
  ),
  takeaway:
      'Close the sale at your own deadline, with the bids you have. A late bid loses, however high it is.',
  limit:
      'If many bids arrive late, you sell with little competition. Then find out why. A bidder may be too far away or overloaded.',
  alternative:
      'If a late answer is still useful, as in a list of flight prices that can grow, add it when it arrives instead of dropping it.',
  why: [
    Explanation(
      'Is it fair to drop a higher bid?',
      'Every advertiser gets the same limit and can plan for it. Waiting longer would not save that bid, because the app has stopped waiting too.',
    ),
    Explanation(
      'How do advertisers learn the limit?',
      'The request can say it. OpenRTB, a common message format for these sales, has a field called tmax: the milliseconds allowed for a bid to arrive, network time included.',
    ),
    Explanation(
      'Why close at 80 ms and not 90?',
      'At 90 ms you would have nothing spare after the 10 ms of picking. One slow moment on your server or the network would leave the space empty.',
    ),
    Explanation(
      'What about an advertiser that is often late?',
      'Count its late bids. Google requires bidders on its ad exchange to get 85 percent of answers in by the deadline, and sends fewer requests to those who cannot.',
    ),
  ],
  twist: Scene(
    id: 'partner-with-its-own-auction',
    story:
        'You add a partner that collects bids from ten more advertisers. It waits 80 ms, then sends you its best one. A message between you and the partner takes 10 ms each way. Not one of its bids has won.',
    facts: [
      'Today you close bidding at 80 ms. Picking takes 10 ms, and the app gives up at 100 ms.',
      'The partner collects bids for as long as your request asks.',
      'Most of its advertisers answer within 40 ms.',
    ],
    question: 'What do you do about the partner?',
    choices: [
      Choice(
        'extend-for-partner',
        'Keep bidding open until 100 ms so the partner can answer.',
        verdict: Verdict.breaks,
        result: 'No page view gets an ad.',
        because:
            'The partner lands at 100 ms: 10 there, 80 waiting, 10 back. Picking takes 10 more, so each ad is ready at 110 ms.',
      ),
      Choice(
        'send-partner-limit',
        'Ask the partner to stop collecting bids after 55 ms.',
        verdict: Verdict.fits,
        result: 'Its best bid reaches you at 75 ms.',
        because:
            'The trip is 10 there, 55 collecting and 10 back. Its advertisers slower than 55 ms miss out, but most answer within 40.',
        picture: Bars(
          'The partner stops collecting at 55 ms',
          unit: 'ms',
          bars: [
            Bar('Request travels', 0, 10),
            Bar('Partner collects bids', 10, 65, tone: Tone.good),
            Bar('Best bid travels back', 65, 75),
          ],
          limit: Limit('Bidding closes', 80),
        ),
      ),
      Choice(
        'partner-first',
        'Ask the partner first, then ask your own five advertisers.',
        verdict: Verdict.breaks,
        result: 'No page view gets an ad.',
        because:
            'The partner alone takes 100 ms, which is all the app allows. Your own advertisers have not been asked yet.',
      ),
      Choice(
        'drop-partner',
        'Remove the partner and keep selling to your own five.',
        verdict: Verdict.costs,
        result: 'Ads stay on time, with ten fewer bidders.',
        because:
            'Nothing is late, but you give up ten advertisers. A shorter limit would have let most of them compete.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'courier-quote-at-checkout',
      story:
          'A shop\'s checkout page asks your server for delivery prices. Your server asks six couriers and gives each five seconds. Five answer within two seconds. The sixth sometimes takes forty, and then shoppers see "No delivery options".',
      facts: [
        'The checkout page gives up on your server after five seconds.',
        'Most shoppers will not wait longer than that either.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'wait-for-every-courier',
          'Let the checkout page wait ten seconds for your server.',
          verdict: Verdict.breaks,
          result: 'Prices show, but most shoppers have left.',
          because:
              'When the sixth is slow, your server still replies only after its full five seconds. The shopper waits that long and more.',
        ),
        Choice(
          'reuse-courier-price',
          'When the sixth has not answered in five seconds, use its last price.',
          verdict: Verdict.breaks,
          result: 'Still no delivery options.',
          because:
              'Your server fills the gap at five seconds, the moment the page gives up. The reply arrives too late to be shown.',
        ),
        Choice(
          'cheapest-at-three-seconds',
          'Give the couriers three seconds, then reply with the prices in hand.',
          verdict: Verdict.fits,
          result: 'Prices appear after about three seconds.',
          because:
              'Five couriers are always in by then, and the page is still waiting. A cheaper sixth price is sometimes missed.',
        ),
      ],
    ),
    Scene(
      id: 'harbour-bid-after-close',
      story:
          'A harbour app sells the morning catch. Buyers bid without seeing each other, until 6:00. Then the app shows the winning price. Two seconds later, a higher bid reaches your server. Its phone stamp says 5:59.',
      facts: [
        'Buyers can set their own phone clocks.',
        'Some buyers are out on boats with a weak signal.',
      ],
      question: 'What do you do with the higher bid?',
      choices: [
        Choice(
          'trust-phone-time',
          'Accept it, because the phone shows it was sent in time.',
          verdict: Verdict.breaks,
          result: 'The winner already announced loses the fish.',
          because:
              'A phone stamp proves little. A buyer could set the clock back, read the winning price, then offer one rupee more.',
        ),
        Choice(
          'five-second-grace',
          'Accept it, allowing five seconds of grace for slow signals.',
          verdict: Verdict.breaks,
          result: 'Buyers can see the price, then beat it.',
          because:
              'It forgives slow signals, but the winning price is on screen at 6:00. Anyone can read it and offer a rupee more.',
          onlyIf: 'someone bids again after reading the price',
        ),
        Choice(
          'refuse-after-close',
          'Refuse it, and keep the winner shown at 6:00.',
          verdict: Verdict.fits,
          result: 'The 6:00 winner gets the fish.',
          because:
              'Every bid is judged by one clock that no buyer controls. This buyer may have tapped in time on a slow network, and still loses.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Google Authorized Buyers: the response deadline',
      'https://developers.google.com/authorized-buyers/rtb/get-started/peer-guide',
    ),
    Source(
      'IAB Tech Lab: OpenRTB 2.6, the tmax field',
      'https://github.com/InteractiveAdvertisingBureau/openrtb2.x/blob/main/2.6.md',
    ),
  ],
);
