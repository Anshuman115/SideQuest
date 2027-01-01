import '../concepts/caching.dart';
import '../concepts/networking.dart';
import '../concepts/scalability.dart';
import '../concepts/security.dart';
import '../picture.dart';
import '../quest.dart';

const floodFromEverywhere = Quest(
  title: 'Full cable, idle server',
  domain: Domain.security,
  level: 2,
  concept: ddosProtection,
  related: [rateLimiting, cdn, dnsResolution],
  scene: Scene(
    id: 'flood-from-everywhere',
    story:
        "At nine a museum's ticket site stops loading, for everyone. You get in through a separate maintenance line. The server is nearly asleep: 5% CPU, and fewer requests than on a quiet Monday. Nothing was changed this week.",
    facts: [
      'The cable to the server carries 1 Gbit a second. 40 Gbit a second is being sent to its address.',
      'It comes from 90,000 machines around the world.',
      'Your hosting company can give the server a new address within minutes.',
    ],
    question: 'What gets visitors back in?',
    choices: [
      Choice(
        'block-at-the-server',
        "Load the 90,000 addresses into the server's firewall and block them.",
        verdict: Verdict.breaks,
        result: 'The page still does not load.',
        because:
            'The firewall drops what it sees, but it stands at the far end of the cable. The visitors were lost before it, in the queue to get in.',
        picture: Bars(
          'What reaches your firewall',
          unit: 'Gbit/s',
          bars: [
            Bar.amount('Sent to your address', 40, tone: Tone.bad),
            Bar.amount('Seen by your firewall', 1),
          ],
          limit: Limit('What the cable carries', 1),
        ),
      ),
      Choice(
        'new-address-only',
        'Take a new address from the hosting company, and point the site at it.',
        verdict: Verdict.breaks,
        result: 'Visitors return, and then the flood does.',
        because:
            "The site's name has to lead visitors to the new address, so it leads the attacker there too.",
        onlyIf: 'the attacker looks up the name again',
      ),
      Choice(
        'host-drops-the-address',
        "Have the hosting company drop everything sent to the server's address.",
        verdict: Verdict.breaks,
        result: 'The cable is empty, and so is the site.',
        because:
            "Visitors use that address too, so they are dropped with the rest. It protects the host's other customers.",
      ),
      Choice(
        'large-filter-in-front',
        'Point the site at a large filtering company, and move the server to a new address.',
        verdict: Verdict.fits,
        result: 'The flood ends at the filter. Tickets sell again.',
        because:
            'The company takes in the 40 Gbit with room to spare and drops the junk. Real requests go on to the new address, which the site\'s name does not show. The host drops the old one.',
        picture: Messages(
          'The same flood, stopped before your cable',
          actors: ['Flood', 'Visitor', 'Filter', 'Server'],
          signals: [
            Signal(0, 2, '40 Gbit a second'),
            Signal.note(2, 'Drops it', tone: Tone.good),
            Signal(1, 2, 'Ticket page, please'),
            Signal(2, 3, 'Ticket page, please'),
            Signal(3, 2, 'The page'),
            Signal(2, 1, 'The page', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'When a flood is bigger than your line, it has to be stopped before the line, by someone with more room.',
  limit:
      'A filter easily drops junk. Machines that ask for real pages at a normal pace are harder to spot, and each request it passes on costs your server work.',
  alternative:
      'If the line has room and a single caller sends far too much, a limit on your own server is enough and costs nothing extra.',
  why: [
    Explanation(
      'Can the server do nothing about it?',
      'With 40 Gbit pushed at a 1 Gbit cable, about 39 of every 40 packets are lost on the way. Your firewall never gets the chance to pick the right ones.',
    ),
    Explanation(
      'How does the filtering company survive it?',
      'Large ones have many sites that all announce the same address. The 90,000 machines end up at different sites, so each site gets a part. Ask what size of flood your contract covers.',
    ),
    Explanation(
      'Why does the server need a new address?',
      'The attacker knows the old one. Traffic sent straight to it skips the filter. Once you have moved, the hosting company can drop everything still sent there, and your cable stays clear.',
    ),
    Explanation(
      'Should the server still accept anyone?',
      'No. Let it accept only traffic from the filtering company that also proves it was sent for your account. The company has other customers, and an attacker can be one of them.',
    ),
  ],
  twist: Scene(
    id: 'keen-readers-of-the-catalogue',
    story:
        'The filter holds. Two weeks later the site crawls again, with the cable nearly empty. 20,000 machines are searching the museum\'s catalogue, each time for a different random word.',
    facts: [
      '3,000 searches arrive each second. Your database manages 500.',
      'Each machine searches about once in seven seconds, like a keen visitor.',
      'The machines are hacked cameras and home routers.',
    ],
    question: 'What should the filter do with searches?',
    choices: [
      Choice(
        'ten-a-minute-each',
        'Allow each address 10 searches a minute, and refuse the rest.',
        verdict: Verdict.breaks,
        result: 'All 3,000 a second still get through.',
        because:
            'Each machine makes about 9 a minute. Even a limit of 5 lets in 1,667 a second, and it starts to refuse keen visitors.',
        picture: Bars(
          'Searches that reach the database each second',
          unit: 'searches',
          bars: [
            Bar.amount('No limit', 3000, tone: Tone.bad),
            Bar.amount('10 a minute each', 3000, tone: Tone.bad),
            Bar.amount('5 a minute each', 1667, tone: Tone.bad),
          ],
          limit: Limit('What the database manages', 500),
        ),
      ),
      Choice(
        'keep-search-results',
        'Keep a copy of each result page, and answer repeated searches from it.',
        verdict: Verdict.breaks,
        result: 'Hardly a search is repeated.',
        because:
            'Saved copies help when many people ask for the same thing. Random words are nearly always new, so the database still does the work.',
      ),
      Choice(
        'is-it-a-browser',
        "Have each new visitor's browser solve a small task before the first search.",
        verdict: Verdict.fits,
        result: 'The cameras fail, and visitors can search.',
        because:
            'A browser does the task by itself, usually without a click. The program on the cameras only sends searches, so it fails. Keep watching, since some attackers do run real browsers.',
      ),
      Choice(
        'search-closed-for-now',
        'Refuse all searches until the attack is over, and leave the rest open.',
        verdict: Verdict.costs,
        result: 'Tickets sell. Nobody can search.',
        because:
            'The database gets its rest. The attacker now decides how long the catalogue stays closed.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'new-address-lasted-three-days',
      story:
          'A roofing company puts a filtering company in front of its quote page and gives the server a new, secret address. Three days later the server\'s cable is full again. The filtering company\'s graph shows a calm day.',
      facts: [
        'Anyone can ask for a quote. The same server emails it to them.',
        'A received email usually shows the address of the server that sent it.',
      ],
      question: 'What do you do?',
      choices: [
        Choice(
          'quotes-on-the-page-only',
          'Stop the emails, show quotes only on the page, then move to another address.',
          verdict: Verdict.costs,
          result: 'The leak is closed. Customers get no email.',
          because:
              'Nothing carries the new address outside any more. But people compare roofers for days, and your quote is no longer in their mailbox.',
        ),
        Choice(
          'yet-another-address',
          'Move the server to another new address tonight.',
          verdict: Verdict.breaks,
          result: 'Quiet for a few days, then full again.',
          because:
              'The flood stays behind at the old address. The next quote email carries the new one.',
          onlyIf: 'the attacker asks for another quote',
        ),
        Choice(
          'accept-filter-only',
          'Have the server refuse everything that the filter did not send.',
          verdict: Verdict.breaks,
          result: 'The cable is as full as before.',
          because:
              'The server refuses the flood after it has come through the cable. The rule is worth having, but it does not make room.',
        ),
        Choice(
          'mail-from-elsewhere',
          'Send the emails through a mail company, then move to another address.',
          verdict: Verdict.fits,
          result: 'Customers get their quote, without your address.',
          because:
              "The email shows the mail company's address instead. Send one to yourself and read its hidden lines, because some companies pass yours on. Look through your DNS records for the address too.",
        ),
      ],
    ),
    Scene(
      id: 'tills-lose-the-order-server',
      story:
          'A catering company keeps its order server in its office across town. During a big concert, 200 food tills at the arena lose contact with it. The internet line into the office is full, mostly with replies from time servers around the world. Nobody there ever asked them anything.',
      facts: [
        'The line carries 1 Gbit a second. 6 Gbit a second is being sent to it.',
        'The replies use UDP. The tills use TCP, with a protocol of their own.',
        "The internet company's own network has room for far more than that.",
        "Each till has the server's address typed into its settings.",
      ],
      question: 'Where do you stop it?',
      choices: [
        Choice(
          'office-router',
          "At the office's own router, with a rule that drops those replies.",
          verdict: Verdict.breaks,
          result: 'The router drops it. The line stays full.',
          because:
              'The router stands at the office end of the line. The replies have used up the space by the time it drops them.',
        ),
        Choice(
          'website-filter',
          'At a company that filters websites, placed in front of the order server.',
          verdict: Verdict.breaks,
          result: 'The tills cannot order at all.',
          because:
              'That service passes on web requests, and the tills speak something else. The flood also still pours into the office line.',
        ),
        Choice(
          'internet-company-drops-replies',
          'At the internet company, which drops those replies before your line.',
          verdict: Verdict.fits,
          result: 'The line clears, and the tills are back.',
          because:
              'Its network has room for the 6 Gbit. The rule matches UDP from time servers, and the tills use neither.',
        ),
        Choice(
          'move-the-order-server',
          'Nowhere. Give the order server an address the attacker does not know.',
          verdict: Verdict.costs,
          result: '200 tills to change during the concert.',
          because:
              'Your line clears once the internet company stops delivering the old address. It stays clear until someone finds the new one.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'RFC 4732: denial-of-service considerations',
      'https://www.rfc-editor.org/rfc/rfc4732.html#section-4.4.2.1',
    ),
    Source(
      'Cloudflare: protect your origin server',
      'https://developers.cloudflare.com/fundamentals/security/protect-your-origin-server/',
    ),
    Source(
      'Cloudflare: browser challenges',
      'https://developers.cloudflare.com/cloudflare-challenges/',
    ),
  ],
);
