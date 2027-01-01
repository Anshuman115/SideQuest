import '../concept.dart';

const adaptiveBitrate = Concept(
  id: 'adaptive-bitrate',
  name: 'Adaptive bitrate',
  summary:
      'Store a video in several sizes, cut into short pieces, so each player can change size as its connection changes.',
  how:
      'A football highlight is stored at 1, 3 and 6 Mbit/s, in pieces of six seconds. A phone on Wi-Fi fetches the 6 version. On the walk to the station pieces arrive more slowly, so the phone asks for the next one at 3. The picture softens and keeps playing.',
  avoid:
      'It cannot help a link that is slower than the smallest size. For a call between two people, pieces of several seconds add too much delay.',
);

const interestManagement = Concept(
  id: 'interest-management',
  name: 'Interest management',
  summary:
      'Tell each player or viewer only about the things that matter to them, instead of telling everyone everything.',
  how:
      "A battle map is divided into squares. A tank's computer hears about its own square and the eight around it, ten times a second, and about its team leader anywhere on the map. A distant enemy tank is not sent at all until it comes closer.",
  avoid:
      'It saves little when everyone gathers in one place. Do not filter out news that concerns everyone, such as the final score.',
);
