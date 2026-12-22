import '../concepts/architecture.dart';
import '../concepts/storage.dart';
import '../picture.dart';
import '../quest.dart';

const contentModerationUploadPipeline = Quest(
  title: 'Seen before anyone checked',
  domain: Domain.security,
  level: 2,
  concept: contentModerationPipeline,
  related: [objectStorage],
  scene: Scene(
    id: 'content-moderation-upload-pipeline',
    story:
        "A children's art app has a shared gallery. A parent writes in: her daughter saw an adult photo there. It stayed up for twenty minutes until someone reported it. You are adding an automatic picture checker.",
    facts: [
      'A check takes about 20 seconds, and sometimes no answer comes back.',
      'No child may see another person\'s picture before it passes.',
      'Children want to see their own upload straight away.',
    ],
    question: 'What happens to a new upload?',
    choices: [
      Choice(
        'publish-then-check',
        'Show it in the gallery at once, and remove it if the check says no.',
        verdict: Verdict.breaks,
        result: 'A bad picture is public for 20 seconds or more.',
        because:
            'Children browse while the check runs. If no answer comes, nothing ever says no and the picture stays up.',
        picture: Messages(
          'A bad photo, checked after it is shown',
          actors: ['Uploader', 'App', 'Children'],
          signals: [
            Signal(0, 1, 'Upload photo'),
            Signal(1, 2, 'In the gallery', tone: Tone.bad),
            Signal.note(1, 'Checking, 20 s'),
            Signal.note(1, 'Check says no'),
            Signal(1, 2, 'Removed, too late'),
          ],
        ),
      ),
      Choice(
        'wait-and-pass-on-timeout',
        'Make the upload wait for the check, and publish if no answer comes.',
        verdict: Verdict.breaks,
        result: 'Pictures nobody checked go into the gallery.',
        because:
            'Silence does not mean the picture is fine. A bad one gets through on exactly the days the checker struggles.',
        onlyIf: 'a check gives no answer',
        picture: Messages(
          "If the checker's answer never arrives",
          actors: ['Uploader', 'App', 'Checker'],
          signals: [
            Signal(0, 1, 'Upload photo'),
            Signal(1, 2, 'Check this'),
            Signal.lost(2, 1, 'Says no'),
            Signal.note(1, 'Gave up: publish', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'wait-and-reject-on-failure',
        'Make the upload wait for the check, and show an error if no answer comes.',
        verdict: Verdict.costs,
        result: 'Safe, but every child watches a spinner.',
        because:
            'Nothing unchecked appears. But each upload holds a child for 20 seconds, and when the checker struggles she has to send her drawing again.',
      ),
      Choice(
        'pending-until-passed',
        'Show it only to its owner until a check passes.',
        verdict: Verdict.fits,
        result: 'The child sees it. Others see only checked pictures.',
        because:
            'Every picture starts as waiting. Only a pass makes it public. No answer changes nothing, so you check it again later.',
        picture: Messages(
          'The first check times out',
          actors: ['Child', 'App', 'Checker'],
          signals: [
            Signal(0, 1, 'Upload drawing'),
            Signal(1, 0, 'Saved, only you see it'),
            Signal(1, 2, 'Check this'),
            Signal.lost(2, 1, 'Answer'),
            Signal(1, 2, 'Check again'),
            Signal(2, 1, 'Pass', tone: Tone.good),
            Signal.note(1, 'Now in the gallery', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Start every upload hidden, and let only a passed check make it public. No answer is not a pass.',
  limit:
      'A pass is not proof. Checkers miss things, so keep a report button and a person who can take a picture down quickly.',
  alternative:
      'Among known adults, where a late picture does more harm than a rare bad one, publish at once and check afterwards.',
  why: [
    Explanation(
      'What if the checker is down for an hour?',
      'New pictures stay waiting and nothing unsafe gets out. Run the checks when it returns, and alert someone when the oldest waiting picture gets old.',
    ),
    Explanation(
      'Is hiding it from the gallery screen enough?',
      'No. If the file has a public web address, anyone with the link can open it. Keep waiting files private, and let only their owner fetch them.',
    ),
    Explanation(
      'What about the pictures the checker is unsure of?',
      'They stay hidden and go to a person. The checker settles the clear cases, so people only look at the small doubtful pile.',
    ),
  ],
  twist: Scene(
    id: 'swapped-during-check',
    story:
        'Children can edit their pictures. An older boy uploads a drawing, then replaces it with a photo ten seconds later. The check of the drawing then says pass, and the photo appears in the gallery.',
    facts: ['Editing keeps the same gallery entry and file name.'],
    question: 'How do you stop this?',
    choices: [
      Choice(
        'recheck-each-edit',
        "Start a new check on each edit, and mark the entry when one passes.",
        verdict: Verdict.breaks,
        result: "The drawing's pass still publishes the photo.",
        because:
            'The first pass marks the entry, and the entry now holds the photo. Nothing records which file the checker looked at.',
      ),
      Choice(
        'approve-exact-file',
        'Save each edit as a new file, and approve only the file checked.',
        verdict: Verdict.fits,
        result: 'The photo waits for its own check.',
        because:
            'The pass names the drawing. The entry now points at a different file with no pass, so nothing new is shown until that file is checked.',
        picture: Holders('When the first pass arrives', [
          Holder('The pass', ['Approves file 1, the drawing']),
          Holder('The entry', [
            'Now holds file 2, the photo',
            'File 2 has no pass: hidden',
          ], tone: Tone.good),
        ]),
      ),
      Choice(
        'no-editing',
        'Turn off editing, so an uploaded picture can never change.',
        verdict: Verdict.costs,
        result: 'Safe, and nobody can fix a drawing.',
        because:
            'The file that passed is the file shown. But children lose a feature they use, to close a gap that can be closed without that.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'trail-flood-warning-photos',
      story:
          "A walking club's app has 200 members, all adults who know each other. They post photos to warn of floods and fallen trees. You are deciding when a photo appears.",
      facts: [
        'A warning that arrives hours late can send someone into a flood.',
        'One bad photo has been posted in three years.',
        'The automatic checker is sometimes down for hours.',
      ],
      question: 'When should a photo appear to others?',
      choices: [
        Choice(
          'show-then-check',
          'At once. Check it afterwards, and let members report it.',
          verdict: Verdict.fits,
          result: 'Warnings arrive in time.',
          because:
              'The likely harm here is a late warning. A rare bad photo among known adults can be removed after the fact.',
        ),
        Choice(
          'hold-until-checked',
          'Only after the automatic check has passed it.',
          verdict: Verdict.breaks,
          result: 'A flood warning sits hidden for hours.',
          because:
              'This protects against something that has happened once, by risking something that can hurt a walker today.',
          onlyIf: 'the checker is down when the warning is posted',
        ),
        Choice(
          'hold-for-moderator',
          'Only after a volunteer moderator approves it each evening.',
          verdict: Verdict.breaks,
          result: 'A morning warning appears at night.',
          because:
              'By then the walk is over. A person looking first is careful, and useless for news that matters now.',
        ),
      ],
    ),
    Scene(
      id: 'hidden-listing-shared-link',
      story:
          'A second-hand market hides each listing until its photo passes a check. Yet a banned photo is going round group chats, as a link to your own file storage. Its listing never appeared.',
      facts: [
        'Sellers see their own photo as soon as it uploads.',
        'Nobody else may open a photo before it passes.',
      ],
      question: 'How do you close this?',
      choices: [
        Choice(
          'random-file-names',
          'Give files long random names that nobody can guess.',
          verdict: Verdict.breaks,
          result: 'The shared link still opens.',
          because:
              "Nobody had to guess it. The seller's own screen loads the photo from that address, and anyone who has it can open the file.",
        ),
        Choice(
          'private-until-passed',
          'Keep files private, and publish a link only after a pass.',
          verdict: Verdict.fits,
          result: 'Before a pass, the link opens nothing.',
          because:
              'The rule now covers the file itself, not only the page that shows it. The seller previews it through your server, which checks who is asking.',
        ),
        Choice(
          'delete-after-rejection',
          'Keep the links public, and delete files the check rejects.',
          verdict: Verdict.breaks,
          result: 'The photo is open until the check finishes.',
          because:
              'That is at least the length of the check, and longer when it fails. A shared link is used in seconds.',
        ),
      ],
    ),
  ],
);
