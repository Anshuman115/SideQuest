import 'concept.dart';
import 'quest.dart';
import 'quests/ab_test_experiment_store.dart';
import 'quests/ad_auction_latency_budget.dart';
import 'quests/api_versioning_mobile_break.dart';
import 'quests/blue_green_schema_break.dart';
import 'quests/cache_cluster_resize.dart';
import 'quests/canary_release_regression.dart';
import 'quests/cap_theorem_checkout.dart';
import 'quests/cdc_search_index_sync.dart';
import 'quests/cdn_video_thumbnails.dart';
import 'quests/celebrity_post.dart';
import 'quests/chaos_engineering_spof.dart';
import 'quests/chat_presence_status.dart';
import 'quests/chat_read_receipts_at_scale.dart';
import 'quests/click_analytics_write_heavy_ingestion.dart';
import 'quests/clock_skew_lock_ttl.dart';
import 'quests/cold_start_serverless_latency.dart';
import 'quests/column_change_locks_table.dart';
import 'quests/concert_seat_lock.dart';
import 'quests/connection_pool_exhaustion_spike.dart';
import 'quests/content_moderation_upload_pipeline.dart';
import 'quests/database_leader_crash.dart';
import 'quests/deploy_drops_requests.dart';
import 'quests/distributed_cron_exactly_once_illusion.dart';
import 'quests/distributed_trace_latency_spike.dart';
import 'quests/dns_move_old_address.dart';
import 'quests/dropbox_sync_conflict.dart';
import 'quests/events_out_of_order.dart';
import 'quests/failover_lost_write.dart';
import 'quests/feature_flag_inconsistent_ux.dart';
import 'quests/flash_sale_inventory_oversell.dart';
import 'quests/gossip_protocol_membership.dart';
import 'quests/graphql_n_plus_one_scale.dart';
import 'quests/grpc_vs_rest_internal.dart';
import 'quests/image_thumbnail_pipeline_scale.dart';
import 'quests/instagram_explore_fanout.dart';
import 'quests/load_balancer_choice.dart';
import 'quests/log_aggregation_at_scale.dart';
import 'quests/logged_out_token_works.dart';
import 'quests/login_code_stolen.dart';
import 'quests/metrics_ingestion_downsampling.dart';
import 'quests/missing_id_flood.dart';
import 'quests/mobile_game_leaderboard_scale.dart';
import 'quests/mtls_rotation_outage.dart';
import 'quests/multi_region_conflict_resolution.dart';
import 'quests/multiplayer_state_reconciliation.dart';
import 'quests/netflix_recommendation_serving.dart';
import 'quests/notification_digest_batching.dart';
import 'quests/one_slow_shard.dart';
import 'quests/oom_pod_eviction_storm.dart';
import 'quests/order_saved_event_lost.dart';
import 'quests/pagination_skips_rows.dart';
import 'quests/payment_gateway_circuit_breaker.dart';
import 'quests/payment_ledger_reconciliation_mismatch.dart';
import 'quests/photo_storage_estimate.dart';
import 'quests/poison_message_blocks_queue.dart';
import 'quests/power_cut_lost_orders.dart';
import 'quests/push_notification_fanout_storm.dart';
import 'quests/queue_backpressure_flood.dart';
import 'quests/rate_limiter_abuse.dart';
import 'quests/replica_failover_lag.dart';
import 'quests/search_autocomplete_latency.dart';
import 'quests/sensor_writes_slow_index.dart';
import 'quests/service_discovery_deploy_failure.dart';
import 'quests/service_mesh_sidecar_latency.dart';
import 'quests/slow_chain_timeouts.dart';
import 'quests/split_brain_leader_election.dart';
import 'quests/stale_price_in_cache.dart';
import 'quests/stolen_backup.dart';
import 'quests/surge_pricing_live_calculation.dart';
import 'quests/thundering_herd_restart_storm.dart';
import 'quests/two_phase_commit_vs_saga.dart';
import 'quests/two_phones_one_cart.dart';
import 'quests/uber_dispatch_matching.dart';
import 'quests/upi_double_tap.dart';
import 'quests/url_shortener_collisions.dart';
import 'quests/webhook_exactly_once_illusion.dart';
import 'quests/webhook_forged_event.dart';
import 'quests/whatsapp_group.dart';

/// By topic, easiest first. New learners meet the first one first.
const quests = <Quest>[
  upiDoubleTap,
  concertSeatLock,
  flashSaleInventoryOversell,
  webhookExactlyOnceIllusion,
  paymentLedgerReconciliationMismatch,
  twoPhaseCommitVsSaga,
  paginationSkipsRows,
  replicaFailoverLag,
  capTheoremCheckout,
  connectionPoolExhaustionSpike,
  powerCutLostOrders,
  searchAutocompleteLatency,
  twoPhonesOneCart,
  urlShortenerCollisions,
  databaseLeaderCrash,
  failoverLostWrite,
  mobileGameLeaderboardScale,
  multiRegionConflictResolution,
  sensorWritesSlowIndex,
  splitBrainLeaderElection,
  cdnVideoThumbnails,
  imageThumbnailPipelineScale,
  stalePriceInCache,
  cacheClusterResize,
  celebrityPost,
  missingIdFlood,
  netflixRecommendationServing,
  notificationDigestBatching,
  poisonMessageBlocksQueue,
  queueBackpressureFlood,
  clickAnalyticsWriteHeavyIngestion,
  eventsOutOfOrder,
  instagramExploreFanout,
  logAggregationAtScale,
  pushNotificationFanoutStorm,
  whatsappGroup,
  cdcSearchIndexSync,
  metricsIngestionDownsampling,
  orderSavedEventLost,
  photoStorageEstimate,
  rateLimiterAbuse,
  thunderingHerdRestartStorm,
  chaosEngineeringSpof,
  coldStartServerlessLatency,
  distributedTraceLatencySpike,
  oneSlowShard,
  paymentGatewayCircuitBreaker,
  slowChainTimeouts,
  clockSkewLockTtl,
  distributedCronExactlyOnceIllusion,
  oomPodEvictionStorm,
  dnsMoveOldAddress,
  loadBalancerChoice,
  graphqlNPlusOneScale,
  grpcVsRestInternal,
  serviceDiscoveryDeployFailure,
  gossipProtocolMembership,
  serviceMeshSidecarLatency,
  apiVersioningMobileBreak,
  deployDropsRequests,
  featureFlagInconsistentUx,
  blueGreenSchemaBreak,
  canaryReleaseRegression,
  abTestExperimentStore,
  columnChangeLocksTable,
  loggedOutTokenWorks,
  stolenBackup,
  contentModerationUploadPipeline,
  loginCodeStolen,
  webhookForgedEvent,
  mtlsRotationOutage,
  chatPresenceStatus,
  dropboxSyncConflict,
  chatReadReceiptsAtScale,
  surgePricingLiveCalculation,
  uberDispatchMatching,
  adAuctionLatencyBudget,
  multiplayerStateReconciliation,
];

/// Every quest and review story, by the ID of its scene.
final lessons = <String, Lesson>{
  for (final quest in quests)
    for (final scene in quest.stories) scene.id: Lesson(quest, scene),
};

/// The topic an idea is met in.
Domain domainOf(Concept concept) => quests
    .firstWhere(
      (quest) => quest.concept == concept,
      orElse: () =>
          quests.firstWhere((quest) => quest.related.contains(concept)),
    )
    .domain;
