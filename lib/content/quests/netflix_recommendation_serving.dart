import '../concepts/architecture.dart';
import '../concepts/caching.dart';
import '../concepts/interview_fundamentals.dart';
import '../side_quest.dart';

const netflixRecommendationServing = SideQuest(
  id: 'netflix-recommendation-serving',
  topic: 'ARCHITECTURE',
  minutes: 4,
  title:
      'Training your recommendation model takes six hours. The homepage has to load in 200 milliseconds. How?',
  hook:
      'The recommendation model takes six hours to train.\n\nThe homepage must load in 200 milliseconds.\n\nYou cannot run the heavy model for every request.\n\nWhere does the expensive work happen?',
  question:
      'How do you serve personalized recommendations to millions of users within a strict low-latency budget, given that the underlying model is expensive to compute?',
  options: [
    QuestOption(
      id: 'full-model-per-request',
      label:
          'Run the full recommendation model against the entire catalog for every homepage load.',
      feedback:
          'Scoring every title in a catalog of tens of thousands against a heavy model per request would blow any reasonable latency budget by orders of magnitude.',
    ),
    QuestOption(
      id: 'offline-online-split',
      label:
          'Precompute expensive models, features, or candidate results offline or nearline, then do only bounded contextual processing online with a fast fallback.',
      isCorrect: true,
      feedback:
          'Correct. The request path reuses precomputed work, blends in fresh context where useful, and falls back to cached results if an online component misses its latency budget.',
    ),
    QuestOption(
      id: 'skip-personalization',
      label:
          'Show the same globally popular titles to everyone and skip personalization to keep latency low.',
      feedback:
          "This solves latency by removing the feature entirely; it's not a design that satisfies the actual requirement of personalized recommendations.",
    ),
  ],
  answer:
      'Train models and compute expensive features or recommendation results outside the request path. At request time, fetch those precomputed inputs and run only bounded work that benefits from current context, such as filtering or re-ranking a shortlist. Keep a cached precomputed result as a fallback so a slow online dependency does not break the homepage SLA.',
  eli5:
      'A chef preps and slow-cooks elaborate stock and sauces overnight (offline training); the person at the counter during the lunch rush just plates and serves in seconds (online serving), never touching the six-hour process directly.',
  engineering:
      'Netflix publicly describes combining offline, nearline, and online computation. Offline jobs can train models or precompute results; nearline work can react asynchronously to recent events; online work handles only what must use request context. Results may be served directly from precomputed lists or post-processed online. Embeddings and approximate nearest-neighbor retrieval are possible implementations, but the cited source does not establish them as this exact serving path.',
  architecture: [
    ArchitectureStep(
      'Offline feature pipeline',
      'Builds reusable user, item, and context features from historical events.',
    ),
    ArchitectureStep(
      'Candidate generation',
      'Retrieves a bounded set of plausible items using one or more models.',
    ),
    ArchitectureStep(
      'Online ranker',
      'Scores candidates with recent context under a strict latency budget.',
    ),
    ArchitectureStep(
      'Fallback and cache',
      'Serves safe popular or precomputed results when online dependencies fail.',
    ),
  ],
  concepts: [recommendationServingLayer, cacheAside, latencyVsThroughput],
  scaleTwist:
      'A user finished a show five minutes ago, but the expensive offline results refresh nightly. How do you blend that fresh event into serving without re-running the full pipeline?',
  tradeoff:
      'More precomputation improves latency and reliability but can become stale. More online computation improves freshness but consumes latency budget and needs a fast fallback. Most systems combine offline, nearline, and online paths rather than choosing only one.',
  interviewFollowup:
      'Which signals belong in offline, nearline, and online paths, and what cached result should appear if the online path misses its deadline?',
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'Netflix Technology Blog: recommendation systems',
      'https://netflixtechblog.com/system-architectures-for-personalization-and-recommendation-e081aa94b5d8',
    ),
  ],
);
