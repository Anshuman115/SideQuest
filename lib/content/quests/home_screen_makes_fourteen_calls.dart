import '../concepts/apis.dart';
import '../concepts/architecture.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const homeScreenMakesFourteenCalls = Quest(
  title: 'Seven seconds in a field',
  domain: Domain.networking,
  level: 2,
  concept: backendForFrontend,
  related: [graphqlNPlusOne, gracefulDegradation],
  scene: Scene(
    id: 'home-screen-makes-fourteen-calls',
    story:
        'Couples plan their wedding in your app. At home its first screen opens at once. Standing in a field to look at a venue, they stare at a grey page for about seven seconds, while the venue manager waits for today\'s head count.',
    facts: [
      'The screen makes 14 calls in 5 rounds, because later calls need earlier answers.',
      'From the field, one trip to the server and back takes 0.4 seconds.',
      'The signal there carries 250 KB a second.',
      'The replies total 1.2 MB, already compressed. The screen shows 40 KB of it.',
    ],
    question: 'What do you change?',
    choices: [
      Choice(
        'twice-the-servers',
        'Double the servers, so that each of the 14 calls is answered faster.',
        verdict: Verdict.breaks,
        result: 'Still about seven seconds.',
        because:
            'Two seconds go on five trips, and almost five on the download. Neither gets shorter when the servers have less to do.',
        picture: Bars(
          'The seven seconds in the field',
          unit: 's',
          bars: [
            Bar('Five trips', 0, 2.0, tone: Tone.bad),
            Bar('Download of 1.2 MB', 2.0, 6.8, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'choose-fields',
        'Let the app ask each of the 14 calls for only the fields it shows.',
        verdict: Verdict.costs,
        result: 'About 2.2 seconds, most of it travelling.',
        because:
            'The download shrinks to 40 KB, which takes 0.16 seconds. The five trips still take 2, and there were 14 calls to change.',
        picture: Bars(
          'The same screen, with only the fields it shows',
          unit: 's',
          bars: [
            Bar('Five trips', 0, 2.0, tone: Tone.bad),
            Bar('Download of 40 KB', 2.0, 2.16, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'last-visit-first',
        'Show the screen from the last visit, and replace it when the calls finish.',
        verdict: Verdict.costs,
        result: "No grey page. Today's head count takes seven seconds.",
        because:
            'The screen fills at once with the last visit. If two guests cancelled this morning, the couple reads out a wrong number, or waits as long as before.',
      ),
      Choice(
        'one-call-per-screen',
        'Add one call for this screen. The server makes the 14 and trims the answers.',
        verdict: Verdict.fits,
        result: 'The screen fills in well under a second.',
        because:
            'One trip takes 0.4 seconds and 40 KB takes 0.16. The 14 calls still happen, between machines that stand next to each other.',
        picture: Messages(
          'One trip through the air',
          actors: ['Phone', 'Your server', 'Services'],
          signals: [
            Signal(0, 1, 'First screen, please'),
            Signal(1, 2, '14 calls in 5 rounds'),
            Signal(2, 1, '1.2 MB'),
            Signal.note(1, 'Keeps the 40 KB shown'),
            Signal(1, 0, '40 KB', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Gather many small calls next to the data, and send a phone one reply cut to fit its screen.',
  limit:
      'This relies on short trips between your own machines. If the 14 calls go to services on another continent, gathering them saves much less.',
  alternative:
      'If the screen needed only one round of calls, asking for fewer fields would do almost as well, and the server would need no new call to maintain.',
  why: [
    Explanation(
      'Why not trim the 14 calls for everyone?',
      'Other screens may need what this one throws away. If a website uses the same calls and shows most of those fields, cutting them for the phone leaves holes in its pages.',
    ),
    Explanation(
      'Where does the new call live?',
      'It can be one more call on the server you have. A backend for frontend goes further: a small server that holds all the calls made for one app.',
    ),
    Explanation(
      'What if one of the 14 fails?',
      'Decide it for each part before it happens. A missing photo can be left out. A head count that nobody could look up must be shown as unknown, and the app has to know how to draw that.',
    ),
    Explanation(
      'Would GraphQL do the same job?',
      'Largely. The phone asks for exactly the fields it shows, in one request. You still build and run the layer that answers, and one careless query can be very expensive.',
    ),
  ],
  twist: Scene(
    id: 'two-answers-for-the-budget',
    story:
        'The app now has its own small server, and so has the website. A couple rings you. The app says they have €18,200 left to spend. The website says €17,900. The rule for deposits changed on Monday, and so far only the app has it.',
    facts: [
      'Each small server fetches the payments and works out the sum itself.',
      'Two teams run them, and release on different days.',
      'The rule will change again in spring.',
    ],
    question: 'How do you make both show the same number?',
    choices: [
      Choice(
        'rule-in-both-servers',
        "Put the new rule in the website's server too, and test both with the same examples.",
        verdict: Verdict.costs,
        result: 'They agree until spring.',
        because:
            'The next rule has to be written twice and released twice. Between the two releases, couples see two numbers again.',
      ),
      Choice(
        'sum-on-the-device',
        'Send the payments to the phone and the browser, and do the sum there.',
        verdict: Verdict.breaks,
        result: 'After spring, older phones show an old sum.',
        because:
            'The website gets the new rule with the next page load. An installed app keeps the old one until that phone gets an update.',
        onlyIf: 'some couples have not updated the app',
      ),
      Choice(
        'sum-with-the-payments',
        'Do the sum in the service that stores the payments. Both servers pass it on.',
        verdict: Verdict.fits,
        result: 'One rule, so one number.',
        because:
            'In spring the rule changes in one place. The small servers still decide what each screen shows, and neither does any sums with money.',
        picture: Holders('After the move', [
          Holder('Payments service', [
            'All payments',
            'The deposit rule',
          ], tone: Tone.good),
          Holder("App's server", ['What fits on a phone']),
          Holder("Website's server", ['What fits on a desk']),
        ]),
      ),
      Choice(
        'website-asks-app-server',
        "Have the website's server ask the app's server for the number.",
        verdict: Verdict.costs,
        result: 'One number, and one team waiting for another.',
        because:
            "Both show the app's sum. When the app team breaks or restarts its server, the budget page on the website goes with it.",
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'nine-calls-for-one-plot',
      story:
          "An allotment society's website shows gardeners their plot, place on the shed list and water bill. In the gardens it takes nearly seven seconds. It makes 8 calls one after another, then a ninth for the bill. A volunteer offers to build a second server that gathers the answers.",
      facts: [
        'Each of the 8 takes 0.4 seconds, nearly all of it travelling.',
        'The bill comes from the water company, which needs three seconds.',
        'Only this website uses the calls.',
        'Two volunteers look after everything in their evenings.',
      ],
      question: 'What should they do?',
      choices: [
        Choice(
          'second-server',
          'Build it, and let it gather everything except the bill, which loads by itself.',
          verdict: Verdict.costs,
          result: 'A quick page, and two servers to keep alive.',
          because:
              'The plot shows after one trip. But the first server could have gathered the answers itself, and two volunteers now have twice as much to update and restart.',
        ),
        Choice(
          'show-parts-as-they-come',
          'Keep the 9 calls, and show each part of the page when its call returns.',
          verdict: Verdict.costs,
          result: 'The plot shows early. The page still takes seven seconds.',
          because:
              'It is the least work, and gardeners see something after the first trip. The nine trips still happen in a row.',
        ),
        Choice(
          'one-call-whole-page',
          'Add one call to the server they have, which gathers the whole page.',
          verdict: Verdict.costs,
          result: 'One trip, and over three seconds of blank page.',
          because:
              'The eight quick answers are ready almost at once. They wait on the server until the water company has replied.',
        ),
        Choice(
          'one-call-bill-apart',
          'Add one call to the server they have, for everything but the bill.',
          verdict: Verdict.fits,
          result: 'The plot in half a second. The bill follows.',
          because:
              'The eight lookups happen inside one server, in one trip. The page asks for the bill in a second call and fills it in after three seconds.',
        ),
      ],
    ),
    Scene(
      id: 'drivers-wait-five-weeks',
      story:
          "A courier firm has one app for drivers, one for clerks and one for clients. A single team runs the API behind all three. Drivers asked for one more line on a screen. It took five weeks, and then the clerks' screen broke.",
      facts: [
        'The line was already stored. Only the reply had to change.',
        "For four of the five weeks the request waited in the API team's list.",
        'Each app has its own team, able to run a server.',
        'Drivers are often on a weak mobile signal.',
      ],
      question: "Where should the drivers' app get its data?",
      choices: [
        Choice(
          'straight-from-services',
          'Straight from the services that the API calls, without the API team.',
          verdict: Verdict.costs,
          result: 'Ships soon, loads slowly.',
          because:
              'The drivers can use what is already stored. But one screen now needs several calls over a weak signal, and every service it uses has to be reachable from the internet.',
        ),
        Choice(
          'version-per-app',
          "From a drivers' version of the API, which the API team keeps apart.",
          verdict: Verdict.breaks,
          result: 'Clerks are safe. Drivers still wait five weeks.',
          because:
              "A change for drivers can no longer break the clerks' screen. It still joins the same team's list of work, behind clerks and clients.",
        ),
        Choice(
          'drivers-own-server',
          "From a small server run by the drivers' team, which calls the services.",
          verdict: Verdict.fits,
          result: 'The next line ships when the drivers want it.',
          because:
              'The team that draws the screen also shapes its reply. No other app reads that reply, and the phone still makes one call.',
        ),
        Choice(
          'bigger-api-team',
          'From the same API, with twice as many people on its team.',
          verdict: Verdict.costs,
          result: 'Shorter waits, and twice the salaries.',
          because:
              'More hands clear the list faster. Every change still touches a reply that three apps read, so each one needs checking against all three.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Sam Newman: Backends For Frontends',
      'https://samnewman.io/patterns/architectural/bff/',
    ),
    Source(
      'Azure: Backends for Frontends pattern',
      'https://learn.microsoft.com/en-us/azure/architecture/patterns/backends-for-frontends',
    ),
    Source('GraphQL: security', 'https://graphql.org/learn/security/'),
  ],
);
