import 'concept.dart';
import 'quest.dart';
import 'quests/ab_test_experiment_store.dart';
import 'quests/ad_auction_latency_budget.dart';
import 'quests/alarm_an_hour_early.dart';
import 'quests/answer_before_the_question.dart';
import 'quests/api_versioning_mobile_break.dart';
import 'quests/are_we_there_yet_every_second.dart';
import 'quests/average_says_all_is_well.dart';
import 'quests/balance_nobody_can_explain.dart';
import 'quests/blue_green_schema_break.dart';
import 'quests/both_databases_or_neither.dart';
import 'quests/built_fine_yesterday.dart';
import 'quests/cache_cluster_resize.dart';
import 'quests/cache_restart_takes_down_everything.dart';
import 'quests/canary_release_regression.dart';
import 'quests/cap_theorem_checkout.dart';
import 'quests/card_declined_on_renewal.dart';
import 'quests/card_number_in_the_log.dart';
import 'quests/cdc_search_index_sync.dart';
import 'quests/cdn_video_thumbnails.dart';
import 'quests/celebrity_post.dart';
import 'quests/cent_nobody_owns.dart';
import 'quests/change_one_digit_in_the_link.dart';
import 'quests/chaos_engineering_spof.dart';
import 'quests/charged_before_it_ships.dart';
import 'quests/chat_presence_status.dart';
import 'quests/chat_read_receipts_at_scale.dart';
import 'quests/click_analytics_write_heavy_ingestion.dart';
import 'quests/clock_skew_lock_ttl.dart';
import 'quests/cold_start_serverless_latency.dart';
import 'quests/column_change_locks_table.dart';
import 'quests/comment_that_acts_like_code.dart';
import 'quests/concert_seat_lock.dart';
import 'quests/connection_pool_exhaustion_spike.dart';
import 'quests/content_moderation_upload_pipeline.dart';
import 'quests/copy_that_copied_the_mistake.dart';
import 'quests/counted_twice_after_a_crash.dart';
import 'quests/database_leader_crash.dart';
import 'quests/deleted_but_still_there.dart';
import 'quests/deleting_last_year_takes_all_night.dart';
import 'quests/deploy_drops_requests.dart';
import 'quests/distributed_cron_exactly_once_illusion.dart';
import 'quests/distributed_trace_latency_spike.dart';
import 'quests/dns_move_old_address.dart';
import 'quests/dropbox_sync_conflict.dart';
import 'quests/events_out_of_order.dart';
import 'quests/every_word_arrives_late.dart';
import 'quests/everyone_hears_about_everyone.dart';
import 'quests/everyone_syncs_at_midnight.dart';
import 'quests/export_dies_at_sixty_seconds.dart';
import 'quests/export_that_fills_the_memory.dart';
import 'quests/failover_lost_write.dart';
import 'quests/faster_each_slower_for_all.dart';
import 'quests/feature_flag_inconsistent_ux.dart';
import 'quests/find_one_failed_booking.dart';
import 'quests/fix_undone_on_tuesday.dart';
import 'quests/flash_sale_inventory_oversell.dart';
import 'quests/flood_from_everywhere.dart';
import 'quests/form_sent_from_another_site.dart';
import 'quests/gossip_protocol_membership.dart';
import 'quests/graphql_n_plus_one_scale.dart';
import 'quests/green_on_the_third_run.dart';
import 'quests/grpc_vs_rest_internal.dart';
import 'quests/healthy_servers_removed.dart';
import 'quests/home_screen_makes_fourteen_calls.dart';
import 'quests/homepage_expires_at_noon.dart';
import 'quests/how_many_different_people.dart';
import 'quests/image_thumbnail_pipeline_scale.dart';
import 'quests/index_in_the_wrong_order.dart';
import 'quests/instagram_explore_fanout.dart';
import 'quests/joining_seven_tables.dart';
import 'quests/key_in_the_old_commit.dart';
import 'quests/last_years_invoice_changed.dart';
import 'quests/leaked_password_table.dart';
import 'quests/load_balancer_choice.dart';
import 'quests/log_aggregation_at_scale.dart';
import 'quests/logged_out_token_works.dart';
import 'quests/login_code_stolen.dart';
import 'quests/menu_in_the_wrong_language.dart';
import 'quests/message_from_the_future.dart';
import 'quests/metrics_ingestion_downsampling.dart';
import 'quests/missing_id_flood.dart';
import 'quests/mobile_game_leaderboard_scale.dart';
import 'quests/month_end_report_slows_sales.dart';
import 'quests/more_servers_same_queue.dart';
import 'quests/moving_house_with_guests_inside.dart';
import 'quests/mtls_rotation_outage.dart';
import 'quests/multi_region_conflict_resolution.dart';
import 'quests/multiplayer_state_reconciliation.dart';
import 'quests/nearest_vet_at_midnight.dart';
import 'quests/netflix_recommendation_serving.dart';
import 'quests/new_engine_nobody_sees.dart';
import 'quests/new_team_needs_last_month.dart';
import 'quests/night_export_empties_the_cache.dart';
import 'quests/notification_digest_batching.dart';
import 'quests/old_messages_new_reader.dart';
import 'quests/one_bad_row_in_five_hundred.dart';
import 'quests/one_customer_fills_a_shard.dart';
import 'quests/one_error_in_ten_thousand.dart';
import 'quests/one_line_everywhere_at_once.dart';
import 'quests/one_login_for_every_service.dart';
import 'quests/one_lost_packet_stops_forty_files.dart';
import 'quests/one_slow_shard.dart';
import 'quests/oom_pod_eviction_storm.dart';
import 'quests/order_saved_event_lost.dart';
import 'quests/other_companys_invoices.dart';
import 'quests/other_region_cannot_take_it.dart';
import 'quests/pagination_skips_rows.dart';
import 'quests/payment_gateway_circuit_breaker.dart';
import 'quests/payment_ledger_reconciliation_mismatch.dart';
import 'quests/photo_storage_estimate.dart';
import 'quests/photos_inside_the_database.dart';
import 'quests/picture_freezes_every_ten_seconds.dart';
import 'quests/picture_link_to_our_own_network.dart';
import 'quests/player_who_is_always_first.dart';
import 'quests/poison_message_blocks_queue.dart';
import 'quests/power_cut_lost_orders.dart';
import 'quests/push_notification_fanout_storm.dart';
import 'quests/queue_backpressure_flood.dart';
import 'quests/rate_limiter_abuse.dart';
import 'quests/replica_failover_lag.dart';
import 'quests/report_left_open_overnight.dart';
import 'quests/restarted_every_forty_seconds.dart';
import 'quests/reviews_down_nobody_can_book.dart';
import 'quests/rides_that_arrive_late.dart';
import 'quests/right_password_wrong_person.dart';
import 'quests/same_timetable_downloaded_again.dart';
import 'quests/search_autocomplete_latency.dart';
import 'quests/search_box_that_runs_commands.dart';
import 'quests/search_that_reads_every_page.dart';
import 'quests/second_server_logs_people_out.dart';
import 'quests/sensor_writes_slow_index.dart';
import 'quests/service_discovery_deploy_failure.dart';
import 'quests/service_mesh_sidecar_latency.dart';
import 'quests/settings_that_revert.dart';
import 'quests/signup_waits_for_six_services.dart';
import 'quests/slow_chain_timeouts.dart';
import 'quests/slow_partner_blocks_everyone.dart';
import 'quests/split_app_still_deploys_together.dart';
import 'quests/split_brain_leader_election.dart';
import 'quests/stale_price_in_cache.dart';
import 'quests/stolen_backup.dart';
import 'quests/surge_pricing_live_calculation.dart';
import 'quests/three_copies_two_answers.dart';
import 'quests/retries_keep_it_down.dart';
import 'quests/three_trips_before_hello.dart';
import 'quests/thundering_herd_restart_storm.dart';
import 'quests/transfer_stops_halfway.dart';
import 'quests/two_hundred_alerts_a_night.dart';
import 'quests/two_hundred_ok_it_failed.dart';
import 'quests/two_people_run_the_same_import.dart';
import 'quests/two_phase_commit_vs_saga.dart';
import 'quests/two_phones_one_cart.dart';
import 'quests/two_transfers_waiting_forever.dart';
import 'quests/uber_dispatch_matching.dart';
import 'quests/upi_double_tap.dart';
import 'quests/upload_fails_at_ninety_percent.dart';
import 'quests/url_shortener_collisions.dart';
import 'quests/webhook_exactly_once_illusion.dart';
import 'quests/webhook_forged_event.dart';
import 'quests/whatsapp_group.dart';
import 'quests/who_changed_the_dose.dart';
import 'quests/who_opened_the_file.dart';

/// By topic, easiest first. New learners meet the first one first.
const quests = <Quest>[
  upiDoubleTap,
  concertSeatLock,
  flashSaleInventoryOversell,
  webhookExactlyOnceIllusion,
  centNobodyOwns,
  lastYearsInvoiceChanged,
  transferStopsHalfway,
  paymentLedgerReconciliationMismatch,
  balanceNobodyCanExplain,
  cardDeclinedOnRenewal,
  chargedBeforeItShips,
  twoPhaseCommitVsSaga,
  paginationSkipsRows,
  replicaFailoverLag,
  alarmAnHourEarly,
  copyThatCopiedTheMistake,
  deletedButStillThere,
  exportThatFillsTheMemory,
  photosInsideTheDatabase,
  capTheoremCheckout,
  connectionPoolExhaustionSpike,
  powerCutLostOrders,
  searchAutocompleteLatency,
  twoPhonesOneCart,
  urlShortenerCollisions,
  deletingLastYearTakesAllNight,
  indexInTheWrongOrder,
  joiningSevenTables,
  monthEndReportSlowsSales,
  nearestVetAtMidnight,
  oneCustomerFillsAShard,
  searchThatReadsEveryPage,
  twoTransfersWaitingForever,
  databaseLeaderCrash,
  failoverLostWrite,
  mobileGameLeaderboardScale,
  multiRegionConflictResolution,
  sensorWritesSlowIndex,
  splitBrainLeaderElection,
  bothDatabasesOrNeither,
  howManyDifferentPeople,
  movingHouseWithGuestsInside,
  reportLeftOpenOvernight,
  threeCopiesTwoAnswers,
  cdnVideoThumbnails,
  imageThumbnailPipelineScale,
  stalePriceInCache,
  menuInTheWrongLanguage,
  sameTimetableDownloadedAgain,
  cacheClusterResize,
  celebrityPost,
  missingIdFlood,
  netflixRecommendationServing,
  homepageExpiresAtNoon,
  nightExportEmptiesTheCache,
  settingsThatRevert,
  cacheRestartTakesDownEverything,
  notificationDigestBatching,
  poisonMessageBlocksQueue,
  queueBackpressureFlood,
  clickAnalyticsWriteHeavyIngestion,
  eventsOutOfOrder,
  instagramExploreFanout,
  logAggregationAtScale,
  pushNotificationFanoutStorm,
  whatsappGroup,
  newTeamNeedsLastMonth,
  oldMessagesNewReader,
  signupWaitsForSixServices,
  whoChangedTheDose,
  cdcSearchIndexSync,
  metricsIngestionDownsampling,
  orderSavedEventLost,
  countedTwiceAfterACrash,
  ridesThatArriveLate,
  photoStorageEstimate,
  rateLimiterAbuse,
  thunderingHerdRestartStorm,
  findOneFailedBooking,
  reviewsDownNobodyCanBook,
  secondServerLogsPeopleOut,
  chaosEngineeringSpof,
  coldStartServerlessLatency,
  distributedTraceLatencySpike,
  oneSlowShard,
  paymentGatewayCircuitBreaker,
  slowChainTimeouts,
  averageSaysAllIsWell,
  everyoneSyncsAtMidnight,
  fasterEachSlowerForAll,
  healthyServersRemoved,
  moreServersSameQueue,
  slowPartnerBlocksEveryone,
  twoHundredAlertsANight,
  twoPeopleRunTheSameImport,
  clockSkewLockTtl,
  distributedCronExactlyOnceIllusion,
  oomPodEvictionStorm,
  otherRegionCannotTakeIt,
  retriesKeepItDown,
  dnsMoveOldAddress,
  loadBalancerChoice,
  exportDiesAtSixtySeconds,
  twoHundredOkItFailed,
  uploadFailsAtNinetyPercent,
  graphqlNPlusOneScale,
  grpcVsRestInternal,
  serviceDiscoveryDeployFailure,
  homeScreenMakesFourteenCalls,
  oneBadRowInFiveHundred,
  threeTripsBeforeHello,
  gossipProtocolMembership,
  serviceMeshSidecarLatency,
  oneErrorInTenThousand,
  oneLostPacketStopsFortyFiles,
  apiVersioningMobileBreak,
  deployDropsRequests,
  featureFlagInconsistentUx,
  builtFineYesterday,
  fixUndoneOnTuesday,
  greenOnTheThirdRun,
  blueGreenSchemaBreak,
  canaryReleaseRegression,
  oneLineEverywhereAtOnce,
  restartedEveryFortySeconds,
  abTestExperimentStore,
  columnChangeLocksTable,
  newEngineNobodySees,
  splitAppStillDeploysTogether,
  loggedOutTokenWorks,
  stolenBackup,
  cardNumberInTheLog,
  changeOneDigitInTheLink,
  keyInTheOldCommit,
  leakedPasswordTable,
  searchBoxThatRunsCommands,
  contentModerationUploadPipeline,
  loginCodeStolen,
  webhookForgedEvent,
  commentThatActsLikeCode,
  floodFromEverywhere,
  formSentFromAnotherSite,
  oneLoginForEveryService,
  otherCompanysInvoices,
  rightPasswordWrongPerson,
  whoOpenedTheFile,
  mtlsRotationOutage,
  pictureLinkToOurOwnNetwork,
  chatPresenceStatus,
  dropboxSyncConflict,
  areWeThereYetEverySecond,
  pictureFreezesEveryTenSeconds,
  playerWhoIsAlwaysFirst,
  chatReadReceiptsAtScale,
  surgePricingLiveCalculation,
  uberDispatchMatching,
  everyWordArrivesLate,
  everyoneHearsAboutEveryone,
  messageFromTheFuture,
  adAuctionLatencyBudget,
  multiplayerStateReconciliation,
  answerBeforeTheQuestion,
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
