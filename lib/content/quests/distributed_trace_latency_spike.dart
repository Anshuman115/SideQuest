import '../concepts/observability.dart';
import '../side_quest.dart';

const distributedTraceLatencySpike = SideQuest(
  id: 'distributed-trace-latency-spike',
  topic: 'OBSERVABILITY',
  minutes: 4,
  title: 'Checkout is slow, but every dashboard is green. Which hop is lying?',
  hook:
      'Checkout p99 jumps from 200 ms to 4 seconds.\n\nThe app server is green. The database is green.\n\nSomewhere between the client and the payment provider, one hop is lying.\n\nHow do you find it without guessing?',
  question: 'How do you find the slow hop in a green dashboard?',
  options: [
    QuestOption(
      id: 'manual-timestamp-correlation',
      label:
          "Manually correlate timestamps across each service's separate logs.",
      feedback:
          'Clock skew between machines and the sheer volume of unrelated concurrent requests make manual timestamp correlation unreliable and slow at scale.',
    ),
    QuestOption(
      id: 'shared-trace-id-spans',
      label: 'Propagate one trace ID and record a span at each hop.',
      isCorrect: true,
      feedback:
          'Correct. Correlated parent-child spans reconstruct the request timeline and localize where time was observed.',
    ),
    QuestOption(
      id: 'add-cpu-everywhere',
      label: 'Add more CPU to every service until the problem goes away.',
      feedback:
          'Throwing resources at every service is expensive and does not diagnose which specific hop is actually slow.',
    ),
  ],
  answer:
      'Distributed tracing propagates trace and parent identifiers across downstream calls and records timed spans. The waterfall localizes the slow segment, but it does not by itself prove root cause: a long span may be waiting on a database, network, queue, lock, or uninstrumented dependency.',
  eli5:
      "A relay baton with a barcode; as it's passed from runner to runner, each leg's start and finish time is logged against that same barcode, letting you reconstruct the whole race afterward.",
  engineering:
      'An OpenTelemetry service reads the W3C traceparent context, creates child spans, and exports them through an OpenTelemetry Collector to a tracing backend. Correlate the slow span with metrics, structured logs, database traces, or profiling to determine cause. Sampling decisions must remain consistent across the trace, and sensitive or high-cardinality attributes need controls.',
  architecture: [
    ArchitectureStep(
      'Trace context',
      'Carries a trace ID and parent span across service boundaries.',
    ),
    ArchitectureStep(
      'Instrumented services',
      'Record timed spans around meaningful work and dependency calls.',
    ),
    ArchitectureStep(
      'Collector and trace store',
      'Samples, exports, and assembles spans into a request waterfall.',
    ),
    ArchitectureStep(
      'Correlated diagnosis',
      'Combines the slow segment with metrics, logs, database traces, or profiling.',
    ),
  ],
  concepts: [distributedTracing, slisAndSlos, structuredLogging],
  scaleTwist:
      "The slow span turns out to be a call to a third-party payment provider outside your infrastructure. Tracing can show you it's slow; what else do you need to actually respond to it?",
  tradeoff:
      'Full distributed tracing on every request adds overhead and storage cost for trace data, which is why most systems sample only a percentage of requests rather than tracing everything.',
  interviewFollowup:
      'How can tail-based sampling retain failed and slow traces while exporting only a small fraction of healthy traffic, and what buffering cost does it add?',
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'OpenTelemetry documentation',
      'https://opentelemetry.io/docs/concepts/observability-primer/',
    ),
    Source(
      'Google Dapper paper: large-scale distributed systems tracing infrastructure',
      'https://research.google/pubs/dapper-a-large-scale-distributed-systems-tracing-infrastructure/',
    ),
  ],
);
