import '../concepts/architecture.dart';
import '../concepts/interview_fundamentals.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const netflixRecommendationServing = Quest(
  title: 'Film picks in 200 milliseconds',
  domain: Domain.caching,
  level: 2,
  concept: recommendationServingLayer,
  related: [latencyVsThroughput, gracefulDegradation, tailLatency],
  scene: Scene(
    id: 'netflix-recommendation-serving',
    story:
        'A film app has a new model that picks much better films. In testing, the home screen now takes over 3 seconds to appear, and testers close the app.',
    facts: [
      'Scoring all 20,000 films for one viewer takes 3 seconds. Scoring 200 takes 30 ms.',
      'The home screen must appear within 200 ms.',
      'A film finished a minute ago must not be offered again.',
      'Which 200 films might suit someone changes little in a day.',
    ],
    question: 'How do you build the home screen?',
    choices: [
      Choice(
        'full-model-per-request',
        'Score all 20,000 films each time someone opens the app.',
        verdict: Verdict.breaks,
        result: 'A 3 second wait on every visit.',
        because:
            'That is fifteen times the deadline, paid again each time someone opens the app.',
      ),
      Choice(
        'skip-personalization',
        'Show the week\'s most watched films, minus ones the viewer has seen.',
        verdict: Verdict.costs,
        result: 'Fast, but nobody gets their own picks.',
        because:
            'It meets the deadline by throwing away the reason for the new model.',
      ),
      Choice(
        'nightly-top-twenty',
        'Each night, work out every viewer\'s top 20 and show that.',
        verdict: Verdict.breaks,
        result: 'A film just finished is offered again.',
        because:
            'The screen is fast, but the list was made last night and knows nothing about today.',
        onlyIf: 'the viewer finishes one of those 20 films today',
        picture: Messages(
          'If the viewer finishes a listed film today',
          actors: ['Night job', 'Lists', 'App', 'Viewer'],
          signals: [
            Signal(0, 1, 'Top 20, with Film A'),
            Signal(3, 2, 'Finishes Film A'),
            Signal(3, 2, 'Opens home screen'),
            Signal(2, 1, 'Top 20?'),
            Signal(1, 2, 'Film A and 19 more'),
            Signal(2, 3, 'Try Film A', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'offline-online-split',
        'Each night, pick 200 films per viewer. On opening, drop watched ones and re-score.',
        verdict: Verdict.fits,
        result: 'Up-to-date picks with about 30 ms of scoring.',
        because:
            'The slow search through 20,000 films happens while nobody waits. Only the small, fresh part is done on the spot, using what the viewer just watched.',
        picture: Bars(
          'Scoring time while the viewer waits',
          unit: 'ms',
          bars: [
            Bar.amount('All 20,000 films', 3000, tone: Tone.bad),
            Bar.amount('200 picked overnight', 30, tone: Tone.good),
          ],
          limit: Limit('Screen deadline', 200),
        ),
      ),
    ],
  ),
  takeaway:
      'Do the slow work before anyone is waiting. When they arrive, do only the small part that depends on right now.',
  limit:
      'A brand new viewer has no 200 yet, and a film added today is in nobody\'s. Both need a second source when the screen is built.',
  alternative:
      'If scoring the whole catalogue fitted inside the deadline, doing it on each visit would be simpler and never out of date.',
  why: [
    Explanation(
      'Why keep 200 films, not just 20?',
      'The spare films leave room to work. Watched ones can be dropped and the order can change with the last film seen, and there are still plenty to show.',
    ),
    Explanation(
      'Must the same model pick the 200?',
      'No. Often a cheaper method finds a few hundred likely films and the careful model puts them in order. These steps are usually called candidate generation and scoring.',
    ),
    Explanation(
      'What does the night job cost?',
      'It works for every viewer, including those who never open the app that day, and it has to store 200 films for each of them.',
    ),
    Explanation(
      'Do large services really work this way?',
      'Netflix wrote in 2013 about mixing work done ahead of time with lighter work during the request, and keeping a ready-made result to fall back on.',
    ),
  ],
  twist: Scene(
    id: 'film-scorer-slows-down',
    story:
        'Friday night. The service that re-scores films is overloaded and some calls take 2 seconds. Home screens hang.',
    facts: [
      'The screen must still appear within 200 ms.',
      'Last night\'s 200 films, in order, can be read in 10 ms.',
      'Removing watched films does not need the scoring service.',
    ],
    question: 'What should the app do when scoring is slow?',
    choices: [
      Choice(
        'wait-for-scorer',
        'Wait for the scores, so the order is always the freshest.',
        verdict: Verdict.breaks,
        result: 'Some screens take 2 seconds.',
        because:
            'A better order is worth nothing to a viewer who has already closed the app.',
      ),
      Choice(
        'retry-scorer',
        'Give up after 100 ms and ask twice more.',
        verdict: Verdict.breaks,
        result: 'The overloaded service gets even more calls.',
        because:
            'Each retry adds work to a service that is already behind. Three waits of 100 ms also miss the deadline.',
      ),
      Choice(
        'popular-fallback',
        'After 100 ms, show the week\'s hits, minus films already seen.',
        verdict: Verdict.costs,
        result: 'On time, but the picks are not personal.',
        because:
            'It meets the deadline while the viewer\'s own list sits ready and unused.',
      ),
      Choice(
        'saved-order-fallback',
        'After 100 ms, show last night\'s list without watched films.',
        verdict: Verdict.fits,
        result: 'Every screen appears on time.',
        because:
            'Quick calls still give a fresh order. Slow ones fall back to a list that is still personal and only a day old.',
        picture: Messages(
          'A slow scoring call',
          actors: ['Viewer', 'App', 'Scorer', 'Lists'],
          signals: [
            Signal(0, 1, 'Open'),
            Signal(1, 3, 'Saved 200?'),
            Signal(3, 1, 'Here they are'),
            Signal(1, 2, 'Score these'),
            Signal.note(1, '100 ms, no answer', tone: Tone.bad),
            Signal(1, 0, 'Last night\'s order', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'lunch-places-closed',
      story:
          'A food app ranks restaurants by each person\'s taste. It saves their top 20 from the whole city every night. At lunch, people see places that are closed or across town.',
      facts: [
        'The city has 8,000 restaurants, and scoring one takes 1 ms.',
        'About 150 are open and close enough at any moment.',
        'The list must show within 500 ms. Tastes change slowly.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'save-200-citywide',
          'Save 200 per person overnight, then remove closed and distant ones.',
          verdict: Verdict.breaks,
          result: 'Only about 4 places are left.',
          because:
              'Just 150 in 8,000 pass the filter. Of 200 saved from the whole city, that leaves about 4 on average.',
        ),
        Choice(
          'score-whole-city',
          'Score all 8,000 restaurants when the app is opened.',
          verdict: Verdict.breaks,
          result: 'The list takes 8 seconds.',
          because: '8,000 scores at 1 ms each is far past 500 ms.',
        ),
        Choice(
          'filter-then-score',
          'On opening, find open places nearby, then score only those.',
          verdict: Verdict.fits,
          result: 'A full list of open places, in time.',
          because:
              'Time and place are only known now, so they narrow the field first. 150 scores take 150 ms, using tastes worked out overnight.',
        ),
      ],
    ),
    Scene(
      id: 'lists-nobody-sees',
      story:
          'A second-hand shop app ranks items for each member. A job builds every member\'s list each night. The computing bill is large, and most lists are never seen.',
      facts: [
        'Of 50 million members, 500,000 open the app on a given day.',
        'Ranking one member\'s list takes 40 ms.',
        'The screen may take 300 ms. Items often sell within hours.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'rank-every-week',
          'Run the job for everyone once a week instead.',
          verdict: Verdict.breaks,
          result: 'Lists fill up with sold items.',
          because:
              'Items go within hours, so much of a week-old list is already gone.',
        ),
        Choice(
          'one-list-for-all',
          'Show every member the same newest items.',
          verdict: Verdict.costs,
          result: 'Cheap and fresh, but not personal.',
          because:
              'It drops personal picks to save money, although ranking one list fits easily in the screen\'s time.',
        ),
        Choice(
          'rank-on-open',
          'Rank a member\'s list only when they open the app.',
          verdict: Verdict.fits,
          result: 'Fresher lists for far less computing.',
          because:
              'Only the 1 member in 100 who turns up costs anything. 40 ms fits well inside 300, and sold items can be left out.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Netflix TechBlog: architectures for personalization',
      'https://netflixtechblog.com/system-architectures-for-personalization-and-recommendation-e081aa94b5d8',
    ),
    Source(
      'Google for Developers: recommendation system stages',
      'https://developers.google.com/machine-learning/recommendation/overview/types',
    ),
  ],
);
