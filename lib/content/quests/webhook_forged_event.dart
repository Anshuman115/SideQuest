import '../concepts/messaging.dart';
import '../concepts/reliability.dart';
import '../concepts/security.dart';
import '../picture.dart';
import '../quest.dart';

const webhookForgedEvent = Quest(
  title: 'Coins nobody paid for',
  domain: Domain.security,
  level: 2,
  concept: webhookSignatures,
  related: [atLeastOnceDelivery, idempotency],
  scene: Scene(
    id: 'webhook-forged-event',
    story:
        'A mobile game adds coins when the payment company sends your server a "paid" notice. One player has 80,000 coins and has never paid. The company has no record of those purchases.',
    facts: [
      'Anyone on the internet can send a request to the address that receives notices.',
      'Players can see their order number on the checkout screen.',
      'The company sometimes starts sending from new network addresses.',
    ],
    question: 'How does your server tell a real notice from a fake?',
    choices: [
      Choice(
        'order-exists',
        'Accept a notice only if its order number exists and is still unpaid.',
        verdict: Verdict.breaks,
        result: 'The player still gets free coins.',
        because:
            'They open checkout, read the order number, leave without paying and send "paid" for it themselves. That order does exist, and it is unpaid.',
        picture: Messages(
          'The player writes the notice',
          actors: ['Player', 'Server'],
          signals: [
            Signal(0, 1, 'Start checkout'),
            Signal(1, 0, 'Your order is 812'),
            Signal.note(0, 'Does not pay'),
            Signal(0, 1, '"Paid" for order 812', tone: Tone.bad),
            Signal.note(1, 'Adds the coins', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'hidden-address',
        'Move to a long random web address that only the company is told.',
        verdict: Verdict.breaks,
        result: 'Fakes stop until the address gets out.',
        because:
            'Knowing the address is now the only proof. It sits in logs, settings pages and screenshots, and anyone who reads it can pose as the company.',
        onlyIf: 'the new address leaks',
      ),
      Choice(
        'company-addresses-only',
        'Accept notices only from the company\'s published network addresses.',
        verdict: Verdict.costs,
        result: 'Most fakes stop. Real notices can get blocked later.',
        because:
            'Someone with their own account at that company may still send from those addresses. And when your copy of the list falls behind, players who paid get nothing.',
        onlyIf: 'the company sends from an address missing from your list',
      ),
      Choice(
        'check-signature',
        'Check a signature made with a secret you share with the company.',
        verdict: Verdict.fits,
        result: 'Fake notices are refused.',
        because:
            'A stranger can write any notice but cannot make the matching signature without the secret. Changing one character of a real notice breaks it too.',
        picture: Messages(
          'A real notice, then a made-up one',
          actors: ['Company', 'Server', 'Stranger'],
          signals: [
            Signal(0, 1, 'Order 812 paid, signed a7f'),
            Signal.note(1, 'a7f matches', tone: Tone.good),
            Signal(2, 1, 'Order 813 paid, signed a7f', tone: Tone.bad),
            Signal.note(1, 'No match, refused', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Before acting on a notice, check a signature only the real sender could make, over the exact bytes received.',
  limit:
      'It proves only that someone with the secret wrote it. A leaked secret lets fakes pass, and a real notice can still arrive twice.',
  alternative:
      'If a sender does not sign its notices, treat each one as a hint and ask the sender\'s API before giving anything.',
  why: [
    Explanation(
      'What is the signature, exactly?',
      'A short code computed from the message and the secret, often with a method called HMAC-SHA256. Your server computes it again from what arrived. If the two codes differ, the message or the secret is not the same.',
    ),
    Explanation(
      'What if someone copies a real, signed notice?',
      'Its signature still matches. Some senders, such as Stripe, also sign the time of sending, so you can refuse old notices. Stripe\'s libraries allow five minutes by default. With other senders, remember what you have handled, by an ID inside the signed body.',
    ),
    Explanation(
      'Why not compare the two codes with "=="?',
      'An ordinary comparison can stop at the first wrong character, and the tiny time difference can leak hints. Use the constant-time comparison in your language, or the company\'s own library.',
    ),
    Explanation(
      'Should you still filter by network address?',
      'Stripe advises both. The filter turns junk away early, and the signature shows who wrote the message. Keep the list updated automatically, or one day it blocks real notices.',
    ),
  ],
  twist: Scene(
    id: 'every-real-notice-refused',
    story:
        'You add the check, and now every real notice is refused too. The secret is correct. Your code gets each notice from the web framework already split into fields.',
    facts: [
      'The company signed the exact bytes it sent.',
      'The framework can also hand your code the request exactly as it arrived.',
    ],
    question: 'How do you get real notices through again?',
    choices: [
      Choice(
        'rebuild-text',
        'Join the fields back into text, in the company\'s order and spacing.',
        verdict: Verdict.breaks,
        result: 'Some real notices still fail.',
        because:
            'Spacing, field order and how 10.50 or a name like Zoë is written can all shift. The signature covers bytes, not meaning.',
        onlyIf: 'your text differs from theirs by one character',
        picture: Holders('The same notice, written twice', [
          Holder('Company sent', ['{"order":812,"sum":10.50}', 'Code a7f']),
          Holder('Your code rebuilt', [
            '{"order":812,"sum":10.5}',
            'Code 3c1',
          ], tone: Tone.bad),
        ]),
      ),
      Choice(
        'accept-and-log',
        'Let failed notices through for now, and log them to study.',
        verdict: Verdict.breaks,
        result: 'Fake notices work again.',
        because:
            'A check that lets failures through stops nobody. The player with 80,000 coins can carry on while you read logs.',
      ),
      Choice(
        'raw-body',
        'Check the signature on what arrived, before reading any field.',
        verdict: Verdict.fits,
        result: 'Real notices pass. Fakes are refused.',
        because:
            'You compute the code over the same bytes the company used, before anything has had a chance to rewrite them.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'gate-opened-at-night',
      story:
          'A farm gate opens when it receives a signed "open" message. At 2 am it opened on its own. The log shows last Tuesday\'s message arriving again, exactly as before.',
      facts: [
        'The signature covers the message and matches.',
        'A real message arrives within seconds of being sent.',
        'Two tractors can need the gate within one minute.',
      ],
      question: 'What stops an old message opening it again?',
      choices: [
        Choice(
          'encrypt-message',
          'Encrypt the message so that nobody can read it.',
          verdict: Verdict.breaks,
          result: 'The copy still opens the gate.',
          because:
              'Whoever copied it does not need to read it. The gate decrypts the old bytes as readily as it did the first time.',
        ),
        Choice(
          'unsigned-time',
          'Put a send time next to the signed message, and refuse ones over a minute old.',
          verdict: Verdict.breaks,
          result: 'The copy arrives with a fresh time.',
          because:
              'Nothing protects the new field, so it can say any time they like.',
          onlyIf: 'the person sending the copy edits the time',
        ),
        Choice(
          'signed-time-and-id',
          'Sign a send time and ID too. Refuse old or used ones.',
          verdict: Verdict.fits,
          result: 'The old message is refused.',
          because:
              'Its signed time cannot be made to look new. The ID stops a copy sent seconds later, while two real openings carry two IDs.',
        ),
      ],
    ),
    Scene(
      id: 'delivered-but-still-in-depot',
      story:
          'A shop takes "delivered" messages from 30 courier firms. Parcels still in Firm A\'s depot show as delivered. The messages passed the check and carry Firm A\'s name, but Firm A never sent them.',
      facts: [
        'All 30 firms sign with the same secret.',
        'Each message names the firm that sends it.',
      ],
      question: 'What stops one firm speaking for another?',
      choices: [
        Choice(
          'name-carries-parcel',
          'Check that the named firm really carries that parcel.',
          verdict: Verdict.breaks,
          result: 'Messages in Firm A\'s name still pass.',
          because:
              'Firm A does carry it. The name is only text, and any of the 30 firms can write it and sign.',
        ),
        Choice(
          'new-shared-secret',
          'Change the shared secret every month.',
          verdict: Verdict.breaks,
          result: 'The false messages start again.',
          because:
              'Whoever sent the false messages receives the next secret with everyone else.',
          onlyIf: 'the sender is one of the firms or their staff',
        ),
        Choice(
          'secret-per-firm',
          'Give each firm its own secret, and check with the named firm\'s.',
          verdict: Verdict.fits,
          result: 'Only Firm A can speak as Firm A.',
          because:
              'A passing check now tells you which firm wrote the message. If one secret leaks, you replace one and the other 29 carry on.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Stripe: verify webhook signatures',
      'https://docs.stripe.com/webhooks',
    ),
    Source(
      'GitHub: validating webhook deliveries',
      'https://docs.github.com/en/webhooks/using-webhooks/validating-webhook-deliveries',
    ),
  ],
);
