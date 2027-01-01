import '../../content/quest.dart';
import '../brief.dart';

const priceWatch = Brief(
  id: 'price-watch',
  title: 'Price watch',
  look: Domain.queues,
  story:
      'Tomasz wants a cargo bike that costs 2,400 euros. He pastes the address of the shop page and asks to hear when it drops below 2,000. The shop is run by two sisters, on one small server.',
  facts: [
    'People keep 15 million watches on 10 million pages, in 20,000 shops. The largest shop has 1 million of those pages.',
    'You aim to check each page once a day. A page is about 200 KB.',
    'You ask one shop for at most one page a second, unless it agrees to more.',
    'Your checks must never make a shop slow for its own customers.',
  ],
  tasks: {
    Part.needs: Task(
      'What do you promise Tomasz, what do you promise the shops, and what will you leave out?',
      [
        Point(
          'He gives a page and a price, and hears once the price is below it.',
          'This is the whole product. He should not have to open the app to find out.',
        ),
        Point(
          'Says how late an alert can be, and shows when the price was last checked.',
          'With one check a day, a sale that lasts three hours can come and go unseen. He should know that before he relies on it.',
        ),
        Point(
          'Says which addresses you refuse to fetch.',
          'A pasted address can point into your own network. And the sisters never asked for your visits, so leave alone the pages their site tells robots to skip.',
        ),
        Point(
          'Leaves something out on purpose, such as finding cheaper shops or buying for him.',
          'Comparing shops means knowing that two pages sell the same bike. That is a hard problem of its own.',
        ),
      ],
    ),
    Part.numbers: Task(
      'How many pages a second, how much data, and can every shop be checked daily?',
      [
        Point(
          'About 116 pages a second on average.',
          '10 million pages divided by 86,400 seconds.',
        ),
        Point(
          'About 2 TB downloaded a day, and far less worth keeping.',
          '10 million times 200 KB. If a price and its time take 100 bytes, a day of prices is 1 GB.',
        ),
        Point(
          'Sees that the largest shop cannot be checked daily at one page a second.',
          'One a second is 86,400 a day. A million pages would take almost 12 days.',
        ),
      ],
    ),
    Part.design: Task(
      "Follow the bike's page from its daily check to an alert on Tomasz's phone.",
      [
        Point(
          'One check of a page serves everyone who watches it.',
          'If 40,000 people wait for the same games console, the shop still gets one request for each check.',
        ),
        Point(
          'Says how a price is read from shop pages that all look different.',
          'There are 20,000 shops. Some mark the price so that programs can find it. The others need rules of their own, or a reader that can guess.',
        ),
        Point(
          'A shop that answers slowly holds up only its own pages.',
          'At one request a second, a shop that takes 30 seconds a page ties up 30 workers. A few shops like that can take them all.',
        ),
        Point(
          'One price drop sends each person one alert.',
          'The bike stays at 1,990 for a week. Seven checks must not become seven messages.',
        ),
      ],
    ),
    Part.hardPart: Task(
      'The largest shop has 1 million watched pages, and you may ask for one a second. What do you do?',
      [
        Point(
          'All your machines together keep to one limit for each shop.',
          'If 50 machines each send one request a second, the shop gets 50.',
        ),
        Point(
          'Chooses which pages go first, and says by what rule.',
          'A page with 3,000 watchers, or a price just above what someone asked for, matters more than one that has not moved in a year.',
        ),
        Point(
          'Agrees something better with the shop, fetches fewer pages, or tells people checks will be rarer.',
          'The shop may share a price list or allow a faster rate. One category page may show 50 prices. Otherwise "daily" is not true here.',
        ),
        Point(
          'Slows down further when a shop struggles or asks you to wait.',
          'One page a second can be too much for a small server on a bad day. Slower answers and "too many requests" are both signs.',
        ),
      ],
    ),
    Part.failure: Task(
      'The bike shop changes its page. Your reader now takes the 5 euro delivery fee for the price. What happens?',
      [
        Point(
          'Doubts a price that suddenly looks absurd before telling anyone.',
          'From 2,400 to 5 euros is more likely a reading mistake than a sale. A second look or a person can decide.',
        ),
        Point(
          'Notices when many pages of one shop change or fail together.',
          'If everything in one shop costs 5 euros this morning, the page layout probably changed. One alarm for the shop says more than a long list of odd prices.',
        ),
        Point(
          'Keeps the last good price and its date when a page cannot be read.',
          'If a failed read is saved as zero, every watch on that page goes off.',
        ),
      ],
    ),
  },
);
