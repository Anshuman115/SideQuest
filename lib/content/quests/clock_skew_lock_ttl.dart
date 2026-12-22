import '../concepts/distributed_systems.dart';
import '../concepts/reliability.dart';
import '../side_quest.dart';

const clockSkewLockTtl = SideQuest(
  id: 'clock-skew-lock-ttl',
  topic: 'DISTRIBUTED SYSTEMS',
  minutes: 4,
  title:
      'A distributed lock with a 10-second TTL let two processes write to the same file at once. Neither crashed. What happened?',
  hook:
      'Process A acquired a 10-second lease, then paused or was delayed before writing.\n\nBy the time it resumed, the lock service had expired the lease and granted it to Process B.',
  question: 'What can clock drift do to a distributed lock?',
  options: [
    QuestOption(
      id: 'clock-disagreement',
      label: 'A paused holder can lose its lease before it writes.',
      isCorrect: true,
      feedback:
          'Exactly. Acquisition time, network delay, process suspension, long garbage collection, scheduling stalls, and clock-rate error can consume the lease before the protected operation occurs.',
    ),
    QuestOption(
      id: 'network-speed',
      label:
          'The network was slow, but the holder correctly subtracted acquisition time and stopped before the remaining lease window ended.',
      feedback:
          'Network delay matters because it consumes lease time. If the client accounts for it and refuses to act after the remaining validity window, delay alone does not violate safety.',
    ),
    QuestOption(
      id: 'lock-service-bug',
      label: 'The lock service itself has a bug in how it stores TTLs.',
      feedback:
          'The service expired and reassigned the lease correctly. The unsafe behavior is the stale holder continuing to write after its conservative validity window ended.',
    ),
  ],
  answer:
      'A lease protects work only during its remaining validity window. Time spent acquiring the lease, network delay, process pauses, scheduling stalls, and clock-rate error can leave a client acting after expiry. A static wall-clock offset alone is not enough if elapsed time is measured correctly with a monotonic clock. The protected operation must stop before the conservative validity window ends.',
  eli5:
      "Two people's watches are each a few minutes off in different directions. One of them is sure they still have five minutes left on a parking meter, according to their own watch, while the meter itself; running on its own clock; has already expired and let someone else take the spot.",
  engineering:
      'A safer lease algorithm subtracts acquisition time, uses a monotonic clock, includes a drift margin, and refuses work after the conservative remaining window. That still cannot protect a client paused between its final check and the write. A fencing token closes that gap only when the protected resource records the highest token it accepted and rejects lower tokens. A longer TTL or tighter time synchronization reduces risk but does not give that stale-writer guarantee.',
  architecture: [
    ArchitectureStep(
      'Lease service',
      'Grants a time-bounded lease with a monotonically increasing fencing token.',
    ),
    ArchitectureStep(
      'Paused old holder',
      'May resume after its lease expired because of delay, suspension, or drift.',
    ),
    ArchitectureStep(
      'New holder',
      'Receives a newer lease and a higher fencing token.',
    ),
    ArchitectureStep(
      'Protected resource',
      'Rejects every operation carrying a token older than the latest accepted token.',
    ),
  ],
  concepts: [clockSkew, fencingToken, distributedLock],
  scaleTwist:
      "Even after adding fencing tokens, a downstream system that isn't token-aware (e.g. a legacy file write with no way to check a token) is still vulnerable. What architectural change do you make to that downstream system to actually close the gap?",
  tradeoff:
      "Fencing tokens require every protected resource to be modified to check and enforce them; for legacy systems that can't be changed, the practical mitigation is a conservative TTL plus monitoring for lock-holder pauses, which reduces but never eliminates the risk.",
  interviewFollowup:
      'Why do monotonic elapsed-time checks and a drift margin reduce risk, while only a token-aware protected resource can reject a stale writer?',
  status: VerificationStatus.publiclyDocumented,
  state: PublicationState.quarantined,
  problem:
      'The question asks about clocks that disagree. The answer is about a server that paused while it held a lock.',
  sources: [
    Source(
      'Martin Kleppmann, "How to do distributed locking"',
      'https://martin.kleppmann.com/2016/02/08/how-to-do-distributed-locking.html',
    ),
    Source(
      'Google Chubby lock service paper',
      'https://research.google/pubs/the-chubby-lock-service-for-loosely-coupled-distributed-systems/',
    ),
  ],
);
