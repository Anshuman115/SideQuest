import '../concepts/data_handling.dart';
import '../concepts/databases.dart';
import '../picture.dart';
import '../quest.dart';

const searchThatReadsEveryPage = Quest(
  title: 'Every page that says scurvy',
  domain: Domain.data,
  level: 2,
  concept: invertedIndex,
  related: [databaseIndexing, prefixSearch],
  scene: Scene(
    id: 'search-that-reads-every-page',
    story:
        'An expedition archive put 2 million typed diary pages online. A historian searches for "scurvy". The answer is right, 312 pages, but it takes 50 seconds. The next word takes 50 seconds too.',
    facts: [
      'People search for any word, wherever it stands on a page.',
      'Most searches are for a word nobody has tried before.',
      'An answer should take about a second.',
      'The site runs on one small server today.',
    ],
    question: 'How do you speed up the search?',
    choices: [
      Choice(
        'sorted-page-text',
        'Add an ordinary sorted index on the page text.',
        verdict: Verdict.breaks,
        result: 'Still 50 seconds.',
        because:
            'It sorts pages by how they begin. That finds pages starting with "scurvy". The word in line nine of a page could be anywhere in that order.',
        picture: Holders('Pages sorted by their first words', [
          Holder('Page 90,551', ['14 March. Two men have scurvy']),
          Holder('Page 1,204', ['Blizzard. The cook has scurvy']),
          Holder('Page 88', ['We ate seal. No more scurvy']),
          Holder('Search', ['"scurvy" starts none of them'], tone: Tone.bad),
        ]),
      ),
      Choice(
        'word-lists',
        'For every word, keep a list of the pages that contain it.',
        verdict: Verdict.fits,
        result: 'One list opened, 312 page numbers read.',
        because:
            'The 2 million pages were read once, when the lists were made. A new page adds its number to the lists of its own words.',
        picture: Holders('What the search opens', [
          Holder('scurvy', ['88, 1,204, 90,551 and 309 more'], tone: Tone.good),
          Holder('sea', ['Not opened']),
          Holder('seal', ['Not opened']),
        ]),
      ),
      Choice(
        'fifty-machines',
        'Spread the pages over 50 machines, and search all of them at once.',
        verdict: Verdict.costs,
        result: 'About one second, on 50 machines.',
        because:
            'Each machine reads its 40,000 pages. The site pays for 50 machines instead of one, and needs 100 when the archive doubles.',
      ),
      Choice(
        'save-answers',
        'Save the answer to each search for the next person.',
        verdict: Verdict.breaks,
        result: 'Most people still wait 50 seconds.',
        because:
            'A saved answer helps only when a word comes back, and most words here are new.',
      ),
    ],
  ),
  takeaway:
      'To find words inside long text, turn it around: for each word, keep the list of places that contain it.',
  limit:
      'It matches words as they were filed. In PostgreSQL\'s word lists, the typo "scurvey" finds nothing, however many pages say scurvy.',
  alternative:
      'For a few thousand short notes, reading them all takes less than a second and leaves nothing to keep up to date.',
  why: [
    Explanation(
      'What about a search for two words?',
      'Open both lists and keep the pages that appear in both. If "scurvy" has 312 pages and "sledge" has 40,000, you check 312 numbers against the longer list.',
    ),
    Explanation(
      'Do I need a separate search server?',
      'Not for this. PostgreSQL builds these lists itself, in an index type called GIN. A search engine on its own server gives you more control over ranking and typos. It also gives you a second copy of the pages to keep in step.',
    ),
    Explanation(
      'What does it cost?',
      'Disk space for the lists, and slower saving. A diary page with 300 different words goes into 300 lists. If someone corrects the page, its lists have to be updated again.',
    ),
  ],
  twist: Scene(
    id: 'sledges-and-captain-banks',
    story:
        'The lists are fast. But a search for "sledge" misses pages that say "sledges" or "sledging". And one historian wants Captain Banks, without every page that mentions a river bank.',
    facts: ['Historians look up names every day, and ordinary words too.'],
    question: 'What should a word on a page be filed under?',
    choices: [
      Choice(
        'root-only',
        'Under its root, so sledges and sledging both go to sledge.',
        verdict: Verdict.breaks,
        result: 'Sledges are found. Captain Banks is lost.',
        because:
            'The same rule cuts "Banks" to "bank". His pages sit in one list with every river bank, and nothing on the list tells them apart.',
      ),
      Choice(
        'exact-only',
        'Under the word as typed, and let people list every form they want.',
        verdict: Verdict.costs,
        result: 'Both work, for people who list every form.',
        because:
            'The historian types "sledge or sledges or sledging or sledged". Someone who forgets one form is never told what was missed.',
      ),
      Choice(
        'both-forms',
        'Under its root, and again as typed, capitals kept. Quotation marks pick that one.',
        verdict: Verdict.fits,
        result: 'sledge finds every form. "Banks" skips river banks.',
        because:
            'The second list keeps the capital, so river banks stay off it. A sentence that starts with "Banks" still slips in. You pay with a larger index, because most words are filed twice.',
        picture: Holders('Two sets of lists for the same pages', [
          Holder('Root: sledge', [
            'sledge, sledges, sledging',
          ], tone: Tone.good),
          Holder('Root: bank', ['River banks and the captain']),
          Holder('As typed: Banks', ['The captain'], tone: Tone.good),
        ]),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'worn-crane-part-number',
      story:
          'A crane hire firm looks up spare parts by the number stamped on them. Plates are worn. A mechanic can often read only "7QK4" from the middle of LTM7QK4410. The search takes 20 seconds.',
      facts: [
        'The catalogue has 90 million part numbers, each one unbroken word.',
        'Either end of a number can be worn, and often both are.',
        'Some parts arrive loose, and nobody knows which crane they came from.',
      ],
      question: 'What should the search use to find the part?',
      choices: [
        Choice(
          'whole-number-lists',
          'A list for each word, giving the parts that carry it.',
          verdict: Verdict.breaks,
          result: '"7QK4" finds nothing.',
          because:
              'LTM7QK4410 is one word, so it was filed whole. "7QK4" was never filed at all.',
        ),
        Choice(
          'three-letter-pieces',
          'A list for each run of three characters, giving the parts with it.',
          verdict: Verdict.fits,
          result: 'Two lists lead to the part.',
          because:
              '"7QK4" holds the runs 7QK and QK4. Parts on both lists are checked against the full number. PostgreSQL has this as pg_trgm.',
        ),
        Choice(
          'forwards-and-backwards',
          'Two sorted indexes, one of the numbers and one of them reversed.',
          verdict: Verdict.breaks,
          result: 'It needs one readable end.',
          because:
              'The first finds numbers by how they start, the second by how they finish. "7QK4" is neither.',
        ),
        Choice(
          'crane-model-first',
          'The parts of one crane model, chosen by the mechanic first.',
          verdict: Verdict.costs,
          result: 'Fast for parts still on a crane.',
          because:
              'Reading through the parts of one model is quick. For a loose part, the mechanic has to try one model after another.',
        ),
      ],
    ),
    Scene(
      id: 'saffron-and-lentils',
      story:
          'A cookbook publisher\'s site lets readers tick ingredients and see every recipe that uses all of them. Ticking saffron and lentils takes six seconds. Each recipe stores its ingredients as one line of text.',
      facts: [
        'There are 600,000 recipes and 5,000 ingredients.',
        'Readers tick two, three or more.',
        'Editors change recipes all day.',
      ],
      question: 'How should ingredients be stored for this?',
      choices: [
        Choice(
          'row-per-ingredient',
          'One row for each ingredient of each recipe, indexed by ingredient.',
          verdict: Verdict.fits,
          result: 'It reads the saffron and lentil rows only.',
          because:
              'Each ingredient now leads to its recipes. The database keeps the recipes found under both, and a third tick is one more list.',
        ),
        Choice(
          'answer-per-pair',
          'A saved list of recipes for each pair of ingredients.',
          verdict: Verdict.breaks,
          result: 'Two ticks are fast. Three have no list.',
          because:
              '5,000 ingredients already make about 12.5 million pairs. Lists for every three would run to billions.',
          onlyIf: 'a reader ticks a third ingredient',
        ),
        Choice(
          'sort-ingredient-line',
          'The same line of text, with a sorted index on it.',
          verdict: Verdict.breaks,
          result: 'Still six seconds.',
          because:
              'Lines are sorted by their first ingredient. Saffron in fourth place could be anywhere.',
        ),
        Choice(
          'recipes-in-memory',
          'All recipes in each web server\'s memory, checked one by one.',
          verdict: Verdict.costs,
          result: 'Fast, with a copy to refresh all day.',
          because:
              '600,000 short lists are quick to check in memory. But every edit has to reach every server, or readers get different answers.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL: index types for text search',
      'https://www.postgresql.org/docs/current/textsearch-indexes.html',
    ),
    Source(
      'PostgreSQL: pg_trgm',
      'https://www.postgresql.org/docs/current/pgtrgm.html',
    ),
  ],
);
