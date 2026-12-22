import '../concepts/databases.dart';
import '../concepts/interview_fundamentals.dart';
import '../side_quest.dart';

const replicaFailoverLag = SideQuest(
  id: 'replica-failover-lag',
  topic: 'DATABASES',
  minutes: 4,
  title: 'The comment saved, then vanished on refresh. Which read lied?',
  hook:
      "The primary database fails.\n\nThe replica is promoted in seconds.\n\nA user refreshes and sees yesterday's data.\n\nHow much data did the failover silently lose?",
  question: 'What happens when a replica is promoted with stale data?',
  options: [
    QuestOption(
      id: 'never-saved',
      label:
          'The comment was actually never saved, despite the success message.',
      feedback:
          'The scenario explicitly assumes a durable primary commit, so the likely problem is on the read path.',
    ),
    QuestOption(
      id: 'replica-lag',
      label: 'The replica had not applied the latest write.',
      isCorrect: true,
      feedback:
          'Correct; this is classic replica lag: the read landed on a replica that is a few milliseconds to seconds behind the primary.',
    ),
    QuestOption(
      id: 'spam-filter-deleted',
      label: 'The comment was deleted by a spam filter within milliseconds.',
      feedback:
          'Possible in theory, but the scenario as described is the textbook signature of replication lag, not moderation.',
    ),
  ],
  answer:
      "The primary committed the write, but the follow-up read reached an asynchronous replica that had not applied it yet. Preserve read-your-writes by routing the session to the primary, waiting for a replica to reach the write's log position or version, or using a suitable session or quorum consistency mode.",
  eli5:
      "A newspaper is printed centrally but takes a few minutes to reach every newsstand; checking the newsstand right after the presses ran can show yesterday's edition.",
  engineering:
      'Many primary-replica deployments acknowledge on the primary and ship WAL or binlog records asynchronously. The write response can carry a commit LSN or version; a later read can select a sufficiently caught-up replica, wait within a deadline, or fall back to the primary. A short session token or bounded sticky-primary window avoids routing every future read to the primary.',
  architecture: [
    ArchitectureStep(
      'Primary commit',
      'Durably records the write and returns a version or log position.',
    ),
    ArchitectureStep(
      'Replication stream',
      'Transfers committed changes asynchronously or synchronously according to policy.',
    ),
    ArchitectureStep(
      'Replica apply',
      'May trail the writer even after receiving data, depending on apply progress.',
    ),
    ArchitectureStep(
      'Session-aware read router',
      'Pins or waits when the caller requires read-your-writes consistency.',
    ),
  ],
  concepts: [databaseReplication, readReplicaLag, consistencyModels],
  scaleTwist:
      'The primary is now in a different region than most read replicas, and cross-region replication lag has grown to several seconds. Does read-your-writes routing to the primary still scale?',
  tradeoff:
      'Asynchronous replication improves latency and read scaling but permits stale reads. Synchronous replication adds latency and can reduce write availability, and it only helps a later read when that read targets a replica known to have received or applied the commit.',
  interviewFollowup:
      'How would you implement read-your-writes consistency without routing every single read from that user to the primary forever?',
  status: VerificationStatus.engineeringInference,
  state: PublicationState.quarantined,
  problem:
      'The story is about writes lost in a failover, but the answer is about slow copies. Reading from the main database cannot bring lost writes back.',
  sources: [],
);
