import 'concepts/architecture.dart';
import 'concepts/caching.dart';
import 'concepts/databases.dart';
import 'concepts/distributed_systems.dart';
import 'concepts/interview_fundamentals.dart';
import 'concepts/messaging.dart';
import 'concepts/networking.dart';
import 'concepts/observability.dart';
import 'concepts/reliability.dart';
import 'concepts/scalability.dart';
import 'concepts/security.dart';
import 'concepts/storage.dart';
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
import 'quests/concert_seat_lock.dart';
import 'quests/connection_pool_exhaustion_spike.dart';
import 'quests/content_moderation_upload_pipeline.dart';
import 'quests/database_leader_crash.dart';
import 'quests/distributed_cron_exactly_once_illusion.dart';
import 'quests/distributed_trace_latency_spike.dart';
import 'quests/dropbox_sync_conflict.dart';
import 'quests/feature_flag_inconsistent_ux.dart';
import 'quests/flash_sale_inventory_oversell.dart';
import 'quests/gossip_protocol_membership.dart';
import 'quests/graphql_n_plus_one_scale.dart';
import 'quests/grpc_vs_rest_internal.dart';
import 'quests/image_thumbnail_pipeline_scale.dart';
import 'quests/instagram_explore_fanout.dart';
import 'quests/load_balancer_choice.dart';
import 'quests/log_aggregation_at_scale.dart';
import 'quests/metrics_ingestion_downsampling.dart';
import 'quests/mobile_game_leaderboard_scale.dart';
import 'quests/mtls_rotation_outage.dart';
import 'quests/multi_region_conflict_resolution.dart';
import 'quests/multiplayer_state_reconciliation.dart';
import 'quests/netflix_recommendation_serving.dart';
import 'quests/notification_digest_batching.dart';
import 'quests/oom_pod_eviction_storm.dart';
import 'quests/payment_gateway_circuit_breaker.dart';
import 'quests/payment_ledger_reconciliation_mismatch.dart';
import 'quests/push_notification_fanout_storm.dart';
import 'quests/queue_backpressure_flood.dart';
import 'quests/rate_limiter_abuse.dart';
import 'quests/replica_failover_lag.dart';
import 'quests/search_autocomplete_latency.dart';
import 'quests/service_discovery_deploy_failure.dart';
import 'quests/service_mesh_sidecar_latency.dart';
import 'quests/split_brain_leader_election.dart';
import 'quests/surge_pricing_live_calculation.dart';
import 'quests/thundering_herd_restart_storm.dart';
import 'quests/two_phase_commit_vs_saga.dart';
import 'quests/uber_dispatch_matching.dart';
import 'quests/upi_double_tap.dart';
import 'quests/url_shortener_collisions.dart';
import 'quests/webhook_exactly_once_illusion.dart';
import 'quests/whatsapp_group.dart';
import 'concept.dart';
import 'side_quest.dart';

/// The order here is the order ideas are listed in.
const concepts = <Concept>[
  horizontalScaling,
  loadBalancing,
  consistentHashing,
  rateLimiting,
  hotPartition,
  databaseReplication,
  databaseSharding,
  databaseIndexing,
  acidTransactions,
  readReplicaLag,
  cacheAside,
  writeThroughCache,
  cdn,
  cacheStampede,
  messageQueue,
  kafka,
  atLeastOnceDelivery,
  exactlyOnceSemantics,
  deadLetterQueue,
  consensusAlgorithms,
  raftLeaderElection,
  distributedLock,
  vectorClocks,
  quorumReadsWrites,
  idempotency,
  retriesAndBackoff,
  circuitBreaker,
  bulkheadPattern,
  gracefulDegradation,
  dnsResolution,
  tcpVsUdp,
  tlsHandshake,
  websocketProtocol,
  objectStorage,
  writeAheadLog,
  lsmTree,
  appendOnlyLog,
  fanOutOnWrite,
  eventDrivenArchitecture,
  changeDataCapture,
  microservices,
  apiGateway,
  distributedTracing,
  slisAndSlos,
  structuredLogging,
  healthChecks,
  oauth2Authorization,
  jwtTokens,
  encryptionAtRest,
  ddosProtection,
  capTheorem,
  backOfEnvelopeEstimation,
  latencyVsThroughput,
  consistencyModels,
  twoPhaseCommit,
  sagaPattern,
  splitBrain,
  gossipProtocol,
  serviceDiscovery,
  serviceMesh,
  sidecarProxy,
  clockSkew,
  fencingToken,
  chaosEngineering,
  blueGreenDeployment,
  canaryRelease,
  featureFlags,
  apiVersioning,
  graphqlNPlusOne,
  grpc,
  mtls,
  connectionPoolExhaustion,
  thunderingHerd,
  coldStartLatency,
  containerOrchestration,
  memoryPressureEviction,
  multiRegionActiveActive,
  crdtConflictResolution,
  fanOutOnRead,
  geospatialIndexing,
  vectorClocksConflictResolution,
  clientSidePrediction,
  timeSeriesDownsampling,
  writeHeavyIngestion,
  optimisticConcurrencyControl,
  reservationHoldPattern,
  batchWindowAggregation,
  bloomFilter,
  recommendationServingLayer,
  contentModerationPipeline,
  ledgerReconciliation,
  sealedBidAuction,
  readReceiptFanOut,
  surgePricingCalculation,
  logAggregationPipeline,
  approximateCounting,
  derivedThumbnailGeneration,
  experimentAssignmentService,
  syncConflictDetection,
  gameStateAuthority,
  dispatchMatchingAlgorithm,
  cronSchedulingService,
];

/// The order here is the order of the quest library, and it decides which
/// quest comes first in the feed when two rank the same.
const quests = <SideQuest>[
  upiDoubleTap,
  whatsappGroup,
  celebrityPost,
  rateLimiterAbuse,
  urlShortenerCollisions,
  instagramExploreFanout,
  chatPresenceStatus,
  searchAutocompleteLatency,
  concertSeatLock,
  databaseLeaderCrash,
  cacheClusterResize,
  cdnVideoThumbnails,
  loadBalancerChoice,
  replicaFailoverLag,
  capTheoremCheckout,
  cdcSearchIndexSync,
  distributedTraceLatencySpike,
  paymentGatewayCircuitBreaker,
  queueBackpressureFlood,
  webhookExactlyOnceIllusion,
  pushNotificationFanoutStorm,
  twoPhaseCommitVsSaga,
  splitBrainLeaderElection,
  gossipProtocolMembership,
  serviceDiscoveryDeployFailure,
  serviceMeshSidecarLatency,
  clockSkewLockTtl,
  chaosEngineeringSpof,
  blueGreenSchemaBreak,
  canaryReleaseRegression,
  featureFlagInconsistentUx,
  apiVersioningMobileBreak,
  graphqlNPlusOneScale,
  grpcVsRestInternal,
  mtlsRotationOutage,
  connectionPoolExhaustionSpike,
  thunderingHerdRestartStorm,
  coldStartServerlessLatency,
  oomPodEvictionStorm,
  multiRegionConflictResolution,
  uberDispatchMatching,
  netflixRecommendationServing,
  dropboxSyncConflict,
  mobileGameLeaderboardScale,
  distributedCronExactlyOnceIllusion,
  paymentLedgerReconciliationMismatch,
  adAuctionLatencyBudget,
  contentModerationUploadPipeline,
  metricsIngestionDownsampling,
  multiplayerStateReconciliation,
  abTestExperimentStore,
  imageThumbnailPipelineScale,
  logAggregationAtScale,
  clickAnalyticsWriteHeavyIngestion,
  flashSaleInventoryOversell,
  chatReadReceiptsAtScale,
  surgePricingLiveCalculation,
  notificationDigestBatching,
];

/// Quests a person can come across. Quarantined ones open only from history
/// and saved quests.
final visibleQuests = [
  for (final quest in quests)
    if (!quest.isQuarantined) quest,
];

final questsById = <String, SideQuest>{
  for (final quest in quests) quest.id: quest,
};
