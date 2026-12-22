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
      'An SLI might be the share of payments that succeed. The SLO says 99.9% over 30 days. The remaining 0.1% is the error budget, about 43 minutes if it were all total downtime. When it runs out, reliability work comes first.',
  avoid:
      'A target on a number users never feel changes nothing. It is an internal goal, not a contract, and 100% is rarely worth its cost.',
);

const structuredLogging = Concept(
  id: 'structured-logging',
  name: 'Structured logging',
  summary:
      'Write each log entry as named fields instead of a sentence, so it can be searched and counted.',
  how:
      'A line carries fields such as time, service, level, order ID and trace ID, often as JSON. You can then ask for every error for order 4471 across all services, without guessing how each developer worded the message.',
  avoid:
      'Never log passwords, card numbers or unneeded personal data. Fields with inconsistent names are nearly as hard to search as free text.',
);

const healthChecks = Concept(
  id: 'health-checks',
  name: 'Health checks',
  summary:
      'Small tests that tell the platform whether a server should get traffic or be restarted.',
  how:
      'A liveness check asks whether the process is stuck and needs a restart. A readiness check asks whether it can serve now. A server still loading a price list for 40 seconds is alive but not ready, so it gets no requests yet.',
  avoid:
      'Do not restart servers because a shared database is down. A passing check also does not prove that real user requests work.',
);

const logAggregationPipeline = Concept(
  id: 'log-aggregation-pipeline',
  name: 'Log aggregation pipeline',
  summary:
      'Collect logs from all machines into one place, so they can be searched together.',
  how:
      'A small agent on each machine reads new log lines and ships them to a central store that indexes them. With 200 servers, you search once for an error instead of logging in to each. The agent can buffer while the store is slow.',
  avoid:
      'Buffers are limited, so logs can be delayed or lost. Set retention and access rules, because storing every debug line forever is costly and risky.',
);
