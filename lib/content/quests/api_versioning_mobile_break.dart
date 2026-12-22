import '../concepts/architecture.dart';
import '../side_quest.dart';

const apiVersioningMobileBreak = SideQuest(
  id: 'api-versioning-mobile-break',
  topic: 'ARCHITECTURE',
  minutes: 4,
  title: 'One renamed JSON field broke a 14-month-old app. How do you recover?',
  hook:
      'You rename one JSON field.\n\nThe web app is fine.\n\nA 14-month-old mobile app starts crashing in production.\n\nHow do you evolve an API without breaking clients you cannot force to update?',
  question: 'How do you change an API without breaking old phones?',
  options: [
    QuestOption(
      id: 'user-should-update',
      label:
          'Those users should have updated their app; this is a user problem, not an engineering problem.',
      feedback:
          'Mobile app updates depend on app store review cycles, user willingness to update, and OS compatibility; a meaningful fraction of any real user base is always running an old build, and designing as if that fraction is zero is a design mistake, not a user failing.',
    ),
    QuestOption(
      id: 'additive-not-breaking',
      label:
          'The field rename was a breaking change made without keeping the old field name available; it should have been additive, keeping the old field alongside the new one until old clients aged out.',
      isCorrect: true,
      feedback:
          'Exactly. Renaming (as opposed to adding) a field breaks any client still reading the old name; the fix is an additive, backward-compatible change: introduce the new field, keep populating the old one, and only remove the old field once telemetry shows old clients have genuinely aged out.',
    ),
    QuestOption(
      id: 'load-test-more',
      label:
          'The backend should have load-tested more thoroughly before the release.',
      feedback:
          'This is a compatibility bug, not a capacity bug; no amount of load testing would have caught a JSON field that old clients simply do not know how to parse anymore, since the failure has nothing to do with volume or performance.',
    ),
  ],
  answer:
      'A field rename is a breaking schema change. An old client may receive null, use a fallback, show incorrect data, or crash depending on its parser and assumptions. Mobile clients update on their own schedule, so evolve the response additively, serve an explicit API version, or adapt the response to a declared client capability. Removal requires an intentional support and sunset policy, not an assumption that every client updated.',
  eli5:
      'A restaurant reprints its menu with a dish renamed, and pulls every printed copy of the old menu from every table; except a large number of regular customers are still holding onto photos of the old menu on their phones and keep ordering by the old name, which the kitchen no longer recognizes.',
  engineering:
      'A safe policy records app or API version on every request and defines which versions remain supported. Add the new field while retaining the old representation, migrate current clients, measure remaining version traffic, communicate a sunset, and remove compatibility only when the agreed support floor allows it. Returning both fields cannot reveal which one a client reads, so explicit version or capability telemetry matters. Stripe demonstrates versioned response behavior under a documented upgrade policy, not a promise that every historical shape is supported forever.',
  architecture: [
    ArchitectureStep(
      'Versioned mobile client',
      'Identifies its API version or capabilities on each request.',
    ),
    ArchitectureStep(
      'Compatibility layer',
      'Serves a response shape the client can parse safely.',
    ),
    ArchitectureStep(
      'Evolving service model',
      'Adds compatible fields or uses an adapter for breaking changes.',
    ),
    ArchitectureStep(
      'Version telemetry and sunset',
      'Measures remaining clients and enforces a communicated support policy.',
    ),
  ],
  concepts: [apiVersioning, featureFlags, microservices],
  scaleTwist:
      'Six months later, 3% of traffic still comes from client versions documented to require the old field, concentrated in a slow-update region. How does that change your support floor, removal timeline, and communication plan?',
  tradeoff:
      'Additive-only API evolution means carrying deprecated fields and old code paths far longer than feels clean, and it requires ongoing telemetry to know when it is actually safe to remove them; the alternative (breaking changes on your own schedule) is faster to ship but pushes the real cost onto users as crashes.',
  interviewFollowup:
      'How would you measure remaining client versions, define a support floor, communicate a sunset, and protect unsupported clients?',
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'Stripe API versioning documentation',
      'https://docs.stripe.com/upgrades',
    ),
  ],
);
