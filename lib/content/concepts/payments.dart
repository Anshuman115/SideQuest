import '../concept.dart';

const authorizeAndCapture = Concept(
  id: 'authorize-and-capture',
  name: 'Authorize and capture',
  summary:
      'Have the bank set money aside when someone orders, then take it later, when you know what they owe.',
  how:
      'A bike shop holds €200 while it checks that the last bike is in stock. The buyer cannot spend that money elsewhere, but it has not left the account. The bike is there, so the shop takes the €200. This is called capture. If nobody captures it, the hold ends by itself.',
  avoid:
      'A hold ends after a set time, often 7 days for online card payments. By default, Stripe allows one capture per hold. Some ways to pay have no holds.',
);

const moneyInMinorUnits = Concept(
  id: 'money-in-minor-units',
  name: 'Money in minor units',
  summary:
      "Store an amount as a whole number of the currency's smallest unit, with the currency beside it.",
  how:
      'Save €12.50 as 1,250 and EUR. Adding such numbers never leaves a stray fraction. When a bill does not divide evenly, your code says who gets the leftover cent.',
  avoid:
      'A tax rate or an exchange rate is not an amount of money. Keep all its digits, because a rounded rate makes every sum built on it a little wrong.',
);

const doubleEntryLedger = Concept(
  id: 'double-entry-ledger',
  name: 'Double-entry ledger',
  summary:
      'Record each movement of money with where it came from and where it went, in amounts that cancel out.',
  how:
      "A player buys a €10 game from her wallet. The wallet loses €10, the studio gains €7 and the store gains €3. The lines add up to zero, or the save is refused. An account's balance is the sum of its lines. Saved lines are never edited.",
  avoid:
      "It cannot show a movement that was never saved, and it does not compare your books with the bank's. For a counter nobody disputes, it is too much work.",
);

const paymentRetrySchedule = Concept(
  id: 'payment-retry-schedule',
  name: 'Payment recovery',
  summary:
      "When a recurring payment is refused, use the bank's reason to decide whether to retry, wait or contact the customer.",
  how:
      "A news site's charge fails for lack of money, so it tries again in a few days. For a stolen card it stops, and asks for another one. The reader keeps access for a set time meanwhile. Billing teams call this dunning.",
  avoid:
      'Card networks limit repeat tries, and too many can look like fraud. Someone who stopped paying on purpose needs an easy way to leave.',
);

const priceSnapshot = Concept(
  id: 'price-snapshot',
  name: 'Snapshot at purchase',
  summary:
      'When a sale is agreed, copy its price, name and terms onto the order, so later changes cannot reach it.',
  how:
      'A hotel booking keeps the €90 rate and the cancellation terms the guest agreed to. Next month the room page says €120. The booking still says €90.',
  avoid:
      'Copy only what is part of the deal. A stock count or a page layout is not. A wrong copy needs a visible correction, because editing it hides the mistake.',
);
