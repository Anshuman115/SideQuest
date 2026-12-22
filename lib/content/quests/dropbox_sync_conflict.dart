import '../concepts/distributed_systems.dart';
import '../concepts/interview_fundamentals.dart';
import '../side_quest.dart';

const dropboxSyncConflict = SideQuest(
  id: 'dropbox-sync-conflict',
  topic: 'DISTRIBUTED SYSTEMS',
  minutes: 4,
  title: 'Two devices changed the same state offline. Which version wins?',
  hook:
      'You pause a movie on your phone and resume it on your TV at the exact same second.\n\nNetflix knew where you stopped.\n\nIs your phone constantly sending playback progress to a server for millions of viewers?\n\nWhat happens when both devices update while offline?',
  question:
      'How does a file-sync system detect and handle two offline devices editing the same file concurrently?',
  options: [
    QuestOption(
      id: 'last-writer-silent',
      label: 'The last device to reconnect always overwrites the file.',
      feedback:
          "This silently discards one user's work with no warning and no recovery path; exactly the failure mode a sync product cannot afford.",
    ),
    QuestOption(
      id: 'revision-conflict-copy',
      label:
          "Each client tracks the file's last-synced revision; on reconnect, divergent revisions from a common ancestor are flagged and both versions are preserved as separate files.",
      isCorrect: true,
      feedback:
          'This is one safe policy. Revision comparison detects stale-base writes, and preserving both versions avoids silently guessing which user intent should win.',
    ),
    QuestOption(
      id: 'block-until-online',
      label:
          'Block all edits on a file until every device is confirmed online and synced.',
      feedback:
          "Defeats the entire purpose of offline-first sync, which is exactly the feature users depend on when they don't have connectivity.",
    ),
  ],
  answer:
      'Each client uploads against the remote revision it last synchronized. If the remote file has advanced and the new contents differ, the upload is based on a stale revision and must not silently overwrite the newer version. A safe general policy preserves both versions and asks the user or a format-aware merge tool to reconcile them. Which filename becomes the conflicted copy is product-specific.',
  eli5:
      'A librarian checking the due-date stamp before re-shelving a returned book; if a different edited copy already came back while this one was checked out, both copies get kept on the shelf rather than one silently thrown away.',
  engineering:
      'The sync client keeps local metadata that associates a file with the remote revision it last observed. A conditional upload detects that the expected base revision is stale; identical content may be treated as a no-op, while true divergence creates a conflict. Dropbox documents that the last version saved is named as the conflicted copy, with the editor name and date added. That documented naming rule replaces the incorrect assumption that the server version always keeps the original name.',
  architecture: [
    ArchitectureStep(
      'Local change journals',
      'Record edits independently on offline devices.',
    ),
    ArchitectureStep(
      'Versioned metadata service',
      'Compares each upload against the base revision the device edited.',
    ),
    ArchitectureStep(
      'Conflict detector',
      'Recognizes concurrent edits instead of overwriting one silently.',
    ),
    ArchitectureStep(
      'Merge or conflict copy',
      'Merges compatible changes or preserves both versions for user resolution.',
    ),
  ],
  concepts: [syncConflictDetection, consistencyModels],
  scaleTwist:
      "Now three devices; laptop, phone, and a shared team folder's desktop client; all edited the file offline and reconnect within seconds of each other. How does pairwise conflict detection extend to three-way divergence?",
  tradeoff:
      'Preserving both versions as separate files is safe but pushes the actual merge work onto the user; a CRDT-based structured format (like a Google Doc) can auto-merge but only works for content types built to support it, not arbitrary binary files.',
  interviewFollowup:
      'For which file types could you actually attempt an automatic three-way merge instead of creating a conflicted copy, and what would that require from the file format?',
  status: VerificationStatus.publiclyDocumented,
  state: PublicationState.quarantined,
  problem:
      'The story is about playing a video, but the question is about two people editing the same file.',
  sources: [
    Source(
      'Dropbox Tech Blog: sync engine design',
      'https://dropbox.tech/infrastructure/rewriting-the-heart-of-our-sync-engine',
    ),
    Source(
      'Dropbox Help, "What is a conflicted copy?"',
      'https://help.dropbox.com/organize/conflicted-copy',
    ),
  ],
);
