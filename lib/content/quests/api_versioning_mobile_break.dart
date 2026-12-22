import '../concepts/architecture.dart';
import '../picture.dart';
import '../quest.dart';

const apiVersioningMobileBreak = Quest(
  title: 'Every fare reads zero',
  domain: Domain.releases,
  level: 1,
  concept: apiVersioning,
  scene: Scene(
    id: 'api-versioning-mobile-break',
    story:
        'A bus company renames "fare" to "price" in what its server sends. The website and newest app change the same day. By evening, riders with last month\'s app see ₹40 tickets priced at zero.',
    facts: [
      'A month after an app release, a third of riders still run an older one.',
      'Some phones can no longer install the newest app.',
      'Only the name changes. The amount means the same.',
    ],
    question: 'How should the server have made this change?',
    choices: [
      Choice(
        'rename-after-app',
        'Release an app that reads either name, then rename a week later.',
        verdict: Verdict.breaks,
        result: 'At least a third of riders see zero.',
        because:
            'After a month a third are still on an older app, so after a week there are at least as many. The new app being available does not put it on their phones.',
        picture: Messages(
          'A week later, on a phone not yet updated',
          actors: ['Old app', 'Server'],
          signals: [
            Signal(0, 1, 'Show my ticket'),
            Signal(1, 0, 'price: 40, and no fare'),
            Signal.note(0, 'Finds no fare, shows 0', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'additive-not-breaking',
        'Send the amount under both names, "fare" and "price".',
        verdict: Verdict.fits,
        result: 'Old and new apps both show ₹40.',
        because:
            'Each app finds the name it was built to read. Nobody has to update for tickets to keep working.',
        picture: Holders('One reply for a ₹40 ticket', [
          Holder('Server sends', ['fare: 40', 'price: 40'], tone: Tone.good),
          Holder("Last month's app", ['Reads fare, shows ₹40']),
          Holder('Newest app', ['Reads price, shows ₹40']),
        ]),
      ),
      Choice(
        'second-address',
        'Leave the old reply alone, and send "price" from a new address.',
        verdict: Verdict.costs,
        result: 'Nothing breaks. You now maintain two replies.',
        because:
            'Old apps keep calling the old address. Every later change to tickets may need making and testing twice, all for one new name.',
      ),
      Choice(
        'force-update',
        'Block older apps with an "update now" screen before the rename.',
        verdict: Verdict.costs,
        result: 'No zero fares. Some riders are locked out.',
        because:
            'Phones that cannot install the newest app can no longer buy a ticket.',
        onlyIf: 'the older apps already have that screen built in',
      ),
    ],
  ),
  takeaway:
      'Installed apps keep reading what they were built to read. Add new names, and keep old ones while anyone reads them.',
  limit:
      'Adding works only while old and new can both be true. A change that the old reply cannot express needs a new version of it.',
  alternative:
      'If you can update every caller at the same moment, rename it and carry nothing extra.',
  why: [
    Explanation(
      'Why did the website survive?',
      'A browser fetches the current pages from your servers when you visit. An installed app is a copy on someone\'s phone, and it changes only when that phone updates it.',
    ),
    Explanation(
      'When can "fare" be removed?',
      'When the versions that read it have nearly gone. Record the app version on every request, agree on a cut-off, and warn those riders before it arrives.',
    ),
    Explanation(
      'What does carrying both names cost?',
      'A few bytes and a line of code. The real risk is that nobody remembers why both exist, so write down when the old one can go.',
    ),
  ],
  twist: Scene(
    id: 'fare-changes-meaning',
    story:
        'Tax must now be shown on its own line. A teammate proposes that "fare" and "price" hold the amount before tax, with tax in a new field. Riders would pay the same as before.',
    facts: [
      'A ₹40 ticket is ₹38 plus ₹2 tax.',
      'The server still sends both names. Installed apps show the one they read as the amount to pay.',
    ],
    question: 'What should those two names hold from now on?',
    choices: [
      Choice(
        'fare-before-tax',
        'The price before tax. An app update adds the tax to it.',
        verdict: Verdict.breaks,
        result: 'Apps not yet updated show ₹38. Riders pay ₹40.',
        because:
            'Nothing crashes and no field is missing, so nothing warns you. Those apps trust a number that now means something else.',
        picture: Holders('The same ticket on two phones', [
          Holder('Updated app', ['Shows ₹38 + ₹2 tax']),
          Holder('Not yet updated', ['Shows ₹38 to pay'], tone: Tone.bad),
          Holder('Charged', ['₹40']),
        ]),
      ),
      Choice(
        'fare-stays-total',
        'The full amount, as before. Put the split in new fields.',
        verdict: Verdict.fits,
        result: 'Installed apps show ₹40. Updated apps show the split.',
        because:
            'Both names still mean what every installed app thinks they mean. The tax line arrives under names that only updated apps read.',
      ),
      Choice(
        'remove-fare',
        'Nothing. Remove both, so no app can show a wrong number.',
        verdict: Verdict.breaks,
        result: 'Installed apps show zero again.',
        because:
            'A missing amount is no kinder than a wrong one. It is the first outage repeated on purpose.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'locker-status-blank-screen',
      story:
          'A parcel company adds a new delivery status, "waiting in locker". People with older apps now get a blank screen for those parcels.',
      facts: [
        'The app sends its version with every request.',
        'Every version can show all the older statuses, each with any note attached.',
      ],
      question: 'What should the server send older apps?',
      choices: [
        Choice(
          'new-status-and-release',
          'The new status, with an app update that can draw it.',
          verdict: Verdict.breaks,
          result: 'Old apps stay blank until people update.',
          because:
              'The update helps the people who take it. Everyone else still receives a word their app has never heard of.',
        ),
        Choice(
          'known-status-and-note',
          '"Ready to collect", with a note saying which locker.',
          verdict: Verdict.fits,
          result: 'The parcel shows, with where to get it.',
          because:
              'The server picks a reply that the version asking can draw. Newer apps can still receive the new status.',
        ),
        Choice(
          'call-it-delivered',
          '"Delivered", which every version of the app understands.',
          verdict: Verdict.breaks,
          result: 'People look for the parcel at their door.',
          because:
              'The screen works and says something false. A parcel in a locker has not reached them.',
        ),
      ],
    ),
    Scene(
      id: 'flat-number-now-required',
      story:
          'A food delivery server starts rejecting orders that have no flat number. The newest app asks for one. Customers call to say they cannot order at all.',
      facts: [
        'Older apps have no box for a flat number.',
        'Some customers do not update for months.',
      ],
      question: 'How should the server treat the flat number?',
      choices: [
        Choice(
          'reject-with-message',
          'Reject, with a clear message asking for the flat number.',
          verdict: Verdict.breaks,
          result: 'They read it and cannot act on it.',
          because:
              'The message asks for something their app has no place to type.',
        ),
        Choice(
          'require-after-a-month',
          'Accept orders without it for one month, then require it.',
          verdict: Verdict.breaks,
          result: 'A month later, older apps fail again.',
          because:
              'Some customers take longer than a month to update. The date moves the outage, it does not remove it.',
        ),
        Choice(
          'optional-on-server',
          'Accept orders without it. Only the newest app insists.',
          verdict: Verdict.fits,
          result: 'Everyone can order. New apps send flat numbers.',
          because:
              'Old apps send what they always sent and it is still enough. The delivery driver may still have to phone about the flat, as before.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Google AIP-180, Backwards compatibility',
      'https://google.aip.dev/180',
    ),
  ],
);
