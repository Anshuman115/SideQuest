import '../concepts/caching.dart';
import '../concepts/messaging.dart';
import '../concepts/storage.dart';
import '../side_quest.dart';

const imageThumbnailPipelineScale = SideQuest(
  id: 'image-thumbnail-pipeline-scale',
  topic: 'STORAGE',
  minutes: 3,
  title: 'One upload, three sizes, a million viewers. Resize once or forever?',
  hook:
      'One upload.\n\nThree image sizes.\n\nA million viewers.\n\nDo you resize on every request, or once in the background?',
  question:
      'How do you serve multiple image sizes for a photo viewed millions of times without repeatedly recomputing the same resize?',
  options: [
    QuestOption(
      id: 'resize-every-request',
      label:
          'Resize the original image to the requested size on every single request that needs it.',
      feedback:
          'Wastes CPU recomputing an identical transformation for every one of potentially millions of views of the same popular photo.',
    ),
    QuestOption(
      id: 'pregenerate-derived-assets',
      label:
          'Generate common variants asynchronously, cache rare variants after first use, and store every result under a versioned immutable key behind a CDN.',
      isCorrect: true,
      feedback:
          'Correct. Eager generation covers predictable traffic, while cached on-demand generation handles the long tail without recomputing on every view.',
    ),
    QuestOption(
      id: 'client-side-resize-only',
      label:
          'Store only the original resolution and let each client app resize the image locally after downloading it.',
      feedback:
          'Forces every client to download the full-resolution original just to show a tiny thumbnail, wasting bandwidth and battery on mobile networks for no benefit.',
    ),
  ],
  answer:
      'Store the original immutably, then generate common variants asynchronously. A rare crop or format can be generated on first demand with request coalescing, then cached like an eager variant. Queue retries may repeat the physical resize, so deterministic versioned keys and idempotent writes make the result logically stable rather than claiming exactly-once computation.',
  eli5:
      'A photo lab that prints a wallet-size, a 4x6, and a poster from your negative once, right after you drop off the film; asking for another wallet-size copy later just means grabbing the one already printed, not redeveloping the negative again.',
  engineering:
      'Write the original to object storage and enqueue variant jobs. Keys include source identity, transform specification, format, and transform version, for example photos/{id}/v3/320x320-cover.webp. Workers validate image size and format, normalize orientation, strip unsafe metadata as policy requires, and write idempotently. Until a variant is ready, return a placeholder, processing state, or bounded original fallback. Rare variants use a single-flight lock so concurrent cache misses trigger one logical generation, then the CDN serves the immutable result.',
  architecture: [
    ArchitectureStep(
      'Original upload',
      'Stores the source image durably and emits one versioned processing event.',
    ),
    ArchitectureStep(
      'Idempotent work queue',
      'Buffers variant jobs and retries transient failures safely.',
    ),
    ArchitectureStep(
      'Image workers',
      'Generate bounded derivative sizes under CPU and memory limits.',
    ),
    ArchitectureStep(
      'Object store and CDN',
      'Publishes immutable variants under cache-friendly keys.',
    ),
  ],
  concepts: [derivedThumbnailGeneration, cdn, objectStorage, messageQueue],
  scaleTwist:
      'A new feature needs a size that was never in the original pre-generated set, and it suddenly becomes extremely popular. How does the pipeline avoid falling back to expensive per-request generation for that new size at scale, without pre-generating every conceivable size upfront?',
  tradeoff:
      'Eager variants spend compute and storage even when unused; lazy variants add first-view latency and need request coalescing. A hybrid keeps common reads fast without pre-generating every possible crop or format.',
  interviewFollowup:
      "How would you decide which derived sizes to pre-generate versus generate on demand, if you don't know in advance which sizes future features will need?",
  status: VerificationStatus.engineeringInference,
  sources: [],
);
