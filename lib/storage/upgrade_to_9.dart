import 'package:drift/drift.dart';

import 'database.dart';

/// Moves a database from any earlier version. Old answers become the start of
/// the answer log, and interview drafts become design answers. A topic that was
/// started more than once keeps the fullest attempt.
Future<void> upgradeTo9(SideQuestDatabase db, Migrator m, int from) async {
  if (from < 5) await m.createTable(db.mentorMessages);
  if (from < 7) await m.createTable(db.appSettings);
  await m.createTable(db.answers);
  await m.createTable(db.designAnswers);
  await m.createTable(db.designChecks);

  final best = _bestChoicesInVersion8.map((id) => "'$id'").join(', ');
  await db.customStatement('''
    INSERT INTO answers (scene_id, choice_id, verdict, day, answered_at)
    SELECT sidequest_id, selected_option_id,
      CASE WHEN sidequest_id || '/' || selected_option_id IN ($best)
        THEN 'fits' ELSE 'breaks' END,
      CAST(julianday(date(completed_at, 'unixepoch', 'localtime'))
        - julianday('1970-01-01') AS INTEGER),
      completed_at
    FROM user_sidequest_interactions
    WHERE completed_at IS NOT NULL AND selected_option_id IS NOT NULL
    ORDER BY completed_at
  ''');
  if (from >= 4) {
    for (final MapEntry(key: topic, value: briefId) in _briefs.entries) {
      for (final MapEntry(key: section, value: steps) in _sections.entries) {
        await db.customStatement(
          '''
          INSERT INTO design_answers (brief_id, section, content)
          SELECT ?, ?, group_concat(content, char(10) || char(10)) FROM (
            SELECT content FROM interview_messages
            WHERE step IN (${steps.join(', ')}) AND session_id = (
              SELECT s.id FROM interview_sessions s
              JOIN interview_messages m ON m.session_id = s.id
              WHERE s.topic = ? GROUP BY s.id
              ORDER BY count(*) DESC, s.updated_at DESC LIMIT 1)
            ORDER BY step)
          HAVING count(*) > 0
          ''',
          [briefId, section, topic],
        );
      }
    }
  }
  await db.customStatement(
    "DELETE FROM app_settings WHERE key = 'feed_position' OR key LIKE 'draft/%'",
  );
  for (final table in const [
    'concepts',
    'concept_relationships',
    'sidequests',
    'sidequest_options',
    'sidequest_concepts',
    'user_concept_states',
    'user_sidequest_interactions',
    'daily_recommendations',
    'interview_sessions',
    'interview_messages',
    'interview_reviews',
  ]) {
    await m.deleteTable(table);
  }
  // Drift writes the version after the transaction. If the app is killed in
  // between, the upgrade would run again on tables that are gone.
  await db.customStatement('PRAGMA user_version = 9');
}

/// Old interview topics and the briefs that replaced them.
const _briefs = {
  'Design WhatsApp': 'group-chat',
  'Design Instagram Feed': 'photo-feed',
  'Design Uber': 'ride-matching',
  'Design YouTube': 'video-sharing',
  'Design Dropbox': 'file-sync',
  'Design a URL Shortener': 'short-links',
  'Design Google Docs': 'shared-document',
  'Design Ticketmaster': 'ticket-sales',
};

/// Which of the eight old steps went into each section.
const _sections = {
  'needs': [0],
  'numbers': [1],
  'design': [2, 3, 4],
  'hard-part': [5, 7],
  'failure': [6],
};

const _bestChoicesInVersion8 = [
  'ab-test-experiment-store/deterministic-hash-bucket',
  'ad-auction-latency-budget/parallel-fanout-timeout',
  'api-versioning-mobile-break/additive-not-breaking',
  'blue-green-schema-break/shared-db-migration',
  'cache-cluster-resize/consistent-hashing-ring',
  'canary-release-regression/real-traffic-diversity',
  'cap-theorem-checkout/cp-vs-ap-choice',
  'cdc-search-index-sync/cdc-tails-wal',
  'cdn-video-thumbnails/cdn-edge-replication',
  'celebrity-post/hot-partition-stampede',
  'chaos-engineering-spof/shared-hidden-dependency',
  'chat-presence-status/websocket-connection-state',
  'chat-read-receipts-at-scale/high-water-mark-cursor',
  'click-analytics-write-heavy-ingestion/append-log-async-aggregate',
  'clock-skew-lock-ttl/clock-disagreement',
  'cold-start-serverless-latency/cold-start-explanation',
  'concert-seat-lock/distributed-lock-or-conditional-update',
  'connection-pool-exhaustion-spike/pool-cap-exhausted',
  'content-moderation-upload-pipeline/tiered-sync-async',
  'database-leader-crash/raft-majority-vote',
  'distributed-cron-exactly-once-illusion/lock-plus-idempotent',
  'distributed-trace-latency-spike/shared-trace-id-spans',
  'dropbox-sync-conflict/revision-conflict-copy',
  'feature-flag-inconsistent-ux/deterministic-bucketing',
  'flash-sale-inventory-oversell/atomic-conditional-decrement',
  'gossip-protocol-membership/gossip-random-peers',
  'graphql-n-plus-one-scale/per-resolver-n-plus-one',
  'grpc-vs-rest-internal/volume-justifies-grpc',
  'image-thumbnail-pipeline-scale/pregenerate-derived-assets',
  'instagram-explore-fanout/precomputed-at-write',
  'load-balancer-choice/l4-vs-l7-visibility',
  'log-aggregation-at-scale/agent-ship-with-buffering',
  'metrics-ingestion-downsampling/downsample-on-age',
  'mobile-game-leaderboard-scale/sorted-set-structure',
  'mtls-rotation-outage/cert-rotation-pipeline-failure',
  'multi-region-conflict-resolution/accept-and-merge',
  'multiplayer-state-reconciliation/predict-then-reconcile',
  'netflix-recommendation-serving/offline-online-split',
  'notification-digest-batching/buffer-then-digest',
  'oom-pod-eviction-storm/no-limit-node-pressure',
  'payment-gateway-circuit-breaker/circuit-breaker-fail-fast',
  'payment-ledger-reconciliation-mismatch/scheduled-diff-reconciliation',
  'push-notification-fanout-storm/parallel-batch-workers',
  'queue-backpressure-flood/scale-and-signal-backpressure',
  'rate-limiter-abuse/shared-redis-counter',
  'replica-failover-lag/replica-lag',
  'search-autocomplete-latency/precomputed-prefix-index',
  'service-discovery-deploy-failure/stale-registry-entry',
  'service-mesh-sidecar-latency/sidecar-hop-overhead',
  'split-brain-leader-election/quorum-majority',
  'surge-pricing-live-calculation/per-cell-streaming-multiplier',
  'thundering-herd-restart-storm/synchronized-reconnect-burst',
  'two-phase-commit-vs-saga/saga-compensate',
  'uber-dispatch-matching/batched-optimization',
  'upi-double-tap/idempotency-key',
  'url-shortener-collisions/sharded-id-generator',
  'webhook-exactly-once-illusion/idempotent-handler-regardless',
  'whatsapp-group/depends-fanout',
];
