import '../concepts/architecture.dart';
import '../concepts/storage.dart';
import '../side_quest.dart';

const metricsIngestionDownsampling = SideQuest(
  id: 'metrics-ingestion-downsampling',
  topic: 'OBSERVABILITY',
  minutes: 4,
  title:
      'You collect a metric every 15 seconds from 50,000 hosts. Six months later, your dashboard needs to show a full year. Do you keep every point?',
  hook:
      "At 15-second resolution across 50,000 hosts, a single metric generates over 250 million data points a day.\n\nNobody is zooming into six-month-old data at 15-second granularity; but the storage bill doesn't know that unless you tell it.",
  question:
      'How do time-series monitoring systems store years of metrics history without storage growing without bound?',
  options: [
    QuestOption(
      id: 'store-everything-forever',
      label:
          'Store every raw sample forever at full resolution, and rely on cheap disk to absorb the growth.',
      feedback:
          'Storage growth is unbounded and linear in host count times retention, and query performance over years of full-resolution data would be unusably slow regardless of disk cost.',
    ),
    QuestOption(
      id: 'downsample-on-age',
      label:
          'Use finite retention tiers: keep raw samples for a defined window, then retain mergeable coarser rollups for longer fixed windows.',
      isCorrect: true,
      feedback:
          'Correct. Retention is what bounds storage. Rollups make long-range queries cheaper, and space is saved when the raw samples are deleted. Recent data keeps full detail.',
    ),
    QuestOption(
      id: 'reduce-collection-frequency',
      label:
          'Reduce the collection interval from every host to once per hour to cut data volume at the source.',
      feedback:
          'Destroys the recent-minute granularity needed for real-time alerting and incident detection, which is the primary reason the metric is collected frequently in the first place.',
    ),
  ],
  answer:
      'Define finite retention per resolution. Keep raw samples for the recent investigation window, retain 5-minute or hourly rollups longer, and delete each tier when its retention expires. A long-range query selects a resolution that fits its point budget. Rollups are extra data, so they save no space while the raw samples are still kept. The finite retention windows are what prevent storage from growing forever.',
  eli5:
      "A dashcam that keeps this hour's footage frame-by-frame in full detail, but only keeps one representative thumbnail per minute from a month ago; you can still see the general shape of that day, just not every individual frame.",
  engineering:
      'Prometheus local TSDB applies time or size retention; it does not automatically replace old raw samples with rollups. Systems such as Thanos and M3 can add downsampled long-term tiers. Rollups should preserve mergeable state: count and sum, min and max where meaningful, plus histogram buckets or mergeable sketches for distributions. Averaging averages or combining stored percentiles does not produce a correct coarser percentile. Query routing selects the finest retained resolution within a point budget. High-cardinality labels can dominate storage even when retention is well designed.',
  architecture: [
    ArchitectureStep(
      'Metric producers',
      'Emit bounded-cardinality samples with timestamps and labels.',
    ),
    ArchitectureStep(
      'Ingestion and partitioning',
      'Validates, batches, and routes time series by a stable key.',
    ),
    ArchitectureStep(
      'Recent raw store',
      'Keeps high-resolution data for short-term diagnosis.',
    ),
    ArchitectureStep(
      'Rollups and retention tiers',
      'Stores longer-term aggregates while expiring expensive raw samples.',
    ),
  ],
  concepts: [timeSeriesDownsampling, writeHeavyIngestion],
  scaleTwist:
      "An incident happened three weeks ago and someone needs to investigate at 15-second granularity, but that raw data was already rolled up and discarded per the retention policy. Do you keep a longer raw-retention tier just for incidents, and how do you decide what's worth that extra storage cost?",
  tradeoff:
      'Downsampling makes long-range queries cheaper but is lossy once raw data expires. Longer raw retention improves investigations and raises cost. Downsampling alone does not bound storage; every tier still needs a finite retention policy.',
  interviewFollowup:
      'How would you decide the raw-resolution retention window, and would you make it adaptive based on which hosts or services are currently flagged as higher-risk?',
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'Prometheus documentation, local storage retention',
      'https://prometheus.io/docs/prometheus/latest/storage/',
    ),
    Source(
      'Thanos documentation, downsampling and retention',
      'https://thanos.io/tip/components/compact.md/#downsampling-resolution-and-retention',
    ),
    Source('M3DB engineering blog (Uber)', 'https://www.uber.com/blog/m3/'),
  ],
);
