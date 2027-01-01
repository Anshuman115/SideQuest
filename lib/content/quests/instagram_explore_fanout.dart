import '../concepts/architecture.dart';
import '../concepts/caching.dart';
import '../picture.dart';
import '../quest.dart';

const instagramExploreFanout = Quest(
  title: 'A feed that opens slowly',
  domain: Domain.queues,
  level: 2,
  concept: fanOutOnWrite,
  related: [fanOutOnRead, cacheAside],
  scene: Scene(
    id: 'instagram-explore-fanout',
    story:
        'You run a photo app for cyclists. Opening it shows a spinner for two seconds, and members close it before the first ride appears.',
    facts: [
      'On average, a member follows 200 accounts and has 200 followers.',
      'Members open it 50 million times a day, hours apart, and post 1 million times.',
      'Opening fetches each followed account\'s posts one by one, 10 ms each. The database is near its limit.',
      'A new post should show within a minute.',
    ],
    question: 'When should a member\'s feed be put together?',
    choices: [
      Choice(
        'open-then-keep-ten-minutes',
        'On opening, then keep that feed for the next ten minutes.',
        verdict: Verdict.breaks,
        result: 'Opening still usually takes two seconds.',
        because:
            'Members mostly come back hours later, when the kept feed has expired. One who returns sooner misses new posts for up to ten minutes.',
      ),
      Choice(
        'build-every-night',
        'Once a night, for every member at the same time.',
        verdict: Verdict.breaks,
        result: 'A morning ride appears the next day.',
        because:
            'Opening is instant, but the saved feed knows nothing about anything posted since the night run.',
        picture: Messages(
          'A ride posted after the night run',
          actors: ['Asha', 'Server', 'Ben'],
          signals: [
            Signal.note(1, '3:00, builds Ben\'s feed'),
            Signal(0, 1, 'Posts a ride, 8:00'),
            Signal(2, 1, 'Opens the app, 9:00'),
            Signal(1, 2, 'The 3:00 feed', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'gather-in-parallel-on-open',
        'On opening, asking about all 200 followed accounts at once.',
        verdict: Verdict.costs,
        result:
            'Fast opening. The database still serves 116,000 lookups a second.',
        because:
            'The waits now overlap. The work does not shrink: 50 million openings times 200 is 10 billion lookups a day.',
        onlyIf: 'the database can be made bigger as members join',
      ),
      Choice(
        'add-to-followers-on-post',
        'When someone posts, adding it to each follower\'s saved feed.',
        verdict: Verdict.fits,
        result:
            'Opening reads one ready list, then fetches those posts together.',
        because:
            'Each post is added to about 200 feeds, around 2,300 writes a second. Ready lists are read about 580 times a second.',
        picture: Bars(
          'Average database work each second',
          unit: 'a second',
          bars: [
            Bar.amount('Lookups, gathering on open', 115700, tone: Tone.bad),
            Bar.amount('Writes, adding on post', 2300, tone: Tone.good),
            Bar.amount('Reads of ready feeds', 580, tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'When feeds are opened far more often than posts are made, build them as posts arrive.',
  limit:
      'The writing grows with followers. An account followed by millions turns one post into millions of writes.',
  alternative:
      'If each member follows only five accounts, asking about all five on opening is quick, and there is no saved feed to look after.',
  why: [
    Explanation(
      'Is copying every post 200 times not wasteful?',
      'It is 200 million small writes a day. Gathering on opening is 10 billion lookups a day. Each follower gets one copy, however often they open the app.',
    ),
    Explanation(
      'What goes into a saved feed?',
      'The post\'s ID and time, not the photo. The app then fetches those posts together, so an edited caption or a deleted ride shows correctly.',
    ),
    Explanation(
      'What happens after someone unfollows?',
      'Entries from that account are still in the saved feed. Skip them when the feed is read, or remove them in the background.',
    ),
  ],
  twist: Scene(
    id: 'champion-joins-feed',
    story:
        'A racing champion joins and soon has 5 million followers. Each time she posts, everyone\'s new rides show up minutes late.',
    facts: [
      'All feed writes wait in one queue. The database takes 10,000 of them a second.',
      'A new post should still show within a minute.',
    ],
    question: 'What do you change?',
    choices: [
      Choice(
        'second-queue-for-champion',
        'Copy her posts through a second queue, so other posts go first.',
        verdict: Verdict.breaks,
        result: 'Her followers still wait over eight minutes.',
        because:
            'Friends\' rides are no longer stuck behind hers. But 5 million writes at 10,000 a second cannot finish inside a minute.',
      ),
      Choice(
        'capacity-for-her-bursts',
        'Add database machines until 5 million writes fit in a minute.',
        verdict: Verdict.costs,
        result: 'On time, with machines that mostly sit idle.',
        because:
            'It needs about 83,000 writes a second, eight times today\'s limit, only for the minute after she posts.',
      ),
      Choice(
        'merge-her-posts-on-open',
        'Stop copying her posts. Add them when a follower opens the app.',
        verdict: Verdict.fits,
        result: 'Her posts and everyone else\'s show on time.',
        because:
            'Her post is written once. Opening a feed reads the saved list, then adds her latest posts, held in memory.',
        picture: Holders('Ben opens the app', [
          Holder('Ben\'s saved feed', ['Rides from ordinary accounts']),
          Holder('Champion\'s list', [
            'Her latest posts, stored once',
          ], tone: Tone.good),
          Holder('Ben\'s screen', ['Both lists, sorted by time']),
        ]),
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'timetable-page-at-eight',
      story:
          'A school app shows each pupil their timetable. At 8:00, when everyone checks for their first room, the page takes ten seconds.',
      facts: [
        'Every opening works the page out again from twelve tables.',
        'A timetable changes about twice a term. Pupils open it six times a day.',
        'A room change must show within a minute.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'save-page-once-a-day',
          'Work each page out once a day, before school, and keep it.',
          verdict: Verdict.breaks,
          result: 'A 9:00 room change shows tomorrow.',
          because:
              'The page is fast, but pupils walk to the old room for the rest of the day.',
        ),
        Choice(
          'save-page-on-change',
          'Save the page, and rebuild it when that pupil\'s timetable changes.',
          verdict: Verdict.fits,
          result: 'At 8:00 each page is one lookup.',
          because:
              'The hard work happens twice a term instead of six times a day. A room change rebuilds the affected pages at once.',
        ),
        Choice(
          'read-copies-for-timetable',
          'Add database copies to share the work of building pages.',
          verdict: Verdict.costs,
          result: 'More machines, all rebuilding unchanged pages.',
          because:
              'With enough copies the rush is served. Nearly every page they work out is identical to the one before.',
        ),
      ],
    ),
    Scene(
      id: 'manager-reports-slow-save',
      story:
          'Agents at a help desk say that saving a ticket now takes five seconds. It started when managers got live reports.',
      facts: [
        'Each ticket change updates a saved report for all 40 managers.',
        'Tickets change 200,000 times a day. Each manager looks about once a week.',
        'A manager wants current numbers and will wait three seconds for them.',
        'Working a report out from the tickets takes three seconds.',
      ],
      question: 'When should a report be built?',
      choices: [
        Choice(
          'update-reports-from-queue',
          'After each change, in the background, by workers reading a queue.',
          verdict: Verdict.costs,
          result: 'Quick saves. Eight million updates a day remain.',
          because:
              'Agents stop waiting, but you still pay for the updates, and for the queue, to serve a handful of openings.',
        ),
        Choice(
          'rebuild-reports-nightly',
          'Every night, rebuilding all 40 reports once.',
          verdict: Verdict.breaks,
          result: 'Managers see yesterday\'s numbers.',
          because:
              'Saving is quick again, but the reports are up to a day old.',
        ),
        Choice(
          'build-report-on-open',
          'Only when a manager opens it, from the tickets.',
          verdict: Verdict.fits,
          result: 'Quick saves, and current reports in three seconds.',
          because:
              'About six reports a day get built, instead of 8 million updates for reports nobody is reading.',
        ),
      ],
    ),
  ],
);
