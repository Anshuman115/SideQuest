import '../concepts/databases.dart';
import '../concepts/scalability.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Server A', 'Stock', 'Server B'];

const flashSaleInventoryOversell = Quest(
  title: '100 pairs, 137 orders',
  domain: Domain.payments,
  level: 1,
  concept: optimisticConcurrencyControl,
  related: [acidTransactions, hotPartition],
  scene: Scene(
    id: 'flash-sale-inventory-oversell',
    story:
        'A shoe shop puts 100 pairs on sale at noon. By 12:01 it has taken 137 paid orders. The stock page still says 6 pairs are left.',
    facts: [
      'Twenty servers share one database, which keeps the stock count.',
      'Thousands of people press Buy within the same few seconds.',
      'Every pair sold must be one the shop really has.',
    ],
    question: 'How do you stop the 101st sale?',
    choices: [
      Choice(
        'read-then-write',
        'Read the count. If it is above zero, save the count minus one.',
        verdict: Verdict.breaks,
        result: 'Two buyers get the same pair.',
        because:
            'Each thinks a pair is free, and the second save overwrites the first.',
        onlyIf: 'two servers read before either one saves',
        picture: Messages(
          'Two buyers, one pair left',
          actors: _actors,
          signals: [
            Signal(0, 1, 'How many?'),
            Signal(1, 0, '1'),
            Signal(2, 1, 'How many?'),
            Signal(1, 2, '1'),
            Signal(0, 1, 'Save 0'),
            Signal(2, 1, 'Save 0'),
            Signal.note(0, 'Sells a pair'),
            Signal.note(2, 'Sells it again', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'lock-in-server',
        'Let each server handle one purchase at a time.',
        verdict: Verdict.breaks,
        result: 'Still more than 100 orders.',
        because: 'Each server now waits for itself, not for the other 19.',
        onlyIf: 'two servers read the count at the same moment',
      ),
      Choice(
        'save-if-unchanged',
        'Save the new count only if it has not changed since you read it, else retry.',
        verdict: Verdict.costs,
        result: 'No oversell, but a storm of retries.',
        because:
            'Of all the buyers who read a count of 100, only one save works. The rest read and try again, and most fail again. People wait while pairs sit unsold.',
      ),
      Choice(
        'subtract-if-above-zero',
        'Tell the database to subtract one only if the count is above zero.',
        verdict: Verdict.fits,
        result: '100 orders, then "sold out".',
        because:
            'Checking and taking are one write, and writes to one row take turns. Buyer 101 changes nothing, and the server creates an order only when a row changed.',
        picture: Messages(
          'Two buyers, one pair left',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Take 1 if above 0'),
            Signal(2, 1, 'Take 1 if above 0'),
            Signal(1, 0, 'Done, 0 left', tone: Tone.good),
            Signal(1, 2, 'Nothing changed'),
            Signal.note(0, 'Creates the order', tone: Tone.good),
            Signal.note(2, 'Says sold out'),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Check and take in one write, and sell only if that write changed something.',
  limit:
      'Every buyer writes the same row, so sales happen one after another. With enough buyers, that one row decides how fast you can sell.',
  alternative:
      'Saving only if unchanged wins when your code builds the new value from what it read, such as an edited description, and clashes are rare.',
  why: [
    Explanation(
      'Why did the page still say 6 pairs?',
      'Two servers read 40 and both save 39. Two pairs are sold, but the count drops by one. Every clash like that leaves the count too high.',
    ),
    Explanation(
      'Does a transaction fix the first approach?',
      'Not by itself. At PostgreSQL\'s default setting, two transactions can both read 1 before either saves. A transaction makes your changes land together. It does not stop others reading in between.',
    ),
    Explanation(
      'Why does this work across 20 servers?',
      'The database is the one place all of them share. A second write to the row waits for the first to finish, then checks "above zero" again against the new count.',
    ),
    Explanation(
      'What if the buyer\'s payment then fails?',
      'Add the pair back in the same transaction that marks the order cancelled, and only if it was not cancelled already. A repeated failure notice then cannot add it twice.',
    ),
  ],
  twist: Scene(
    id: 'one-stock-row-too-busy',
    story:
        'The next drop has 10,000 pairs and 200,000 buyers. The count is never wrong, but sales crawl, and buyers see timeouts.',
    facts: [
      'Each sale holds the row for 5 ms.',
      'The database could run 4,000 sales a second on different rows.',
      'Selling a pair you do not have is still not allowed.',
      'Under this load, servers sometimes crash.',
    ],
    question: 'How do you sell more pairs each second?',
    choices: [
      Choice(
        'count-in-server-memory',
        'Give each of the 20 servers 500 pairs, counted in memory and saved every minute.',
        verdict: Verdict.breaks,
        result: 'A restarted server sells some pairs twice.',
        because:
            'Its saved count misses the sales since the last save, so it offers those pairs again.',
        onlyIf: 'a server crashes during the sale',
      ),
      Choice(
        'sell-then-cancel',
        'Stop counting during the sale, and cancel extra orders afterwards.',
        verdict: Verdict.breaks,
        result: 'Buyers pay for pairs that do not exist.',
        because:
            'With 200,000 buyers, the orders run far past 10,000. Each extra buyer needs a refund and an apology.',
      ),
      Choice(
        'split-stock-rows',
        'Split the stock over 20 rows, and take from one with pairs left.',
        verdict: Verdict.fits,
        result: 'Twenty sales can happen side by side.',
        because:
            'One row allows 200 sales a second. Twenty rows reach the 4,000 the database can run, with the same "only if above zero" rule on each.',
        picture: Bars(
          'Time to sell 10,000 pairs at full speed',
          unit: 'seconds',
          bars: [
            Bar.amount('One row', 50, tone: Tone.bad),
            Bar.amount('Twenty rows', 2.5, tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'coupon-used-611-times',
      story:
          'A food app gives ₹200 off to the first 500 orders that use a code. By evening 611 orders have the discount.',
      facts: [
        'Each order counts the earlier uses, then saves itself.',
        'Orders arrive on many servers, hundreds at once after the advert.',
      ],
      question: 'What keeps it at 500?',
      choices: [
        Choice(
          'count-twice',
          'Count the uses again just before saving the order.',
          verdict: Verdict.breaks,
          result: 'Still over 500.',
          because:
              'The gap is shorter but still there, and hundreds of orders arrive at once.',
          onlyIf: 'two orders fall into the same gap',
        ),
        Choice(
          'used-counter-below-500',
          'Add one to a "used" number only while it is below 500.',
          verdict: Verdict.fits,
          result: '500 discounts, then none.',
          because:
              'The check and the count are one write on one row. An order gets the discount only if that write changed the number.',
        ),
        Choice(
          'trim-each-night',
          'Each night, remove the discount from orders after the 500th.',
          verdict: Verdict.costs,
          result: 'Customers are charged ₹200 they did not expect.',
          because:
              'The limit holds by morning, after people were already shown the lower price.',
        ),
      ],
    ),
    Scene(
      id: 'clinic-note-overwritten',
      story:
          'At a clinic, two receptionists open the same booking. One adds "allergic to latex". The other changes the phone number and saves second. The allergy note is gone.',
      facts: [
        'Two people editing one booking happens about once a week.',
        'Staff often leave a booking open over lunch.',
      ],
      question: 'How do you stop edits vanishing?',
      choices: [
        Choice(
          'lock-while-open',
          'Lock a booking while anyone has it open.',
          verdict: Verdict.costs,
          result: 'Staff wait for a colleague at lunch.',
          because:
              'Nothing is lost, but a form left open blocks everyone else, to prevent something that happens once a week.',
          onlyIf: 'someone leaves the form open',
        ),
        Choice(
          'save-if-version-matches',
          'Save only if the booking is unchanged since it was opened.',
          verdict: Verdict.fits,
          result: 'The second save is refused and redone.',
          because:
              'The first save raises a version number. The second still carries the old one, so its writer gets the latest booking and edits that.',
        ),
        Choice(
          'latest-time-wins',
          'Stamp each save with the time, and keep the latest.',
          verdict: Verdict.breaks,
          result: 'The note is still lost.',
          because:
              'The second save is the latest, and it was made from a copy without the note.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL: how concurrent updates behave',
      'https://www.postgresql.org/docs/current/transaction-iso.html',
    ),
  ],
);
