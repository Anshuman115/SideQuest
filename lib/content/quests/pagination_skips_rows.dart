import '../concepts/databases.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['App', 'Server'];

const paginationSkipsRows = Quest(
  title: 'The bicycle you saw twice',
  domain: Domain.data,
  level: 1,
  concept: cursorPagination,
  related: [databaseIndexing],
  scene: Scene(
    id: 'pagination-skips-rows',
    story:
        'A second-hand market app lists the newest items first, 20 at a time. Scrolling down, people see some bicycles twice, and never see others at all.',
    facts: [
      'For page two, the app asks to skip 20 items and send the next 20.',
      'New items are posted every few seconds.',
      'Sold items leave the list at once.',
      'People only scroll down. There are no page numbers.',
    ],
    question: 'How should the app ask for the next page?',
    choices: [
      Choice(
        'hide-repeats',
        'Keep skipping, and have the app hide items it has already shown.',
        verdict: Verdict.breaks,
        result: 'No repeats, but some items are still missed.',
        because:
            'When an item on page one sells, everything below moves up. The first item of page two slides onto page one, and the app never asks for it.',
        onlyIf: 'something already shown sells while the person scrolls',
        picture: Messages(
          'If one item on page one sells',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Skip 0, send 20'),
            Signal(1, 0, 'Items 1 to 20'),
            Signal.note(1, 'Item 5 sells'),
            Signal(0, 1, 'Skip 20, send 20'),
            Signal(1, 0, 'Items 22 to 41'),
            Signal.note(0, 'Item 21 never appears', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'after-last-seen',
        'Ask for the 20 items posted before the last one on screen.',
        verdict: Verdict.fits,
        result: 'Page two starts where page one ended.',
        because:
            'The request names a point in the list, not a count. New posts and sales above that point cannot move it.',
        picture: Messages(
          'New posts arrive, and the point stays',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Send the newest 20'),
            Signal(1, 0, 'Items 1 to 20'),
            Signal.note(1, '3 new items, item 5 sells'),
            Signal(0, 1, 'Send 20 older than item 20'),
            Signal(1, 0, 'Items 21 to 40', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'bigger-pages',
        'Keep skipping, but send 100 items in each page.',
        verdict: Verdict.breaks,
        result: 'Fewer page edges, the same fault at each one.',
        because:
            'Item 101 moves exactly like item 21 did. People who scroll past 100 still see repeats and miss items.',
        onlyIf: 'items are posted or sold while the person scrolls',
      ),
      Choice(
        'freeze-list',
        'Save each visitor\'s whole list when they start, and page through that.',
        verdict: Verdict.costs,
        result: 'Clean pages, from an old list.',
        because:
            'Nothing shifts, but you store a list for every visitor, and sold bicycles stay on it. People tap items that are already gone.',
      ),
    ],
  ),
  takeaway:
      'Ask for what comes after the last item you saw, not for a number of items to skip.',
  limit:
      'You cannot jump straight to page seven. If the sort order can change, such as by edited price, items can still cross the mark.',
  alternative:
      'For a list that rarely changes, where people want page numbers, skipping a count is simple and good enough.',
  why: [
    Explanation(
      'Why does skipping go wrong?',
      'Skip 20 means skip whatever is first right now. Three new posts push three items you have seen down past position 20. A sale above pulls an unseen one up.',
    ),
    Explanation(
      'What if the last item on screen sells?',
      'It still works. The app remembers that item\'s posting time and ID, not its place, and asks for items older than those values.',
    ),
    Explanation(
      'Why send the ID as well as the time?',
      'Two items can be posted at the same moment. With time alone, one of them can be left out. The ID settles which comes first.',
    ),
    Explanation(
      'Is this also faster?',
      'Deep down the list, yes. With an index on time and ID the database jumps to the mark. A skip has to work through every row it skips.',
    ),
  ],
  twist: Scene(
    id: 'same-price-cursor',
    story:
        'Shoppers can now sort by price, cheapest first. Page one shows 20 phone cases at ₹199. Ten more at ₹199 should come next.',
    facts: [
      '30 items cost exactly ₹199, the lowest price.',
      'Every item has its own ID.',
    ],
    question: 'What should the app send to get page two?',
    choices: [
      Choice(
        'price-above',
        'The last price shown, asking for items that cost more.',
        verdict: Verdict.breaks,
        result: 'Ten phone cases are never shown.',
        because:
            'They cost ₹199, which is not more than ₹199. Page two starts at the next price.',
      ),
      Choice(
        'price-or-above',
        'The last price shown, asking for items that cost that or more.',
        verdict: Verdict.breaks,
        result: 'Page two repeats phone cases from page one.',
        because:
            'All 30 match again, and only 10 are new, so page two has to repeat some. If ties always come out in the same order, it is page one again.',
      ),
      Choice(
        'price-and-id',
        'The last price and item ID, sorting by price and then ID.',
        verdict: Verdict.fits,
        result: 'The other ten appear next.',
        because:
            'Price plus ID puts every item in one fixed order. "After ₹199, ID 812" points at exactly one place.',
        picture: Holders('The cheapest items, in one fixed order', [
          Holder('Page one', ['20 cases at ₹199', 'Last one: ID 812']),
          Holder('Page two', [
            '10 cases at ₹199, IDs above 812',
            'Then dearer items',
          ], tone: Tone.good),
        ]),
      ),
      Choice(
        'skip-for-price',
        'Go back to skipping 20 when sorting by price.',
        verdict: Verdict.breaks,
        result: 'Repeats and gaps return.',
        because:
            'A new cheap item or a sale still shifts every position below it.',
        onlyIf: 'cheap items are posted or sold while the person scrolls',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'reminders-half-missed',
      story:
          'A clinic\'s night job texts every patient with an unpaid bill, 500 at a time. About half of them never get a text.',
      facts: [
        'Each batch asks for patients not yet texted, skipping 500 more than last time.',
        'A patient is marked as texted before the next batch.',
        'Some numbers are wrong, so those patients stay unmarked.',
        'The job stops when a batch comes back empty.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'always-first-batch',
          'Stop skipping, and always take the first 500 not yet texted.',
          verdict: Verdict.breaks,
          result: 'The job never finishes.',
          because:
              'Patients with wrong numbers stay unmarked, so they come back in every batch. The batch is never empty.',
        ),
        Choice(
          'after-last-patient',
          'Take the next 500 unmarked patients with IDs above the last one tried.',
          verdict: Verdict.fits,
          result: 'Everyone is tried once, and the job ends.',
          because:
              'Marking a patient changes nobody\'s ID, so nobody slips past the place where you stopped. Wrong numbers stay unmarked for staff to fix.',
        ),
        Choice(
          'batches-of-5000',
          'Keep skipping, but take 5,000 patients in each batch.',
          verdict: Verdict.breaks,
          result: 'Patients are still missed.',
          because:
              'The first batch is marked and leaves the list, then the job skips 5,000 of the people who moved up.',
          onlyIf: 'more than 5,000 patients owe money',
        ),
      ],
    ),
    Scene(
      id: 'milk-export-slows-down',
      story:
          'A dairy co-op exports 3 million milk records, 1,000 at a time. The first pages take 20 ms. The last ones take 4 seconds each.',
      facts: [
        'Each page asks to skip everything already sent.',
        'Records are never changed or removed.',
        'Record IDs only go up, and are already indexed.',
      ],
      question: 'How do you speed up the export?',
      choices: [
        Choice(
          'add-second-index',
          'Add another index on the record ID.',
          verdict: Verdict.breaks,
          result: 'The last pages still take 4 seconds.',
          because:
              'The ID is already indexed. The time goes on working through millions of skipped rows.',
        ),
        Choice(
          'after-last-record',
          'Ask for the next 1,000 after the last ID received.',
          verdict: Verdict.fits,
          result: 'Every page is as fast as the first.',
          because:
              'The index takes the database straight to that ID. It reads 1,000 rows, however far into the export it is.',
        ),
        Choice(
          'pages-of-100000',
          'Ask for 100,000 records in each page.',
          verdict: Verdict.costs,
          result: '30 heavy pages instead of 3,000.',
          because:
              'Much less skipping in total, but each reply is a hundred times bigger and the last one still walks past 2.9 million rows.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Slack: evolving API pagination',
      'https://slack.engineering/evolving-api-pagination-at-slack/',
    ),
    Source(
      'PostgreSQL: LIMIT and OFFSET',
      'https://www.postgresql.org/docs/current/queries-limit.html',
    ),
  ],
);
