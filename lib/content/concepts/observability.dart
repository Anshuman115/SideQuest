import '../concept.dart';

const distributedTracing = Concept(
  id: 'distributed-tracing',
  name: 'Distributed tracing',
  summary:
      'Follow one request through every service it touches, and see how long each step took.',
  how:
      'The first service creates a trace ID and passes it along in request headers. Each step records a timed piece called a span. For a slow checkout, the picture might show 80 ms in the cart and 2.4 seconds waiting for the tax service.',
  avoid:
      'A step that drops the headers breaks the trail. If you keep only a sample of traces, the one request you want may be missing.',
);

const slisAndSlos = Concept(
  id: 'slis-and-slos',
  name: 'SLIs and SLOs',
  summary:
      'An SLI measures how well users are served, and an SLO is the target you set for that measure.',
  how:
      'An SLI might be the share of payments that succeed. The SLO says 99.9% over 30 days. The remaining 0.1% is the error budget. With a million payments in those 30 days, up to 1,000 may fail.',
  avoid:
      'A target on a number users never feel changes nothing. An SLO is a goal without the penalties of a contract, and 100% is rarely worth its cost.',
);

const structuredLogging = Concept(
  id: 'structured-logging',
  name: 'Structured logging',
  summary:
      'Write each log entry as named fields instead of a sentence, so it can be searched and counted.',
  how:
      'A line carries fields such as time, service, level, order ID and trace ID, often as JSON. If every service writes them and all logs are in one place, you can ask for every error for order 4471, without guessing how each developer worded the message.',
  avoid:
      'Never log passwords, card numbers or unneeded personal data. Every field costs storage, so choose the ones someone will search for.',
);

const healthChecks = Concept(
  id: 'health-checks',
  name: 'Health checks',
  summary:
      'Small tests that tell the platform whether a server should get traffic or be restarted.',
  how:
      'Kubernetes keeps two kinds apart. A failed liveness check restarts the server. A failed readiness check only stops its traffic. A server that loads a price list for 40 seconds should pass the first and fail the second, so it gets no requests yet.',
  avoid:
      'A passing check does not prove that real user requests work. A check that fails too easily takes away servers you still need.',
);

const logAggregationPipeline = Concept(
  id: 'log-aggregation-pipeline',
  name: 'Log aggregation pipeline',
  summary:
      'Collect logs from all machines into one place, so they can be searched together.',
  how:
      'A small agent on each machine reads new log lines and ships them to a central store that you can search. With 200 servers, you search once for an error instead of logging in to each. The agent can buffer while the store is slow.',
  avoid:
      'Buffers are limited, so logs can be delayed or lost. Set retention and access rules, because storing every debug line forever is costly and risky.',
);

const alertOnSymptoms = Concept(
  id: 'alerting-on-symptoms',
  name: 'Alerting on symptoms',
  summary:
      'Wake a person for harm that users feel now or will feel soon, and keep possible causes on a screen.',
  how:
      'A shop calls its engineer when 2 in 100 checkouts fail for five minutes. The cause may be a full disk, a bad release or a dead server. The rule catches any of them once checkouts fail. Readings for each cause sit on a dashboard, ready for the person who was called.',
  avoid:
      'It says nothing until harm begins. Where harm is certain and close, that can be too late, and a cause deserves a call as well.',
);
