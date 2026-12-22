import '../concepts/architecture.dart';
import '../concepts/databases.dart';
import '../side_quest.dart';

const surgePricingLiveCalculation = SideQuest(
  id: 'surge-pricing-live-calculation',
  topic: 'ARCHITECTURE',
  minutes: 4,
  title:
      'Rain hits downtown. Your price multiplier changes in seconds. Can it be trusted?',
  hook:
      'Supply and demand for rides shifts constantly and locally; a stadium letting out, a rainstorm, a subway outage.\n\nThe pricing engine has to react in near real time, per neighborhood, without letting prices swing wildly or get gamed by drivers.',
  question:
      'How do you design a system that computes a dynamic price multiplier per geographic zone, reacting to live supply and demand within seconds?',
  options: [
    QuestOption(
      id: 'hourly-citywide-recompute',
      label:
          "Recompute pricing city-wide once per hour based on the previous hour's aggregate ride volume.",
      feedback:
          "An hourly city-wide recompute can't react to a highly localized event like one neighborhood's stadium letting out, and by the time it updates, the actual demand spike may already be over.",
    ),
    QuestOption(
      id: 'per-cell-streaming-multiplier',
      label:
          'Continuously compute supply and demand per geographic zone, then publish a smoothed multiplier with explicit safety caps.',
      isCorrect: true,
      feedback:
          "This gives the geographic and time responsiveness the problem needs. One stadium's crowd can affect its area without moving prices across the whole city, while smoothing and caps limit unstable changes.",
    ),
    QuestOption(
      id: 'driver-set-own-price',
      label:
          'Let each individual driver set their own price for each ride they accept.',
      feedback:
          'This does not satisfy the requirement for a consistent marketplace quote before the rider requests the trip; it creates a different driver-negotiated product.',
    ),
  ],
  answer:
      "Uber publicly describes surge as a real-time, hyperlocal response to rider demand and driver availability. A plausible teaching architecture divides a city into geographic zones, aggregates live marketplace signals, and maps them to a multiplier. Smoothing, caps, anomaly detection, and quote expiry are reasonable safeguards, but they are design inferences here, not claims about Uber's private implementation.",
  eli5:
      "Like a farmers market where the price of umbrellas quietly climbs the moment it starts raining and everyone suddenly wants one; but the vendor caps how fast the price can rise so it doesn't triple in thirty seconds.",
  engineering:
      'In a plausible design, driver availability and ride-request events feed a stream processor that groups signals by a geospatial index such as H3 or S2. Rolling windows estimate local imbalance, and a pricing function maps that estimate to a multiplier. Floors, ceilings, hysteresis, maximum change rates, anomaly detection, and short-lived quoted prices are possible controls. The exact zones, formula, limits, and anti-gaming mechanisms are company-specific and are not established by the public source.',
  architecture: [
    ArchitectureStep(
      'Marketplace events',
      'Provide recent demand and available-supply signals with quality checks.',
    ),
    ArchitectureStep(
      'Geographic aggregation',
      'Groups signals into adaptive areas and rolling time windows.',
    ),
    ArchitectureStep(
      'Pricing policy',
      'Maps imbalance to a multiplier with smoothing, limits, and abuse controls.',
    ),
    ArchitectureStep(
      'Short-lived quote',
      'Presents a price with a defined expiry so confirmation behavior is predictable.',
    ),
  ],
  concepts: [
    surgePricingCalculation,
    geospatialIndexing,
    dispatchMatchingAlgorithm,
    writeHeavyIngestion,
  ],
  scaleTwist:
      'A group of drivers coordinates to all go offline simultaneously in one small geo-cell to manufacture artificial surge pricing, then come back online once the multiplier rises. How does your system detect and dampen this kind of manipulation without also dampening genuine demand spikes?',
  tradeoff:
      'Fine-grained zones react quickly but have noisier, lower-volume signals that are easier to manipulate. Smoothing and change limits reduce instability and price shock at the cost of lagging the fastest current estimate of marketplace imbalance.',
  interviewFollowup:
      'How would you detect and dampen coordinated driver behavior intended to manufacture artificial surge, without also dampening legitimate, fast-moving demand spikes?',
  status: VerificationStatus.engineeringInference,
  sources: [
    Source(
      'Uber Marketplace, "How surge pricing works"',
      'https://www.uber.com/us/en/marketplace/pricing/surge-pricing/',
    ),
  ],
);
