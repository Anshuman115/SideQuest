import '../concepts/databases.dart';
import '../concepts/messaging.dart';
import '../concepts/reliability.dart';
import '../side_quest.dart';

const paymentLedgerReconciliationMismatch = SideQuest(
  id: 'payment-ledger-reconciliation-mismatch',
  topic: 'RELIABILITY',
  minutes: 4,
  title:
      "Your internal ledger says a customer was charged. The payment processor's report says they weren't. Who is right?",
  hook:
      "Both systems believe their own record.\n\nNobody wrote a bug on purpose.\n\nBut somewhere between your webhook handler and the processor's settlement file, one event either got lost or got double-counted; and it involves real money.",
  question:
      "How do you design a system to catch and resolve discrepancies between your internal payment ledger and an external payment processor's records?",
  options: [
    QuestOption(
      id: 'trust-internal-only',
      label:
          "Trust the internal ledger as the source of truth and ignore the processor's reports.",
      feedback:
          "Defeats the entire point; the processor is the system that actually moved the money, so if your internal record disagrees with it, your ledger could be the one that's wrong.",
    ),
    QuestOption(
      id: 'scheduled-diff-reconciliation',
      label:
          'Normalize the same payment lifecycle stages, reconcile stable IDs and monetary fields on a schedule, then route persistent mismatches to an exceptions queue.',
      isCorrect: true,
      feedback:
          'Correct. Matching capture to capture or settlement to settlement avoids false mismatches, while an exception workflow preserves an auditable path for genuine differences.',
    ),
    QuestOption(
      id: 'auto-overwrite-ledger',
      label:
          "Automatically overwrite the internal ledger with whatever the processor's report says whenever they disagree.",
      feedback:
          'Silently trusting one side without investigation risks masking a real bug (like a lost webhook or a double-processed refund) instead of catching it, and can itself corrupt legitimate internal records.',
    ),
  ],
  answer:
      'First compare records at the same lifecycle stage: authorization, capture, refund, settlement, and payout are different events. Normalize processor IDs, event type, currency, gross amount, fees, net amount, and accounting date. Allow documented settlement delay before escalating. Persistent missing or unequal records enter an exceptions workflow, and any correction is appended as an auditable ledger entry rather than overwriting history.',
  eli5:
      "Balancing your checkbook against your bank statement at month end; most entries line up instantly, but the two or three that don't get circled for you to actually look into, not silently erased to make the totals match.",
  engineering:
      'The ledger records each transition separately, such as capture, fee, refund, settlement, and payout. A reconciliation worker ingests a complete processor report, validates its checksum and control totals, and waits for an agreed watermark so late records do not become false exceptions. Matching uses the processor transaction ID plus type, currency, amounts, and time window, including one-to-many cases such as fees or grouped payouts. Automated retries repair transient gaps; unresolved differences keep both records side by side and are resolved through append-only correction entries with an audit trail.',
  architecture: [
    ArchitectureStep(
      'Immutable ledger',
      'Records balanced internal entries with stable transaction references.',
    ),
    ArchitectureStep(
      'Provider settlement feed',
      'Supplies independent external records and settlement status.',
    ),
    ArchitectureStep(
      'Reconciliation matcher',
      'Matches by stable keys, amount, currency, and expected timing.',
    ),
    ArchitectureStep(
      'Exception workflow',
      'Classifies discrepancies and routes safe repair or human investigation.',
    ),
  ],
  concepts: [
    ledgerReconciliation,
    atLeastOnceDelivery,
    idempotency,
    acidTransactions,
  ],
  scaleTwist:
      "The processor briefly returned a corrupted settlement file that under-reported one day's transactions, and your reconciliation job flagged 40,000 false mismatches overnight, paging the on-call team. How do you make the reconciliation process itself resilient to a bad input file rather than trusting it blindly?",
  tradeoff:
      'Longer watermarks reduce false mismatches from settlement delay but postpone detection of real loss. Shorter windows detect problems sooner but require more automated retry and exception triage.',
  interviewFollowup:
      "How would you design the reconciliation job to detect that the processor's own settlement file was itself corrupted or incomplete, rather than treating every gap as a ledger bug?",
  status: VerificationStatus.engineeringInference,
  sources: [],
);
