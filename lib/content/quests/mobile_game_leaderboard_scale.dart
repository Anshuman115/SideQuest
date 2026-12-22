import '../concepts/databases.dart';
import '../concepts/scalability.dart';
import '../picture.dart';
import '../quest.dart';

const mobileGameLeaderboardScale = Quest(
  title: 'You are rank 4,213,000',
  domain: Domain.data,
  level: 3,
  concept: databaseIndexing,
  related: [hotPartition],
  scene: Scene(
    id: 'mobile-game-leaderboard-scale',
    story:
        'A mobile game has 10 million players, and 200 matches end every second. After a match it shows your place in the world, such as "4,213,000th". That screen now takes seconds to load.',
    facts: [
      'Most players have millions of others above them.',
      'A typical match moves a player past about 10,000 others.',
      'Counting through an index, the database gets through 5 million entries a second.',
      'The screen must load within 100 ms and include the match just played.',
    ],
    question: 'How do you find each player\'s place?',
    choices: [
      Choice(
        'index-and-count',
        'Add an index on score and count the players above this one.',
        verdict: Verdict.breaks,
        result: 'Place 4,213,000 takes about 0.8 seconds.',
        because:
            'The index finds your score at once. Then the database counts the entries above it one by one, all 4,212,999 of them.',
        picture: Bars(
          'Entries counted to find your place',
          unit: 'entries',
          bars: [
            Bar.amount('Player in 100th place', 99),
            Bar.amount('Player in 4,213,000th', 4212999, tone: Tone.bad),
          ],
          limit: Limit('Most you can count in 100 ms', 500000),
        ),
      ),
      Choice(
        'sorted-set-structure',
        'Also keep every score in a Redis sorted set, and ask it.',
        verdict: Verdict.fits,
        result: 'Your place, within milliseconds.',
        because:
            'A sorted set can work out a position without visiting everyone above. Place 4,000,000 costs about the same as place 4.',
        picture: Messages(
          'After a match',
          actors: ['Game', 'Database', 'Sorted set'],
          signals: [
            Signal(0, 1, 'New total: 8,450'),
            Signal(0, 2, 'Set my score to 8,450'),
            Signal(0, 2, 'What is my place?'),
            Signal(2, 0, '4,213,000th', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'place-column',
        'Store each player\'s place in their row and update it after every match.',
        verdict: Verdict.breaks,
        result: 'Writes pile up and places go stale.',
        because:
            'Passing 10,000 players means rewriting 10,001 rows. At 200 matches a second, that is about 2 million row updates every second.',
      ),
      Choice(
        'hourly-places',
        'Once an hour, work out every place and save the results.',
        verdict: Verdict.breaks,
        result: 'Loads fast, shows the old place.',
        because:
            'You win a match, the screen opens, and your place has not moved for up to an hour.',
      ),
    ],
  ),
  takeaway:
      'An index is fast when the database reads only a few of its entries. Walking past millions is not.',
  limit:
      'The sorted set is a second copy that you must keep in step and be able to rebuild. One sorted set also lives on one server.',
  alternative:
      'If you only show the top 100, or the few players just above someone, an index on score is enough.',
  why: [
    Explanation(
      'Why is the top 100 fast but place 4,213,000 slow?',
      'The index is in score order, so both start at the right spot quickly. The top 100 reads 100 entries and stops. Your place needs every entry above you to be counted.',
    ),
    Explanation(
      'Does the index not know how many entries it holds?',
      'An ordinary index finds one score fast, but it cannot hand you a count of the entries above. The database still has to go through them.',
    ),
    Explanation(
      'What about players with equal scores?',
      'Redis orders equal scores by member name. To give them the same place, ask how many scores are strictly higher with ZCOUNT, then add one.',
    ),
    Explanation(
      'What if the sorted set gets out of step?',
      'The database stays the record. Always send the new total, not the points won, so sending it twice does no harm. Rebuild from the database if the set is lost.',
    ),
  ],
  twist: Scene(
    id: 'friends-leaderboard',
    story:
        'The game adds a friends board. It shows your place among your friends, with their scores, updated whenever you open it.',
    facts: [
      'A player has at most 50 friends.',
      'The players table is already indexed by player ID.',
    ],
    question: 'How do you build the friends board?',
    choices: [
      Choice(
        'fetch-friends-and-sort',
        'Look up the friends\' scores by player ID and sort them.',
        verdict: Verdict.fits,
        result: 'The board is ready in milliseconds.',
        because:
            'The index jumps straight to 51 rows, yours included. Sorting 51 numbers takes almost no time, and there is nothing new to keep up to date.',
      ),
      Choice(
        'set-per-player',
        'Keep a separate sorted set for every player, holding their friends.',
        verdict: Verdict.costs,
        result: 'Fast to read, costly to keep.',
        because:
            'One match now updates up to 51 sets instead of one, and you store 10 million small boards that may never be opened.',
      ),
      Choice(
        'walk-global-board',
        'Read the world board from the top and pick out friends.',
        verdict: Verdict.breaks,
        result: 'The friends board is slow to load.',
        because:
            'One friend in 4,000,000th place means reading about 4 million entries to find them.',
        onlyIf: 'any friend is far down the world board',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'last-five-bus-trips',
      story:
          'A bus company\'s app shows your last five trips. The trips table has grown to 200 million rows, and the screen now takes many seconds.',
      facts: [
        'The query asks for one passenger\'s trips, newest first, limit five.',
        'Some daily commuters have 5,000 trips.',
        'Some passengers last rode a year ago.',
      ],
      question: 'Which index do you add?',
      choices: [
        Choice(
          'index-trip-time',
          'An index on trip time alone.',
          verdict: Verdict.breaks,
          result: 'Rare riders still wait for seconds.',
          because:
              'The database walks from the newest trip, looking for yours. Someone who last rode a year ago is behind a year of other people\'s trips.',
        ),
        Choice(
          'index-passenger',
          'An index on passenger ID alone.',
          verdict: Verdict.costs,
          result: 'Fine for most, slower for commuters.',
          because:
              'It finds your trips at once, but then sorts all of them. A commuter has 5,000 sorted to show five.',
        ),
        Choice(
          'index-passenger-then-time',
          'One index on passenger, then trip time.',
          verdict: Verdict.fits,
          result: 'Five rows read, for every passenger.',
          because:
              'Each passenger\'s trips sit together in time order. The database jumps to you and reads the newest five.',
        ),
      ],
    ),
    Scene(
      id: 'school-email-search',
      story:
          'A school office searches for a parent by email. The email column has an index, yet every search takes eight seconds.',
      facts: [
        'Some emails were saved with capital letters.',
        'The query compares lower(email) with the typed address in small letters.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'index-lower-email',
          'Add an index on lower(email).',
          verdict: Verdict.fits,
          result: 'The parent appears at once.',
          because:
              'The index now holds exactly what the query compares. The old one holds the emails as typed, so the query could not use it.',
        ),
        Choice(
          'rebuild-email-index',
          'Rebuild the email index from scratch.',
          verdict: Verdict.breaks,
          result: 'Still eight seconds.',
          because:
              'A fresh copy holds the same values. The query asks about lower(email), which that index does not contain.',
        ),
        Choice(
          'drop-lower',
          'Remove lower() and compare the email exactly as typed.',
          verdict: Verdict.breaks,
          result: 'Fast, but some parents are not found.',
          because:
              'The old index is used again, but "Asha@school.in" no longer matches "asha@school.in".',
        ),
      ],
    ),
  ],
  sources: [
    Source('Redis: ZRANK', 'https://redis.io/docs/latest/commands/zrank/'),
    Source(
      'PostgreSQL: indexes on expressions',
      'https://www.postgresql.org/docs/current/indexes-expressional.html',
    ),
  ],
);
