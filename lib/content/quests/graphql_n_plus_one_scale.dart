import '../concepts/architecture.dart';
import '../concepts/caching.dart';
import '../concepts/databases.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Server', 'Database'];

const graphqlNPlusOneScale = Quest(
  title: 'A longer list, a slower screen',
  domain: Domain.networking,
  level: 2,
  concept: graphqlNPlusOne,
  related: [databaseIndexing, cacheAside],
  scene: Scene(
    id: 'graphql-n-plus-one-scale',
    story:
        "A bookshop app lists books, each with its author's name. Ten books appear in 0.3 seconds. A hundred take 3 seconds.",
    facts: [
      'The app gets the whole screen with one GraphQL request.',
      'Opening it once fills the database log with small, quick queries.',
      'A corrected author name must show at once.',
    ],
    question: 'What do you change?',
    choices: [
      Choice(
        'index-authors',
        'Add an index so each author is found faster.',
        verdict: Verdict.breaks,
        result: 'Still about 3 seconds.',
        because:
            'Each query was already quick. The time goes on the number of trips to the database, and that has not changed.',
        picture: Messages(
          'One trip for every book',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Get 100 books'),
            Signal(0, 1, 'Get author of book 1'),
            Signal(0, 1, 'Get author of book 2'),
            Signal.note(0, '97 more like these'),
            Signal(0, 1, 'Get author of book 100', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'cache-authors',
        'Cache every author for an hour.',
        verdict: Verdict.breaks,
        result: 'Fast, but a corrected name stays wrong.',
        because:
            'Once authors are cached, most trips vanish. The old name can then show for up to an hour.',
      ),
      Choice(
        'batch-authors',
        'Collect the author IDs, then fetch those authors in one query.',
        verdict: Verdict.fits,
        result: 'Two queries. The list loads quickly.',
        because:
            'One query gets the books and one gets all their authors. The number of queries no longer grows with the list.',
        picture: Messages(
          'One trip for books, one for authors',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Get 100 books'),
            Signal(1, 0, '100 books'),
            Signal.note(0, 'Notes every author ID'),
            Signal(0, 1, 'Get these authors, by ID', tone: Tone.good),
            Signal(1, 0, 'All the authors', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'When each item in a list needs a lookup, gather all the keys first and fetch them in one go.',
  limit:
      'Batching cuts the number of queries, not their size. A screen that asks for 10,000 books is still heavy.',
  alternative:
      'If one screen always needs the same joined data, one query with a join, or an endpoint built for that screen, is simpler.',
  why: [
    Explanation(
      'Why was there one query per book?',
      'GraphQL fills in each field of each book on its own. The small function that finds an author runs once per book and knows nothing about the other books.',
    ),
    Explanation(
      'How does the server gather the IDs?',
      'A tool such as DataLoader holds each ID until the current round of work ends, then calls your function once with the whole list. It asks for each author once, however many books they wrote.',
    ),
    Explanation(
      'Does this only happen with GraphQL?',
      'No. Any loop that fetches one thing per item does it, including database libraries that load related rows only when your code first touches them.',
    ),
    Explanation(
      'How do you catch it early?',
      'Count database queries per request in tests or logs. A count that grows with the size of the list is the sign.',
    ),
  ],
  twist: Scene(
    id: 'one-loader-for-everyone',
    story:
        'Batching works so well that a colleague creates one DataLoader when the server starts, so authors stay remembered between requests. Days later, an author corrects her name, yet some screens still show the old one.',
    facts: [
      'The site runs on six servers.',
      "Some shops may see an author's real name, and others only the pen name.",
      'The loading function returns only what the asking shop may see.',
    ],
    question: 'What do you change?',
    choices: [
      Choice(
        'clear-on-edit',
        'Clear an author from the loader when their record is edited.',
        verdict: Verdict.breaks,
        result: 'Five servers keep the old name.',
        because:
            'Only the server that handled the edit hears of it. A shared copy also still ignores who is asking.',
        picture: Holders('Right after the edit', [
          Holder('Server 1, took edit', ['New name'], tone: Tone.good),
          Holder('Servers 2 to 6', ['Old name'], tone: Tone.bad),
        ]),
      ),
      Choice(
        'clear-every-minute',
        'Empty the shared loader once a minute.',
        verdict: Verdict.breaks,
        result: 'Names catch up, but real names still leak.',
        because:
            'Whatever one shop loaded is handed to the next shop that asks, whatever it is allowed to see.',
        onlyIf: 'shops with different rights ask within the same minute',
      ),
      Choice(
        'loader-per-request',
        'Make a new DataLoader for each request.',
        verdict: Verdict.fits,
        result: "Fresh names, loaded with each shop's own rights.",
        because:
            'It still batches within one request, then forgets. Nothing carries over to the next shop.',
        picture: Holders('Two requests arriving together', [
          Holder('Shop A request', ['Its own loader', 'Sees real names']),
          Holder('Shop B request', [
            'Its own loader',
            'Sees pen names only',
          ], tone: Tone.good),
        ]),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'bus-stops-for-a-school',
      story:
          "A school's office page lists 200 pupils with their bus stops. It asks the bus company's system about each pupil in turn, and now the request times out before the page appears.",
      facts: [
        'One call to the bus system can ask about up to 100 pupils.',
        'It refuses more than 20 calls a second.',
        'Parents change bus stops during the day.',
      ],
      question: 'How should the page get the stops?',
      choices: [
        Choice(
          'all-at-once',
          'Send all 200 single calls at the same moment.',
          verdict: Verdict.breaks,
          result: 'Most calls are refused.',
          because:
              'The bus system takes 20 calls a second, so most pupils are shown with no stop.',
        ),
        Choice(
          'copy-each-night',
          'Copy every stop into the school database each night.',
          verdict: Verdict.costs,
          result: 'A fast page that can be a day old.',
          because:
              'The page reads its own database. A stop changed this morning stays wrong until tomorrow.',
        ),
        Choice(
          'two-calls-of-100',
          'Gather the pupil IDs and ask in two calls of 100.',
          verdict: Verdict.fits,
          result: 'Two calls, and the page appears.',
          because:
              '200 trips become 2, well inside the limit, and the stops are the current ones.',
        ),
      ],
    ),
    Scene(
      id: 'ratings-on-the-wrong-hotel',
      story:
          "A hotel site now fetches the ratings of all 50 listed hotels in one query. The page is fast, but some hotels show another hotel's rating.",
      facts: [
        'The batching tool matches answers to hotels by their position in the list.',
        'The database returns rows in any order. New hotels have no row.',
      ],
      question: 'What do you fix in the fetching function?',
      choices: [
        Choice(
          'sort-by-id',
          'Sort the query results by hotel ID.',
          verdict: Verdict.breaks,
          result: 'Ratings still land on the wrong hotels.',
          because:
              'The hotels are asked for in page order, not ID order. A missing row also shifts every later rating up one place.',
          onlyIf: 'a listed hotel has no row, or the page order differs',
        ),
        Choice(
          'one-query-each',
          'Go back to one query for each hotel.',
          verdict: Verdict.costs,
          result: 'Right ratings, and a slow page again.',
          because:
              'Each answer can only belong to one hotel, but 50 trips replace one.',
        ),
        Choice(
          'match-by-id',
          'Return one entry per requested ID, in order, empty if missing.',
          verdict: Verdict.fits,
          result: 'Each hotel shows its own rating or none.',
          because:
              'The answers now line up with what was asked, whatever order the database used and whichever hotels have no rating.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'DataLoader: batching and caching',
      'https://github.com/graphql/dataloader#readme',
    ),
  ],
);
