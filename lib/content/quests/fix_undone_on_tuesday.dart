import '../concepts/architecture.dart';
import '../concepts/releases.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Nadia', 'Files', 'Firewall'];

const fixUndoneOnTuesday = Quest(
  title: 'Forty gauges go silent',
  domain: Domain.releases,
  level: 1,
  concept: infrastructureAsCode,
  related: [containerOrchestration, configurationRollout],
  scene: Scene(
    id: 'fix-undone-on-tuesday',
    story:
        'On Saturday night a river rises. Nadia is on call. She opens the river authority\'s firewall by hand, so that 40 extra gauges can send in water levels. It works. On Tuesday a colleague releases a new website logo, and the 40 gauges go silent.',
    facts: [
      'Each release makes the whole cloud account match a set of files, firewall included.',
      'A release takes 40 minutes.',
      'The river can rise a metre in an hour.',
    ],
    question: 'How should the next emergency change be made?',
    choices: [
      Choice(
        'through-a-release',
        'In the files, and let a release carry it out.',
        verdict: Verdict.costs,
        result: 'It lasts. The 40 new gauges wait 40 more minutes.',
        because:
            'The files and the firewall agree, so nothing undoes it later. But 40 places stay unmeasured while the water rises.',
      ),
      Choice(
        'list-to-redo',
        'By hand, and on a list of things to redo after each release.',
        verdict: Verdict.breaks,
        result: 'The gauges go silent at every release.',
        because:
            'The release removes the change first. The list helps only once somebody has opened it and done the work again.',
        picture: Messages(
          'The next release, with a list to redo',
          actors: _actors,
          signals: [
            Signal(0, 2, 'Allow 40 more gauges'),
            Signal.note(2, 'Lets in 40 more'),
            Signal(1, 2, 'Release: without the 40'),
            Signal.note(2, 'Shuts out the 40', tone: Tone.bad),
            Signal(0, 2, 'Allow them again'),
          ],
        ),
      ),
      Choice(
        'hand-then-files',
        'By hand, then in the files too before anyone releases.',
        verdict: Verdict.fits,
        result: 'Levels arrive at once, and keep arriving on Tuesday.',
        because:
            'The hand-made change buys time. Hold releases until the files say the same. The next one then finds nothing to put right.',
        picture: Messages(
          'The same week, with the files changed too',
          actors: _actors,
          signals: [
            Signal(0, 2, 'Allow 40 more gauges'),
            Signal.note(2, 'Lets in 40 more'),
            Signal(0, 1, 'Add the same 40', tone: Tone.good),
            Signal(1, 2, 'Release: 40 included'),
            Signal.note(2, 'Nothing to change', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'skip-the-firewall',
        'By hand, and take the firewall out of the releases for good.',
        verdict: Verdict.costs,
        result: 'It lasts. The files stop describing the firewall.',
        because:
            'From now on each firewall change is made by hand. If the firewall ever has to be built again, the files will lack every rule added since.',
      ),
    ],
  ),
  takeaway:
      'A change made by hand lasts until the next release, unless the files say the same.',
  limit:
      'It relies on a tired person remembering at 3 a.m. Compare the account with the files every morning, to catch the nights when nobody did.',
  alternative:
      'If a release took two minutes, sending emergency changes through the files would be quick enough, and nothing would need writing down twice.',
  why: [
    Explanation(
      'Why did a logo change touch the firewall?',
      'The release compared everything with the files. The firewall allowed 40 gauges that the files did not mention, so the release took them out.',
    ),
    Explanation(
      'Could the release have warned someone?',
      'Yes. Terraform, one tool that works this way, can print its plan first. A logo change that also removes 40 gauges is easy to spot, if somebody reads the plan.',
    ),
    Explanation(
      'How do you find hand-made changes you were not told about?',
      'Ask the tool to compare without changing anything. In Terraform this is a refresh-only plan. It lists changes made outside Terraform to anything it looks after.',
    ),
  ],
  twist: Scene(
    id: 'thirty-one-differences',
    story:
        'The authority has a second cloud account, for flood warnings. It has been changed by hand for three years. Files for it were written last week, from memory. A comparison lists 31 differences, few with a name or a reason. The first release would undo all 31.',
    facts: [
      'Finding out what one of them is for takes about half a day.',
      'A fix for late flood warnings is waiting to go out there.',
    ],
    question: 'What do you do with the 31 first?',
    choices: [
      Choice(
        'let-files-win',
        'Let the first release undo them, and restore whatever people miss.',
        verdict: Verdict.breaks,
        result: 'Something stops, and you learn which from a complaint.',
        because:
            'The gauges showed how this goes. A setting that matters only in a flood may not be missed until the next one.',
        onlyIf: 'at least one of the 31 is still needed',
      ),
      Choice(
        'trace-then-release',
        'Trace all 31 to their owners, and hold releases until then.',
        verdict: Verdict.costs,
        result: 'No surprises, and no releases for three weeks.',
        because:
            '31 times half a day is over 15 working days. The flood warning fix waits behind settings that may turn out not to matter.',
      ),
      Choice(
        'copy-then-question',
        'Copy all 31 into the files unchanged, then question each.',
        verdict: Verdict.fits,
        result: 'The fix goes out now. Nothing else changes.',
        because:
            'Files and account agree, so a release undoes nothing. Any bad setting stays a little longer, but it is now on a list you can work through.',
      ),
      Choice(
        'skip-the-31',
        'Tell releases to leave those 31 settings alone.',
        verdict: Verdict.costs,
        result: 'The fix goes out. The 31 stay a mystery.',
        because:
            'The files are still wrong in 31 places, and now nothing pushes anyone to ask why. Whoever builds the account again will find out.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'payslip-letters-missing',
      story:
          'A payroll bureau prints payslips from one server. It dies on a Thursday, and a new one is running within the hour. Every Polish name now comes out with empty boxes in place of some letters.',
      facts: [
        'Three people set up the old server by hand, over four years.',
        'In spring the server must be replaced again, with a newer operating system.',
      ],
      question: 'How do you make the spring server right first time?',
      choices: [
        Choice(
          'image-of-the-server',
          'Save an image of today\'s server once it works, and start from that.',
          verdict: Verdict.breaks,
          result: 'The upgrade breaks something, and nobody knows what.',
          because:
              'The image brings the font, and the old operating system. You must then upgrade it in place, with no list of what is on it.',
          onlyIf: 'the newer version drops something an old setting needs',
        ),
        Choice(
          'setup-page',
          'Write the setup steps on a page for the next person to follow.',
          verdict: Verdict.breaks,
          result: 'The spring server is missing something else.',
          because:
              'Nobody finds out that the page is incomplete until payslips are printed. The font was missed the same way.',
          onlyIf: 'a step was left out of the page, or skipped',
        ),
        Choice(
          'script-on-empty-server',
          'Put the setup in a script, and run it on an empty test server.',
          verdict: Verdict.fits,
          result: 'Missing steps show up before spring.',
          because:
              'Print test payslips from the empty server. Each empty box is a line the script still lacks. Then try the script on the newer operating system.',
        ),
      ],
    ),
    Scene(
      id: 'servers-cut-during-show',
      story:
          'Viewers of a quiz show vote by phone. A program adds servers as votes come in, and by 20:30 there are 60. A small fix is released during the show. Within a minute, votes start failing.',
      facts: [
        'The release files say how many servers to run: 4.',
        'Some shows need 15 servers, others more than 60.',
        'Now and then a fix has to go out during a show.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'sixty-in-the-files',
          'Change the number in the files from 4 to 60.',
          verdict: Verdict.breaks,
          result: 'A show with 80 servers is cut to 60.',
          because:
              'The number is still fixed, so it is wrong for most shows. A release on a quiet morning starts 56 servers that nobody needs.',
          onlyIf: 'a release goes out while more than 60 are running',
        ),
        Choice(
          'number-left-out',
          'Take the number out of the files, and let the program set it.',
          verdict: Verdict.fits,
          result: 'From then on, a release leaves the server count alone.',
          because:
              'The program watches the votes, so it owns the number. The files keep the lowest and highest. Take the line out on a quiet day, because removing it can itself cut the servers once.',
        ),
        Choice(
          'releases-after-the-show',
          'Allow no releases until the show is over.',
          verdict: Verdict.costs,
          result: 'No votes are cut. A bug at 20:05 stays.',
          because:
              'The show lives with whatever goes wrong until it ends, even when the fix takes one line.',
        ),
        Choice(
          'add-servers-back',
          'Raise the number again by hand after each release.',
          verdict: Verdict.breaks,
          result: 'Votes fail until the servers are back.',
          because:
              'The release has already stopped 56 servers. New ones need time to start, and the voting does not wait.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Terraform tutorial: manage resource drift',
      'https://developer.hashicorp.com/terraform/tutorials/state/resource-drift',
    ),
    Source(
      'Kubernetes: moving a Deployment to autoscaling',
      'https://kubernetes.io/docs/concepts/workloads/autoscaling/horizontal-pod-autoscale/#migrating-deployments-and-statefulsets-to-horizontal-autoscaling',
    ),
  ],
);
