import '../concepts/payments.dart';
import '../picture.dart';
import '../quest.dart';

const centNobodyOwns = Quest(
  title: '£99.99 out of £100',
  domain: Domain.payments,
  level: 1,
  concept: moneyInMinorUnits,
  related: [doubleEntryLedger],
  scene: Scene(
    id: 'cent-nobody-owns',
    story:
        "Three actors share a theatre group's ticket money equally every night. Last night's £100 went out as three transfers that add up to £99.99. The night before, £200 went out as £200.01.",
    facts: [
      'The bank moves whole pennies only.',
      'The actors agreed to share all of it, and the group has no money to add.',
    ],
    question: 'How should the app work out the three shares?',
    choices: [
      Choice(
        'six-decimals',
        'Keep six decimal places, and round each share when it is sent to the bank.',
        verdict: Verdict.breaks,
        result: 'Still £99.99 one night and £200.01 the next.',
        because:
            '£33.333333 becomes £33.33 at the bank, three times. £66.666667 becomes £66.67, three times. The rounding has only moved to the last step.',
        picture: Holders('Last night, rounded at the bank', [
          Holder('Leila', ['£33.33']),
          Holder('Owen', ['£33.33']),
          Holder('Tunde', ['£33.33']),
          Holder('Paid out', ['£99.99 of £100.00'], tone: Tone.bad),
        ]),
      ),
      Choice(
        'leftovers-in-turn',
        'Divide in whole pennies, and hand out any that are left over in turn.',
        verdict: Verdict.fits,
        result: '£33.34, £33.33 and £33.33.',
        because:
            '10,000 pennies split three ways is 3,333 each, with one over. The app gives that one to the next name on its list, so the transfers match the ticket money every night.',
        picture: Holders("Last night, and it is Leila's turn", [
          Holder('Leila', ['3,333 pennies, plus 1'], tone: Tone.good),
          Holder('Owen', ['3,333 pennies']),
          Holder('Tunde', ['3,333 pennies']),
          Holder('Paid out', ['10,000 of 10,000 pennies'], tone: Tone.good),
        ]),
      ),
      Choice(
        'round-down',
        "Round every share down, and leave the rest in the group's account.",
        verdict: Verdict.costs,
        result: 'Never too much. Up to 2p stays behind.',
        because:
            'The app never pays out money it does not have. But the actors agreed to share all of it, so someone has to divide the saved pennies later.',
      ),
    ],
  ),
  takeaway:
      'Count money in its smallest unit, and have the code say who gets what is left over.',
  limit:
      'Taking turns needs a saved list. If the app forgets whose turn it was, the same actor gets the extra penny every night.',
  alternative:
      'If the actors had agreed to keep a small fund for costumes, rounding down and leaving the pennies there would be easier to explain.',
  why: [
    Explanation(
      'Is a decimal column wrong for money?',
      'No. PostgreSQL recommends its exact numeric type for amounts of money. You still have to decide where the odd penny goes, because no type can split £100 three ways.',
    ),
    Explanation(
      'What about ordinary floating point numbers?',
      'They store many values only roughly. In JavaScript, 19.99 times 100 gives 1998.9999999999998. Cut off the fraction and £19.99 has become 1,998 pennies.',
    ),
    Explanation(
      'Does the order of the names matter?',
      'Only that it is written down, so the same night gives the same answer if you run it again. Taking turns is fair over a season. Always picking the first name is less code.',
    ),
  ],
  twist: Scene(
    id: 'tokyo-ticket-times-hundred',
    story:
        'The group goes on tour to Tokyo and Seoul. A ticket in Tokyo costs ¥5,000. The app multiplies every price by 100 before it sends it to the payment company, and the first fan is charged ¥500,000.',
    facts: [
      'Nobody can pay with less than one yen or one won.',
      'The posters show prices in yen and won.',
      'The group visits a new country every year.',
    ],
    question: 'What do you change?',
    choices: [
      Choice(
        'skip-yen-and-won',
        'Add a rule to never multiply when the currency is yen or won.',
        verdict: Verdict.costs,
        result: 'Both cities are right, until a later tour.',
        because:
            'Someone has to remember this rule before each new country. In Kuwait, where the dinar has three decimal places, times 100 would charge a tenth of the price.',
      ),
      Choice(
        'units-from-table',
        "Look up each currency's decimal places in a table, and store its smallest unit.",
        verdict: Verdict.fits,
        result: '¥5,000 is stored and sent as 5,000.',
        because:
            "Yen and won have 0 places, and pounds have 2. Check the payment company's own table too. Stripe wants two places for Icelandic króna, although the official list says 0.",
      ),
      Choice(
        'charge-in-pounds',
        'Convert both prices to pounds, and charge every fan in pounds.',
        verdict: Verdict.costs,
        result: 'A fair amount, but never the price on the poster.',
        because:
            "The rate moves between printing and paying. The fan's bank may also add a fee for a payment in foreign money.",
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'three-crowns-returned',
      story:
          'A dental lab sells a dentist three crowns for €100 together, as a special offer. Over the next month he sends all three back, one at a time. Each time, the lab refunds one crown.',
      facts: [
        'The price list says €40 a crown.',
        'The payment company will not refund more than was paid.',
      ],
      question: 'How much does the lab refund for each crown?',
      choices: [
        Choice(
          'list-price-back',
          'The price on the list, €40, for each crown that comes back.',
          verdict: Verdict.breaks,
          result: '€40, €40, and then a refused refund.',
          because:
              'After two crowns, only €20 of the €100 is left. The dentist has sent back everything and is still owed money.',
        ),
        Choice(
          'third-rounded-up',
          'A third of the offer price, rounded up to €33.34 each time.',
          verdict: Verdict.breaks,
          result: 'The third refund is refused.',
          because:
              'Three times €33.34 is €100.02. That is 2 cents more than he paid.',
        ),
        Choice(
          'share-set-at-sale',
          'Its own share of the €100, saved with each crown on the day of the sale.',
          verdict: Verdict.fits,
          result: '€33.34, €33.33 and €33.33.',
          because:
              'The extra cent was given to the first crown on the day of the sale. The refunds come to €100 in whatever order the crowns return.',
        ),
        Choice(
          'third-rounded-down',
          'A third rounded down to €33.33, and the office settles the last cent.',
          verdict: Verdict.costs,
          result: '€99.99 goes back. Someone chases a cent.',
          because:
              'No refund is refused. But an order that was fully returned still shows 1 cent open, and a person has to close it.',
        ),
      ],
    ),
    Scene(
      id: 'thousand-texts-billed-zero',
      story:
          'A phone company lets street kiosks send texts for 0.4 cents each. It saves a charge for every text and sends a bill each Monday. One kiosk sent 1,000 texts last week. Its bill says \$0.00.',
      facts: [
        'Each charge is rounded to a whole cent when it is saved.',
        'Bills are paid in whole cents.',
      ],
      question: 'How should the charge for a text be saved?',
      choices: [
        Choice(
          'one-cent-each',
          'As 1 cent, by always rounding a charge up.',
          verdict: Verdict.breaks,
          result: 'The bill says \$10. The kiosk owes \$4.',
          because:
              'Each text is rounded up by 0.6 cents. Over 1,000 texts, that adds \$6 the kiosk never agreed to.',
        ),
        Choice(
          'tenths-of-a-cent',
          'As 4 tenths of a cent, with the total rounded on Monday.',
          verdict: Verdict.fits,
          result: 'The bill says \$4.00.',
          because:
              '1,000 texts make 4,000 tenths, which is 400 cents. The bill is rounded once, so it is off by less than a cent.',
        ),
        Choice(
          'dollar-per-250',
          'As a plain count from zero each Monday, at \$1 for every full 250.',
          verdict: Verdict.costs,
          result: '\$4 here. A kiosk with 240 texts pays nothing.',
          because:
              '250 texts are worth exactly \$1, so the sum is right for this kiosk. Those 240 texts were worth 96 cents, and small kiosks get that for free each week.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Stripe: currencies and zero-decimal amounts',
      'https://docs.stripe.com/currencies',
    ),
    Source(
      'PostgreSQL: numeric types',
      'https://www.postgresql.org/docs/current/datatype-numeric.html',
    ),
    Source(
      'ISO 4217 currency list, with decimal places',
      'https://www.six-group.com/dam/download/financial-information/data-center/iso-currrency/lists/list-one.xml',
    ),
  ],
);
