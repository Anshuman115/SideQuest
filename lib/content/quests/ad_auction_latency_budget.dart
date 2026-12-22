import '../concepts/architecture.dart';
import '../concepts/interview_fundamentals.dart';
import '../concepts/reliability.dart';
import '../side_quest.dart';

const adAuctionLatencyBudget = SideQuest(
  id: 'ad-auction-latency-budget',
  topic: 'ARCHITECTURE',
  minutes: 4,
  title: 'Forty bidders, a 100ms deadline. Who gets cut off?',
  hook:
      'Forty different advertising companies each need to evaluate the user, decide a price, and respond; all before the page has finished loading.\n\nIf any single bidder is slow, does the whole page wait for them?',
  question:
      'How do real-time ad auctions run a bidding process across dozens of independent advertisers within a page-load-scale latency budget?',
  options: [
    QuestOption(
      id: 'wait-for-all-bidders',
      label:
          "Wait for every bidder to respond before picking a winner, since a fair auction needs everyone's bid.",
      feedback:
          'Any single slow or unresponsive bidder would then stall every ad impression on the page, which is unacceptable when the entire auction has to complete in under 100 milliseconds.',
    ),
    QuestOption(
      id: 'parallel-fanout-timeout',
      label:
          'Send requests to eligible bidders in parallel, enforce one overall auction deadline, and evaluate only valid responses received before it.',
      isCorrect: true,
      feedback:
          'Correct. Parallel fan-out prevents sequential latency, while the overall deadline bounds how long bidder participation can delay the auction.',
    ),
    QuestOption(
      id: 'fixed-price-no-auction',
      label:
          'Pre-negotiate a single fixed price with one advertiser ahead of time and skip the live auction entirely.',
      feedback:
          'Removes real-time competitive bidding entirely, which defeats the purpose of an auction system and the revenue optimization it provides across many advertisers.',
    ),
  ],
  answer:
      'The exchange sends bid requests to eligible demand-side platforms in parallel and enforces the auction deadline defined by the integration. Only timely, valid bids participate. The exchange then applies creative checks, floors, deal priority, policy rules, and its declared pricing model. Google Ad Manager uses first-price auctions, but OpenRTB itself does not make every exchange first-price.',
  eli5:
      "A game-show buzzer round where every contestant hears the question at the same instant and has exactly two seconds to answer; whoever doesn't buzz in time just doesn't get a turn, the round doesn't pause and wait for them.",
  engineering:
      'Budget the publisher, exchange, network, bidder computation, creative response, and rendering separately under one end-to-end deadline. Parallel bidder calls receive a strict remaining-time budget and are not retried after expiry. The exchange evaluates only bids that arrive in time and pass eligibility checks. Track latency percentiles and timeout rates per bidder and trading region; traffic shaping or circuit breaking can protect capacity, but those controls are policy choices rather than requirements of OpenRTB.',
  architecture: [
    ArchitectureStep(
      'Ad opportunity',
      'Creates a request with a strict end-to-end auction deadline.',
    ),
    ArchitectureStep(
      'Parallel bidder calls',
      'Requests bounded bids concurrently with shorter per-bidder timeouts.',
    ),
    ArchitectureStep(
      'Eligibility and auction',
      'Filters invalid bids and selects a winner under policy and pricing rules.',
    ),
    ArchitectureStep(
      'Fallback response',
      'Returns a house ad or no ad rather than exceeding the page latency budget.',
    ),
  ],
  concepts: [sealedBidAuction, latencyVsThroughput, circuitBreaker],
  scaleTwist:
      'One DSP starts missing the auction deadline in one trading region, reducing competition and revenue. How do latency histograms, timeout rates, adaptive traffic allocation, and circuit breaking respond without overreacting to a short regional incident?',
  tradeoff:
      "A hard overall deadline bounds the auction's contribution to page latency but excludes potentially valuable late bids. The page still needs separate render budgets and a no-ad or house-ad fallback.",
  interviewFollowup:
      "How would you choose bidder-specific budgets inside the overall deadline without allowing one bidder's historical latency to unfairly exclude it forever?",
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'OpenRTB protocol specification',
      'https://iabtechlab.com/standards/openrtb/',
    ),
    Source(
      'Google Ad Manager real-time bidding docs',
      'https://developers.google.com/authorized-buyers/rtb/get-started/request-guide',
    ),
  ],
);
