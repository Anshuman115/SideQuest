import '../concepts/caching.dart';
import '../concepts/databases.dart';
import '../concepts/security.dart';
import '../picture.dart';
import '../quest.dart';

const missingIdFlood = Quest(
  title: 'Listings that never existed',
  domain: Domain.caching,
  level: 2,
  concept: bloomFilter,
  related: [cacheAside, ddosProtection],
  scene: Scene(
    id: 'missing-id-flood',
    story:
        'Late at night a used-goods marketplace slows to a crawl. Someone\'s script is asking for listing pages that do not exist, thousands every second. Real buyers wait.',
    facts: [
      'The script sends 20,000 random IDs a second, never the same one twice.',
      'The database can do 5,000 lookups a second.',
      'There are 200 million real listings, each with a 36-character ID.',
      'Each app server has 1 GB of memory to spare.',
    ],
    question: 'How do you keep the script away from the database?',
    choices: [
      Choice(
        'cache-not-found',
        'Cache a "not found" answer for every ID that turns up nothing.',
        verdict: Verdict.breaks,
        result: 'The database still gets every junk request.',
        because:
            'Each ID is new, so a saved answer is never used again. The cache also fills with answers nobody will ask for.',
        picture: Messages(
          'Every ID the script sends is new',
          actors: ['Script', 'App', 'Cache', 'Database'],
          signals: [
            Signal(0, 1, 'Listing a41?'),
            Signal(1, 2, 'a41?'),
            Signal.note(2, 'Never seen it'),
            Signal(1, 3, 'a41?', tone: Tone.bad),
            Signal(3, 1, 'Not found'),
            Signal(1, 2, 'Save: a41 missing'),
            Signal.note(2, 'Never asked again', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'bigger-listing-cache',
        'Give the cache ten times more memory.',
        verdict: Verdict.breaks,
        result: 'The same flood, with a bigger bill.',
        because:
            'A cache can only answer for IDs it has seen. No amount of memory holds an answer for an ID asked for the first time.',
      ),
      Choice(
        'all-ids-in-memory',
        'Load every real listing ID into memory on each app server.',
        verdict: Verdict.breaks,
        result: 'The app servers run out of memory.',
        because:
            'Even packed into 16 bytes each, 200 million IDs need 3.2 GB. Each server has 1 GB to spare.',
      ),
      Choice(
        'compact-id-filter',
        'Keep a bit filter of real IDs, and check it first.',
        verdict: Verdict.fits,
        result: 'About 200 junk lookups a second get through.',
        because:
            'It answers "certainly not listed" or "maybe listed", using about 240 MB. At a 1% error rate, 99 in 100 junk requests stop before the database.',
        picture: Bars(
          'Junk lookups reaching the database',
          unit: 'a second',
          bars: [
            Bar.amount('With no check', 20000, tone: Tone.bad),
            Bar.amount('With the filter, about', 200, tone: Tone.good),
          ],
          limit: Limit('Database can do', 5000),
        ),
      ),
    ],
  ),
  takeaway:
      'To turn away IDs that never existed, check a small filter of the real ones before you go to the database.',
  limit:
      'The filter must know each new ID before anyone asks, even one added during a rebuild. It cannot forget IDs, so many deletions mean rebuilding it.',
  alternative:
      'If the same few missing IDs are asked for again and again, caching the "not found" answer is enough and needs nothing new.',
  why: [
    Explanation(
      'How can a filter be so small?',
      'It stores no IDs. Each real ID switches on a few bits. If any of an ID\'s bits is off, it was never added. Some unknown IDs find all theirs on by chance.',
    ),
    Explanation(
      'Where does 240 MB come from?',
      'At a 1% error rate, each ID needs just under 10 bits, however long the ID is. 200 million times 10 bits is about 240 MB.',
    ),
    Explanation(
      'What happens when "maybe" is wrong?',
      'The request goes to the database, which says not found, as before. The filter wastes a lookup now and then. It never turns away an ID that was added to it.',
    ),
    Explanation(
      'Should the script be blocked too?',
      'Yes, if you can tell it apart from buyers. Scripts often change addresses, so the filter helps even while the blocking lags behind.',
    ),
  ],
  twist: Scene(
    id: 'new-listing-not-found',
    story:
        'The flood is under control. Now sellers complain. A listing they have just posted says "not found" for up to ten minutes.',
    facts: [
      'The filter is rebuilt from the database every ten minutes.',
      'Every new listing is saved by your own code.',
      'One shared filter serves all app servers, and it can take one new ID at a time.',
    ],
    question: 'How do you show new listings at once?',
    choices: [
      Choice(
        'rebuild-every-minute',
        'Rebuild the whole filter every minute instead.',
        verdict: Verdict.breaks,
        result: 'New listings still vanish for a while.',
        because:
            'A seller opens the listing seconds after posting. Reading 200 million IDs every minute also puts new load on the database.',
      ),
      Choice(
        'database-when-filter-says-no',
        'When the filter says no, still check the database to be sure.',
        verdict: Verdict.breaks,
        result: 'The junk floods the database again.',
        because:
            'New listings show, but every junk ID also gets a no from the filter. The filter now protects nothing.',
      ),
      Choice(
        'add-id-on-publish',
        'Add the ID to the filter, and any being rebuilt, then share the link.',
        verdict: Verdict.fits,
        result: 'New listings open at once.',
        because:
            'The ID goes into the live filter and any one being rebuilt, before anyone can ask for it. Rebuilds are now only for forgetting deleted listings.',
        picture: Messages(
          'The filter learns the ID first',
          actors: ['Seller', 'App', 'Filter', 'Database'],
          signals: [
            Signal(0, 1, 'Post listing'),
            Signal(1, 3, 'Save it'),
            Signal(1, 2, 'Add to old and new', tone: Tone.good),
            Signal(1, 0, 'Here is your link'),
            Signal(0, 1, 'Open it'),
            Signal(1, 2, 'Is it listed?'),
            Signal(2, 1, 'Maybe'),
            Signal(1, 3, 'Fetch it'),
          ],
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'stolen-card-maybe',
      story:
          'A payment app checks each card against a huge list of stolen cards. To save time it first asks a compact filter of that list. For an honest customer, the filter says "maybe stolen".',
      facts: [
        'About 1 in 100 cards not on the list still gets "maybe".',
        'It never misses a card that was added to it.',
        'The full list is in a database that answers in 20 ms.',
      ],
      question: 'What should the app do with a "maybe"?',
      choices: [
        Choice(
          'decline-on-maybe',
          'Decline the payment to be safe.',
          verdict: Verdict.breaks,
          result: 'An honest customer is turned away.',
          because:
              'A "maybe" is not proof. About 1 honest card in 100 would get this answer.',
        ),
        Choice(
          'check-full-list',
          'Look the card up in the full list, then decide.',
          verdict: Verdict.fits,
          result: 'The honest customer pays, 20 ms later.',
          because:
              'The full list is certain. Most cards get a clear no from the filter, so only a few pay for this second look.',
        ),
        Choice(
          'bigger-card-filter',
          'Keep declining on "maybe", but rebuild the filter much bigger so it is rare.',
          verdict: Verdict.breaks,
          result: 'Some honest customers are still refused.',
          because:
              'More memory lowers the error rate but never to zero. Each honest card that still gets a "maybe" is turned away.',
        ),
      ],
    ),
    Scene(
      id: 'deleted-article-links',
      story:
          'A news site removes 30 old articles. Links to them are still being shared, and each click runs a database search that finds nothing. The database is struggling.',
      facts: [
        'The same 30 addresses get 2,000 clicks a second.',
        'Editors sometimes restore an article.',
        'The site already has a cache.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'filter-of-article-ids',
          'Keep a bit filter of removed IDs, and refuse whatever it matches.',
          verdict: Verdict.breaks,
          result: 'A restored article stays blocked.',
          because:
              'A filter cannot forget an ID, so the article is refused until you rebuild the filter. A few other articles may match by chance too.',
          onlyIf: 'an editor restores one of them',
        ),
        Choice(
          'cache-missing-for-a-minute',
          'Cache "not found" for those addresses for one minute.',
          verdict: Verdict.fits,
          result: 'About 30 searches a minute, not 2,000 a second.',
          because:
              'The same addresses repeat, so a saved answer is used again and again. A restored article is back within a minute.',
        ),
        Choice(
          'database-read-copies',
          'Add database copies to share the searches.',
          verdict: Verdict.costs,
          result: 'The pressure drops, at a monthly cost.',
          because:
              'It works while you keep paying for machines that search for 30 articles you know are gone.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Redis: Bloom filter',
      'https://redis.io/docs/latest/develop/data-types/probabilistic/bloom-filter/',
    ),
    Source(
      'Redis: BF.RESERVE, bits per item',
      'https://redis.io/docs/latest/commands/bf.reserve/',
    ),
  ],
);
