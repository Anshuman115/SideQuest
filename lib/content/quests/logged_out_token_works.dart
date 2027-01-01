import '../concepts/security.dart';
import '../picture.dart';
import '../quest.dart';

const loggedOutTokenWorks = Quest(
  title: 'Logged out, still inside',
  domain: Domain.security,
  level: 1,
  concept: jwtTokens,
  related: [oauth2Authorization],
  scene: Scene(
    id: 'logged-out-token-works',
    story:
        'A thief snatches Meera\'s unlocked phone at a bus stop. From her laptop she taps "Log out of all devices". Two hours later, the thief is still messaging her friends from your app, asking for money.',
    facts: [
      'Requests carry a signed token, valid 8 hours. Servers check signature and expiry only.',
      'A logout may take 5 minutes to work, but not hours.',
      '60,000 people are active at once, sending 20,000 requests a second.',
      'The login database can take 1,000 more lookups a second.',
    ],
    question: 'How do you make logout work?',
    choices: [
      Choice(
        'delete-token-on-phone',
        'Have the server tell her phone to delete its token.',
        verdict: Verdict.breaks,
        result: 'The thief keeps a working token.',
        because:
            'Deleting is a request to a device you no longer control. If the token has been copied, or the message never arrives, nothing changes.',
        onlyIf: 'the thief copies the token or blocks the message',
        picture: Messages(
          'If the thief copied the token first',
          actors: ['Server', 'Her phone', 'Thief'],
          signals: [
            Signal(1, 2, 'Token copied off'),
            Signal(0, 1, 'Delete your token'),
            Signal.note(1, 'Deletes it'),
            Signal(2, 0, 'Send message, token', tone: Tone.bad),
            Signal(0, 2, 'Sent', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'longer-secret',
        'Make her choose a new, longer password.',
        verdict: Verdict.breaks,
        result: "The thief's token still passes every check.",
        because:
            'Requests carry the token, not the password. Servers check its signature and expiry, and neither changes with a new password.',
      ),
      Choice(
        'check-every-request',
        "Keep each user's last logout time in a new fast store, and refuse older tokens.",
        verdict: Verdict.costs,
        result: 'Cut off at once, for 20,000 lookups a second.',
        because:
            'Every request now depends on a new store. If it fails, you refuse everyone or let thieves in. The rule allowed 5 minutes, so this buys speed nobody asked for.',
      ),
      Choice(
        'short-token-checked-renewal',
        'Make tokens last 5 minutes, and check the database before renewing one.',
        verdict: Verdict.fits,
        result: 'The thief is out within 5 minutes.',
        because:
            'Normal requests still need no lookup. Only renewals do: 60,000 people once every 300 seconds is 200 a second.',
        picture: Messages(
          "The thief's next renewal",
          actors: ['Laptop', 'Server', 'Thief'],
          signals: [
            Signal(0, 1, 'Log out everywhere'),
            Signal.note(1, 'Marks every login dead'),
            Signal.note(2, 'Token: 5 min at most'),
            Signal(2, 1, 'Renew my token'),
            Signal(1, 2, 'Refused', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'A signed token works until it expires. Keep its life short, and check the login at every renewal.',
  limit:
      'For up to 5 minutes the stolen token still works. All Meera can do is wait.',
  alternative:
      'If a stolen login can do little harm, as in an app for guitar chords, longer tokens are fine and the login server has less to do.',
  why: [
    Explanation(
      'Why did logout change nothing?',
      'A signed token carries its own proof. The server checks the signature and the expiry time and asks nobody. Logout changed a record that the server never read.',
    ),
    Explanation(
      'What renews the token?',
      'A second, longer-lived token that the app keeps, usually called a refresh token. It goes only to the login server, which checks the database before handing out a new short one.',
    ),
    Explanation(
      'Will people have to log in every 5 minutes?',
      'No. The app renews in the background and nobody sees it. A person notices only when a renewal is refused, and then the login screen appears.',
    ),
  ],
  twist: Scene(
    id: 'payments-after-logout',
    story:
        'Your app adds a wallet. Now the rule is stricter: after an owner logs out everywhere, not one more payment may leave the account.',
    facts: [
      'Payments arrive at 20 a second.',
      '60,000 people are active, sending 20,000 requests a second.',
      'The login database has room for 800 more lookups a second.',
    ],
    question: 'How do you protect payments?',
    choices: [
      Choice(
        'fresh-token-for-payments',
        'For payments, accept only tokens issued in the last minute.',
        verdict: Verdict.breaks,
        result: 'A payment can still leave after logout.',
        because:
            'A token issued seconds before the logout is fresh enough to pass. The gap is smaller, not gone.',
        onlyIf: "the thief's token is under a minute old when he pays",
      ),
      Choice(
        'five-second-tokens',
        'Make every token last 5 seconds.',
        verdict: Verdict.breaks,
        result: 'The login database is flooded with renewals.',
        because:
            '60,000 people renewing every 5 seconds is 12,000 lookups a second, with room for 800. And 5 seconds is still a gap.',
      ),
      Choice(
        'check-on-payments',
        'Look up the login in the database for each payment, not for other requests.',
        verdict: Verdict.fits,
        result: 'Every payment sent after logout is refused.',
        because:
            'The database is asked at the moment of each payment, which costs 20 lookups a second. Everything else stays as it was.',
        picture: Bars(
          'Extra lookups a second',
          unit: 'lookups',
          bars: [
            Bar.amount('Check payments only', 20, tone: Tone.good),
            Bar.amount('5 second tokens', 12000, tone: Tone.bad),
          ],
          limit: Limit('Room left', 800),
        ),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'dismissed-cleaner-door-pass',
      story:
          "A cleaning firm's phone app holds a signed pass, valid 30 days, that opens client offices. Doors check the signature themselves. A man dismissed on Monday lets himself in on Thursday.",
      facts: [
        'Office internet drops often, and doors must still open then.',
        "After a dismissal, that person's pass may keep working until the end of the day.",
        'Staff phones are online every morning, and all cleaning ends by 10 at night.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'door-asks-server',
          'Have each door ask your server before it opens.',
          verdict: Verdict.breaks,
          result: 'Cleaners stand locked out when the internet drops.',
          because:
              'It does stop the dismissed man. It also ties every door to an office connection that often drops.',
        ),
        Choice(
          'one-day-pass',
          'End each pass at midnight, and renew it each morning for current staff.',
          verdict: Verdict.fits,
          result: 'His pass dies on Monday at midnight.',
          because:
              'Doors keep working offline, and the employment check happens once a day, when the phone has a connection.',
        ),
        Choice(
          'app-deletes-pass',
          'Have the app delete the pass when someone is dismissed.',
          verdict: Verdict.breaks,
          result: 'He keeps a working pass.',
          because:
              'The order to delete has to reach his phone, and he decides when that phone is online.',
          onlyIf: 'he keeps mobile data off after being dismissed',
        ),
      ],
    ),
    Scene(
      id: 'removed-admin-still-clicking',
      story:
          "A school's admin panel holds pupils' records. A staff member was removed for misusing it, and kept reading for another hour, until her signed token expired.",
      facts: [
        'A removal must take effect immediately.',
        '15 staff use the panel, about 2 requests a second.',
        'Its database is nearly idle.',
      ],
      question: 'How should a removal work from now on?',
      choices: [
        Choice(
          'account-check-every-request',
          'Look up the account in the database on every request.',
          verdict: Verdict.fits,
          result: "A removed person's next click is refused.",
          because:
              '2 lookups a second is nothing here, and there is no window left for an old token.',
        ),
        Choice(
          'five-minute-admin-tokens',
          'Cut tokens to 5 minutes and check accounts at renewal.',
          verdict: Verdict.breaks,
          result: 'A removed person gets up to 5 more minutes.',
          because:
              'Short tokens are for apps that cannot afford a lookup on every request. This one can, and the school wants removal at once.',
        ),
        Choice(
          'change-signing-key',
          'Change the signing key each time somebody is removed.',
          verdict: Verdict.costs,
          result: 'The person is out, and so is everyone else.',
          because:
              'Every token signed with the old key stops working. The other 14 have to log in again each time.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'RFC 7009: token revocation, implementation note',
      'https://www.rfc-editor.org/rfc/rfc7009#section-3',
    ),
  ],
);
