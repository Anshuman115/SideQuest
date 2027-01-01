import '../concepts/security.dart';
import '../picture.dart';
import '../quest.dart';

const commentThatActsLikeCode = Quest(
  title: 'Everything relisted at £1',
  domain: Domain.security,
  level: 2,
  concept: outputEncoding,
  related: [parameterizedQueries, requestForgery],
  scene: Scene(
    id: 'comment-that-acts-like-code',
    story:
        'On a stamp collectors\' site, everyone who opens listing 40 finds their own stamps offered for £1 a minute later. The only new thing on that page is a comment that looks empty.',
    facts: [
      'A comment goes into the page exactly as it was typed.',
      'Members write things like "worth < £5 here but > £20 abroad".',
      'Comments are also printed in a monthly catalogue.',
      'HTML has a code that browsers draw as <, without treating it as the start of a tag.',
    ],
    question: 'What stops a comment acting on its readers\' accounts?',
    choices: [
      Choice(
        'delete-between-brackets',
        'When a comment is saved, delete everything between < and >.',
        verdict: Verdict.breaks,
        result: '"Worth £20 abroad." The £5 is gone.',
        because:
            'The rule cannot tell a price from code, so it changes what members say. Code can also arrive in forms that a home-made rule does not expect.',
      ),
      Choice(
        'hide-login-cookie',
        'Hide the login cookie from any script in the page.',
        verdict: Verdict.breaks,
        result: 'Stamps are still relisted at £1.',
        because:
            'The script never needed to read the cookie. It sends the request from inside your page, and the browser attaches the cookie by itself.',
        picture: Messages(
          'A reader opens listing 40, cookie hidden',
          actors: ['Browser', 'Your site'],
          signals: [
            Signal(0, 1, 'Show listing 40'),
            Signal(1, 0, 'Page with the empty comment'),
            Signal.note(0, 'Runs the script in it', tone: Tone.bad),
            Signal(0, 1, 'Set price £1, cookie attached'),
            Signal.note(1, 'Cookie is valid. Price is £1', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'encode-when-saving',
        'When a comment is saved, swap < and other special characters for HTML codes.',
        verdict: Verdict.costs,
        result: 'New comments are safe. The catalogue prints codes for <.',
        because:
            'The stored comment is now web page text, so the catalogue program has to turn every code back. Comments saved earlier, like the empty one, still need converting.',
        picture: Holders('One comment, codes swapped in when saved', [
          Holder('Stored', ['worth [code for <] £5 here']),
          Holder('Reader sees', ['worth < £5 here'], tone: Tone.good),
          Holder('Catalogue prints', [
            'worth [code for <] £5 here',
          ], tone: Tone.bad),
        ]),
      ),
      Choice(
        'encode-when-showing',
        'When a page shows a comment, swap < and other special characters for HTML codes.',
        verdict: Verdict.fits,
        result: 'Readers see the comment\'s text. Nothing runs.',
        because:
            'The browser is told to draw a < and never starts reading code. The stored comment stays as typed, so the catalogue prints it correctly.',
        picture: Holders('One comment, codes swapped in by the web page', [
          Holder('Stored', ['worth < £5 here']),
          Holder('Sent to browser', [
            'worth [code for <] £5 here',
          ], tone: Tone.good),
          Holder('Reader sees', ['worth < £5 here'], tone: Tone.good),
          Holder('Catalogue prints', ['worth < £5 here'], tone: Tone.good),
        ]),
      ),
    ],
  ),
  takeaway:
      'Store text as people typed it. Encode it when it goes into a page, using the rules of that exact spot.',
  limit:
      'These codes work for text between tags. Inside a script or a style they do not protect you, so keep people\'s text out of those places.',
  alternative:
      'If code in the browser adds the comment to the page, set it with textContent. It is treated as text from the start, and there is nothing to encode.',
  why: [
    Explanation(
      'How can a comment change a price?',
      'The browser gets one page and cannot tell which parts you wrote and which a member wrote. A script inside a comment runs as if it were yours, with the reader\'s login.',
    ),
    Explanation(
      'Does your web framework already do this?',
      'Probably. Most encode every value they show unless told otherwise. Look for the places where someone told it otherwise, such as dangerouslySetInnerHTML in React.',
    ),
    Explanation(
      'Would a content security policy stop it?',
      'Often. It tells the browser which scripts may run. OWASP calls it an extra layer on top of encoding. One mistake in the policy can let scripts through again.',
    ),
    Explanation(
      'What if you encode twice?',
      'Then readers see the code itself where a < should be. If that shows up on your site, some text is probably encoded once when saved and again when shown.',
    ),
  ],
  twist: Scene(
    id: 'seller-description-formatting',
    story:
        'Comments are safe. Then sellers complain about their item descriptions, which now show <b> and <li> on screen where they used to show bold words and lists.',
    facts: [
      'Sellers paste descriptions, formatting included, from a word processor.',
      'They need bold, lists and paragraphs, and nothing else.',
      'Code can also hide in the attributes of ordinary tags.',
    ],
    question: 'How do you show formatted descriptions safely?',
    choices: [
      Choice(
        'remove-script-tags',
        'Remove every script tag, and show the rest as formatting.',
        verdict: Verdict.breaks,
        result: 'A description can still run code.',
        because:
            'Script tags are one place for code out of many. A list of what to remove has to name them all.',
        onlyIf: 'someone puts code in another tag\'s attributes',
      ),
      Choice(
        'maintained-cleaner',
        'Run it through a maintained HTML cleaner that keeps those tags and no attributes.',
        verdict: Verdict.fits,
        result: 'Bold and lists return. Everything else is dropped.',
        because:
            'The cleaner reads the HTML like a browser does and keeps only what is on your short list. DOMPurify is one that OWASP recommends. Keep it updated.',
      ),
      Choice(
        'stars-for-bold',
        'Have sellers type *bold* and - for lists, which you turn into HTML.',
        verdict: Verdict.costs,
        result: 'Safe, but pasted formatting is lost.',
        because:
            'You encode the text first and then add only tags you wrote. Every seller has to learn the marks and redo their old descriptions by hand.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'failed-login-page',
      story:
          'On a mushroom farm\'s order site, every public page shows customers\' text safely. One morning all prices drop to zero. The change came from the manager\'s own login, just after she opened the "failed logins" page.',
      facts: [
        'That page lists the exact name typed at each failed login.',
        'Only staff can open it, from the farm\'s own network.',
        'Staff use the exact names to spot someone trying many accounts.',
      ],
      question: 'What should change?',
      choices: [
        Choice(
          'office-computer-only',
          'Let only the manager\'s own computer open that page.',
          verdict: Verdict.breaks,
          result: 'Her computer opens it, and prices drop again.',
          because:
              'The stranger never opened the page. Their text got there through the public login form, and it runs in the browser of whoever reads it.',
        ),
        Choice(
          'encode-on-staff-page',
          'Encode the names when the staff page shows them.',
          verdict: Verdict.fits,
          result: 'She reads the odd name. Nothing runs.',
          because:
              'A page for staff can still show text from strangers. What counts is who typed the text, and this text came from anyone who could reach the login form.',
        ),
        Choice(
          'stop-recording-names',
          'Stop recording the names, and show only how many logins failed.',
          verdict: Verdict.costs,
          result: 'Safe, and staff lose their clue.',
          because:
              'There is no strange text left to show. Forty failures on forty accounts now look the same as one person failing forty times.',
        ),
      ],
    ),
    Scene(
      id: 'family-site-link',
      story:
          'A genealogy site lets members add a link to their own website. The address is encoded when the page is built. Yet people who click one member\'s link find their family tree set to public.',
      facts: [
        'A link can hold code to run in place of a web address.',
        'A browser turns HTML codes back into characters before it follows a link.',
        'Members link to about 6,000 different websites.',
      ],
      question: 'How do you make these links safe to click?',
      choices: [
        Choice(
          'encode-every-character',
          'Encode every character of the address, and not only the special ones.',
          verdict: Verdict.breaks,
          result: 'The same click has the same effect.',
          because:
              'The encoding keeps the address inside the link, and it did that already. The browser undoes it and finds the same code to run.',
        ),
        Choice(
          'only-web-addresses',
          'Accept only addresses that begin with https:// or http://.',
          verdict: Verdict.fits,
          result: 'A click can only open a web page.',
          because:
              'The trouble is the kind of address, which encoding never looks at. You still encode it when building the page, so it cannot break out of the link.',
        ),
        Choice(
          'approve-each-website',
          'Allow a link only after staff approve its website.',
          verdict: Verdict.costs,
          result: 'Safe. Staff have 6,000 websites to visit.',
          because:
              'A person would spot code where an address should be. New members wait days for a check that one line of code could do.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'OWASP: cross-site scripting prevention',
      'https://cheatsheetseries.owasp.org/cheatsheets/Cross_Site_Scripting_Prevention_Cheat_Sheet.html',
    ),
    Source(
      'MDN: Set-Cookie and HttpOnly',
      'https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Set-Cookie',
    ),
    Source(
      'MDN: links that hold code',
      'https://developer.mozilla.org/en-US/docs/Web/URI/Reference/Schemes/javascript',
    ),
  ],
);
