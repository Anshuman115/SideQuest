import '../concepts/architecture.dart';
import '../concepts/databases.dart';
import '../concepts/interview_fundamentals.dart';
import '../concepts/scalability.dart';
import '../side_quest.dart';

const uberDispatchMatching = SideQuest(
  id: 'uber-dispatch-matching',
  topic: 'ARCHITECTURE',
  minutes: 4,
  title:
      'Three riders request a ride within the same block, same second. Why not just assign each the nearest driver?',
  hook:
      'Nearest-driver-wins sounds obviously correct.\n\nBut greedily assigning each request can produce a worse result than waiting for a short, bounded batch and optimizing several nearby matches together.',
  question:
      'How would you design a ride-dispatch system that matches riders to drivers efficiently at city scale?',
  options: [
    QuestOption(
      id: 'greedy-nearest',
      label:
          'Assign the closest available driver to each ride request the instant it arrives.',
      feedback:
          'Greedy nearest-match can leave a mediocre global outcome: driver A might be marginally closest to request 1, but reassigning driver B to request 1 and driver A to request 2 could cut total wait time across both riders.',
    ),
    QuestOption(
      id: 'batched-optimization',
      label:
          'Batch nearby requests over a short, bounded window, choose eligible rider-driver pairs together, then atomically lease each assignment.',
      isCorrect: true,
      feedback:
          'Correct. Uber publicly describes evaluating nearby riders and drivers in batches during the seconds after a request. Atomic assignment leases are also needed so overlapping workers cannot offer one driver twice.',
    ),
    QuestOption(
      id: 'driver-browsing',
      label:
          'Let drivers browse a list of nearby requests and pick whichever one they want.',
      feedback:
          'This favors driver preference, not system-wide efficiency or rider wait time, and creates cherry-picking behavior that leaves less desirable rides unmatched.',
    ),
  ],
  answer:
      'Uber publicly describes evaluating nearby riders and drivers in a batch during the seconds after a request, aiming to reduce average wait time rather than choosing each nearest pair greedily. In an interview design, model eligible pairs as a weighted assignment problem with a strict time budget, then atomically lease the chosen rider-driver pairs so concurrent workers cannot double-assign either side.',
  eli5:
      'A restaurant host who seats each walk-in party the instant they arrive at whichever table opens first, versus one who waits ten seconds to see who else just walked in and seats everyone in the better overall arrangement.',
  engineering:
      'Fresh driver locations and ride requests feed a candidate builder that searches the request cell and neighboring cells. A bounded scoring step can rank candidate pairs using ETA and marketplace constraints, but the exact index, algorithm, features, and window are implementation choices, not established by the public Uber source. After scoring, a conditional state transition or short lease claims both request and driver. Rejection, timeout, stale location, and lease expiry return the request to a later matching round.',
  architecture: [
    ArchitectureStep(
      'Location ingestion',
      'Maintains a recent, coarse view of available drivers by geographic area.',
    ),
    ArchitectureStep(
      'Candidate search',
      'Expands nearby cells until it finds a bounded set of eligible drivers.',
    ),
    ArchitectureStep(
      'Match scorer',
      'Ranks candidates using pickup time and marketplace constraints, not distance alone.',
    ),
    ArchitectureStep(
      'Offer and reservation',
      'Temporarily reserves a candidate and retries safely after rejection or timeout.',
    ),
  ],
  concepts: [
    dispatchMatchingAlgorithm,
    geospatialIndexing,
    hotPartition,
    latencyVsThroughput,
  ],
  scaleTwist:
      'A major sports event ends and 50,000 riders in a single stadium geo-cell all request a ride within two minutes. How does your batching window and geo-cell sizing hold up when supply is this concentrated relative to demand?',
  tradeoff:
      'A larger batch can improve aggregate matching quality but delays the first offer and increases the chance that location or availability becomes stale. The window must be bounded and measured per market.',
  interviewFollowup:
      'How would the batching window size change between a dense downtown core and a sparse suburb, and how would you tune that automatically rather than by hand?',
  status: VerificationStatus.engineeringInference,
  sources: [
    Source(
      'Uber Marketplace, "How does Uber match riders with drivers?"',
      'https://www.uber.com/us/en/marketplace/matching/',
    ),
  ],
);
