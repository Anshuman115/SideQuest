import '../concepts/payments.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Site', 'Bank'];

const cardDeclinedOnRenewal = Quest(
  title: 'Eighty declined on the first',
  domain: Domain.payments,
  level: 2,
  concept: paymentRetrySchedule,
  related: [retriesAndBackoff],
  scene: Scene(
    id: 'card-declined-on-renewal',
    story:
        'A crowdfunding site charges 2,000 monthly backers on the 1st. This month 80 cards are declined. The site tries each one five times within an hour, then drops the backer. The next day, dozens of backers write that they never meant to leave.',
    facts: [
      'What the banks said: 50 short of money, 20 reported lost, 10 could not be reached.',
      'Most people who are short of money can pay within two weeks.',
    ],
    question: 'What should happen after a decline?',
    choices: [
      Choice(
        'daily-for-everyone',
        'Try every card once a day for two weeks, then drop the backer.',
        verdict: Verdict.breaks,
        result: '20 people are dropped after 14 useless tries.',
        because:
            'A card that is reported lost stays refused, and nobody told its owner. Card networks limit repeat tries as well. Stripe recommends eight at most.',
        picture: Messages(
          'One of the 20 lost cards',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Charge'),
            Signal(1, 0, 'No, reported lost', tone: Tone.bad),
            Signal.note(0, 'Waits a day'),
            Signal(0, 1, 'Charge'),
            Signal(1, 0, 'No, reported lost', tone: Tone.bad),
            Signal.note(0, 'Tries 12 more times'),
            Signal.note(0, 'Drops the backer', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'new-card-for-most',
        'Retry the unreachable banks tomorrow, and ask everyone else for a new card.',
        verdict: Verdict.costs,
        result: '50 people are asked to replace a working card.',
        because:
            'Most of those cards would have paid within two weeks. Some people will find another one, and some will see the email as a good moment to stop.',
      ),
      Choice(
        'retry-all-but-lost',
        'Ask for a new card where one was lost, and retry the others over two weeks.',
        verdict: Verdict.fits,
        result: 'Most of the 50 pay. The 20 are asked today.',
        because:
            'An empty account can fill up, and a bank that was down comes back. A lost card stays lost, so a retry is wasted there and an email can help.',
        picture: Messages(
          'One of the 50, whose wages arrive on the 5th',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Charge'),
            Signal(1, 0, 'No, short of money'),
            Signal.note(0, 'Waits until the 6th'),
            Signal(0, 1, 'Charge'),
            Signal(1, 0, 'Paid', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      "Let the bank's reason pick the next step: try the card again later, or ask the person for another one.",
  limit:
      'It works for people who still want to pay. Someone who blocked the payment on purpose needs a cancel button, and more tries will only annoy them.',
  alternative:
      'With 20 customers in all, phone whoever was declined. Some payment companies also offer retries that pick the day for you.',
  why: [
    Explanation(
      'Why stop at a few tries?',
      'Banks can take many tries on one card for fraud, and then refuse good payments too. A few tries, days apart, give an account time to fill up.',
    ),
    Explanation(
      'Do you tell someone their card is reported lost?',
      'No. Say that the payment did not go through, and ask for another card. Stripe advises against passing that reason on. You cannot be sure who is reading.',
    ),
    Explanation(
      'What if the bank has already sent a new card?',
      'Card networks can pass the new details on to the payment company, and the saved card keeps working. That depends on the bank and the country, so ask anyway.',
    ),
    Explanation(
      'Do they stay backers during those two weeks?',
      'Decide that before the first decline. Keeping a name on the list costs almost nothing. If you send something each month, decide whether it waits for the money.',
    ),
  ],
  twist: Scene(
    id: 'declined-without-a-reason',
    story:
        'Next month, 40 of the declines come back with no reason. The banks say "declined" and will explain it only to the person who owns the card.',
    facts: [
      'Last year, about half of such cards worked again within two weeks.',
      'The other half never did.',
      "Backers get the month's reward only if they have paid by the 10th.",
    ],
    question: 'What do you do with these 40?',
    choices: [
      Choice(
        'new-card-for-forty',
        'Ask all 40 for a new card today, and stop using the old one.',
        verdict: Verdict.costs,
        result: 'About 20 people replace a card that would have worked.',
        because:
            'You treat every unknown as the bad kind. Backers who ignore the email are lost, even when their card is fine again on day 3.',
      ),
      Choice(
        'retry-then-write',
        'Try again on days 3, 7 and 14, then write to whoever is left.',
        verdict: Verdict.costs,
        result: "20 or more people miss this month's reward.",
        because:
            'The 20 whose cards recover are never bothered. The other 20 first hear of the problem on day 14, when the 10th has already passed.',
      ),
      Choice(
        'write-and-retry',
        'Write to all 40 today, and try again on days 3, 7 and 14.',
        verdict: Verdict.fits,
        result: 'About 20 pay on a retry. The rest know today.',
        because:
            'You cannot learn the reason, but the backer can. A short note asks them to call the bank or change the card, and there is still time before the 10th.',
      ),
      Choice(
        'hourly-until-answer',
        'Try every hour until the banks accept or give a reason.',
        verdict: Verdict.breaks,
        result: "The banks refuse your other backers' payments too.",
        because:
            'Two weeks of that is 336 tries on one card. More tries do not make a bank explain itself.',
        onlyIf: 'the banks take the repeated tries for fraud',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'cardholder-must-confirm',
      story:
          'A tutoring site renews lesson plans at night with saved cards. For 30 students the bank answers "cardholder must confirm". The site has tried eight times in two weeks, always with that answer. When the same students buy a book on the site, their cards work.',
      question: 'What should the site do after that answer?',
      choices: [
        Choice(
          'try-in-daytime',
          'Try again in the afternoon, when the students are awake.',
          verdict: Verdict.breaks,
          result: 'The same answer, twelve hours later.',
          because:
              'The bank wants the student to approve the payment. A charge your server starts on its own gives them no place to do it.',
        ),
        Choice(
          'different-card',
          'Ask each of the 30 students to save a different card.',
          verdict: Verdict.breaks,
          result: 'A new card, and the same answer next month.',
          because:
              'Nothing was wrong with the first card. It works when the student is there.',
          onlyIf: "the new card's bank also asks for confirmation",
        ),
        Choice(
          'link-to-confirm',
          'Send a link where the student opens this bill and approves it.',
          verdict: Verdict.fits,
          result: 'The student approves, and the plan goes on.',
          because:
              'The student is now on the page when the bank asks. That is the one difference between the night job and the book.',
        ),
        Choice(
          'transfer-each-month',
          'Move the 30 students to a bank transfer they make every month.',
          verdict: Verdict.costs,
          result: 'It gets paid when they remember.',
          because:
              'They approve each transfer as they make it, so nothing fails at night. In return, 30 people have a monthly chore, and someone has to match the transfers.',
        ),
      ],
    ),
    Scene(
      id: 'wages-on-the-tenth',
      story:
          'A garage lets drivers pay for big repairs in monthly parts, taken from their bank account on the 1st. For Dario it fails almost every month. The garage tries again until it works. He always pays, and he is angry about it.',
      facts: [
        'His bank charges him €8 for each failed try.',
        'His wages arrive on the 10th.',
      ],
      question: 'What should the garage change?',
      choices: [
        Choice(
          'every-three-days',
          'Try on the 1st, then every three days until it goes through.',
          verdict: Verdict.breaks,
          result: 'He pays €24 in fees before his wages arrive.',
          because:
              'The tries on the 1st, the 4th and the 7th all fail. Three times €8 is €24, every month.',
          onlyIf: 'his account stays empty until the 10th',
        ),
        Choice(
          'second-try-on-twelfth',
          'Keep the 1st, and try only once more, on the 12th.',
          verdict: Verdict.costs,
          result: 'The garage is paid. He loses €8 each month.',
          because:
              'The second try is well timed. The first one fails almost every month, and you know that before you send it.',
        ),
        Choice(
          'collect-on-twelfth',
          'Agree with him to take the payment on the 12th instead.',
          verdict: Verdict.fits,
          result: 'One try a month, and no fees.',
          because:
              'The money has been there for two days by then. The garage waits 11 days longer, once, and stops annoying a man who always pays.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Stripe: card declines and retries',
      'https://docs.stripe.com/declines/card',
    ),
    Source(
      'Stripe: automatic retries and hard declines',
      'https://docs.stripe.com/billing/revenue-recovery/smart-retries',
    ),
    Source(
      'Stripe: how saved cards are updated',
      'https://docs.stripe.com/payments/cards/overview',
    ),
    Source('Stripe: decline codes', 'https://docs.stripe.com/declines/codes'),
  ],
);
