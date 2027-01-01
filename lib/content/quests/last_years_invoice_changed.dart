import '../concepts/payments.dart';
import '../picture.dart';
import '../quest.dart';

const lastYearsInvoiceChanged = Quest(
  title: "October's invoice, January's price",
  domain: Domain.payments,
  level: 1,
  concept: priceSnapshot,
  scene: Scene(
    id: 'last-years-invoice-changed',
    story:
        'In October a freight broker moved five pallets for a toy shop at €60 each. The shop paid €300. In January the broker raised its price to €72. The shop opens the October invoice online, and it says €360.',
    facts: [
      'Some customers pay a lower rate, agreed by phone.',
      'Most weeks a pallet is damaged, and the broker refunds what was paid for it.',
    ],
    question: 'How do you keep old invoices right?',
    choices: [
      Choice(
        'pdf-of-each',
        'Save a PDF of every invoice on the day it is sent.',
        verdict: Verdict.costs,
        result: 'The shop sees €300. Refunds are typed by hand.',
        because:
            'For each damaged pallet, someone opens the PDF, looks for the rate and copies it into the refund.',
      ),
      Choice(
        'prices-with-dates',
        'Keep every past price with its dates, and use the one from that day.',
        verdict: Verdict.breaks,
        result: 'Rates agreed by phone turn into the list price.',
        because:
            'The toy shop is fine, because it paid the list price. Another customer paid less, and no date in the price list knows that.',
        onlyIf: 'the customer had agreed a lower rate',
        picture: Holders('A customer who had agreed €55 by phone', [
          Holder('Price list', ['€60 until December', '€72 from January']),
          Holder('Phone call', ['€55 a pallet']),
          Holder('October invoice', ['€60 a pallet'], tone: Tone.bad),
        ]),
      ),
      Choice(
        'rate-on-job',
        'Write the rate and the total onto each job when it is booked.',
        verdict: Verdict.fits,
        result: 'It says five at €60, €300, for good.',
        because:
            'The invoice reads the job and leaves the price list alone. Rates agreed by phone are kept too. A job booked in December and invoiced in January still says €60.',
        picture: Holders('In January, after the price rise', [
          Holder('Price list', ['€72 a pallet']),
          Holder('October job', [
            '5 pallets at €60',
            '€300 in total',
          ], tone: Tone.good),
          Holder('October invoice', ['Reads the October job']),
        ]),
      ),
      Choice(
        'new-entry-per-price',
        'Never edit a price. Add a new one, and link each invoice to its own.',
        verdict: Verdict.costs,
        result: 'Right, with a list entry for every phone call.',
        because:
            'The October invoice still points at €60. But each agreed rate needs its own entry, and staff scroll past hundreds of prices that were used once.',
      ),
    ],
  ),
  takeaway:
      'Copy the agreed price onto the sale. A link to the price list shows the price of today.',
  limit:
      'A copy keeps mistakes too. If the rate was wrong, send a correction that names the old invoice, because the customer may have filed it.',
  alternative:
      'If every customer paid the list price, keeping past prices with their dates would give the same answer and store each price once.',
  why: [
    Explanation(
      'Is it bad to store the same price twice?',
      'These are two facts. One is what a pallet costs today, and the other is what the shop paid in October. They were equal for a while, and then one of them changed.',
    ),
    Explanation(
      'What else belongs on the invoice?',
      'Whatever the customer agreed to, and what an accountant may ask about: the description of the work, the date, the tax rate and the currency.',
    ),
    Explanation(
      'Do payment companies work like this?',
      'Stripe does. Once an invoice is final, most of it can no longer be changed. The amount of a saved price cannot be edited through its API either. You create a new price.',
    ),
  ],
  twist: Scene(
    id: 'reminder-to-old-office',
    story:
        "The toy shop moves to a new office. Its invoice from May is still unpaid and shows the old address. The broker wants to post a reminder with a copy of that invoice inside.",
    facts: [
      'The shop has entered its new address in its account.',
      "The shop's accountant filed the May invoice weeks ago.",
    ],
    question: 'Which address goes where?',
    choices: [
      Choice(
        'new-on-both',
        'The new address on the envelope, and on the invoice, which is updated to match.',
        verdict: Verdict.breaks,
        result: 'Two different May invoices now exist.',
        because:
            "The accountant's copy names the old office and yours names the new one. Neither side can show which was sent in May.",
      ),
      Choice(
        'old-on-both',
        'The old address on both, because the invoice is the agreed record.',
        verdict: Verdict.breaks,
        result: 'The reminder goes to an office they have left.',
        because:
            'The invoice says where the shop was in May. A letter posted today has to go to where the shop is now.',
      ),
      Choice(
        'new-outside-old-inside',
        'The new address on the envelope, and the May invoice as it was.',
        verdict: Verdict.fits,
        result: 'The letter arrives, and the papers match.',
        because:
            'The address in May is part of the record, so it was copied. The address for today is looked up in the account when the envelope is printed.',
      ),
      Choice(
        'cancel-and-reissue',
        'The new address on both, with May cancelled and a fresh invoice sent.',
        verdict: Verdict.costs,
        result: 'Everything is correct, and filed a second time.',
        because:
            "The accountant has to undo the May entry and book a new one. The sum has not changed, and the old address was true in May.",
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'four-lessons-back',
      story:
          "Noor buys ten lessons from a language tutor. The site notes the tutor's price, €20 a lesson. A 10% code brings the total down to €180. After six lessons she moves abroad and asks for the rest of her money back.",
      facts: [
        'The site promises to give back what unused lessons cost the student.',
        'Codes are edited and deleted all the time.',
        'The tutor raised her price to €25 a lesson last month.',
      ],
      question: 'Which number should the refund use?',
      choices: [
        Choice(
          'price-on-page',
          "The price on the tutor's page today, €25 a lesson.",
          verdict: Verdict.breaks,
          result: '€100 back, for lessons that cost her €72.',
          because:
              'Four times €25 is €100. That is what the next student pays, and Noor bought before the price went up.',
        ),
        Choice(
          'price-noted',
          'The price the site noted at the sale, €20 a lesson.',
          verdict: Verdict.breaks,
          result: '€80 back, for lessons that cost her €72.',
          because:
              'It was copied on the right day, but it is the price before her code. The copy has to hold the deal she got.',
        ),
        Choice(
          'share-of-total',
          'A tenth of her €180, saved with the package: €18 a lesson.',
          verdict: Verdict.fits,
          result: '€72 back, whatever changes later.',
          because:
              'Four times €18 is €72. A new price or a deleted code cannot reach a number that is stored with the sale.',
        ),
        Choice(
          'look-up-code',
          'The noted €20, less the discount of her code, looked up at the refund.',
          verdict: Verdict.costs,
          result: '€72 today. After an edit, some other amount.',
          because:
              'Every old refund now needs a code that marketing is free to change. Nobody may touch it while a package is open.',
          onlyIf: 'someone edits or deletes the code later',
        ),
      ],
    ),
    Scene(
      id: 'basket-from-march',
      story:
          'A theatre group copies the price into your basket when you add a ticket. In April a seat goes from £12 to £15. In June, people are still paying £12, from baskets they filled in March.',
      facts: [
        'The site promises a price only to people who have paid.',
        'Many families fill a basket over a week or two.',
      ],
      question: 'When should the price be copied?',
      choices: [
        Choice(
          'empty-after-a-day',
          'When a ticket is added, with every basket emptied after a day.',
          verdict: Verdict.costs,
          result: 'No more March prices. Families start again each day.',
          because:
              'An old price lasts a day at most. So does the basket of a family that needs a week to fill it.',
        ),
        Choice(
          'at-payment',
          'When they pay. Until then, the basket shows the price of the day.',
          verdict: Verdict.fits,
          result: 'June buyers pay £15. Paid orders keep their price.',
          because:
              'Nothing was agreed when the ticket went into the basket. If the price has changed since the last visit, say so on the page before they pay.',
        ),
        Choice(
          'price-never-copied',
          'Never. Baskets and orders both read the price of the day.',
          verdict: Verdict.breaks,
          result: 'A paid £12 order from March now says £15.',
          because:
              'The basket is right. The receipt of someone who paid before April is wrong from the day the price goes up.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Stripe: how invoicing works',
      'https://docs.stripe.com/invoicing/overview',
    ),
    Source(
      'Stripe: the invoice object',
      'https://docs.stripe.com/api/invoices/object',
    ),
    Source(
      'Stripe: manage products and prices',
      'https://docs.stripe.com/products-prices/manage-prices',
    ),
  ],
);
