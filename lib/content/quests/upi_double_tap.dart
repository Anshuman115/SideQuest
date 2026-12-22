import '../concepts/messaging.dart';
import '../concepts/reliability.dart';
import '../side_quest.dart';

const upiDoubleTap = SideQuest(
  id: 'upi-double-tap',
  topic: 'PAYMENTS',
  minutes: 3,
  title: 'The payment timed out after success. How do you retry safely?',
  hook:
      'You tap Pay.\n\nThe bank debits your account.\n\nYour app times out before the response arrives.\n\nYou tap Pay again.\n\nHow do you prevent two successful payments?',
  question: 'How do you make a payment retry safe?',
  options: [
    QuestOption(
      id: 'gateway-ignores-taps',
      label: 'The payment gateway ignores fast repeated taps.',
      feedback:
          'Timing heuristics are not a correctness guarantee; a slow network can create the same pattern from two genuinely separate user actions.',
    ),
    QuestOption(
      id: 'button-disabled',
      label: 'The app disables the button after the first tap.',
      feedback:
          "Good UX, but it can't stop a network-level retry, a backgrounded app resending the request, or a duplicate webhook.",
    ),
    QuestOption(
      id: 'idempotency-key',
      label: 'Reuse one idempotency key for the payment.',
      isCorrect: true,
      feedback:
          'Correct. The key lets the server recognize a retry, but only within its documented scope and retention window.',
    ),
  ],
  answer:
      "An idempotency key prevents retries from creating a second logical payment within the provider's documented scope and retention window. The service atomically claims the key, rejects reuse with different parameters, and persists the operation state. If charging happens in another system, it forwards the same key when supported or reconciles using a stable merchant order ID.",
  eli5:
      'Like a ticket counter that stamps your hand; showing the same stamped hand again gets you back in, not a second ticket.',
  engineering:
      'The client creates the key before the first call and reuses it only for that operation. A unique constraint serializes concurrent attempts. The stored record includes a request fingerprint and an operation status such as processing, succeeded, or failed, so a retry cannot silently change parameters. A local database transaction cannot atomically cover a remote processor, so the service must propagate the key upstream or reconcile an ambiguous result before retrying the charge.',
  architecture: [
    ArchitectureStep(
      'Client',
      'Creates one stable idempotency key for the logical payment and reuses it on retries.',
    ),
    ArchitectureStep(
      'Payment API',
      'Validates that the same key is not reused with different payment parameters.',
    ),
    ArchitectureStep(
      'Transactional store',
      'Atomically claims the key and records the local payment state.',
    ),
    ArchitectureStep(
      'Processor and reconciler',
      'Forwards a stable reference where supported and reconciles ambiguous external outcomes.',
    ),
  ],
  concepts: [idempotency, retriesAndBackoff, atLeastOnceDelivery],
  scaleTwist:
      "The gateway's webhook confirming settlement arrives twice because the gateway itself retried on a timeout. Which boundary needs deduplication now; the client, the API, or the webhook handler?",
  tradeoff:
      'Persisting idempotency keys costs storage and requires a cleanup/expiry policy, but the alternative; silent duplicate charges; is far more expensive in refunds, chargebacks, and trust.',
  interviewFollowup:
      'What happens when a retry arrives after its idempotency record expires, and how should retention relate to the payment reconciliation window?',
  status: VerificationStatus.engineeringInference,
  sources: [
    Source(
      'Stripe API documentation: Idempotent requests',
      'https://docs.stripe.com/api/idempotent_requests',
    ),
  ],
);
