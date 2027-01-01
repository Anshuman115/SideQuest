import '../concepts/networking.dart';
import '../concepts/security.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Your server', 'Name lookup', 'Inside'];

const pictureLinkToOurOwnNetwork = Quest(
  title: 'A mushroom photo full of passwords',
  domain: Domain.security,
  level: 3,
  concept: serverSideRequestForgery,
  related: [dnsResolution],
  scene: Scene(
    id: 'picture-link-to-our-own-network',
    story:
        'Mushroom growers post pictures in a forum by pasting a link. Your server downloads the picture and keeps a copy. One picture will not display. Opened as text, the file is a page from your own settings server, passwords included.',
    facts: [
      'The settings server answers any machine inside your network, with no login.',
      'Growers link to thousands of sites, and some of those redirect.',
      'Whoever owns a web name decides which address it leads to, and can change that at any moment.',
    ],
    question: 'What should the server do with a pasted link?',
    choices: [
      Choice(
        'read-the-link-text',
        'Refuse links that contain a private address, such as 10.0.0.5, or "localhost".',
        verdict: Verdict.breaks,
        result: 'The settings page is saved again.',
        because:
            'The link can hold an innocent name whose owner points it at 10.0.0.5. Nothing in the text shows that.',
        onlyIf: 'the link uses a name that leads inside',
      ),
      Choice(
        'check-then-download',
        'Look up the name, refuse non-public addresses, then hand the link to your HTTP library, which follows redirects.',
        verdict: Verdict.breaks,
        result: 'The check passes. The settings page is saved.',
        because:
            'The download looks the name up again and can get a new answer. A redirect leads to an address that nobody checked at all.',
        onlyIf: 'the second lookup or a redirect leads inside',
        picture: Messages(
          'If the owner changes the answer',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Where is pics.example?'),
            Signal(1, 0, '203.0.113.9'),
            Signal.note(0, 'Public, so go ahead'),
            Signal(0, 1, 'Where is pics.example?'),
            Signal(1, 0, '10.0.0.5', tone: Tone.bad),
            Signal(0, 2, 'Send me the picture', tone: Tone.bad),
            Signal(2, 0, 'Settings, passwords', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'connect-to-checked-address',
        'Look up the name once, refuse non-public addresses, connect to that address. Repeat for redirects.',
        verdict: Verdict.fits,
        result: 'Pictures load. Links that lead inside are refused.',
        because:
            'The address you checked is the address you connect to, so there is no second answer to be fooled by. Each redirect gets the same check before you follow it.',
        picture: Messages(
          'A picture site redirects to a bad name',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Where is pics.example?'),
            Signal(1, 0, '203.0.113.9'),
            Signal.note(0, 'Connects to 203.0.113.9'),
            Signal.note(0, 'Told to try hop.example'),
            Signal(0, 1, 'Where is hop.example?'),
            Signal(1, 0, '10.0.0.5'),
            Signal.note(0, 'Private, so it stops', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'ten-picture-sites',
        'Download only from ten large picture sites that you list by name, and follow no redirects.',
        verdict: Verdict.costs,
        result: 'Safe. Links to every other site stop working.',
        because:
            'None of the ten will point its name at your network. But growers link to thousands of sites, and must move those pictures first.',
      ),
    ],
  ),
  takeaway:
      'Before your server opens an address someone gave it, check where it really leads, at the moment you connect.',
  limit:
      'The list of private addresses is longer than it looks, and IPv6 can write an IPv4 address in its own way. Use a maintained library for the check.',
  alternative:
      'If growers are happy to upload the picture itself, let them. Then your server never opens an address for anyone, and there is nothing to check.',
  why: [
    Explanation(
      'Why does the server get in where a grower cannot?',
      'The firewall keeps strangers out, but your server is already inside. When it opens a link for someone, it lends them its place in the network.',
    ),
    Explanation(
      'What does someone look for in there?',
      'Admin pages without a login, and cloud keys. A machine at AWS can ask a fixed local address for its keys. The newer version of that service, once you require it, wants a separate request first, which a plain download cannot make.',
    ),
    Explanation(
      'Does https still work with a fixed address?',
      'Yes, if you keep the name. Connect to the checked address, but use the original name for the Host header and for TLS, which means SNI and the certificate check. Many HTTP libraries let you supply the address.',
    ),
    Explanation(
      'Would checking that it is a picture help?',
      'It would keep the settings page out of the forum. The request would still reach the settings server, and some internal addresses do something when they are opened.',
    ),
  ],
  twist: Scene(
    id: 'four-programs-open-links',
    story:
        'Your check works. Then a printed growers\' guide turns up with a page from the staff wiki in the middle. A program you bought makes these PDFs, and it had loaded an address that a grower embedded in a post.',
    facts: [
      'Four programs now open addresses that growers typed.',
      'You cannot change the code of the PDF program.',
      'About 60 internal services answer without a login.',
    ],
    question: 'How do you keep all four out of your network?',
    choices: [
      Choice(
        'shared-library',
        'Put your check in one library, and have every program use it.',
        verdict: Verdict.breaks,
        result: 'Three are safe. The PDF program is not.',
        because:
            'It loads addresses with its own code, which you cannot change. It will never call your library.',
      ),
      Choice(
        'scan-the-text-first',
        'Before making a PDF, look up every address in it and remove the non-public ones.',
        verdict: Verdict.breaks,
        result: 'A later answer or a redirect leads inside.',
        because:
            'You check an address and the program loads it some time later. It does its own lookup and follows its own redirects.',
        onlyIf: 'a name or a redirect changes where it leads',
      ),
      Choice(
        'machines-with-no-way-in',
        'Run them on separate machines that a firewall stops from reaching your network.',
        verdict: Verdict.fits,
        result: 'The wiki page fails to load, whichever program asks.',
        because:
            'The rule sits outside the programs, so it holds for code you cannot change. Your servers connect to them to hand over work. Some cloud firewalls do not block the address that hands out keys, so turn that off.',
      ),
      Choice(
        'login-on-every-service',
        'Add a login to all 60 internal services.',
        verdict: Verdict.costs,
        result: 'The wiki is closed, months from now.',
        because:
            'It is worth doing, because being inside should not be enough. But 60 services take months, and until each one is done the PDF program can still reach it.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'examiner-photo-address',
      story:
          'At a driving test centre, the examiner\'s page sends your server the full address of a candidate\'s photo, and the server fetches it. Someone edited that address and was shown the payroll.',
      facts: [
        'Every candidate photo is on one server inside your network, photos.internal.',
        'Payroll is on the same network, with no login.',
      ],
      question: 'How should the server get the photo?',
      choices: [
        Choice(
          'refuse-inside-addresses',
          'Refuse any address that leads inside your network.',
          verdict: Verdict.breaks,
          result: 'No photos at all.',
          because:
              'The payroll is out of reach, and so is every photo. The one place you do want to fetch from is inside.',
        ),
        Choice(
          'address-starts-with',
          'Fetch it only if the address starts with "http://photos.internal".',
          verdict: Verdict.breaks,
          result: 'The payroll can be fetched again.',
          because:
              'The name photos.internal.other.example starts that way too. Its owner can point it at the payroll.',
          onlyIf: 'someone uses a longer name that starts the same',
        ),
        Choice(
          'send-photo-number',
          'Have the page send a photo number. The server builds the address.',
          verdict: Verdict.fits,
          result: 'The server only ever asks the photo server.',
          because:
              'The page no longer says where to go. Accept digits only, and check that this examiner may see this candidate.',
        ),
        Choice(
          'browser-fetches-photo',
          'Put photos on a public server, with signed links that expire.',
          verdict: Verdict.costs,
          result: 'It works, with candidates\' faces on the internet.',
          because:
              'Your server fetches nothing, so it cannot be sent anywhere. In return you run a public server, and a leaked link shows a photo until it expires.',
        ),
      ],
    ),
    Scene(
      id: 'boat-calendar-link',
      story:
          'Boat owners paste a link to their own calendar, and your site fetches it every hour to block busy days. You check each link when it is pasted. In week three, one boat\'s calendar shows your staff rota.',
      facts: [
        'The link had led to a public address on the day it was pasted.',
        'The staff rota is only reachable from inside your network.',
        'Owners expect bookings to follow a calendar change within about an hour.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'recheck-every-night',
          'Check all the links again every night.',
          verdict: Verdict.breaks,
          result: 'The rota can show for most of a day.',
          because:
              'The owner can change where the name leads just after the nightly check. There are 23 more fetches before the next one.',
          onlyIf: 'the name changes between two checks',
        ),
        Choice(
          'staff-approve-links',
          'Have staff look at each link before it is accepted.',
          verdict: Verdict.breaks,
          result: 'Staff approve it. It changes in week three.',
          because:
              'On the first day there is nothing to see. The link led to a real calendar when they looked.',
        ),
        Choice(
          'check-each-fetch',
          'At every fetch, look up the address, check it, and connect to that one.',
          verdict: Verdict.fits,
          result: 'The week three fetch is refused.',
          because:
              'A link can be fine today and lead elsewhere tomorrow. The only answer that counts is the one you are about to use.',
        ),
        Choice(
          'owners-upload-calendar',
          'Drop the links. Owners upload a calendar file when it changes.',
          verdict: Verdict.costs,
          result: 'Safe, but old calendars let people book busy days.',
          because:
              'Your server opens nothing for anyone. But an owner who forgets to upload has an old calendar on your site, often for longer than an hour.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'OWASP: server-side request forgery prevention',
      'https://cheatsheetseries.owasp.org/cheatsheets/Server_Side_Request_Forgery_Prevention_Cheat_Sheet.html',
    ),
    Source(
      'AWS: use the instance metadata service',
      'https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/configuring-instance-metadata-service.html',
    ),
    Source(
      'AWS: what security groups do not filter',
      'https://docs.aws.amazon.com/vpc/latest/userguide/vpc-security-groups.html',
    ),
  ],
);
