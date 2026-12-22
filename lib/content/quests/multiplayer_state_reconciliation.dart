import '../concepts/architecture.dart';
import '../concepts/networking.dart';
import '../side_quest.dart';

const multiplayerStateReconciliation = SideQuest(
  id: 'multiplayer-state-reconciliation',
  topic: 'ARCHITECTURE',
  minutes: 5,
  title:
      'You press "jump" and your character jumps instantly on screen; before the server even knows you pressed anything. Why does that not break the game?',
  hook:
      'Waiting for a server round-trip before showing every action feels slow.\n\nTrusting the client as authority makes false state easy to report.\n\nPrediction gives fast local feedback while the server keeps the canonical simulation.',
  question:
      'How do multiplayer games make input feel instant despite network latency while keeping the server authoritative?',
  options: [
    QuestOption(
      id: 'wait-for-server-confirm',
      label:
          'The client waits for server confirmation before rendering any action, guaranteeing correctness at the cost of feel.',
      feedback:
          'This is correct but describes exactly the sluggish, laggy-feeling multiplayer experience that client-side prediction exists to avoid.',
    ),
    QuestOption(
      id: 'predict-then-reconcile',
      label:
          'The client predicts and renders the result of its own input immediately, while the server remains authoritative and corrects the client if its predicted state ever diverges.',
      isCorrect: true,
      feedback:
          "This is client-side prediction with server reconciliation: instant local feedback for the player, with the server's authoritative state as the actual source of truth that quietly corrects any drift.",
    ),
    QuestOption(
      id: 'client-authoritative-relay',
      label:
          'The client is the sole authority on its own state, and the server just relays what each client reports to all the others.',
      feedback:
          'Removes any ability to prevent cheating or physics violations, since any modified client can simply report false state and the server has no independent check on it.',
    ),
  ],
  answer:
      'The client predicts local movement immediately and sends sequenced inputs to the authoritative server. Server snapshots acknowledge the last processed input. On receipt, the client restores the authoritative state and replays newer unacknowledged inputs. Small differences can be smoothed visually; large or security-sensitive corrections may need to snap. Server authority limits false state reports but does not prevent every form of cheating.',
  eli5:
      'Assuming the traffic light is about to turn green and starting to ease off the brake a half-second early; if you guessed right, nothing changes; if you guessed wrong, you brake again quickly, and from the outside it barely looked like a mistake.',
  engineering:
      'Many real-time games use UDP or another datagram transport to avoid TCP head-of-line blocking, but UDP does not make lost input harmless. Inputs carry sequence numbers and critical commands may be repeated in later packets or use selective reliability. The server validates and simulates accepted inputs at fixed ticks, then sends snapshots with the last processed sequence. The client rewinds to a snapshot and replays newer inputs. Newer state can supersede stale snapshots, while important one-time actions need reliable delivery semantics.',
  architecture: [
    ArchitectureStep(
      'Local prediction',
      'Applies player input immediately to hide network delay.',
    ),
    ArchitectureStep(
      'Input stream',
      'Sends sequenced commands to the authoritative server.',
    ),
    ArchitectureStep(
      'Authoritative simulation',
      'Validates input and advances the official game state.',
    ),
    ArchitectureStep(
      'Reconciliation',
      'Rewinds to server state and reapplies unacknowledged local inputs.',
    ),
  ],
  concepts: [clientSidePrediction, gameStateAuthority, tcpVsUdp],
  scaleTwist:
      'A hitscan shot reaches the server 150ms after the player fired. How far should the server rewind target history, and how do you cap that trust window so high latency does not create unfair hits?',
  tradeoff:
      'Prediction improves responsiveness but adds input buffering, replay, correction, and transport complexity. More smoothing hides jitter but delays convergence; aggressive correction is accurate but causes visible rubber-banding.',
  interviewFollowup:
      "How would you implement lag compensation so that a high-latency player's shot, validated against a rewound version of the server state, feels fair to the low-latency player being shot at?",
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'Valve Developer Community: Source Multiplayer Networking',
      'https://developer.valvesoftware.com/wiki/Source_Multiplayer_Networking',
    ),
  ],
);
