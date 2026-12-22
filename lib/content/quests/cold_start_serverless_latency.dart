import '../concepts/architecture.dart';
import '../concepts/interview_fundamentals.dart';
import '../concepts/scalability.dart';
import '../side_quest.dart';

const coldStartServerlessLatency = SideQuest(
  id: 'cold-start-serverless-latency',
  topic: 'ARCHITECTURE',
  minutes: 3,
  title:
      'A serverless function averages 40ms. One request in fifty takes 3 seconds. Same code, same input. Why?',
  hook:
      'Tracing shows that nearly all of the slow request is spent in environment initialization before the handler starts.\n\nThe input and handler execution time are unchanged.',
  question:
      'Why do serverless functions have wildly inconsistent latency for identical requests, and what determines which requests get hit with it?',
  options: [
    QuestOption(
      id: 'payload-size',
      label:
          'Those specific requests happened to have slightly larger payloads.',
      feedback:
          'The trace places the delay before handler execution, so payload processing is not the cause in this scenario.',
    ),
    QuestOption(
      id: 'cold-start-explanation',
      label:
          'The slow requests are cold starts; invocations that land on a fresh execution environment that must be provisioned and initialized from scratch before the function code even runs.',
      isCorrect: true,
      feedback:
          "Exactly. When no warm instance is available (after a period of idleness, or during a scale-up), the platform allocates a new environment, initializes the runtime, and runs module-level setup code before your handler executes; that fixed provisioning cost is the 3 seconds, and it's invisible in your function's own code.",
    ),
    QuestOption(
      id: 'deliberate-throttle',
      label:
          'The cloud provider is deliberately throttling every fiftieth request.',
      feedback:
          'Providers do not intentionally throttle requests on a fixed count pattern like this; the actual driver is environment availability (warm vs. cold), which correlates with traffic patterns and idle time, not a deliberate every-Nth-request rule.',
    ),
  ],
  answer:
      'The fast requests reuse initialized environments. The slow requests need a new environment, so the platform prepares the runtime, loads code and dependencies, starts extensions, and runs initialization outside the handler. Cold starts are more likely when concurrency grows beyond warm capacity or environments have been reclaimed, but traces should confirm initialization rather than inferring it from latency alone.',
  eli5:
      "Starting a car that's been sitting in a cold garage all winter takes longer to get moving than one that's already idling in the driveway; same car, same destination, but one of them needs its engine to actually warm up first before it can drive at all.",
  engineering:
      'Initialization varies with runtime, dependency loading, package or image size, memory allocation, extensions, and user initialization code. Measure initialization duration and profile static setup instead of assuming a language threshold. Lambda VPC networking uses managed, reusable Hyperplane ENIs, so routine cold starts should not be explained as one new ENI per invocation. Provisioned Concurrency prepares a configured number of environments, but burst spillover, resets, or an incorrectly targeted alias can still initialize on demand.',
  architecture: [
    ArchitectureStep(
      'Request burst',
      'Uses warm capacity first and may spill beyond provisioned environments.',
    ),
    ArchitectureStep(
      'Environment initialization',
      'Loads the runtime, package, extensions, and user initialization code.',
    ),
    ArchitectureStep(
      'Function execution',
      'Handles the request after initialization and may be reused later.',
    ),
    ArchitectureStep(
      'Provisioned capacity',
      'Reduces cold starts within its allocation but adds continuous cost.',
    ),
  ],
  concepts: [coldStartLatency, latencyVsThroughput, horizontalScaling],
  scaleTwist:
      "The function's cold-start rate spikes specifically during a marketing-driven traffic burst, right when latency matters most for user experience. How would you use Provisioned Concurrency or a pre-warming strategy timed to a known traffic event, versus just always keeping a fixed baseline warm?",
  tradeoff:
      'Provisioned capacity reduces cold starts for traffic within that allocation but adds cost. Burst spillover can still initialize on demand, so scheduled or autoscaled capacity must be paired with measurement and a latency budget.',
  interviewFollowup:
      "How would you measure whether a given function's cold-start rate actually matters for your specific user experience, versus being a metric that looks bad but has no real user impact?",
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'AWS Lambda documentation, "Understanding Lambda function scaling"',
      'https://docs.aws.amazon.com/lambda/latest/dg/lambda-concurrency.html',
    ),
    Source(
      'AWS Lambda documentation, "Execution environment lifecycle"',
      'https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtime-environment.html',
    ),
    Source(
      'AWS Lambda documentation, "VPC networking with Hyperplane ENIs"',
      'https://docs.aws.amazon.com/lambda/latest/dg/configuration-vpc.html',
    ),
  ],
);
