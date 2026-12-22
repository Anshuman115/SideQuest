import '../concepts/distributed_systems.dart';
import '../concepts/interview_fundamentals.dart';
import '../picture.dart';
import '../quest.dart';

const multiRegionConflictResolution = Quest(
  title: 'Two cities, one grocery cart',
  domain: Domain.data,
  level: 3,
  concept: crdtConflictResolution,
  related: [multiRegionActiveActive, capTheorem],
  scene: Scene(
    id: 'multi-region-conflict-resolution',
    story:
        'A family shares a grocery cart holding rice. Dad\'s phone uses your Mumbai servers. Mum, away on work, uses Singapore. The two cities lose contact for a minute. Dad removes the rice. Mum adds eggs. Contact returns.',
    facts: [
      'Contact between the cities drops a few times a week.',
      'Shoppers expect the cart to take changes at any time.',
    ],
    question: 'How do you handle changes made in both cities?',
    choices: [
      Choice(
        'last-write-wins',
        'Keep whichever city\'s cart carries the later timestamp.',
        verdict: Verdict.breaks,
        result: 'Either the eggs vanish or the rice returns.',
        because:
            'Picking one whole cart throws away what the other city did. If Mum\'s cart is later, the rice is back. If Dad\'s is, the eggs are gone.',
        picture: Holders('If Mum\'s change carries the later time', [
          Holder('Mumbai, apart', ['Empty cart']),
          Holder('Singapore, apart', ['Rice', 'Eggs']),
          Holder('Both, after', [
            'Rice, which Dad removed',
            'Eggs',
          ], tone: Tone.bad),
        ]),
      ),
      Choice(
        'keep-every-item',
        'Put every item found in either cart into one cart.',
        verdict: Verdict.breaks,
        result: 'The rice is back.',
        because:
            'Singapore never heard about the removal, so it still lists rice. Side by side, a removed item looks the same as a new one.',
        picture: Holders('The two carts are added together', [
          Holder('Mumbai, apart', ['Empty cart']),
          Holder('Singapore, apart', ['Rice', 'Eggs']),
          Holder('Both, after', ['Rice comes back', 'Eggs'], tone: Tone.bad),
        ]),
      ),
      Choice(
        'tag-adds-and-removes',
        'Tag each add. A removal deletes only tags it saw.',
        verdict: Verdict.fits,
        result: 'Eggs in the cart. Rice gone.',
        because:
            'Dad\'s removal names the rice he saw, so that rice goes. The eggs carry a new tag he never saw. Both cities end with this cart, whichever message arrives first.',
        picture: Holders('Each city sends what was done', [
          Holder('Both, before', ['Rice, tag 1']),
          Holder('Mumbai sends', ['Remove tag 1']),
          Holder('Singapore sends', ['Add eggs, tag 2']),
          Holder('Both, after', ['Eggs, tag 2'], tone: Tone.good),
        ]),
      ),
      Choice(
        'synchronous-cross-region',
        'Accept a change only after both cities have saved it.',
        verdict: Verdict.breaks,
        result: 'Neither change is saved.',
        because:
            'While the cities are apart, neither can reach the other to save, so carts refuse changes. Shoppers meet that a few times a week.',
      ),
    ],
  ),
  takeaway:
      'Record each add and removal, not only the final cart, so a merge can tell new items from removed ones.',
  limit:
      'Merging cannot hold a family to a spending cap, because neither city sees the other\'s spending in time.',
  alternative:
      'If losing one side\'s change does no harm, as with a "last seen" time, keeping the later write is enough.',
  why: [
    Explanation(
      'What happens if Mum adds more rice while apart?',
      'Her new rice gets a new tag that Dad never saw, so it stays. This rule lets an add beat a removal made at the same time. A shop could choose the opposite.',
    ),
    Explanation(
      'Does this kind of data have a name?',
      'It is a CRDT, a conflict-free replicated data type: copies can take in changes separately and still end up equal. This one is called an observed-remove set.',
    ),
    Explanation(
      'Did a real shop meet the returning item?',
      'Amazon\'s paper on its Dynamo store says its merged shopping carts never lost an added item, but deleted items could come back.',
    ),
    Explanation(
      'What does tagging cost?',
      'Every item carries tags, and many designs also remember removed tags until all copies have heard. That is more to store and clean up.',
    ),
  ],
  twist: Scene(
    id: 'two-taps-on-plus',
    story:
        'The cart shows one bag of rice. While the cities are apart, Dad taps plus in Mumbai and Mum taps plus in Singapore. Each city now shows two bags.',
    facts: [
      'Each tap of plus means one more bag.',
      'The first bag was added in Mumbai.',
    ],
    question: 'How do you combine the counts?',
    choices: [
      Choice(
        'keep-higher-count',
        'Keep the higher of the two cities\' numbers.',
        verdict: Verdict.breaks,
        result: 'Two bags. One tap is lost.',
        because:
            'Both cities show two, so the higher number is two. Two people each asked for one more.',
      ),
      Choice(
        'add-both-counts',
        'Add the two cities\' numbers together.',
        verdict: Verdict.breaks,
        result: 'Four bags. The first one counts twice.',
        because:
            'Both numbers include the bag that was already there. Every later merge would count old bags again.',
      ),
      Choice(
        'total-taps-per-city',
        'Count each city\'s added bags, then add them.',
        verdict: Verdict.fits,
        result: 'Three bags.',
        because:
            'Mumbai added two and Singapore one. Each copy keeps the highest count it has received for each city, so getting the same message twice changes nothing.',
        picture: Holders('Each city counts the bags added there', [
          Holder('Mumbai knows', ['Mumbai: 2', 'Singapore: 0']),
          Holder('Singapore knows', ['Mumbai: 1', 'Singapore: 1']),
          Holder('After merging', [
            'Mumbai: 2',
            'Singapore: 1',
            '3 bags',
          ], tone: Tone.good),
        ]),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'notices-read-twice',
      story:
          'A school app runs in two regions. While they cannot reach each other, a parent reads the bus notice on a phone using one, and the fee notice on a laptop using the other.',
      facts: [
        'Each region keeps a list of notices you have read.',
        'A read notice can never be marked unread.',
      ],
      question: 'How should the two lists be combined?',
      choices: [
        Choice(
          'newer-list-wins',
          'Keep whichever list was changed most recently.',
          verdict: Verdict.breaks,
          result: 'One notice shows as unread again.',
          because:
              'Each list holds one reading the other lacks. Keeping one list whole throws the other reading away.',
        ),
        Choice(
          'keep-both-lists',
          'Mark as read every notice that is on either list.',
          verdict: Verdict.fits,
          result: 'Both notices show as read.',
          because:
              'Nothing is ever taken off these lists. A notice missing from one region only means that region has not heard yet.',
        ),
        Choice(
          'tag-reads-and-removals',
          'Give every reading its own tag, and merge the tags.',
          verdict: Verdict.costs,
          result: 'Correct, with bookkeeping that is never used.',
          because:
              'Tags help when items can be taken off. These lists only grow, so you store and check them for nothing.',
        ),
      ],
    ),
    Scene(
      id: 'seat-sold-in-two-cities',
      story:
          'A cinema sells seats through servers in Delhi and Chennai. The cities lose contact for a few minutes. Both sell seat F7 for the same show. Two families arrive holding tickets for it.',
      facts: [
        'A seat can go to only one family.',
        'A sold ticket must not be cancelled.',
        'Turning buyers away for a few minutes is acceptable.',
        'Popular shows sell out, often with most buyers in one city.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'merge-the-sales',
          'Record every sale with its own tag, and merge them.',
          verdict: Verdict.breaks,
          result: 'F7 can still be sold twice.',
          because:
              'The merge runs after both families have tickets. No rule for combining records can turn one seat into two.',
          onlyIf: 'both cities sell the same seat while apart',
        ),
        Choice(
          'one-city-per-show',
          'Let only one chosen city sell the seats for each show.',
          verdict: Verdict.fits,
          result: 'F7 is sold once. Some buyers must wait.',
          because:
              'One place decides who gets each seat. While it cannot be reached, the other city refuses that show, which the cinema accepts.',
        ),
        Choice(
          'half-the-seats-each',
          'Give each city half of every show\'s seats to sell.',
          verdict: Verdict.costs,
          result: 'No double sales, but uneven sell-outs.',
          because:
              'Each city can sell while apart. When most buyers are in one city, it turns families away while the other still has empty seats.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Shapiro and others: CRDTs, the observed-remove set',
      'https://inria.hal.science/inria-00555588/document',
    ),
    Source(
      'Amazon: the Dynamo paper, on merged carts',
      'https://www.allthingsdistributed.com/files/amazon-dynamo-sosp2007.pdf',
    ),
  ],
);
