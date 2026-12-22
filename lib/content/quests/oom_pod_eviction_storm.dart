import '../concepts/architecture.dart';
import '../concepts/reliability.dart';
import '../concepts/scalability.dart';
import '../side_quest.dart';

const oomPodEvictionStorm = SideQuest(
  id: 'oom-pod-eviction-storm',
  topic: 'RELIABILITY',
  minutes: 4,
  title:
      'One misbehaving pod causes twelve unrelated, healthy pods on the same node to get killed. Why did the orchestrator kill the innocent ones?',
  hook:
      "A memory leak in one service slowly consumes more and more of a node's memory.\n\nWhen it finally tips the node into memory pressure, Kubernetes evicts a dozen completely unrelated pods that were behaving perfectly normally, on the same node.",
  question:
      "How does one pod's memory leak cause the orchestrator to evict other, healthy pods on the same node, and how do you prevent that blast radius?",
  options: [
    QuestOption(
      id: 'random-eviction-bug',
      label:
          'Kubernetes evicted the healthy pods randomly, as a bug in its scheduler.',
      feedback:
          'Eviction is performed by the kubelet, not the scheduler, and follows documented ranking: whether usage exceeds requests, Pod Priority, then usage relative to requests.',
    ),
    QuestOption(
      id: 'no-limit-node-pressure',
      label:
          'The leaking pod had no memory limit set, so it kept consuming node memory until the node itself was under pressure; at which point the kubelet evicted other pods (often those using more memory than they requested) to protect the node overall.',
      isCorrect: true,
      feedback:
          'Exactly. A missing or overly high limit can let the leak create node pressure. The leaking pod is not guaranteed to be the first victim because eviction ranking also depends on requests and Pod Priority.',
    ),
    QuestOption(
      id: 'scheduling-order',
      label:
          'The other pods were killed because they were scheduled after the leaking pod and got deprioritized.',
      feedback:
          'Scheduling order at pod creation time has no bearing on eviction decisions later; eviction is based on current memory usage relative to requests and priority class, evaluated at the moment of pressure, not creation order.',
    ),
  ],
  answer:
      'The leak pushed available node memory below an eviction threshold. The kubelet first separates pods using more than their requests, then considers Pod Priority, then relative overage. A healthy Burstable pod with an undersized request can therefore be evicted before a higher-priority leaking pod whose usage remains below a large request. Eviction protects the node, not a judgment about which pod caused the pressure.',
  eli5:
      'An overloaded lifeboat: the crew has to throw cargo overboard to keep the boat from sinking, and they start with whatever looks heaviest relative to what was supposed to be loaded; not necessarily the actual cause of the boat being overloaded in the first place.',
  engineering:
      'A container memory limit lets its cgroup contain an individual overage, while requests guide scheduling and influence eviction ranking. Limits alone do not eliminate node pressure: summed limits can exceed node capacity, a high limit may sit above the eviction point, and system processes also need memory. Use measured requests, bounded limits, node and system reservations, suitable priorities, controlled overcommit, and alerts on working set and available memory. Guaranteed-class pods tend to be evicted later but are not immune when the node must recover.',
  architecture: [
    ArchitectureStep(
      'Scheduled pods',
      'Receive placement based partly on requested memory, not future peak usage.',
    ),
    ArchitectureStep(
      'Node memory pressure',
      'Crosses a kubelet eviction threshold as workloads and system processes consume memory.',
    ),
    ArchitectureStep(
      'Eviction ranking',
      'Considers request overage, Pod Priority, and relative overage for eligible pods.',
    ),
    ArchitectureStep(
      'Capacity controls',
      'Combine realistic requests, limits, reservations, priorities, and monitored headroom.',
    ),
  ],
  concepts: [memoryPressureEviction, containerOrchestration, horizontalScaling],
  scaleTwist:
      'The leaking container is now contained but restart churn degrades neighboring workloads. How would CPU requests and limits, restart backoff, topology spread, or dedicated nodes reduce the next blast radius?',
  tradeoff:
      'Requests, limits, priority, and node headroom improve isolation but reserve capacity and can reject or terminate legitimate bursts when set poorly. Choose them from observed distributions and failure tests, not guesses.',
  interviewFollowup:
      'How would you choose requests, limits, priority, and node headroom so a legitimate spike does not evict critical workloads?',
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'Kubernetes documentation, "Node-pressure Eviction"',
      'https://kubernetes.io/docs/concepts/scheduling-eviction/node-pressure-eviction/',
    ),
    Source(
      'Kubernetes documentation, "Managing Resources for Containers"',
      'https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/',
    ),
  ],
);
