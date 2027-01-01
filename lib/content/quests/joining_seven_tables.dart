import '../concepts/architecture.dart';
import '../concepts/databases.dart';
import '../picture.dart';
import '../quest.dart';

const joiningSevenTables = Quest(
  title: 'Berlin takes three seconds',
  domain: Domain.data,
  level: 2,
  concept: denormalization,
  related: [compositeIndex, acidTransactions, changeDataCapture],
  scene: Scene(
    id: 'joining-seven-tables',
    story:
        'A storage company lists free units in your city, cheapest first, 20 at a time. The query joins seven tables. In the town of Goslar the list opens at once. In Berlin it takes three seconds.',
    facts: [
      'A unit\'s price is worked out from three tables: size, building and offer. Every join has an index.',
      'Berlin has 40,000 free units. Goslar has 30.',
      'The list opens 50,000 times a day. Prices change about once a month.',
      'The price on the list must be the price in the contract.',
    ],
    question: 'What makes the Berlin list quick?',
    choices: [
      Choice(
        'index-every-table',
        'Add an index on every column the query filters on, such as city.',
        verdict: Verdict.breaks,
        result: 'Berlin still takes seconds.',
        because:
            'An index covers one table, and this price exists only after three are joined. All 40,000 prices are still worked out and sorted to show 20.',
      ),
      Choice(
        'price-on-the-unit',
        'Store city and final price on each unit, and change them with the originals.',
        verdict: Verdict.fits,
        result: '20 units read, already in order.',
        because:
            'City, price and whether a unit is free now sit in one row, so one index can keep the free Berlin units sorted by price. A new offer must update its units in the same transaction.',
        picture: Bars(
          'Units read to show 20 in Berlin',
          unit: 'units',
          bars: [
            Bar.amount('Join, work out, sort', 40000, tone: Tone.bad),
            Bar.amount('Price stored on the unit', 20, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'refresh-each-night',
        'Store city and final price on each unit, and refresh them every night.',
        verdict: Verdict.breaks,
        result: 'The list says €79. The contract says €89.',
        because:
            'The list is quick, but the stored price knows nothing of a change until midnight.',
        onlyIf: 'a price changes during the day',
        picture: Holders('At noon, after a price change at nine', [
          Holder('Offer table', ['Unit 12 costs €89']),
          Holder('Unit 12', [
            'Price €79',
            'Refreshed at midnight',
          ], tone: Tone.bad),
        ]),
      ),
      Choice(
        'one-minute-list',
        'Keep each city\'s finished list in memory for a minute.',
        verdict: Verdict.breaks,
        result: 'A new price is missing for up to a minute.',
        because:
            'Most visits are instant. But the list can show an old price or a unit that was rented seconds ago, and once a minute someone in Berlin still waits three seconds.',
        onlyIf: 'a price changes within that minute',
      ),
    ],
  ),
  takeaway:
      'When a value is read far more often than it changes, store it where it is read, and update every copy.',
  limit:
      'The copies are only as right as the code that updates them. A script that changes an offer and nothing else leaves thousands of units with the old price.',
  alternative:
      'If the list may be a few minutes old, a materialized view does the copying for you. It is a saved query result that you tell the database to refresh.',
  why: [
    Explanation(
      'Why is Goslar quick with the same query?',
      'The database works out the price of every free unit before it can say which 20 are cheapest. That is 30 prices in Goslar and 40,000 in Berlin, for the same 20 lines.',
    ),
    Explanation(
      'Are seven joins too many?',
      'No. For one unit, seven joins are a handful of index lookups. The trouble is doing them for 40,000 units and then throwing away all but 20.',
    ),
    Explanation(
      'What does a price change cost now?',
      'A new offer used to change one row. Now it can change thousands of units in the same transaction. Once a month, that is fine. MongoDB\'s guide makes the same trade: extra work for rare updates costs less than a join on every read.',
    ),
  ],
  twist: Scene(
    id: 'three-programs-change-offers',
    story:
        'Six weeks later, 212 Berlin units are listed at €79 and charged at €89. The website updates the stored prices. The phone desk\'s tool and an old import script change offers too, without touching the units.',
    facts: [
      'All three write to the same database.',
      'Nobody has the source code of the import script.',
      'Each wrong price costs the company the difference.',
    ],
    question: 'How do you keep the stored prices right?',
    choices: [
      Choice(
        'one-offer-service',
        'Build one service for changing offers, and have every program call it.',
        verdict: Verdict.breaks,
        result: 'The script still writes to the offer table.',
        because:
            'The phone desk\'s tool can be changed. The script cannot be taught to call anything, and its next import leaves units behind again.',
      ),
      Choice(
        'database-updates-units',
        'Have the database update the units whenever a size, building or offer changes.',
        verdict: Verdict.fits,
        result: 'All three programs leave the prices right.',
        because:
            'This is a trigger. It runs in the same transaction as the change, so the script needs no new code. Some bulk loads skip triggers, so test one import first.',
        picture: Messages(
          'The import script changes an offer',
          actors: ['Script', 'Offers', 'Units'],
          signals: [
            Signal(0, 1, 'Berlin offer is now €89'),
            Signal(1, 2, 'Trigger sets €89', tone: Tone.good),
            Signal.note(1, 'Both saved together', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'follow-the-log',
        'Follow the database\'s change log, and update the units a moment later.',
        verdict: Verdict.costs,
        result: 'Right a moment later, with one more program to run.',
        because:
            'It catches every writer. A contract signed in that moment still has the wrong price. And if the program stops on a Friday, prices stay wrong all weekend.',
      ),
      Choice(
        'compare-each-night',
        'Compare stored prices with the offers each night, and fix the wrong ones.',
        verdict: Verdict.breaks,
        result: 'All day, units are listed at one price, charged another.',
        onlyIf: 'an offer changes during the day',
        because:
            'The check repairs the prices at night, after the contracts are signed. As a second check behind another fix, it is worth having.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'metal-value-on-each-load',
      story:
          'A recycling plant shows what each load of metal in its yard is worth. A developer stored that value on every load. Now lorries wait at the scales, because saving a weight takes ten seconds.',
      facts: [
        'The yard holds 20,000 loads of 40 kinds of metal.',
        'All metal prices change every five seconds.',
        'Managers open the list about 30 times a day.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'index-on-metal',
          'Add an index on metal, so each price change finds its loads faster.',
          verdict: Verdict.breaks,
          result: 'Lorries still wait.',
          because:
              'Finding the loads was the small part. Every five seconds, 20,000 rows are still written, 4,000 a second.',
        ),
        Choice(
          'values-each-minute',
          'Update the stored values once a minute instead of every five seconds.',
          verdict: Verdict.costs,
          result: 'A twelfth of the writes. Values a minute old.',
          because:
              'Lorries wait less. But the plant still rewrites 20,000 rows 1,440 times a day for a list that is opened 30 times.',
        ),
        Choice(
          'multiply-on-opening',
          'Remove the stored value. Multiply weight by price when the list opens.',
          verdict: Verdict.fits,
          result: 'No more rewriting. The list is always current.',
          because:
              'Matching 20,000 loads with 40 prices is a small job, and it now happens 30 times a day.',
        ),
        Choice(
          'faster-disks',
          'Move the database to disks that can take 4,000 writes a second.',
          verdict: Verdict.costs,
          result: 'The scales recover. The database costs more every month.',
          because:
              'You pay for 4,000 writes a second so that a list can skip one small join 30 times a day.',
        ),
      ],
    ),
    Scene(
      id: 'blood-stock-screen',
      story:
          'A national blood bank\'s screen shows how many bags of each blood group are in its fridges. It adds up every bag that ever came in or went out, 12 million entries, and takes eight seconds.',
      facts: [
        'Hospitals order from this number. A wrong one sends a van for nothing.',
        'About 50 times a day, staff correct or delete an entry, sometimes from last week.',
        'The screen refreshes every ten seconds in 40 rooms.',
      ],
      question: 'How do you make the number quick to show?',
      choices: [
        Choice(
          'count-new-entries',
          'Store a count for each group, and update it as bags come in or go out.',
          verdict: Verdict.breaks,
          result: 'The count is wrong after the first correction.',
          because:
              'A corrected entry changes how many bags there are, and no new entry is added. The stored count misses about 50 of these a day.',
        ),
        Choice(
          'midnight-count',
          'Store a count at midnight, and add only today\'s entries to it.',
          verdict: Verdict.breaks,
          result: 'Wrong until midnight.',
          because:
              'Today\'s entries are few, so the sum is quick. But the midnight count still holds the old version of the corrected entry.',
          onlyIf: 'someone corrects an entry from an earlier day',
        ),
        Choice(
          'count-every-change',
          'Store a count for each group, and update it with every change to the entries.',
          verdict: Verdict.fits,
          result: 'Eight numbers to read, and they are exact.',
          because:
              'Each change to an entry and its count is saved in one transaction. The screen reads one row for each of the eight blood groups.',
        ),
        Choice(
          'screen-every-minute',
          'Let the screen do the full sum once a minute for all rooms.',
          verdict: Verdict.breaks,
          result: 'A van goes out for a bag already gone.',
          onlyIf: 'the last bag of a group leaves just after the sum',
          because:
              'One sum now serves 40 rooms. But the number on the screen can be a minute old, and hospitals order from it.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'MongoDB: handle duplicate data',
      'https://www.mongodb.com/docs/manual/data-modeling/handle-duplicate-data/',
    ),
    Source(
      'PostgreSQL: how triggers behave',
      'https://www.postgresql.org/docs/current/trigger-definition.html',
    ),
    Source(
      'PostgreSQL: materialized views',
      'https://www.postgresql.org/docs/current/rules-materializedviews.html',
    ),
  ],
);
