import '../concepts/architecture.dart';
import '../concepts/caching.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Admin', 'Database', 'Cache', 'Customer'];

const stalePriceInCache = Quest(
  title: 'The kettle still costs ₹1,500',
  domain: Domain.caching,
  level: 1,
  concept: cacheAside,
  related: [writeThroughCache, changeDataCapture, cacheStampede],
  scene: Scene(
    id: 'stale-price-in-cache',
    story:
        'A shop cuts a kettle from ₹1,500 to ₹999. The admin screen shows ₹999. Customers still see ₹1,500 on the product page, and they start calling.',
    facts: [
      'Pages read the cache first. If a product is missing, they read the database.',
      'The page then keeps it in the cache for 24 hours.',
      'Two staff sometimes change one price within seconds of each other.',
      'The admin tool can change the cache. A new price must show within seconds.',
    ],
    question: 'How do you get new prices to customers?',
    choices: [
      Choice(
        'shorter-expiry',
        'Keep each product in the cache for one minute, not a day.',
        verdict: Verdict.breaks,
        result: 'The old price can stay for a minute.',
        because:
            'Nothing tells the cache that a price changed. It only forgets sooner, and the database now answers far more often.',
      ),
      Choice(
        'write-price-to-cache',
        'Save the price, then write the new price into the cache.',
        verdict: Verdict.breaks,
        result: 'The cache can keep an outdated price.',
        because:
            'Two saves can reach the database in one order and the cache in the other. The older price then sits there for a day.',
        onlyIf: 'the cache gets the two saves in the wrong order',
        picture: Messages(
          'Two staff save almost together',
          actors: ['Staff A', 'Database', 'Cache', 'Staff B'],
          signals: [
            Signal(0, 1, 'Save ₹999'),
            Signal(3, 1, 'Save ₹899'),
            Signal(3, 2, 'Put ₹899'),
            Signal(0, 2, 'Put ₹999', tone: Tone.bad),
            Signal.note(1, 'Holds ₹899'),
            Signal.note(2, 'Holds ₹999', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'delete-then-save',
        'Delete the cached product, then save the new price.',
        verdict: Verdict.breaks,
        result: 'The old price returns for a day.',
        because:
            'A page finds nothing cached, reads ₹1,500 before the save lands, and puts it back for 24 hours.',
        onlyIf: 'a customer opens the page between the two steps',
        picture: Messages(
          'A customer arrives between the two steps',
          actors: _actors,
          signals: [
            Signal(0, 2, 'Delete kettle'),
            Signal(3, 2, 'Kettle?'),
            Signal.note(2, 'Nothing here'),
            Signal(3, 1, 'Kettle?'),
            Signal(1, 3, '₹1,500'),
            Signal(0, 1, 'Save ₹999'),
            Signal(3, 2, 'Keep ₹1,500', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'save-then-delete',
        'Save the new price, then delete the cached product.',
        verdict: Verdict.fits,
        result: 'The next visitor sees ₹999.',
        because:
            'That visit finds nothing cached and reads ₹999 from the database. Two deletes in any order still leave no old price behind.',
        picture: Messages(
          'The next visit refills the cache',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Save ₹999'),
            Signal(0, 2, 'Delete kettle'),
            Signal(3, 2, 'Kettle?'),
            Signal.note(2, 'Nothing here'),
            Signal(3, 1, 'Kettle?'),
            Signal(1, 3, '₹999', tone: Tone.good),
            Signal(3, 2, 'Keep ₹999', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Save to the database first, then delete the cached copy. The next read brings back the new value.',
  limit:
      'A read that began before the save can still put the old value back. A failed delete leaves it too. Keep an expiry as a backstop.',
  alternative:
      'If a few minutes of old data would harm nobody, a short expiry with no delete is less code, and no new writer can forget it.',
  why: [
    Explanation(
      'Why delete instead of writing the new price?',
      'Two deletes in either order leave the same thing, an empty slot. Two writes in the wrong order leave the older price. Deleting lets the database decide what is current.',
    ),
    Explanation(
      'What if the delete fails?',
      'The old price stays until it expires. Retry the delete. Some teams run a separate program that follows the database\'s change log and deletes whatever changed.',
    ),
    Explanation(
      'Would writing both in one step fix it?',
      'The cache and the database are two machines with no shared transaction. Either write can fail, or two writers can reach them in different orders.',
    ),
  ],
  twist: Scene(
    id: 'slow-reader-puts-price-back',
    story:
        'Staff delete after every save, yet one kettle showed ₹1,500 all afternoon. A page had read the database just before the save, stalled for eight seconds, then cached the old price.',
    facts: [
      'The cache can run a short script that checks and writes in one step.',
      'During backups, a database read can stall for a minute.',
      'The shop must honour whatever price it shows.',
    ],
    question: 'How do you stop a slow reader restoring an old price?',
    choices: [
      Choice(
        'second-delete-later',
        'Also delete once more, five seconds after every price save.',
        verdict: Verdict.breaks,
        result: 'That slow read still gets through.',
        because:
            'It stalled for eight seconds, so its write lands after the second delete. Any fixed wait can be beaten by a slower read.',
      ),
      Choice(
        'short-expiry-backstop',
        'Keep deleting, and expire every price after five minutes.',
        verdict: Verdict.breaks,
        result: 'The old price still comes back.',
        because:
            'The wrong price stays for five minutes, not a day. Customers can still buy at ₹1,500 then, and the shop has to honour it.',
        onlyIf: 'a slow read lands after the delete',
      ),
      Choice(
        'ticket-on-miss',
        'Hand each miss a ticket to write with. A delete cancels it.',
        verdict: Verdict.fits,
        result: 'The late write is refused.',
        because:
            'The delete cancels the reader\'s ticket. When the reader returns with ₹1,500, however late, the cache turns it away. The next visit reads ₹999.',
        picture: Messages(
          'The delete cancels the slow reader\'s ticket',
          actors: ['Reader', 'Cache', 'Database', 'Admin'],
          signals: [
            Signal(0, 1, 'Kettle?'),
            Signal(1, 0, 'Nothing. Ticket 7'),
            Signal(0, 2, 'Kettle?'),
            Signal(2, 0, '₹1,500'),
            Signal(3, 2, 'Save ₹999'),
            Signal(3, 1, 'Delete kettle'),
            Signal.note(1, 'Ticket 7 cancelled'),
            Signal(0, 1, 'Keep ₹1,500, ticket 7'),
            Signal(1, 0, 'Refused', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'clinic-hours-script',
      story:
          'A clinic app caches each doctor\'s free slots for a day and deletes them when staff edit on screen. A new nightly script edits the database directly. Patients now book slots that were removed.',
      facts: [
        'Three programs write that table, and more are planned.',
        'The database keeps a log of every change that programs can follow.',
        'A wrong slot means a wasted trip for a patient.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'every-writer-deletes',
          'Make every program delete the cached slots after it writes.',
          verdict: Verdict.costs,
          result: 'It works until someone forgets.',
          because:
              'Each new program, and each person fixing data by hand, must remember. One miss shows removed slots again.',
        ),
        Choice(
          'expire-slots-hourly',
          'Cache the slots for an hour instead of a day.',
          verdict: Verdict.breaks,
          result: 'Removed slots show for up to an hour.',
          because: 'Patients can still book a slot that no longer exists.',
        ),
        Choice(
          'delete-from-change-log',
          'Have one program follow the change log and clear the cache.',
          verdict: Verdict.fits,
          result: 'Every edit clears the cache, whoever made it.',
          because:
              'It follows what the database really changed, so a new script needs no cache code. The cache clears a moment after each write.',
        ),
      ],
    ),
    Scene(
      id: 'comment-count-final',
      story:
          'A match page shows its number of comments. The number is cached, and each new comment deletes it. During the final, the database grinds to a halt.',
      facts: [
        'Each second, 50 comments arrive and 20,000 people load the page.',
        'Counting the comments takes 200 ms. The database can run about 50 counts a second.',
        'A count a few seconds old is fine.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'no-cached-count',
          'Stop caching the number and count on every page load.',
          verdict: Verdict.breaks,
          result: 'The database falls over even faster.',
          because:
              'That is 20,000 counts a second, each keeping the database busy for 200 ms.',
        ),
        Choice(
          'bigger-count-database',
          'Move the database to a machine with twice the power.',
          verdict: Verdict.breaks,
          result: 'It still grinds to a halt.',
          because:
              'The number is deleted 50 times a second, and every page load that finds it gone starts a count. That is far more than the 100 a second the new machine can run.',
        ),
        Choice(
          'five-second-count',
          'Stop deleting, and let one request recount every five seconds.',
          verdict: Verdict.fits,
          result: 'One count every five seconds.',
          because:
              'Everyone else sees the last number meanwhile. New comments no longer empty the cache, so a busy final costs the database no more than a quiet match.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Microsoft Azure: Cache-Aside pattern',
      'https://learn.microsoft.com/en-us/azure/architecture/patterns/cache-aside',
    ),
    Source(
      'Scaling Memcache at Facebook (stale sets and leases)',
      'https://www.usenix.org/system/files/conference/nsdi13/nsdi13-final170_update.pdf',
    ),
  ],
);
