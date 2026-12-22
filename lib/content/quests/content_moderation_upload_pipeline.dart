import '../concepts/architecture.dart';
import '../concepts/messaging.dart';
import '../side_quest.dart';

const contentModerationUploadPipeline = SideQuest(
  id: 'content-moderation-upload-pipeline',
  topic: 'ARCHITECTURE',
  minutes: 4,
  title:
      'A 50 MB upload got 200 OK before validation. Where did the safety boundary fail?',
  hook:
      'Your upload limit is 5 MB.\n\nA 50 MB file is still streaming when the API gateway hits its 30-second timeout.\n\nThe client receives 200 OK before validation finishes.\n\nHow did that happen, and who owns the safety boundary?',
  question:
      'How do you design an upload pipeline that screens content for policy violations without making every upload wait on slow ML classification?',
  options: [
    QuestOption(
      id: 'sync-full-ml-classify',
      label:
          'Require every upload to wait for every available classifier and human review before it can be accepted.',
      feedback:
          'Some fast classifiers can run synchronously, but waiting for every model and human review gives all content the cost of the slowest path regardless of risk.',
    ),
    QuestOption(
      id: 'tiered-sync-async',
      label:
          'Use a risk-tiered policy: run known-content matching and suitable fast checks synchronously, quarantine high-risk or uncertain uploads, and process lower-risk content asynchronously.',
      isCorrect: true,
      feedback:
          'Correct. Hash matching is useful only for known or near-known material. Publication policy must also account for content type, confidence, legal obligations, and potential harm.',
    ),
    QuestOption(
      id: 'reports-only-no-automation',
      label:
          'Skip automated screening and rely entirely on other users reporting bad content after the fact.',
      feedback:
          'Leaves the worst, most damaging content (like known illegal material) visible for as long as it takes someone to notice and report it, which is unacceptable for platforms with any legal or policy obligations.',
    ),
  ],
  answer:
      'Use layered, risk-based moderation. Known-content matching can quickly identify exact or near-duplicate material already represented in an authorized hash set. Fast classifiers may also run before publication. A hit can block, quarantine, or escalate according to policy; a non-match is not proof that content is safe. Lower-risk uploads can publish while asynchronous classifiers and reports continue, while high-risk or uncertain uploads remain unavailable until review.',
  eli5:
      'An airport security checkpoint that lets your bag through the fast X-ray lane immediately, but pulls it aside for a manual hand-check only if the X-ray flags something specific; most bags never get the slow lane at all.',
  engineering:
      'Meta publicly documents PDQ for photo matching and TMK+PDQF for video matching; PhotoDNA is a separate Microsoft technology. These tools match known material and form only one layer of moderation. A queue fans new uploads to policy-specific classifiers. Clearly violating results may be actioned automatically, ambiguous confidence bands go to trained review, and policy determines whether content is held or temporarily visible. Reviewer decisions may improve models only after labeling quality, privacy, and feedback-loop controls.',
  architecture: [
    ArchitectureStep(
      'Upload quarantine',
      'Stores new media without making high-risk content immediately public.',
    ),
    ArchitectureStep(
      'Fast safety checks',
      'Runs known-hash, malware, and lightweight policy checks.',
    ),
    ArchitectureStep(
      'Async classifiers and review',
      'Applies deeper models and human review according to confidence and impact.',
    ),
    ArchitectureStep(
      'Policy decision and appeal',
      'Publishes, limits, or blocks content with an auditable appeal path.',
    ),
  ],
  concepts: [contentModerationPipeline, messageQueue],
  scaleTwist:
      'A coordinated group uploads the same borderline-violating image with thousands of tiny pixel modifications specifically to evade the perceptual hash. How does your pipeline adapt when the fast synchronous check itself is being actively gamed?',
  tradeoff:
      'Pre-publication holds reduce exposure to severe harm but delay legitimate uploads and increase review load. Publish-then-review improves latency but creates an exposure window. The policy should vary by risk, confidence, audience, and jurisdiction.',
  interviewFollowup:
      'For which categories of content would you choose to hold the upload invisible until async classification completes, rather than publish-then-takedown, and why?',
  status: VerificationStatus.engineeringInference,
  state: PublicationState.quarantined,
  problem:
      'The story is about an upload limit, but the question is about checking images with a model.',
  sources: [
    Source(
      'Meta, PDQ and TMK+PDQF photo and video matching',
      'https://about.fb.com/news/2019/08/open-source-photo-video-matching/',
    ),
  ],
);
