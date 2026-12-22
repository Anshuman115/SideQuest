import '../concepts/caching.dart';
import '../side_quest.dart';

const cdnVideoThumbnails = SideQuest(
  id: 'cdn-video-thumbnails',
  topic: 'CACHING',
  minutes: 3,
  title: 'Uploaded in Mumbai, loaded fast in São Paulo. How?',
  hook:
      'Millions of viewers across five continents open the same thumbnail.\n\nMost repeat requests should not return to the single origin that received the upload.',
  question: 'Where should popular thumbnails be served from?',
  options: [
    QuestOption(
      id: 'served-from-origin',
      label:
          'Every request is served directly from the origin server that processed the upload.',
      feedback:
          "That would mean every viewer's latency depends on their distance to one fixed data center, and the origin would need to absorb all global read traffic.",
    ),
    QuestOption(
      id: 'cdn-edge-replication',
      label: 'Let a CDN cache thumbnails near the viewer.',
      isCorrect: true,
      feedback:
          'Correct. A cold request may reach an origin shield or origin; later nearby requests can be served from the edge.',
    ),
    QuestOption(
      id: 'device-stores-all',
      label:
          "Every viewer's device stores every thumbnail on first app install.",
      feedback:
          "That would require downloading the platform's entire media catalog to every device up front, which isn't remotely feasible.",
    ),
  ],
  answer:
      'A CDN caches the thumbnail on demand at nearby points of presence according to its cache key and freshness policy. The first cold request may reach an origin shield or origin; later nearby requests are served from the edge until the object expires or requires revalidation.',
  eli5:
      'Instead of everyone driving to one central warehouse, a small local store in each neighborhood stocks the popular items after the first customer orders one.',
  engineering:
      'The encoding pipeline writes a thumbnail to object storage. A versioned URL lets the CDN treat that version as immutable and cache it for a long time. An origin shield can collapse misses from many edge locations. Hit ratio depends on popularity, cache key design, capacity, and expiry policy, so cold or revalidated requests still require origin capacity.',
  architecture: [
    ArchitectureStep(
      'Object store',
      'Keeps the authoritative thumbnail object under a stable versioned URL.',
    ),
    ArchitectureStep(
      'Origin or shield',
      'Serves a cold request and reduces duplicate origin fetches across edges.',
    ),
    ArchitectureStep(
      'CDN point of presence',
      'Caches the response according to its cache key and freshness policy.',
    ),
    ArchitectureStep(
      'Viewer',
      'Receives a nearby cached response when the object is warm at that edge.',
    ),
  ],
  concepts: [cdn, cacheAside, cacheStampede],
  scaleTwist:
      'You need to instantly replace a thumbnail that was flagged as inappropriate, globally, within seconds. How do you invalidate it faster than the TTL?',
  tradeoff:
      'Long cache TTLs maximize origin offload and edge hit rate, but make takedowns and corrections slower unless paired with an explicit purge API or versioned URLs.',
  interviewFollowup:
      'Why might a CDN use versioned or content-addressed URLs instead of relying purely on cache-control TTLs?',
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'AWS CloudFront documentation: Cache behavior and freshness',
      'https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/Expiration.html',
    ),
  ],
);
