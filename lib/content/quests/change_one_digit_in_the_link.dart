import '../concepts/databases.dart';
import '../concepts/security.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Browser', 'Server', 'Database'];

const changeOneDigitInTheLink = Quest(
  title: "A stranger's alarm panel",
  domain: Domain.security,
  level: 1,
  concept: objectAuthorization,
  related: [idGeneration],
  scene: Scene(
    id: 'change-one-digit-in-the-link',
    story:
        'Ilmar buys a house and signs in to read his property inspector\'s report, at /reports/5121. He mistypes the link as 5112. Up comes another family\'s house, with a photo of where the alarm panel is.',
    facts: [
      'Every report page first checks that the visitor is signed in.',
      'Each report has one buyer and one inspector.',
      'Buyers sometimes paste a report link into a house forum, without meaning to share the report.',
    ],
    question: 'What keeps other buyers out of report 5112?',
    choices: [
      Choice(
        'long-random-link',
        'Replace the report number in the link with a long random one.',
        verdict: Verdict.breaks,
        result: 'Any signed-in buyer with the link can open it.',
        because:
            'Nobody can mistype their way in now. But some links end up in forums, and the server still asks no more than whether the visitor is signed in.',
        onlyIf: 'another buyer finds a posted link',
        picture: Messages(
          'If Ilmar finds a posted link',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Report k7Qx..., Ilmar'),
            Signal.note(1, 'Ilmar is signed in'),
            Signal(1, 2, 'Find report k7Qx...'),
            Signal(2, 1, "Another family's report"),
            Signal(1, 0, 'Alarm panel photo', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'show-only-own-links',
        'On the "My reports" page, list only the buyer\'s own reports.',
        verdict: Verdict.breaks,
        result: 'Typing 5112 still opens it.',
        because:
            'Ilmar never used that page. He asked for a report by its number, and the server gave it to him.',
      ),
      Choice(
        'load-only-if-theirs',
        'Load a report only if this visitor is its buyer or its inspector.',
        verdict: Verdict.fits,
        result: 'Ilmar sees "Not found". His own report opens.',
        because:
            'The server asks the database for report 5112 belonging to Ilmar. There is none. It makes no difference how he came by the number.',
        picture: Messages(
          'Ilmar mistypes his link',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Report 5112, Ilmar'),
            Signal.note(1, 'Ilmar is signed in'),
            Signal(1, 2, '5112, if Ilmar is on it'),
            Signal(2, 1, 'Nothing', tone: Tone.good),
            Signal(1, 0, 'Not found', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'password-again',
        'Ask for the password again before showing any report.',
        verdict: Verdict.breaks,
        result: 'Ilmar types his password and sees the house.',
        because:
            'It proves again that he is Ilmar. Nobody doubted that. The server never asked whether report 5112 is his.',
      ),
    ],
  ),
  takeaway:
      'Being signed in tells you who someone is. For each record they ask for, check that it is theirs to see.',
  limit:
      'It guards only the routes that have it. If the PDF download has its own lookup without the check, 5112 is open again there.',
  alternative:
      'If anyone holding the link should get in, as with a shared photo album, a long random link is the permission. Give it an end date and a way to cancel it.',
  why: [
    Explanation(
      'Why "Not found" and not "Forbidden"?',
      '"Forbidden" tells a stranger that report 5112 exists. The HTTP standard allows a server to answer 404 when it wants to hide that.',
    ),
    Explanation(
      'Are random links worth having as well?',
      'Yes. OWASP recommends hard-to-guess IDs together with the check. If one route forgets the check, a stranger still has to find a valid ID.',
    ),
    Explanation(
      'Where in the code should the check live?',
      'In the lookup itself: find the report with this number whose buyer or inspector is this person. Then the server never loads a report it should not show.',
    ),
    Explanation(
      'How do you test for it?',
      'Make two buyers. Sign in as the first and ask for everything that belongs to the second: read, change, delete, export. Each one should fail.',
    ),
  ],
  twist: Scene(
    id: 'delete-photo-two-numbers',
    story:
        'Reports are safe now. Inspectors can delete blurred photos from their own reports. One morning, photo 88417 is gone from a report by Farid. The log shows another inspector deleted it.',
    facts: [
      'The delete request carries a report number and a photo number.',
      'The server checks that the inspector wrote that report, then deletes that photo.',
      'Photo numbers are printed in every report.',
      'Inspectors delete about 200 blurred photos a day.',
    ],
    question: 'How should the server handle a delete request?',
    choices: [
      Choice(
        'hide-other-photos',
        'Show the delete button only on photos in the inspector\'s own report.',
        verdict: Verdict.breaks,
        result: 'Other inspectors\' photos can still be deleted.',
        because:
            'The button decides what the page offers. The request can carry any photo number that someone types into it.',
        onlyIf: 'someone sends a request without using the button',
      ),
      Choice(
        'follow-photo-to-report',
        'Look up which report holds that photo, and check who wrote it.',
        verdict: Verdict.fits,
        result: 'Farid\'s photo stays. Own photos still go.',
        because:
            'The server was checking one record and deleting another. Now the record it checks is found from the photo it is about to delete.',
      ),
      Choice(
        'random-photo-numbers',
        'Give each photo a long random number instead of 88417.',
        verdict: Verdict.breaks,
        result: 'Another inspector can still delete Farid\'s photos.',
        because:
            'The numbers cannot be guessed, but they are printed in every report. An inspector can copy one from there.',
        onlyIf: 'an inspector copies a number from someone\'s report',
      ),
      Choice(
        'office-deletes-photos',
        'Let only the office delete photos, when an inspector asks.',
        verdict: Verdict.costs,
        result: 'Farid\'s photos are safe. The office gets 200 requests daily.',
        because:
            'A person now looks at whose photo it is. At a minute each, that is over three hours of work a day.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'boat-booking-cancelled',
      story:
          'Six boat hirers arrive at the harbour to find their bookings cancelled. The log shows one customer\'s phone sent all six requests. Each request carried the right customer number for its booking.',
      facts: [
        'The app sends a booking number and a customer number.',
        'The server cancels if that booking belongs to that customer number.',
        'About 90 people cancel each day, often within an hour of sailing.',
      ],
      question: 'What should the server do with a cancel request?',
      choices: [
        Choice(
          'customer-from-login',
          'Take the customer from the login, and ignore the number sent.',
          verdict: Verdict.fits,
          result: 'Only your own bookings can be cancelled.',
          because:
              'The old check compared two numbers that the sender had chosen. The login is the one thing in the request that the sender cannot make up.',
        ),
        Choice(
          'encrypt-the-request',
          'Encrypt the numbers in the app before sending them.',
          verdict: Verdict.breaks,
          result: 'The app encrypts whatever numbers the sender picks.',
          because:
              'Encryption stops people between the phone and the server. Here the sender is the one lying, and the app that does the encrypting is in their hand.',
          onlyIf: 'the customer changes the numbers before that step',
        ),
        Choice(
          'phone-before-cancelling',
          'Hold each cancellation until staff have phoned the hirer.',
          verdict: Verdict.costs,
          result: 'Strangers are stopped. Boats wait at the dock.',
          because:
              'A phone call reaches the person who booked. But many cancel within an hour of sailing, and by the time staff ring, nobody else can take the boat.',
        ),
      ],
    ),
    Scene(
      id: 'tattoo-health-form',
      story:
          'A tattoo studio locks each health form so that only the customer who wrote it can open it. On Saturday, artists cannot read about allergies before they start, and customers are sent home.',
      facts: [
        'Each form belongs to an appointment, and each appointment names one artist.',
        'Guest artists get a staff login for a week at a time.',
        'The studio holds 3,000 forms.',
      ],
      question: 'Who should be able to open a form?',
      choices: [
        Choice(
          'any-staff-login',
          'The customer, and anyone with a staff login.',
          verdict: Verdict.breaks,
          result: 'A guest artist can read all 3,000 forms.',
          because:
              'It checks that someone works here, and nothing about this customer. Someone here for a week gets the health details of people they will never meet.',
        ),
        Choice(
          'artist-on-appointment',
          'The customer, and the artist named on that appointment.',
          verdict: Verdict.fits,
          result: 'Artists can open the forms of their own customers.',
          because:
              'Owning a record is one reason to see it. Being booked to do the work is another, and the appointment already says who that is.',
        ),
        Choice(
          'desk-adds-names',
          'The customer, and anyone the front desk adds to that form.',
          verdict: Verdict.costs,
          result: 'The desk retypes every booking as a permission.',
          because:
              'The appointment already says who the artist is. A forgotten name sends a customer home, and nobody takes last week\'s guest off the list.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'OWASP: broken object level authorization',
      'https://owasp.org/API-Security/editions/2023/en/0xa1-broken-object-level-authorization/',
    ),
    Source(
      'RFC 9110: 403 Forbidden and 404 Not Found',
      'https://www.rfc-editor.org/rfc/rfc9110.html#section-15.5.4',
    ),
  ],
);
