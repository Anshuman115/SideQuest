import '../concepts/databases.dart';
import '../concepts/interview_fundamentals.dart';
import '../picture.dart';
import '../quest.dart';

const capTheoremCheckout = Quest(
  title: 'Three lamps, one broken link',
  domain: Domain.data,
  level: 2,
  concept: capTheorem,
  related: [consistencyModels, databaseReplication],
  scene: Scene(
    id: 'cap-theorem-checkout',
    story:
        'A shop takes orders in Mumbai and Frankfurt. Three limited lamps are left. The connection between the two sites drops. Both still have customers, and neither can see what the other sells.',
    facts: [
      'Mumbai holds the official stock count. Repairs may take hours.',
      'Cancelling a paid order means a refund and a furious customer.',
      'Buyers want a clear yes or no before they leave.',
    ],
    question: 'What should Frankfurt do when someone orders a lamp?',
    choices: [
      Choice(
        'refuse-for-now',
        'Tell the buyer it cannot be sold right now. Ask them to try later.',
        verdict: Verdict.fits,
        result: 'No lamp is sold twice. Frankfurt buyers are turned away.',
        because:
            'Frankfurt cannot know what Mumbai has sold. Mumbai keeps selling from the official count. The price is a lost sale, which is cheaper than a cancelled paid order.',
        picture: Holders('While the link is down', [
          Holder('Mumbai', [
            'Has the official count',
            'Keeps selling',
          ], tone: Tone.good),
          Holder('Frankfurt', ['Cannot check', 'Says "try later"']),
        ]),
      ),
      Choice(
        'sell-from-last-count',
        'Keep selling from the last count it saw, which was three.',
        verdict: Verdict.breaks,
        result: 'A paid order has to be cancelled.',
        because:
            'Each side thinks all three are its own to sell. Together they can promise six.',
        onlyIf: 'both sides together sell more than three',
        picture: Holders('If each side sells two of the three', [
          Holder('Mumbai', ['Saw 3 lamps', 'Sells 2']),
          Holder('Frankfurt', ['Saw 3 lamps', 'Sells 2'], tone: Tone.bad),
          Holder('The shelf', ['3 lamps, 4 buyers'], tone: Tone.bad),
        ]),
      ),
      Choice(
        'take-a-request',
        'Take the order as a request, and confirm when the link returns.',
        verdict: Verdict.costs,
        result: 'No false promise. Buyers may wait hours to know.',
        because:
            'Nothing is oversold, but buyers wanted an answer now. Some will have bought elsewhere by the time you say yes. Others will hear no, hours late.',
      ),
    ],
  ),
  takeaway:
      'When two sides cannot talk, refuse or risk disagreeing. Pick by which mistake costs more.',
  limit:
      'Refusing hurts more the longer the outage lasts. And if the link drops just after Frankfurt sends Mumbai an order, Frankfurt cannot tell whether it went through.',
  alternative:
      'If buyers are happy to wait, as for a table made to order, taking each order as a request loses fewer sales than refusing it.',
  why: [
    Explanation(
      'Does this trade-off have a name?',
      'It is the CAP theorem. When messages between servers are lost, they cannot both answer every request and keep every answer up to date.',
    ),
    Explanation(
      'Could both sides have kept selling lamps?',
      'Only if the lamps had been shared out before the drop, say two to Mumbai and one to Frankfurt. Each side could then sell its own share without asking.',
    ),
    Explanation(
      'What happens while the link works?',
      'Frankfurt can ask Mumbai before saying yes. The answer is correct and the buyer only pays for the round trip. The hard choice appears when they are cut off.',
    ),
  ],
  twist: Scene(
    id: 'ten-thousand-phone-cases',
    story:
        'Same outage. A Frankfurt customer wants a phone case. The shop has 10,000 in stock, and both sites together sell about 100 an hour.',
    facts: [
      'The link will be fixed within a day.',
      'Every refused sale is money lost.',
    ],
    question: 'Should Frankfurt refuse these too?',
    choices: [
      Choice(
        'keep-selling-cases',
        "No. Sell them, and take both sites' sales off the stock when the link returns.",
        verdict: Verdict.fits,
        result: 'Every order can be filled.',
        because:
            'A day sells at most about 2,400 of 10,000. The counts are wrong for a while, but no customer is promised a case that is missing.',
        picture: Bars(
          'One full day of outage',
          unit: 'cases',
          bars: [Bar.amount('Sold at both sites', 2400, tone: Tone.good)],
          limit: Limit('In stock', 10000),
        ),
      ),
      Choice(
        'same-rule-for-all',
        'Yes. Use the lamp rule for every product.',
        verdict: Verdict.costs,
        result: 'Nothing is oversold. Frankfurt loses the sales.',
        because:
            'The rule protects against running out, and 10,000 cases are not going to run out today.',
      ),
      Choice(
        'stop-both-sites',
        'Not quite. Take each order as a request, and confirm it later.',
        verdict: Verdict.costs,
        result: 'Nothing is oversold. Buyers wait up to a day.',
        because:
            'They wait to hear yes for a case that was always there, and some buy elsewhere first.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'cash-machine-offline',
      story:
          'A village cash machine loses its line to the bank. A farmer needs ₹2,000 for the market this morning. The machine cannot check his balance.',
      facts: [
        'The bank prefers a rare small overdraft to stranding customers.',
        'The machine can store withdrawals and report them later.',
      ],
      question: 'What should the machine do?',
      choices: [
        Choice(
          'pay-up-to-limit',
          'Pay up to ₹2,000 per card, and report it later.',
          verdict: Verdict.fits,
          result: 'The farmer gets cash. The risk is capped.',
          because:
              'The balance may be out of date, but this machine can overpay one card by no more than ₹2,000.',
        ),
        Choice(
          'refuse-cash',
          'Refuse until it can check the balance.',
          verdict: Verdict.costs,
          result: 'No overdraft. The farmer goes without cash.',
          because:
              'The account stays exact, at the price the bank said it would rather not pay.',
        ),
        Choice(
          'pay-any-amount',
          'Pay whatever he asks, since the card is genuine.',
          verdict: Verdict.breaks,
          result: 'A customer can take money he lacks.',
          because:
              'A genuine card says nothing about the balance, and there is no cap on the loss.',
          onlyIf: 'someone asks for more than they have',
        ),
      ],
    ),
    Scene(
      id: 'pharmacy-allergy-record',
      story:
          "A pharmacy's line to the central patient record is down. It has a copy from last night. A customer brings a new prescription for penicillin.",
      facts: [
        'Clinics add new allergies to the record all day.',
        'The wrong medicine can put someone in hospital.',
        "The pharmacist can phone the patient's clinic.",
      ],
      question: 'What should the pharmacy screen do?',
      choices: [
        Choice(
          'say-cannot-check',
          'Say it cannot check, so the pharmacist phones the clinic.',
          verdict: Verdict.fits,
          result: 'The medicine waits for one phone call.',
          because:
              "The screen does not pass off an old answer as current. The pharmacist gets today's answer from the clinic.",
        ),
        Choice(
          'trust-last-night',
          "Show last night's copy as the patient's current record.",
          verdict: Verdict.breaks,
          result: 'A new allergy is missed.',
          because:
              'The pharmacist sees no warning and has no reason to doubt the screen.',
          onlyIf: 'the allergy was recorded today',
        ),
        Choice(
          'block-all-dispensing',
          'Lock dispensing until the line comes back.',
          verdict: Verdict.costs,
          result: 'No mistakes. Sick people go without medicine.',
          because:
              'It is safe from stale records, but it ignores that a phone call could have answered the question.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      "Gilbert and Lynch: Brewer's conjecture (the CAP proof)",
      'https://www.comp.nus.edu.sg/~gilbert/pubs/BrewersConjecture-SigAct.pdf',
    ),
  ],
);
