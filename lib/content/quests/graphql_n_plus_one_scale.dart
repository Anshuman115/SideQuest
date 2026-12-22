import '../concepts/architecture.dart';
import '../concepts/caching.dart';
import '../concepts/databases.dart';
import '../side_quest.dart';

const graphqlNPlusOneScale = SideQuest(
  id: 'graphql-n-plus-one-scale',
  topic: 'ARCHITECTURE',
  minutes: 4,
  title:
      'One GraphQL query takes 3s. REST takes 80ms. Where are the hidden calls?',
  hook:
      "The query asks for 100 posts, each with its author's name.\n\nReasonable-looking GraphQL, reasonable-looking resolvers.\n\nUnderneath, something is issuing 101 separate database round trips for what should be two queries.",
  question: 'Why does one GraphQL query become hundreds of database calls?',
  options: [
    QuestOption(
      id: 'parsing-overhead',
      label:
          'GraphQL parses the query text more slowly than a REST route matches a URL path.',
      feedback:
          'Parsing can have a measurable cost for complex documents, but it does not explain the observed 101 database round trips. The list-size-correlated delay points to repeated fetching.',
    ),
    QuestOption(
      id: 'per-resolver-n-plus-one',
      label:
          "Each post's author resolver runs independently and triggers its own database call, so 100 posts trigger 100 separate author lookups instead of one batched query.",
      isCorrect: true,
      feedback:
          'Exactly. A naive resolver implementation can issue one lookup per post. GraphQL does not require an implementation to batch those lookups, so the server must add batching or a set-based data-access path.',
    ),
    QuestOption(
      id: 'smaller-hardware',
      label:
          'The GraphQL server is running on smaller hardware than the REST server.',
      feedback:
          'Hardware sizing does not explain why the query time scales specifically with the number of posts requested; that scaling pattern is the signature of a per-item query, not a general capacity difference.',
    ),
  ],
  answer:
      'A naive field resolver can run `SELECT * FROM users WHERE id = ?` once per post, producing one posts query plus 100 author queries. A request-scoped batching layer collects author IDs and fetches them with a set-based query, then returns each result to its resolver. The problem is the server implementation, not an unavoidable property of GraphQL or an inherent advantage of REST.',
  eli5:
      "Asking for a class roster, then walking over to each of the 30 students individually to ask their grade, instead of asking the school office once for everyone's grades at the same time; same information, 30 extra trips.",
  engineering:
      'The DataLoader pattern gives each request a loader that batches keys and memoizes repeated loads. JavaScript DataLoader commonly dispatches after collecting loads in the current scheduling frame; other implementations may schedule batches differently. The batch function must preserve key ordering, represent missing rows, respect database parameter limits, and avoid sharing authorization-sensitive cache entries across requests. Complexity budgets bound total resolver work, but they do not repair N+1 fetching by themselves.',
  architecture: [
    ArchitectureStep(
      'GraphQL request',
      'Selects nested fields that may trigger many resolver calls.',
    ),
    ArchitectureStep(
      'Request-scoped loader',
      'Collects compatible keys without leaking cached data across requests.',
    ),
    ArchitectureStep(
      'Batched data query',
      'Fetches many records together and preserves key-to-result ordering.',
    ),
    ArchitectureStep(
      'Cost budget',
      'Bounds total resolver work even after batching removes N+1 calls.',
    ),
  ],
  concepts: [graphqlNPlusOne, databaseIndexing, cacheAside],
  scaleTwist:
      "The Dataloader fix works for a single flat list of posts, but the same query now asks for each post's comments, and each comment's author. How does the N+1 problem compound at each additional level of nesting, and how does Dataloader's per-request batching still help across levels?",
  tradeoff:
      'Dataloader-style batching adds a small amount of per-request complexity and a short buffering delay (waiting for the current tick to collect all requests before firing the batched query), which is a worthwhile trade against the alternative of unbounded per-item query fan-out at any real list size.',
  interviewFollowup:
      'How would you estimate resolver cost and enforce a request budget even after batching is added?',
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'GraphQL DataLoader documentation',
      'https://github.com/graphql/dataloader',
    ),
  ],
);
