import '../concepts/messaging.dart';
import '../concepts/reliability.dart';
import '../side_quest.dart';

const webhookExactlyOnceIllusion = SideQuest(
  id: 'webhook-exactly-once-illusion',
  topic: 'MESSAGING',
  minutes: 3,
  title: 'A webhook arrived twice. What keeps it safe?',
  hook:
      'A webhook arrived twice.\n\nThe provider says exactly once.\n\nYour incident review found the webhook processed twice.\n\nWhich boundary actually guarantees what?',
  question: 'Which boundary must deduplicate a webhook?',
  options: [
    QuestOption(
      id: 'trust-provider-claim',
      label:
          'Yes; if the provider says exactly-once, you can safely process without any deduplication logic.',
      feedback:
          'A provider may offer exactly-once processing inside a documented boundary. Your application still has to understand that boundary and handle ambiguous outcomes at its own side-effect boundary.',
    ),
    QuestOption(
      id: 'idempotent-handler-regardless',
      label: 'Treat every webhook as repeatable and deduplicate it.',
      isCorrect: true,
      feedback:
          'Correct. Local database state can share one transaction; remote effects require another durable, idempotent boundary.',
    ),
    QuestOption(
      id: 'ignore-webhooks-poll',
      label: "No; so ignore all webhooks and poll the provider's API instead.",
      feedback:
          'This overcorrects; polling has its own staleness and rate-limit tradeoffs and does not inherently solve duplicate-processing risk either.',
    ),
  ],
  answer:
      'HTTP delivery and the business effect have different boundaries. A lost acknowledgement can trigger redelivery even after the receiver processed the event, so every transactional boundary needs its own guarantee. For local state, claim the event ID and transition business state in one transaction. For remote effects, write an outbox record in that transaction and deliver it through an idempotent consumer or provider key.',
  eli5:
      'A vending machine that always gives exactly one snack no matter how many times the button is pressed during a power flicker is not magic; it is really "give a snack, then remember it already did, and ignore the button after that."',
  engineering:
      'Insert the provider event ID under a unique constraint and perform the local state transition in one transaction. The same transaction can append an outbox message, but it cannot atomically send email, call another API, or charge a remote processor. Event-ID deduplication also cannot stop different events representing one business action, so enforce a stable business key, version, or state-machine invariant.',
  architecture: [
    ArchitectureStep(
      'Webhook provider',
      'Retries when acknowledgement is missing or according to its delivery policy.',
    ),
    ArchitectureStep(
      'Idempotent handler',
      'Validates the event and atomically claims its stable event ID.',
    ),
    ArchitectureStep(
      'Local transaction and outbox',
      'Commits local state and pending external effects in one database transaction.',
    ),
    ArchitectureStep(
      'Idempotent effect worker',
      'Delivers external effects with retry and provider-specific idempotency where available.',
    ),
  ],
  concepts: [atLeastOnceDelivery, exactlyOnceSemantics, idempotency],
  scaleTwist:
      'Two webhook events for the same underlying transaction arrive with different event IDs but represent the same business action. Does ID-based deduplication alone handle that?',
  tradeoff:
      'Idempotent processing adds storage, unique constraints, state-machine logic, and outbox operations. Without it, ordinary retries and ambiguous acknowledgements can duplicate business effects.',
  interviewFollowup:
      "How would you design deduplication for events that don't come with a globally unique ID from the provider?",
  status: VerificationStatus.engineeringInference,
  sources: [
    Source(
      'Stripe documentation: Handle duplicate webhook events',
      'https://docs.stripe.com/webhooks#handle-duplicate-events',
    ),
    Source(
      'AWS Prescriptive Guidance: Transactional outbox pattern',
      'https://docs.aws.amazon.com/prescriptive-guidance/latest/cloud-design-patterns/transactional-outbox.html',
    ),
  ],
);
