import '../concept.dart';

const infrastructureAsCode = Concept(
  id: 'infrastructure-as-code',
  name: 'Infrastructure as code',
  summary:
      'Describe servers, networks and their settings in files, and let a tool make the real ones match.',
  how:
      'A file says that a database has 100 GB of disk and lets two servers connect. A tool such as Terraform compares the file with what exists and lists what it would change. You review that list like code, then apply it. The history of the file shows who changed what.',
  avoid:
      'It looks after only what is in the files. A hand-made change to one of those things is usually undone at the next run. It does not bring back lost data.',
);

const configurationRollout = Concept(
  id: 'configuration-rollout',
  name: 'Configuration rollout',
  summary:
      'Send a changed setting to a few servers first, watch them, then send it to the rest.',
  how:
      'A team raises a search timeout from 2 to 5 seconds. One server in fifty gets the new value for fifteen minutes. If its memory or errors climb, that server goes back to 2 seconds. If it stays calm, ten servers get the value, then all fifty.',
  avoid:
      'It shows only faults that appear during the wait. Every change takes longer, and someone or something has to watch each stage.',
);

const flakyTests = Concept(
  id: 'flaky-tests',
  name: 'Flaky tests',
  summary:
      'Tests that both pass and fail on the same code, so a red result stops meaning much.',
  how:
      'A test opens a page and looks for a message after one second. On a busy machine the message takes longer, and the test fails. The page is fine. Waiting for the message itself, for up to ten seconds, passes on a busy machine too.',
  avoid:
      'Do not assume the test is to blame. A real timing bug in your product looks the same from outside, and running the test again hides it.',
);

const lockedDependencies = Concept(
  id: 'locked-dependencies',
  name: 'Locked dependencies',
  summary:
      'Record the exact version of every library a build uses, indirect ones too, and install only those.',
  how:
      'A web project accepts any 3.x version of a chart library. Its lockfile records 3.4.1, plus the exact version of everything that library brings along. The command npm ci installs that set. If the lockfile and the project disagree, it stops with an error.',
  avoid:
      'It holds back security fixes along with everything else. It does not cover the operating system or the language version.',
);

const shadowTraffic = Concept(
  id: 'shadow-traffic',
  name: 'Shadow traffic',
  summary:
      'Give real requests to a new version as well, compare its answers, and show people only the old ones.',
  how:
      'A shop rewrites its delivery fees. Each order goes through both versions, and the buyer sees the old fee. A log keeps every order where they differ, such as ₹40 against ₹45 for an island. The team explains each one before switching.',
  avoid:
      'You pay to run both versions, and someone has to read the differences. Cases that do not come up while both run are never compared.',
);
