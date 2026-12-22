import '../concepts/architecture.dart';
import '../concepts/observability.dart';
import '../side_quest.dart';

const canaryReleaseRegression = SideQuest(
  id: 'canary-release-regression',
  topic: 'ARCHITECTURE',
  minutes: 3,
  title: 'Two percent saw a bug staging never could. Do you roll back?',
  hook:
      'The staging environment ran the full suite green.\n\nThe canary; just 2% of real production traffic; started showing a subtle latency regression within ten minutes that no test had reproduced.',
  question: 'What makes a canary reveal a real regression?',
  options: [
    QuestOption(
      id: 'faster-hardware',
      label:
          'Canary traffic runs on faster hardware than staging, so timing bugs show up more clearly.',
      feedback:
          'Canary infrastructure is typically identical to production hardware, not specially fast; the difference that actually matters is the traffic itself, not the machines running it.',
    ),
    QuestOption(
      id: 'real-traffic-diversity',
      label: 'Canary with real traffic shapes, users, and load.',
      isCorrect: true,
      feedback:
          'Exactly. Staging tests exercise known, anticipated cases; real traffic includes the long tail of unusual query parameters, payload sizes, and concurrent access patterns that a test suite; written by people who can only imagine so many edge cases; never covers.',
    ),
    QuestOption(
      id: 'corrupted-data-injection',
      label:
          'The canary was deliberately fed corrupted data to stress-test the new version.',
      feedback:
          'A canary receives ordinary, unmodified real user traffic by design; deliberately corrupting it would defeat the purpose of comparing like-for-like against the stable version.',
    ),
  ],
  answer:
      'Staging cannot perfectly reproduce production data, concurrency, dependencies, and user behavior. A canary exposes the release to a bounded slice of real traffic and compares technical and business signals with a stable control. It can reveal production-only regressions, but a small or unrepresentative cohort can also miss rare or segment-specific failures.',
  eli5:
      "A new recipe tastes fine to the chef and the kitchen staff who tested it; but the first ten real customers who actually order it are the ones who discover it doesn't work with a specific allergy substitution nobody thought to test for.",
  engineering:
      'A trustworthy canary comparison needs representative routing, equivalent infrastructure, enough samples, and guardrails such as error rate, tail latency, saturation, and business outcomes. Analysis may use fixed thresholds, statistical tests, or both. Segment results by region, device, tenant, and request class when those dimensions affect behavior. Halt or roll back on clear harm, but treat a low-traffic no-regression result as insufficient evidence rather than proof of safety.',
  architecture: [
    ArchitectureStep(
      'Traffic router',
      'Sends a small but representative cohort to the candidate release.',
    ),
    ArchitectureStep(
      'Baseline and canary',
      'Run under comparable infrastructure and input conditions.',
    ),
    ArchitectureStep(
      'Guardrail analysis',
      'Compares enough samples across errors, latency, saturation, and business outcomes.',
    ),
    ArchitectureStep(
      'Promote or rollback',
      'Advances only when explicit acceptance criteria are satisfied.',
    ),
  ],
  concepts: [canaryRelease, slisAndSlos, featureFlags],
  scaleTwist:
      "The regression only shows up for users in one specific country, and by chance the canary's 2% slice happened to include a disproportionate share of that country's traffic. How would you design canary traffic selection so it is representative rather than purely random?",
  tradeoff:
      'Canary releases catch real-world regressions before full exposure, but they add real time to every rollout (waiting for enough traffic and signal to trust the comparison) and require automated analysis infrastructure that a simple deploy pipeline does not need.',
  interviewFollowup:
      'How would you decide the minimum canary traffic percentage and duration needed to trust a "no regression" signal for a low-traffic endpoint?',
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'Netflix Technology Blog, "Automated Canary Analysis"',
      'https://netflixtechblog.com/automated-canary-analysis-at-netflix-with-kayenta-3260bc7acc69',
    ),
  ],
);
