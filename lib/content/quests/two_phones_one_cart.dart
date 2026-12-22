import '../concepts/distributed_systems.dart';
import '../picture.dart';
import '../quest.dart';

const twoPhonesOneCart = Quest(
  title: 'Two phones, one cart',
  domain: Domain.data,
  level: 2,
  concept: vectorClocks,
  related: [clockSkew, syncConflictDetection, crdtConflictResolution],
  scene: Scene(
    id: 'two-phones-one-cart',
    story:
        'A couple share one shopping cart on two phones. Your shop stores it on two servers, A and B. Either can take a change and copies its cart across later. B receives a cart from A that differs from its own.',
    facts: [
      'B\'s cart may be old, or hold changes A never saw.',
      'The two server clocks can differ by a few seconds.',
      'Shoppers also remove items.',
    ],
    question: 'How should B decide whether to replace its cart?',
    choices: [
      Choice(
        'newest-time-wins',
        'Stamp each cart with the server\'s time and keep the newer.',
        verdict: Verdict.breaks,
        result: 'A shopper\'s change disappears.',
        because:
            'If both carts hold new changes, one is thrown away whole. A clock a few seconds fast can even make an old cart look newer.',
        onlyIf: 'both changed while apart, or the clocks mislead',
      ),
      Choice(
        'one-version-number',
        'Number each version, one higher per change, and keep the highest.',
        verdict: Verdict.breaks,
        result: 'B throws away its own new item.',
        because:
            'A made two changes and reached 4. B made one and reached 3. Four is higher, but that cart never had B\'s eggs.',
        onlyIf: 'both changed the cart, A more often than B',
        picture: Holders('If A changes twice and B once', [
          Holder('Both start', ['Version 2: milk']),
          Holder('A sends', ['Version 4: milk, rice, tea']),
          Holder('B had', ['Version 3: milk, eggs']),
          Holder('B keeps version 4', ['The eggs are gone'], tone: Tone.bad),
        ]),
      ),
      Choice(
        'count-per-server',
        'Compare counts per server, and keep both if each is ahead.',
        verdict: Verdict.fits,
        result: 'Old carts give way. Real clashes are kept.',
        because:
            'No count lower: A has seen every change B has, removals included. No count higher: A\'s cart is old. One of each: both carts have news.',
        picture: Holders('Counts are changes made on A and on B', [
          Holder('B holds', ['A 2, B 1']),
          Holder('If A 3, B 1 arrives', [
            'No count is lower',
            'B replaces its cart',
          ], tone: Tone.good),
          Holder('If A 3, B 0 arrives', [
            'One count is higher, one is lower',
            'B keeps both carts',
          ], tone: Tone.good),
        ]),
      ),
      Choice(
        'combine-any-difference',
        'Combine the items of both carts whenever they differ.',
        verdict: Verdict.breaks,
        result: 'A removed item comes back.',
        because:
            'When A\'s cart is only newer, B\'s extra items are ones the shopper removed. Combining puts them back.',
        onlyIf: 'A has removed an item that B still lists',
      ),
    ],
  ),
  takeaway:
      'Count changes for each writer. Replace a version only when the new one matches or beats every count.',
  limit:
      'The counts tell you two carts clash, not which items to keep. You still need a rule for combining them.',
  alternative:
      'If every change goes through one server, which checks the version it started from, a single number is enough.',
  why: [
    Explanation(
      'Why is one number not enough?',
      'It says how many changes were made, not which ones. Two carts can both say 3 after each gained a different item from the same start.',
    ),
    Explanation(
      'Does this list of counts have a name?',
      'A vector clock, also called a version vector. In Amazon\'s Dynamo paper, a version with no count higher than another\'s is the older one. If neither is older, they clash.',
    ),
    Explanation(
      'Why not trust the server clocks?',
      'A later time does not show that the writer saw the earlier change. It only says when a clock thought the change happened.',
    ),
    Explanation(
      'Does the list keep growing?',
      'It has one entry for each server that has changed the cart, not one per change. Dynamo drops the oldest entry past a set size, and warns this can blur which version came first.',
    ),
  ],
  twist: Scene(
    id: 'counts-after-combining',
    story:
        'B holds a cart counted A 2, B 1. A cart counted A 3, B 0 arrives from A. Each has a change the other lacks, so B combines the items. It will copy the result back to A.',
    facts: [
      'A cart\'s counts show changes made on A and on B.',
      'A keeps taking changes while this happens.',
    ],
    question: 'What counts should the combined cart carry?',
    choices: [
      Choice(
        'keep-own-counts',
        'Keep B\'s own counts, since B did the combining.',
        verdict: Verdict.breaks,
        result: 'A sees a new clash.',
        because:
            'A 2, B 1 is lower than A\'s cart on A\'s count. A cannot tell that its own cart is already inside.',
      ),
      Choice(
        'add-both-counts',
        'Add the two carts\' counts together, server by server.',
        verdict: Verdict.breaks,
        result: 'A\'s next change is thrown away.',
        because:
            'The sum is A 5, B 1. A is still at 3, so its next cart says A 4, B 0. That looks older on both counts.',
        onlyIf: 'A changes its cart before the combined one arrives',
      ),
      Choice(
        'highest-then-count-merge',
        'Take each server\'s higher count, then count the combining on B.',
        verdict: Verdict.fits,
        result: 'Both earlier carts give way to it.',
        because:
            'A 3, B 2 matches or beats both. A change made on A before this arrives says A 4, B 0. That still shows up as a clash, so it is kept.',
        picture: Holders('The combined cart covers both', [
          Holder('B had', ['A 2, B 1: milk, eggs']),
          Holder('A sent', ['A 3, B 0: milk, rice']),
          Holder('Combined on B', [
            'A 3, B 2: milk, eggs, rice',
          ], tone: Tone.good),
        ]),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'packing-list-on-laptop',
      story:
          'A notes app syncs a packing list between a laptop and a phone. The laptop holds a copy marked laptop 6, phone 2. The phone sends one marked laptop 4, phone 3.',
      facts: [
        'Each mark counts the edits made on that device.',
        'The phone\'s copy was saved more recently.',
      ],
      question: 'What should the laptop do?',
      choices: [
        Choice(
          'larger-total',
          'Add up each copy\'s marks and keep the bigger total.',
          verdict: Verdict.breaks,
          result: 'The phone\'s third edit is lost.',
          because:
              'The laptop totals 8 and the phone 7, but the laptop never saw that edit. A total counts edits and forgets who made them.',
        ),
        Choice(
          'later-saved',
          'Take the phone\'s copy, because it was saved later.',
          verdict: Verdict.breaks,
          result: 'The laptop\'s fifth and sixth edits are lost.',
          because:
              'The phone\'s copy stops at laptop edit 4. Being saved later does not mean it ever saw the next two.',
        ),
        Choice(
          'show-both-copies',
          'Keep both copies and show them as a clash.',
          verdict: Verdict.fits,
          result: 'Both edits survive.',
          because:
              'The laptop is ahead on laptop edits and behind on phone edits. Neither copy has seen everything in the other.',
        ),
      ],
    ),
    Scene(
      id: 'feeding-plan-half-gone',
      story:
          'A farm keeps its feeding plan on an office PC and a barn tablet. The tablet sends a copy with half the lines gone. The PC\'s own copy shows a later clock time.',
      facts: [
        'The tablet\'s copy is marked office 4, barn 3. The PC\'s is marked office 4, barn 2.',
        'Each mark counts the edits made on that device.',
        'Staff can undo any edit from the plan\'s history.',
      ],
      question: 'What should the PC do?',
      choices: [
        Choice(
          'keep-later-clock',
          'Keep the PC\'s copy, because its time is later.',
          verdict: Verdict.breaks,
          result: 'The barn\'s edit is thrown away.',
          because:
              'The marks show the PC never saw the third barn edit. A later clock time does not change that.',
        ),
        Choice(
          'keep-both-because-different',
          'Keep both, because the two copies differ so much.',
          verdict: Verdict.costs,
          result: 'Nothing lost, but someone must sort it.',
          because:
              'There is no clash. One copy follows the other, and a person spends time finding that out.',
        ),
        Choice(
          'take-tablet-copy',
          'Replace the PC\'s copy with the one from the tablet.',
          verdict: Verdict.fits,
          result: 'The PC shows the shorter plan.',
          because:
              'No mark is lower, so this is a newer edit, not an old copy. The marks cannot say if anyone meant to cut those lines.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Amazon: the Dynamo paper, section 4.4',
      'https://www.allthingsdistributed.com/files/amazon-dynamo-sosp2007.pdf',
    ),
  ],
);
