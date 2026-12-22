import '../concepts/caching.dart';
import '../concepts/databases.dart';
import '../concepts/interview_fundamentals.dart';
import '../side_quest.dart';

const searchAutocompleteLatency = SideQuest(
  id: 'search-autocomplete-latency',
  topic: 'SEARCH',
  minutes: 3,
  title:
      'You type three letters and suggestions appear before you finish typing. How?',
  hook:
      'You type three letters.\n\nSuggestions appear before your finger stops moving.\n\nAre they querying the primary database on every keystroke?\n\nWhat changes when millions of users search at once?',
  question: 'How do suggestions stay fast as traffic grows?',
  options: [
    QuestOption(
      id: 'sql-like-wildcard',
      label:
          "An unindexed leading-wildcard LIKE '%query%' query runs against the primary database on every keystroke.",
      feedback:
          'Leading-wildcard LIKE queries cannot use a standard index efficiently and would be far too slow under real keystroke-rate traffic.',
    ),
    QuestOption(
      id: 'precomputed-prefix-index',
      label: 'Use a prefix index with a cached top-k result.',
      isCorrect: true,
      feedback:
          'Correct. The index narrows work by prefix instead of scanning the full catalog, though lookup and ranking are not literally constant-time.',
    ),
    QuestOption(
      id: 'client-downloads-catalog',
      label: 'The client has already downloaded the entire product catalog.',
      feedback:
          "That doesn't scale for large catalogs and doesn't explain popularity-based ranking that updates over time.",
    ),
  ],
  answer:
      'Autocomplete uses a prefix-oriented structure such as a trie, finite-state transducer, or edge-ngram index. Common prefixes can cache a ranked top-k list, turning a full catalog scan into work bounded by prefix length and a small candidate set.',
  eli5:
      'Like a dictionary with sticky tabs on the most commonly looked-up words under each starting letter, instead of reading the whole book every time someone asks.',
  engineering:
      'A pipeline updates prefix candidates and popularity scores offline or near-real-time. The client debounces and cancels superseded requests, while the API applies a minimum prefix length and serves common prefixes from cache. A small real-time trending overlay can improve freshness without rebuilding the complete global index.',
  architecture: [
    ArchitectureStep(
      'Prefix request',
      'Normalizes a short prefix and checks a cache for common queries.',
    ),
    ArchitectureStep(
      'Prefix index',
      'Uses a trie, FST, or edge-ngram structure to retrieve candidates efficiently.',
    ),
    ArchitectureStep(
      'Top-k ranker',
      'Ranks a bounded candidate set by relevance, popularity, and policy.',
    ),
    ArchitectureStep(
      'Freshness overlay',
      'Blends a small real-time trend set without rebuilding the full index.',
    ),
  ],
  concepts: [databaseIndexing, cacheAside, latencyVsThroughput],
  scaleTwist:
      'A completely new, trending search term appears (a breaking news event). How quickly can your precomputed structure reflect it?',
  tradeoff:
      'Prefix indexes make reads fast but increase index size and update cost. Precomputed rankings can become stale, so hot trends may need a small real-time overlay.',
  interviewFollowup:
      'How would you personalize autocomplete suggestions per user without rebuilding the global trie per user?',
  status: VerificationStatus.engineeringInference,
  sources: [],
);
