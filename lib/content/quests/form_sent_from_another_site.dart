import '../concepts/security.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Photo page', 'Browser', 'Your site'];

const formSentFromAnotherSite = Quest(
  title: "Four members, one stranger's email",
  domain: Domain.security,
  level: 2,
  concept: requestForgery,
  related: [outputEncoding, webhookSignatures],
  scene: Scene(
    id: 'form-sent-from-another-site',
    story:
        'Four choir members now have the same stranger\'s email on their accounts. The log says each made the change, signed in, at home. None remembers it. All four had opened a concert photo page on another website that evening.',
    facts: [
      'Your login cookie is marked SameSite=None, so forms on other sites carry it.',
      'After payment, the bank\'s page posts a form back to your site, where members expect to be signed in.',
      'The email change is an ordinary form.',
    ],
    question: 'How does your site refuse these changes?',
    choices: [
      Choice(
        'post-only',
        'Accept the change only from a posted form, never from a link.',
        verdict: Verdict.breaks,
        result: 'The photo page posts a form. Emails still change.',
        because:
            'A page may hold a hidden form that posts to any other site. The browser sends it and adds the cookie.',
        picture: Messages(
          'A member opens the photo page',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Page with a hidden form'),
            Signal(1, 2, 'New email, with cookie', tone: Tone.bad),
            Signal.note(2, 'The cookie is valid'),
            Signal.note(2, 'Saves the new email', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'secret-in-form',
        'Put a secret in your own form, and refuse changes without it.',
        verdict: Verdict.fits,
        result: 'The change is refused. Real ones work.',
        because:
            'The browser adds the cookie by itself, but it does not add the secret. The photo page can send a form to your site and cannot read what your pages contain.',
        picture: Messages(
          'The same visit, with a secret in your form',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Page with a hidden form'),
            Signal(1, 2, 'New email, with cookie'),
            Signal.note(2, 'The cookie is valid'),
            Signal.note(2, 'No secret, so refused', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'cors-own-site-only',
        'Allow only your own site in the server\'s cross-origin (CORS) settings.',
        verdict: Verdict.breaks,
        result: 'Emails still change.',
        because:
            'Those settings decide which sites may read your answers. The photo page does not need the answer. Its form has arrived and done its work.',
      ),
      Choice(
        'same-site-cookie',
        'Mark the cookie SameSite=Lax, so forms other sites post arrive without it.',
        verdict: Verdict.costs,
        result: 'The change fails. Paying members return to a login page.',
        because:
            'The browser holds the cookie back from every form another site posts. The bank\'s form is one of those, so it arrives as if nobody were signed in.',
      ),
    ],
  ),
  takeaway:
      'A cookie shows whose browser sent a request. To know your own page sent it, ask for something only that page had.',
  limit:
      'If a stranger\'s script runs inside your own page, it can read the secret and send a perfect form. Close that hole first.',
  alternative:
      'Browsers from 2023 on send a Sec-Fetch-Site header, which says whether another site sent the request. You can refuse on that. Older browsers leave it out, so check Origin there.',
  why: [
    Explanation(
      'What makes a good secret?',
      'A long random value, tied to this member\'s login and checked by the server. Most web frameworks can make and check one for you. It is usually called a CSRF token.',
    ),
    Explanation(
      'What if the cookie has no SameSite setting?',
      'Browsers differ. Chrome treats it as Lax, but for two minutes after the cookie is set, forms from other sites may still carry it. OWASP says Firefox and Safari do not default to Lax. Always set it yourself.',
    ),
    Explanation(
      'What about the form the bank posts?',
      'It has no secret either. Skip the check for that one address, and trust the message for another reason, such as the bank\'s signature.',
    ),
    Explanation(
      'Why not ask for the password as well?',
      'For an email change, you should consider it. Another site cannot fill it in. Asking before every small change would wear people out, so the secret covers the rest.',
    ),
  ],
  twist: Scene(
    id: 'leave-concert-link',
    story:
        'The bank now sends members back with a normal link, so you also mark the cookie SameSite=Lax. A week later, 12 singers have dropped out of the Christmas concert without knowing. Each had clicked a link in another site\'s forum.',
    facts: [
      'Leaving a concert is a plain link: /concerts/9/leave.',
      'Lax keeps the cookie from forms other sites post, but sends it when someone follows a link.',
      'Members open reminder links from web mail and expect to be signed in.',
    ],
    question: 'What do you change?',
    choices: [
      Choice(
        'popup-before-leaving',
        'Show "Leave this concert?" in a pop-up before following the link.',
        verdict: Verdict.breaks,
        result: 'The forum link still drops singers.',
        because:
            'The pop-up belongs to your page. Someone who clicks in the forum never sees that page and goes straight to the address that does the work.',
      ),
      Choice(
        'strict-cookie',
        'Mark the cookie SameSite=Strict, so links elsewhere arrive without it.',
        verdict: Verdict.costs,
        result: 'Forum links fail. Reminder links ask for a login.',
        because:
            'Strict makes no exception for links. The reminder in web mail is a link on another site too, so members arrive signed out.',
      ),
      Choice(
        'leaving-needs-a-form',
        'Make leaving a form with the secret. Let links only show pages.',
        verdict: Verdict.fits,
        result: 'The forum link opens a page. Nobody leaves.',
        because:
            'Following a link should never change anything. Lax and the secret both guard forms, and this action had slipped past them by being a link.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'boat-owner-pages',
      story:
          'A boat rental site marks its cookie SameSite=Strict and adds no other check. Still, hirers who look at one owner\'s page find their bookings cancelled.',
      facts: [
        'Hirers sign in and cancel with forms at www.boats.example. Owners have pages such as anna.boats.example.',
        'Owners write their own HTML and scripts on those pages.',
        'Browsers count both addresses as one site.',
        'About 300 owners have their page address painted on their boats.',
      ],
      question: 'How do you stop owner pages cancelling bookings?',
      choices: [
        Choice(
          'secret-in-cancel-form',
          'Require a secret that only the booking page contains.',
          verdict: Verdict.fits,
          result: 'The cancel request lacks it and is refused.',
          because:
              'Anna\'s page may send requests to www, but the browser does not let it read pages there. They are one site but two origins. Also stop owner pages from framing yours.',
        ),
        Choice(
          'refuse-other-sites',
          'Refuse any request the browser marks as sent from another site.',
          verdict: Verdict.breaks,
          result: 'Bookings are still cancelled.',
          because:
              'To the browser, Anna\'s page is on the same site. Her request is marked that way, and your rule lets it through.',
        ),
        Choice(
          'separate-domain-for-owners',
          'Move owner pages to a different domain, such as boat-pages.example.',
          verdict: Verdict.costs,
          result: 'Strict works. 300 boats still show the old address.',
          because:
              'The owner pages become another site, so their requests arrive without the cookie. You move 300 pages, and keep the painted addresses forwarding for years.',
        ),
      ],
    ),
    Scene(
      id: 'grow-room-controller',
      story:
          'A security checklist says every change must carry a secret from a form. Your mushroom growers\' controllers change temperatures through an API. Adding the secret means one extra request before each change, over weak farm links.',
      facts: [
        'Each of the 5,000 controllers runs your own program, with no browser.',
        'The program adds the grower\'s key to a header in each request.',
        'The API ignores cookies.',
      ],
      question: 'What do you do about the checklist?',
      choices: [
        Choice(
          'fetch-secret-first',
          'Follow it. Fetch a secret before each change and send it along.',
          verdict: Verdict.costs,
          result: 'Twice the requests, and no attack stopped.',
          because:
              'The secret guards against a browser that adds a login by itself. These controllers have no browser, so the extra trip buys nothing.',
        ),
        Choice(
          'require-own-page',
          'Refuse any change whose Origin header is not your own website.',
          verdict: Verdict.breaks,
          result: 'All 5,000 controllers stop working.',
          because:
              'Browsers fill in that header. Your program is not a web page and sends none, so each real change is refused.',
        ),
        Choice(
          'explain-key-header',
          'Leave it out, and write down why: the program adds the key itself.',
          verdict: Verdict.fits,
          result: 'One request per change, as safe as before.',
          because:
              'Another website can make a browser send your cookies. It cannot make anything send this key, because it does not have the key.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'OWASP: cross-site request forgery prevention',
      'https://cheatsheetseries.owasp.org/cheatsheets/Cross-Site_Request_Forgery_Prevention_Cheat_Sheet.html',
    ),
    Source(
      'MDN: Set-Cookie and SameSite',
      'https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Set-Cookie',
    ),
    Source(
      'MDN: cross-origin resource sharing',
      'https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/CORS',
    ),
  ],
);
