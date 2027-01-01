import '../concepts/networking.dart';
import '../picture.dart';
import '../quest.dart';

const dnsMoveOldAddress = Quest(
  title: 'Moved, but still visited',
  domain: Domain.networking,
  level: 1,
  concept: dnsResolution,
  related: [connectionDraining],
  scene: Scene(
    id: 'dns-move-old-address',
    story:
        'A dance school moved its website to a new server an hour ago and changed the address record. Most parents reach the new site. Some still reach the old server, and classes they book there are lost.',
    facts: [
      'The record says it may be remembered for 24 hours.',
      'The old server is still running, and you control both servers.',
    ],
    question: 'How do you stop losing bookings today?',
    choices: [
      Choice(
        'short-lifetime-now',
        "Change the record's lifetime to one minute.",
        verdict: Verdict.breaks,
        result: 'The same parents still reach the old server.',
        because:
            'Their internet provider saved the old address for 24 hours. It will not ask again until then, so it never sees your change.',
        picture: Messages(
          'The ISP does not ask again yet',
          actors: ['Parent', 'ISP', 'Your DNS'],
          signals: [
            Signal.note(2, 'Lifetime now 1 minute'),
            Signal(0, 1, 'Where is the school?'),
            Signal.note(1, 'Saved answer still valid', tone: Tone.bad),
            Signal(1, 0, 'The old address', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'switch-old-off',
        'Switch the old server off, so browsers look up the new address.',
        verdict: Verdict.breaks,
        result: 'Those parents see an error page.',
        because:
            'Looking it up again returns the same saved address until its 24 hours are over.',
      ),
      Choice(
        'ask-to-restart',
        'Email parents to restart their browsers and phones.',
        verdict: Verdict.breaks,
        result: 'Some still reach the old server.',
        because:
            "A restart clears the phone's memory. It does not clear the internet provider's, which answers the next lookup.",
        onlyIf: 'their internet provider still holds the old address',
      ),
      Choice(
        'forward-from-old',
        'Have the old server pass every request to the new one.',
        verdict: Verdict.fits,
        result: 'Every booking arrives, from either address.',
        because:
            'Parents holding the old address still find a working door. Keep it open for the rest of the 24 hours.',
        picture: Messages(
          'A parent who still has the old address',
          actors: ['Parent', 'Old server', 'New server'],
          signals: [
            Signal(0, 1, 'Book a class'),
            Signal(1, 2, 'Pass it on', tone: Tone.good),
            Signal(2, 1, 'Booked'),
            Signal(1, 0, 'Booked', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Saved copies of an address outlive the change. Keep the old address working until the longest one expires.',
  limit:
      'Some programs and providers keep an address longer than you asked. Watch the old server, and switch it off once visits stop.',
  alternative:
      'If the name points at a load balancer or proxy that stays put, you can change the servers behind it and the address never moves.',
  why: [
    Explanation(
      'What is that lifetime?',
      'It is called TTL, time to live. Each record carries one, and whoever looks the name up may reuse the answer for that long without asking again.',
    ),
    Explanation(
      'Why not redirect from the old server?',
      'A redirect to the same name sends the browser to the same saved address, so it comes straight back. The old server has to do the work or pass it on.',
    ),
    Explanation(
      'Which lifetime counts after a change?',
      'The one the record had when it was fetched. A copy fetched at 9:00 with a 24 hour lifetime can be used until 9:00 the next day, whatever you change in between.',
    ),
    Explanation(
      'Why not keep it short all the time?',
      "You can. More lookups reach your DNS service, and visitors wait for a fresh one more often. Five minutes is Cloudflare's automatic setting.",
    ),
  ],
  twist: Scene(
    id: 'plan-the-payment-move',
    story:
        'Next Friday at 22:00 the payment page moves to a new server. Its record still has the 24 hour lifetime. This time you want visitors on the new server within minutes.',
    question: 'When do you change the lifetime?',
    choices: [
      Choice(
        'five-to-ten',
        'Lower it to five minutes at 21:55 on Friday.',
        verdict: Verdict.breaks,
        result: 'Some visitors use the old server into Saturday evening.',
        because:
            'A copy fetched at 21:54 still carries 24 hours. The five minutes applies only to lookups made after the change.',
        onlyIf: 'someone looked the name up shortly before 21:55',
      ),
      Choice(
        'after-the-move',
        'Move first, then lower it once the new server works.',
        verdict: Verdict.breaks,
        result: 'Some visitors take a day to move.',
        because:
            'Anyone who looked up the name before the move keeps the old address for up to 24 hours.',
      ),
      Choice(
        'two-days-before',
        'Lower it to five minutes on Wednesday night, then move.',
        verdict: Verdict.fits,
        result: 'Nearly everyone moves within five minutes.',
        because:
            'By Friday, every copy made under the 24 hour rule has expired. The copies still around last five minutes at most.',
        picture: Bars(
          'Hours after the change on Wednesday night',
          unit: 'hours',
          bars: [
            Bar('Old 24 hour copies run out', 0, 24),
            Bar('Only 5 minute copies', 24, 48, tone: Tone.good),
          ],
          limit: Limit('The move', 48),
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'label-printer-never-asked',
      story:
          'A warehouse moved its order server a week ago, and the old one still runs. Everything uses the new one except a label printing program, which has not been restarted in months.',
      facts: [
        "The record's lifetime was five minutes.",
        "The program looks up the server's name once, when it starts.",
      ],
      question: 'How do you free the old server?',
      choices: [
        Choice(
          'wait-another-week',
          'Wait another week for the old address to expire.',
          verdict: Verdict.breaks,
          result: 'The program still uses the old server.',
          because:
              'The five minutes ran out long ago. The program keeps its own copy and never asks again.',
        ),
        Choice(
          'thirty-second-lifetime',
          "Restart it, and lower the record's lifetime to 30 seconds.",
          verdict: Verdict.costs,
          result: 'It moves now. The next move leaves it behind again.',
          because:
              'The restart does all the work today. A shorter lifetime cannot help a program that looks the name up only at start.',
        ),
        Choice(
          'restart-and-look-again',
          'Restart it, and make it look the name up on every reconnect.',
          verdict: Verdict.fits,
          result: 'It moves now, and can follow the next move too.',
          because:
              'It held the address in its own memory, where no record change could reach. Next time, switching off the old server drops the connection, and it looks the name up again.',
        ),
      ],
    ),
    Scene(
      id: 'results-day-standby',
      story:
          "A school's exam results site has a standby server in another building. If the main server fails on results day, visitors should reach the standby within minutes. The record's lifetime is 24 hours.",
      facts: [
        'Changing the record is your only way to move visitors.',
        'The results date is known months ahead.',
      ],
      question: 'What is your plan?',
      choices: [
        Choice(
          'lower-when-it-fails',
          'If the server fails, lower the lifetime and point at the standby.',
          verdict: Verdict.breaks,
          result: 'Many visitors stay on the dead server.',
          because:
              'They already hold its address for up to 24 hours. The new lifetime reaches them only after that ends.',
        ),
        Choice(
          'keep-refreshing',
          'If it fails, point at the standby and ask people to refresh.',
          verdict: Verdict.breaks,
          result: 'They keep reaching the dead server.',
          because:
              'A refresh asks the same internet provider, which still holds the old address.',
        ),
        Choice(
          'lower-days-before',
          'Set it to one minute days ahead, and switch only on failure.',
          verdict: Verdict.fits,
          result: 'Most visitors can move within minutes.',
          because:
              'By results day, saved copies last a minute, so a change spreads quickly. This has to be done before anything fails.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'RFC 1034: DNS record lifetimes',
      'https://www.rfc-editor.org/rfc/rfc1034#section-3.6',
    ),
    Source(
      'Cloudflare: Time to Live (TTL)',
      'https://developers.cloudflare.com/dns/manage-dns-records/reference/ttl/',
    ),
  ],
);
