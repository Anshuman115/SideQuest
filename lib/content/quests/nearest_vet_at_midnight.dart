import '../concepts/databases.dart';
import '../concepts/interview_fundamentals.dart';
import '../picture.dart';
import '../quest.dart';

const nearestVetAtMidnight = Quest(
  title: 'Nearest open vet, 31 December',
  domain: Domain.data,
  level: 2,
  concept: geospatialIndexing,
  related: [databaseIndexing, backOfEnvelopeEstimation],
  scene: Scene(
    id: 'nearest-vet-at-midnight',
    story:
        "New Year's fireworks frighten pets all over Athens. Owners open your app to find the nearest vet that is open. Answers take ten seconds, and the database processor is at 100%.",
    facts: [
      'The app lists 2 million vets, kennels and pet pharmacies worldwide.',
      'Latitude and longitude each have an index. One search reads 40,000 and 30,000 entries, to find 20 places.',
      'Even in the city centre, fewer than 300 places lie within 5 km of any point.',
      'At midnight 1,500 people search each second. The database can read 20 million entries a second.',
    ],
    question: 'How do you get answers back quickly?',
    choices: [
      Choice(
        'joined-index',
        'Replace the two with one index on latitude and longitude together.',
        verdict: Verdict.breaks,
        result: '40,000 entries a search, still far too many.',
        because:
            'The new index is sorted by latitude first. Athens, Palermo and San Francisco share a strip around the globe, and the search still reads along all of it.',
        picture: Bars(
          'Entries wanted each second at midnight',
          unit: 'million',
          bars: [
            Bar.amount('Two separate indexes', 105, tone: Tone.bad),
            Bar.amount('One joined index', 60, tone: Tone.bad),
          ],
          limit: Limit('Database can read', 20),
        ),
      ),
      Choice(
        'more-database-copies',
        'Add five more copies of the database, and share the searches among them.',
        verdict: Verdict.costs,
        result: 'It keeps up, on six databases.',
        because:
            'Six can read 120 million entries a second, and midnight asks for 105 million. Nearly all of that reading is still for places in other countries.',
      ),
      Choice(
        'index-by-square',
        'Cut the map into 5 km squares, and index every place by its square.',
        verdict: Verdict.fits,
        result: 'Fewer than 300 entries a search, down from 70,000.',
        because:
            "The owner's position gives the square, and the index goes straight to the places in it. North, south, east and west are narrowed in one step.",
        picture: Holders('What lies side by side in each index', [
          Holder('Latitude index', [
            'Palermo, 38.1 north',
            'Athens, 38.0 north',
            'San Francisco, 37.8 north',
          ], tone: Tone.bad),
          Holder('Index by square', [
            'Vet, 400 m from the owner',
            'Pet pharmacy, 1 km away',
            'Vet, 2 km away',
          ], tone: Tone.good),
        ]),
      ),
    ],
  ),
  takeaway:
      'For places on a map, index small areas. Sorting by latitude puts Athens next to San Francisco.',
  limit:
      'It finds what is near in a straight line. A vet on the far bank of a river can be close on the map and half an hour away by road.',
  alternative:
      'If people searched only by town name, an ordinary index on the town would be enough.',
  why: [
    Explanation(
      'Why do two indexes not narrow it together?',
      'Each one gives a strip: everything as far north as the owner, and everything as far east. The database reads both strips to find the few places in both. 40,000 and 30,000 entries are read for 20 answers.',
    ),
    Explanation(
      'Do I have to build the squares myself?',
      'Usually not. PostGIS adds a map index to PostgreSQL. Ask with ST_DWithin, which uses that index. Comparing ST_Distance with a number does not use it.',
    ),
    Explanation(
      'How do you name a square?',
      'A geohash is one common way. It turns a position into a short text. Places whose texts start with the same characters are near each other, and each extra character names a smaller area.',
    ),
  ],
  twist: Scene(
    id: 'open-vet-across-the-street',
    story:
        'Searches are fast now. But the app sends one man to a vet 4 km away. The next day he finds another, 300 m from his door. It was open all night, and it is in your list.',
    facts: [
      'The search reads the 5 km square that the person is in.',
      'The distances it shows are correct.',
    ],
    question: 'How should the search find the closer one?',
    choices: [
      Choice(
        'larger-squares',
        'Use 50 km squares, so that hardly anyone lives near an edge.',
        verdict: Verdict.breaks,
        result: 'He is still sent 4 km away.',
        because:
            'Edges are rarer now, but somebody lives beside each of them. Every search also reads a hundred times the area.',
        onlyIf: 'an edge of the big squares runs past the door',
      ),
      Choice(
        'neighbours-when-empty',
        'Look in the squares around it when his own square has no open vet.',
        verdict: Verdict.breaks,
        result: 'He is still sent 4 km away.',
        because:
            'His own square is not empty. It has the vet 4 km away, so the search stops there and never looks across the street.',
      ),
      Choice(
        'nine-squares-measured',
        'Read his square and the eight around it, then measure every distance.',
        verdict: Verdict.fits,
        result: 'The vet 300 m away comes first.',
        because:
            'Anything within 5 km of him lies in one of those nine. If the closest one found is farther than that, search a wider ring.',
        picture: Holders('What the nine squares hold that night', [
          Holder('His square', ['Open vet, 4 km away']),
          Holder('Next square east', ['Open vet, 300 m away'], tone: Tone.good),
          Holder('The other seven', ['Two open vets, over 5 km away']),
        ]),
      ),
      Choice(
        'store-in-nine-squares',
        'Store every place nine times, in its own square and the eight around.',
        verdict: Verdict.costs,
        result: 'One square answers. The index grows ninefold.',
        because:
            'His square now lists the vet across the street too. 2 million entries become 18 million, and a vet that moves must be changed in up to 18 squares.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'drone-photos-desert-and-city',
      story:
          'A drone survey archive files each photo under the 20 km map square it was taken in. Finding photos near a point takes 10 ms in the desert. In one city it takes six seconds.',
      facts: [
        'People ask for the 50 photos nearest to a point.',
        'One city square holds 400,000 photos.',
        'In the desert, photos lie about 30 km apart.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'small-squares-everywhere',
          'Use 100 metre squares everywhere.',
          verdict: Verdict.breaks,
          result: 'The city is fast. The desert crawls.',
          because:
              '50 photos lying 30 km apart cover about 45,000 square km. That is 4.5 million of the small squares, and nearly all are empty.',
        ),
        Choice(
          'stop-after-fifty',
          'Keep the squares, and stop reading after the first 50 photos.',
          verdict: Verdict.breaks,
          result: '50 photos, but not the nearest 50.',
          because:
              'Inside a square, photos are in no useful order. The first 50 of 400,000 can come from the other side of town.',
        ),
        Choice(
          'split-crowded-squares',
          'Cut a square into four whenever it holds more than 1,000 photos.',
          verdict: Verdict.fits,
          result: 'Neither reads more than a few thousand photos.',
          because:
              'City squares are cut again and again until each holds at most 1,000. Desert squares never reach the limit and stay 20 km wide.',
        ),
        Choice(
          'two-grids',
          'File photos under both 20 km and 100 metre squares, and pick per search.',
          verdict: Verdict.costs,
          result: 'Both work, with two entries per photo.',
          because:
              'Someone has to decide which places count as city. A suburb fits neither size well, and a growing town has to be moved over by hand.',
        ),
      ],
    ),
    Scene(
      id: 'first-aid-bikes-at-the-marathon',
      story:
          '120 first aiders follow a city marathon on bicycles. When a runner collapses, the control room needs the nearest one. A developer wants to file every bicycle under a map square in the database.',
      facts: [
        'Each bicycle sends its position to one server every two seconds.',
        'The control room asks about ten times an hour.',
      ],
      question: 'How should the server find the nearest bicycle?',
      choices: [
        Choice(
          'squares-for-bicycles',
          'File each bicycle under its square, and read the squares near the runner.',
          verdict: Verdict.costs,
          result: 'Right answers, for 60 saves a second.',
          because:
              '120 bicycles, each every two seconds, make 60 changes a second. All that filing serves ten questions an hour.',
        ),
        Choice(
          'measure-all-in-memory',
          'Keep the last position of each in memory, and measure all 120.',
          verdict: Verdict.fits,
          result: 'The nearest one, after measuring 120 distances.',
          because:
              'An index pays off when it skips a lot of reading. Here there are only 120 rows to skip. After a restart, the positions are back within two seconds.',
        ),
        Choice(
          'closest-kilometre-sign',
          "Keep each one's last kilometre sign, and pick the closest number.",
          verdict: Verdict.breaks,
          result: 'It overlooks someone on the next street.',
          because:
              'The runner is at kilometre 31. A first aider at kilometre 4 may be around the corner, and the numbers say 27 km.',
          onlyIf: 'the route passes close to itself',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL: how a joined index is read',
      'https://www.postgresql.org/docs/current/indexes-multicolumn.html',
    ),
    Source(
      'PostGIS: ST_DWithin and indexes',
      'https://postgis.net/docs/ST_DWithin.html',
    ),
    Source(
      'Redis: what a geohash says about nearness',
      'https://redis.io/docs/latest/commands/geohash/',
    ),
  ],
);
