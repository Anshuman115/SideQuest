import '../concepts/interview_fundamentals.dart';
import '../concepts/messaging.dart';
import '../concepts/networking.dart';
import '../side_quest.dart';

const chatPresenceStatus = SideQuest(
  id: 'chat-presence-status',
  topic: 'MESSAGING',
  minutes: 4,
  title:
      'The green dot says online. Can you trust it across millions of users?',
  hook:
      'The green dot says online.\n\nThe phone lost Wi-Fi two minutes ago.\n\nMillions of users are watching that tiny status change.\n\nHow do you make presence feel real when the network never is?',
  question: 'How can an online status stay useful when networks fail?',
  options: [
    QuestOption(
      id: 'poll-db-frequently',
      label:
          "Poll the database for every user's last-seen timestamp every few seconds.",
      feedback:
          'Polling at that frequency for millions of users generates enormous, mostly-wasted database load.',
    ),
    QuestOption(
      id: 'websocket-connection-state',
      label: 'Track sessions and publish presence to authorized subscribers.',
      isCorrect: true,
      feedback:
          'Correct. A live connection is evidence, but leases, multiple devices, privacy, and transient disconnects define the visible status.',
    ),
    QuestOption(
      id: 'presence-on-message-only',
      label: 'Presence is only updated when you send a message.',
      feedback:
          'That would make everyone appear offline unless actively typing, which does not match what users actually see.',
    ),
  ],
  answer:
      'Presence is an eventually consistent application state. Gateways maintain leased sessions for each active device, refresh them through heartbeats, and mark a user offline only when all sessions expire. Authorized subscribers receive changes through pub/sub, usually with a grace period to hide transient disconnects.',
  eli5:
      "Each device renews a short visitor pass. If all of a user's passes expire, the system shows them as offline.",
  engineering:
      'A gateway holds each long-lived connection and refreshes a lease on heartbeat. Multiple device leases are aggregated, so one disconnect does not mark the user offline while another device remains active. A routing registry or broker distributes changes only to authorized subscribers. Heartbeat timeout, disconnect debounce, privacy settings, and background-app behavior make presence approximate rather than a perfectly current fact.',
  architecture: [
    ArchitectureStep(
      'Device sessions',
      'Represents each active device independently rather than equating one socket with one user.',
    ),
    ArchitectureStep(
      'Gateway heartbeats',
      'Refreshes leased sessions while balancing detection speed against battery and bandwidth.',
    ),
    ArchitectureStep(
      'Presence store',
      'Marks a user offline only after all authorized sessions expire.',
    ),
    ArchitectureStep(
      'Presence pub/sub',
      'Sends eventually consistent changes only to authorized subscribers.',
    ),
  ],
  concepts: [websocketProtocol, messageQueue, consistencyModels],
  scaleTwist:
      'A user has three devices open at once; phone, laptop, tablet. How do you decide whether they are "online" if one disconnects but two remain connected?',
  tradeoff:
      'Short heartbeat intervals detect failures quickly but consume more battery, bandwidth, and gateway capacity. Longer leases reduce that cost but leave stale online indicators visible for longer and complicate stateful failover.',
  interviewFollowup:
      'How would you design presence to gracefully degrade if the pub/sub layer distributing status changes goes down?',
  status: VerificationStatus.engineeringInference,
  sources: [],
);
