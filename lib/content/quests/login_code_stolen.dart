import '../concepts/security.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Your app', 'Bank', 'Torch app'];

const loginCodeStolen = Quest(
  title: 'The login that went elsewhere',
  domain: Domain.security,
  level: 2,
  concept: oauth2Authorization,
  scene: Scene(
    id: 'login-code-stolen',
    story:
        'Arjun connects your budgeting app to his bank. He approves on the bank\'s page, but your app says "Login failed". Someone else is now reading his statements. A torch app on his phone had signed up to open the same links as yours.',
    facts: [
      'The bank returns a one-time code in a link like budgetapp://done.',
      'Whoever has the code can swap it for a token that reads statements.',
      'Anyone can download your app and read everything built into it.',
    ],
    question: 'How do you make a stolen code useless?',
    choices: [
      Choice(
        'password-in-app',
        'Build a password into the app, and require it with the code.',
        verdict: Verdict.breaks,
        result: 'The torch app sends the same password.',
        because:
            'The password is in every copy of your app. Its makers read it out of the download once, and it works for every user.',
        picture: Messages(
          'The password was read out of your app',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Log in'),
            Signal(1, 2, 'Code, by the shared link'),
            Signal(2, 1, 'Code and password'),
            Signal(1, 2, "Token for Arjun's bank", tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'thirty-second-code',
        'Make each code expire after 30 seconds.',
        verdict: Verdict.breaks,
        result: 'The torch app swaps it at once.',
        because:
            'A program does not need 30 seconds. It sends the code to the bank the moment the link arrives.',
      ),
      Choice(
        'random-value-returned',
        'Send a random value with the login, and check that it comes back.',
        verdict: Verdict.breaks,
        result: 'The torch app still gets a token.',
        because:
            'Your app does that check on links it receives. The torch app never passes the link on. It takes the code straight to the bank.',
      ),
      Choice(
        'hash-first-secret-later',
        'Start each login with the hash of a new secret, and swap with the secret.',
        verdict: Verdict.fits,
        result: 'The stolen code is refused.',
        because:
            'The bank remembers the hash for this code. Only the sender of the matching secret may swap it, and the secret never travelled in a link.',
        picture: Messages(
          'The torch app gets the code and nothing else',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Log in, hash of secret'),
            Signal(1, 2, 'Code, by the shared link'),
            Signal(2, 1, 'Code, but no secret'),
            Signal(1, 2, 'Refused', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Tie each login code to a secret held only by the app that started that login.',
  limit:
      "A bad app can start a login of its own in your app's name, with its own secret, and then catch the code for it.",
  alternative:
      'If your own server makes the swap, it can also hold a password that no download reveals. Use that as well as the hash, not instead.',
  why: [
    Explanation(
      'Why can another app open your links?',
      'A private link name such as budgetapp:// has no proven owner. Where the phone lets two apps declare the same one, the code can reach either.',
    ),
    Explanation(
      'Does this method have a name?',
      'PKCE, said like "pixy". The app makes a new random secret for every login. It sends the hash first and the secret later, and the bank checks that they match.',
    ),
    Explanation(
      'Why send a hash and not the secret?',
      'The first request goes through the browser and can end up in logs. Someone who finds a hash there cannot work backwards to the secret.',
    ),
  ],
  twist: Scene(
    id: 'torch-app-starts-login',
    story:
        "The torch app gets bolder. It starts its own login in your app's name, with its own secret. Arjun's browser opens the bank's real page, and he approves. The torch app waits for the code.",
    facts: [
      "Your app's ID at the bank is not secret.",
      'Your company runs the website budget.example.',
    ],
    question: 'How do you keep this code from the torch app?',
    choices: [
      Choice(
        'longer-secret',
        'Rename your link to one no other app would pick by accident, like example.budget.login://.',
        verdict: Verdict.breaks,
        result: 'The torch app claims the new name too.',
        because:
            'The name is inside your app for anyone to read, and nobody has to prove they own it.',
        onlyIf: 'the torch app is updated with the new name',
      ),
      Choice(
        'hide-app-id',
        "Scramble your app's ID inside the app so nobody can copy it.",
        verdict: Verdict.breaks,
        result: 'The torch app copies the ID anyway.',
        because:
            'Your app has to send the real ID to the bank at every login. Anyone can watch one login on their own phone.',
      ),
      Choice(
        'verified-web-link',
        'Have the bank return codes only to a web link proven to be yours.',
        verdict: Verdict.fits,
        result: 'The code lands in your app, not theirs.',
        because:
            'The phone asks your website which app may open the link, and the torch app cannot change the answer. The bank stops using the old link.',
        picture: Messages(
          'The code follows the proven link',
          actors: _actors,
          signals: [
            Signal(2, 1, 'Log in as your app'),
            Signal.note(1, 'Arjun approves'),
            Signal(1, 0, 'Code, to your web link', tone: Tone.good),
            Signal.note(0, 'Did not ask. Drops it'),
          ],
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'swap-without-secret-accepted',
      story:
          'Your team added the secret-and-hash step to every login. A tester takes a fresh code from one such login, swaps it without sending any secret, and receives a token.',
      facts: [
        'Your app always sends both the hash and the secret.',
        'You run the login server.',
      ],
      question: 'What do you fix?',
      choices: [
        Choice(
          'force-app-update',
          'Refuse any login that does not send a hash.',
          verdict: Verdict.breaks,
          result: "The tester's swap still works.",
          because:
              "The tester's login did send a hash. It is the swap that never asks for the secret.",
        ),
        Choice(
          'shorter-code-life',
          'Cut the life of a code to 30 seconds.',
          verdict: Verdict.breaks,
          result: 'A quick thief still gets a token.',
          because:
              'The server still accepts a swap with no secret. A script can make that swap within a second.',
        ),
        Choice(
          'server-insists-on-secret',
          'Refuse any swap that lacks the matching secret.',
          verdict: Verdict.fits,
          result: 'The swap is refused.',
          because:
              'Only the server can insist. A check that is skipped when the secret is missing protects nobody, because the thief leaves it out.',
        ),
      ],
    ),
    Scene(
      id: 'open-source-desktop-login',
      story:
          "A feed supplier's desktop program signs farmers in through their browser, and already sends the hash of a secret first. It made that secret once, at install, and keeps it in a file.",
      facts: [
        'Everyone who uses the shared office computer can read that file.',
        'Other software there may catch the reply that carries the code.',
      ],
      question: 'How do you protect the code?',
      choices: [
        Choice(
          'secret-in-official-builds',
          'Move the file to a hidden folder with an odd name.',
          verdict: Verdict.breaks,
          result: 'The secret can still be read.',
          because:
              'Hiding a file does not change who may open it. The same secret stays good for every later login.',
        ),
        Choice(
          'random-port',
          'Listen on a different random port for each login.',
          verdict: Verdict.breaks,
          result: 'Software that watches the ports still catches it.',
          because:
              'A new port only makes the thief look first. With the secret from the file, the caught code still works.',
          onlyIf: 'the other software finds the port in time',
        ),
        Choice(
          'new-secret-per-login',
          'Make a new secret for every login, and never save it.',
          verdict: Verdict.fits,
          result: 'A caught code is refused.',
          because:
              'The secret in the file now opens nothing. Each login has its own, held only by the running program.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'RFC 7636: Proof Key for Code Exchange',
      'https://www.rfc-editor.org/rfc/rfc7636',
    ),
    Source(
      'RFC 8252: OAuth 2.0 for Native Apps',
      'https://www.rfc-editor.org/rfc/rfc8252',
    ),
  ],
);
