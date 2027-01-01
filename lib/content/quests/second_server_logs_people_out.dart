import '../concepts/databases.dart';
import '../concepts/scalability.dart';
import '../concepts/security.dart';
import '../picture.dart';
import '../quest.dart';

const secondServerLogsPeopleOut = Quest(
  title: 'Log in, click, log in again',
  domain: Domain.reliability,
  level: 1,
  concept: horizontalScaling,
  related: [loadBalancing, jwtTokens, databaseReplication],
  scene: Scene(
    id: 'second-server-logs-people-out',
    story:
        'A grant application site adds a second server a week before the deadline. Now people land back on the login page every few clicks. When they return to their form, answers are missing.',
    facts: [
      'The two servers take requests in turn.',
      'With one server, people were logged out only when it restarted.',
      'Each server restarts for an update most evenings, while many people are applying.',
    ],
    question: 'What do you change?',
    choices: [
      Choice(
        'signed-cookie',
        'Keep each login in a signed cookie that either server can check.',
        verdict: Verdict.breaks,
        result: 'The login page stops coming back. Answers still go missing.',
        because:
            'Server B can now tell that this is Ana. The page she filled in is still in the memory of server A.',
        picture: Messages(
          'Both servers know Ana, and only one has her answers',
          actors: ['Ana', 'Server A', 'Server B'],
          signals: [
            Signal(0, 1, 'Log in'),
            Signal(1, 0, 'Signed cookie'),
            Signal(0, 1, 'Save page 1, cookie'),
            Signal(0, 2, 'Show page 1, cookie'),
            Signal.note(2, 'Cookie is good'),
            Signal(2, 0, 'Page 1, empty', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'same-server',
        'Have the load balancer send each person to the same server every time.',
        verdict: Verdict.costs,
        result: 'Clicks work. The evening restart throws people out.',
        because:
            'Ana\'s login and answers still sit in the memory of one server. When it restarts, everyone on it starts again.',
        picture: Holders('Just after server A restarts in the evening', [
          Holder('Server A', [
            'No logins',
            'No half-filled forms',
          ], tone: Tone.bad),
          Holder('Server B', [
            'Logins of its own people',
            'Their half-filled forms',
          ]),
        ]),
      ),
      Choice(
        'one-large-server',
        'Go back to one server, on a machine with four times the power.',
        verdict: Verdict.costs,
        result: 'It holds until the evening restart.',
        because:
            'Everything is in one memory again. A restart now logs out everybody and stops the whole site for as long as it takes.',
      ),
      Choice(
        'shared-logins',
        'Save logins and half-filled forms in a database that both servers read.',
        verdict: Verdict.fits,
        result: 'Ana stays logged in on either server.',
        because:
            'Server B looks her up and finds what server A saved. One server can restart in the evening while the other carries on with her form.',
        picture: Messages(
          'The same two clicks, with a shared database',
          actors: ['Ana', 'Server A', 'Database', 'Server B'],
          signals: [
            Signal(0, 1, 'Log in'),
            Signal(1, 2, 'Save: Ana is logged in'),
            Signal(1, 0, 'Page 1'),
            Signal(0, 3, 'Page 2, please'),
            Signal(3, 2, 'Is Ana logged in?'),
            Signal(2, 3, 'Yes', tone: Tone.good),
            Signal(3, 0, 'Page 2', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Keep what must outlive a server outside it. Then any server can answer, restart or be added.',
  limit:
      'Every click now needs the shared database. If it stops, nobody is logged in on any server, so it needs a standby of its own.',
  alternative:
      'If the server only has to know who someone is, a signed token in the browser says so without a lookup. Ending a login early then needs a list on the server.',
  why: [
    Explanation(
      'Why did nobody notice this with one server?',
      'There was one memory, and every click came to it. The weak spot showed only at a restart, when everybody was logged out at once.',
    ),
    Explanation(
      'How does a load balancer keep someone on one server?',
      'With a cookie. AWS\'s load balancer can do this. If that server fails, it picks another one for the same person, and the new one knows nothing of what the first remembered.',
    ),
    Explanation(
      'What may a server still keep in memory?',
      'Anything it can fetch again, such as this year\'s list of grants. If that is lost, the server reads it again. A lost page of answers has to be typed again.',
    ),
  ],
  twist: Scene(
    id: 'eight-servers-no-faster',
    story:
        'Logins now hold. On the last day eight servers ran, and pages crawled. You started four more, and pages crawled exactly as before.',
    facts: [
      'Each click reads the whole application and saves it again, 2 MB each way.',
      'At the peak there are 250 clicks a second.',
      'The shared database can move 1,000 MB a second.',
      'An application has ten pages of answers, 10 KB each. The rest is photos of receipts.',
    ],
    question: 'What do you change before next year\'s deadline?',
    choices: [
      Choice(
        'twelve-more-servers',
        'Run 24 servers, so that each one has half as many clicks.',
        verdict: Verdict.breaks,
        result: 'Pages crawl on 24 servers too.',
        because:
            '250 clicks times 4 MB is 1,000 MB a second. The database is full, and it does not matter how many servers wait for it.',
      ),
      Choice(
        'compress-applications',
        'Compress each application before it is saved, and unpack it when read.',
        verdict: Verdict.breaks,
        result: 'The load barely drops.',
        because:
            'Nearly all of the 2 MB is photos, and a phone has already compressed those. Squeezing them again saves next to nothing.',
      ),
      Choice(
        'page-answers-only',
        'On each click, read and save only the answers on that page.',
        verdict: Verdict.fits,
        result: 'About 5 MB a second instead of 1,000.',
        because:
            '10 KB in and 10 KB out, 250 times a second, is 5 MB. A photo travels once, when someone adds it or opens it.',
        picture: Bars(
          'Data moved through each database at the peak',
          unit: 'MB a second',
          bars: [
            Bar.amount('Whole form, 8 servers', 1000, tone: Tone.bad),
            Bar.amount('Whole form, 24 servers', 1000, tone: Tone.bad),
            Bar.amount('Split over four', 250),
            Bar.amount('Answers on the page', 5, tone: Tone.good),
          ],
          limit: Limit('The most it can move', 1000),
        ),
      ),
      Choice(
        'four-databases',
        'Split people over four databases by the last digits of their application number.',
        verdict: Verdict.costs,
        result: 'Pages move again. Now you run four databases.',
        because:
            'Each one moves about 250 MB a second. You pay for four and back up four, and nearly all they carry is photos that nobody is looking at.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'duet-partner-silent',
      story:
          'A music school app lets two people sing a duet from their own homes. After a second server is added, half of the duets go wrong. Each singer hears the music, but no partner.',
      facts: [
        'Each singer\'s phone sends 50 small pieces of sound a second.',
        'At the peak there are 5,000 duets at once.',
        'The shared database takes 100,000 saves a second.',
        'If a server dies mid-song, singers are happy to start the song again.',
      ],
      question: 'How do you run two servers?',
      choices: [
        Choice(
          'sound-in-database',
          'Save each piece of sound in the shared database, where both servers read it.',
          verdict: Verdict.breaks,
          result: '500,000 saves a second. It takes 100,000.',
          because:
              '5,000 duets, two singers, 50 pieces each. That much traffic buries the database, to protect sound that is worthless a second later.',
        ),
        Choice(
          'singer-stays',
          'Send each singer to the same server for the whole evening.',
          verdict: Verdict.breaks,
          result: 'Half of the duets still have no partner.',
          because:
              'Each singer stays put, but the two of them can be put on different servers. With two servers that happens to about every second pair.',
        ),
        Choice(
          'duet-picks-server',
          'Use the duet\'s number to choose one server for both singers.',
          verdict: Verdict.fits,
          result: 'Both voices meet in one memory.',
          because:
              'Each server mixes its own duets and saves nothing. A crash costs those singers one song, which they accept.',
        ),
        Choice(
          'servers-pass-sound',
          'Have each server pass every piece of sound on to the other one.',
          verdict: Verdict.costs,
          result: 'Duets work. Each server handles all the sound.',
          because:
              'Both servers now receive the sound of all 5,000 duets. A third or fourth server would receive it all too, so adding them brings little relief.',
        ),
      ],
    ),
    Scene(
      id: 'badge-photo-not-found',
      story:
          'A badge printing site crops your picture and shows a Download button. Since last week, when a second server was added, half of the people who press it see "File not found".',
      facts: [
        'The two servers take requests in turn.',
        'Most people press Download within ten seconds.',
        'Each release replaces both servers with new machines, several times a day.',
      ],
      question: 'How do you make every download work?',
      choices: [
        Choice(
          'back-to-same-server',
          'Send each person back to the server that cropped their photo.',
          verdict: Verdict.breaks,
          result: 'Downloads work until a release comes in between.',
          because:
              'The photo is still on the disk of one machine. When a release replaces that machine, the photo goes with it.',
          onlyIf: 'servers are replaced between the crop and the download',
        ),
        Choice(
          'copy-each-minute',
          'Copy new photos from each server\'s disk to the other every minute.',
          verdict: Verdict.breaks,
          result: 'Most failed downloads still fail.',
          because:
              'People press the button within ten seconds. Usually the copy has not run yet.',
        ),
        Choice(
          'photo-in-storage',
          'Save the cropped photo to a file store before showing Download.',
          verdict: Verdict.fits,
          result: 'Every download finds its photo.',
          because:
              'Whichever server gets the click reads the same file. Machines can come and go between the crop and the download.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'The Twelve-Factor App: processes',
      'https://12factor.net/processes',
    ),
    Source(
      'AWS: sticky sessions on a load balancer',
      'https://docs.aws.amazon.com/elasticloadbalancing/latest/application/sticky-sessions.html',
    ),
  ],
);
