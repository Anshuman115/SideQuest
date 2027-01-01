import '../concepts/architecture.dart';
import '../concepts/releases.dart';
import '../picture.dart';
import '../quest.dart';

const builtFineYesterday = Quest(
  title: 'One word fixed, every total wrong',
  domain: Domain.releases,
  level: 1,
  concept: lockedDependencies,
  related: [infrastructureAsCode, containerOrchestration],
  scene: Scene(
    id: 'built-fine-yesterday',
    story:
        'On Monday a printing house fixes one spelling mistake on its order page. After the release, every quote shows a wrong total. The team takes Friday\'s code, which worked, and builds and releases that. The totals are still wrong.',
    facts: [
      'Each build starts on an empty machine and downloads its libraries.',
      'The project lists 12 libraries, each with the oldest version it accepts.',
      'A build downloads 240, because libraries need other libraries.',
    ],
    question: 'What makes the same code give the same site from now on?',
    choices: [
      Choice(
        'twelve-exact-versions',
        'Write one exact version next to each of the 12 libraries.',
        verdict: Verdict.breaks,
        result: 'The totals can change again without you.',
        because:
            'That settles 12 of the 240. The other 228 are asked for by libraries, and each build may still pick newer ones.',
        onlyIf: 'one of the other 228 publishes a new version',
        picture: Holders('If the rounding library is one of the 228', [
          Holder('Your list', ['12 exact versions', 'Rounding: not mentioned']),
          Holder('Friday\'s build', ['Rounding 2.3.1']),
          Holder('Monday\'s build', ['Rounding 2.4.0'], tone: Tone.bad),
        ]),
      ),
      Choice(
        'same-build-machine',
        'Keep one build machine, with the libraries it already has.',
        verdict: Verdict.breaks,
        result: 'It works, and then one day the totals change.',
        because:
            'The next machine starts empty and downloads whatever is newest that day. Until then, nobody else can build the same site.',
        onlyIf: 'the machine is cleaned, replaced or joined by another',
      ),
      Choice(
        'record-all-240',
        'Save the exact versions of all 240, and install only those.',
        verdict: Verdict.fits,
        result: 'The same code gets the same libraries, on any machine.',
        because:
            'First put the changed library back to its old version. The record is saved beside the code, so going back to older code brings back its older versions too.',
        picture: Holders('The same code, with the record, built twice', [
          Holder('Record in the code', [
            '240 exact versions',
            'Rounding 2.3.1',
          ], tone: Tone.good),
          Holder('Newest online', ['Rounding 2.4.0']),
          Holder('Every build', ['Rounding 2.3.1'], tone: Tone.good),
        ]),
      ),
      Choice(
        'copy-libraries-in',
        'Copy the code of all 240 libraries into your own repository.',
        verdict: Verdict.costs,
        result: 'Same libraries every time. You now store 240 projects.',
        because:
            'Nothing is downloaded, so no library changes by itself. But every update arrives as changed lines next to your own, sometimes thousands of them.',
      ),
    ],
  ),
  takeaway:
      'Your code is a small part of what you build. Record the exact version of every library that goes in with it.',
  limit:
      'The record covers libraries. The language version and the operating system of the build machine can still change under you.',
  alternative:
      'If builds must work when the download site is down, or after a library is deleted from it, copying the libraries in is worth the space.',
  why: [
    Explanation(
      'What changed over the weekend?',
      'A small rounding library published a new version. None of the 12 names it, but one of them needs it. Every build after that picked up the new one, whatever your own code said.',
    ),
    Explanation(
      'Where does the record live?',
      'In a lockfile, saved in the repository with the code. npm calls it package-lock.json. The command npm ci installs exactly what it lists, and stops with an error if it does not match the project\'s own list.',
    ),
    Explanation(
      'How do you get the right totals back today?',
      'Ask for rounding version 2.3.1, the one in Friday\'s build, and save the record after that. A record made from Monday\'s build would keep the wrong totals.',
    ),
  ],
  twist: Scene(
    id: 'eight-months-behind',
    story:
        'Every build is now the same. Eight months later, a security hole is announced in one of the 240 libraries. The repaired version needs newer versions of 30 others. Getting them all to work together takes two weeks.',
    facts: [
      'During those two weeks, anyone can read how the hole works.',
      'The project has 900 tests, and they run in ten minutes.',
    ],
    question: 'How do you make the next repair quick?',
    choices: [
      Choice(
        'newest-every-build',
        'Drop the record, so that each build takes the newest versions.',
        verdict: Verdict.breaks,
        result: 'Repairs arrive on their own. So do wrong totals.',
        because:
            'You are back to that Monday. A build changes with no change in the code, and nobody chose the moment.',
        onlyIf: 'a new version behaves differently',
      ),
      Choice(
        'a-few-each-week',
        'Have a program propose a few newer versions each week, for testing.',
        verdict: Verdict.fits,
        result: 'The next repair has only a few libraries to move.',
        because:
            'When a test fails, there are only a few versions to suspect. Check that the program also covers libraries your libraries need, because some skip those. Someone has to read and merge its proposals.',
      ),
      Choice(
        'two-weeks-twice-a-year',
        'Set aside two weeks, twice a year, to update all 240.',
        verdict: Verdict.costs,
        result: 'Four planned weeks a year, and a smaller gap.',
        because:
            'You choose when the work happens. But a hole announced in the fifth month still arrives with five months of other changes in front of it.',
      ),
      Choice(
        'only-when-announced',
        'Update a library on the day a hole in it is announced.',
        verdict: Verdict.breaks,
        result: 'The next repair takes weeks as well.',
        because:
            'This is what happened. The other libraries stay old until the day you need 30 of them to move at once.',
        onlyIf: 'the repaired version again needs many newer libraries',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'accents-sorted-differently',
      story:
          'A quiz show\'s scoring program is packed as a container image. The same code is packed on Tuesday and again on Thursday. Thursday\'s puts names with accents in a different order, and the wrong team is called up first.',
      facts: [
        'Both used the same recorded versions of every library. Nothing else is downloaded except the image.',
        'The build file starts from the public image "linux:3.21".',
      ],
      question: 'How do you make the next two come out the same?',
      choices: [
        Choice(
          'longer-version-number',
          'Start from "linux:3.21.4", a more exact version number.',
          verdict: Verdict.breaks,
          result: 'It changes less often. It can still change.',
          because:
              'The name is a label that its publisher can move to another image. Longer names are moved less often, but that is only a habit unless the publisher locks them.',
          onlyIf: 'the publisher puts a new image under that name',
        ),
        Choice(
          'sort-rule-in-program',
          'Write the rule for sorting accents into the program itself.',
          verdict: Verdict.costs,
          result: 'Names sort the same. Other surprises stay possible.',
          because:
              'It repairs the one difference you have seen. Everything else the public image brings along can still change on any Thursday.',
        ),
        Choice(
          'image-by-digest',
          'Start from the image\'s digest, a fingerprint of its contents.',
          verdict: Verdict.fits,
          result: 'Both start from the same files.',
          because:
              'If one file in the image changes, so does the digest. A digest can therefore only ever mean one image. You now have to choose when to move to a newer one.',
        ),
      ],
    ),
    Scene(
      id: 'tested-one-shipped-another',
      story:
          'A seed exchange builds its program for testing. All tests pass. An hour later it builds the same code again for the live site, and the live site crashes as it starts.',
      facts: [
        'A library published a new version during that hour.',
        'The build tool is old and cannot record versions.',
        'Moving to another tool would take a month.',
      ],
      question: 'What do you change this week?',
      choices: [
        Choice(
          'live-build-at-once',
          'Start the live build the moment the tests pass.',
          verdict: Verdict.breaks,
          result: 'The live site crashes again one day.',
          because:
              'The live build still downloads for itself. A shorter gap makes a new version less likely to arrive in it, and there is still a gap.',
          onlyIf: 'a library is published while the tests run',
        ),
        Choice(
          'one-build-both-places',
          'Build once, and put the file that was tested on the live site.',
          verdict: Verdict.fits,
          result: 'The live site runs what passed the tests.',
          because:
              'There is no second download, so no new library can slip in after testing. The next build may still differ, but the tests will see it first.',
        ),
        Choice(
          'test-the-second-build',
          'Run all the tests again on the live build before it starts.',
          verdict: Verdict.costs,
          result: 'The crash is caught. The release is stuck.',
          because:
              'Visitors are safe. But you have two builds of the same code, one good and one bad, and must find out why before anything goes out.',
        ),
        Choice(
          'new-build-tool',
          'Move to a build tool that records the version of every library.',
          verdict: Verdict.costs,
          result: 'It is solved in a month.',
          because:
              'It fixes the libraries of every build, which is more than you need this week. Until it is ready, each release takes the same risk.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'npm: package-lock.json',
      'https://docs.npmjs.com/cli/configuring-npm/package-lock-json',
    ),
    Source(
      'npm: the npm ci command',
      'https://docs.npmjs.com/cli/commands/npm-ci',
    ),
    Source(
      'Docker: pin base image versions',
      'https://docs.docker.com/build/building/best-practices/#pin-base-image-versions',
    ),
    Source(
      'GitHub: which libraries Dependabot updates',
      'https://docs.github.com/en/code-security/reference/supply-chain-security/dependabot-options-reference',
    ),
  ],
);
