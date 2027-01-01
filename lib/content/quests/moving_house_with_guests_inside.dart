import '../concepts/architecture.dart';
import '../concepts/storage.dart';
import '../picture.dart';
import '../quest.dart';

const movingHouseWithGuestsInside = Quest(
  title: 'Race 7 names the wrong winner',
  domain: Domain.data,
  level: 3,
  concept: liveDataMigration,
  related: [changeDataCapture, onlineSchemaChange, blueGreenDeployment],
  scene: Scene(
    id: 'moving-house-with-guests-inside',
    story:
        'A horse racing site moved to a new database. The copy ran from midnight to 9 a.m., and then the site switched over. Now race 7 names the wrong winner. Stewards had corrected it at 3 a.m.',
    facts: [
      'Stewards correct results at any hour, even old ones.',
      'Each save sends the whole result. Nothing records when a result last changed.',
      'Races abroad run all night, so the site is never quiet.',
      'Comparing all results takes another four hours.',
    ],
    question: 'In what order should the move have gone?',
    choices: [
      Choice(
        'copy-then-save-both',
        'Copy the old results. From then on save to both, and read from the new one.',
        verdict: Verdict.breaks,
        result: 'The 3 a.m. correction is still lost.',
        because:
            'Until the copy ended, saves went only to the old database. The copier had already passed race 7, so nothing carries the correction across.',
        onlyIf: 'a result changes after it has been copied',
        picture: Bars(
          'Hours after midnight, with the copy first',
          unit: 'h',
          bars: [
            Bar('Copy runs', 0, 9),
            Bar('Saved to the old one only', 0, 9, tone: Tone.bad),
            Bar('Saved to both', 9, 24),
          ],
          limit: Limit('Race 7 corrected', 3),
        ),
      ),
      Choice(
        'switch-then-copy',
        'Switch reading and saving to the new one, then copy the old results behind it.',
        verdict: Verdict.breaks,
        result: 'Old results are missing for up to nine hours.',
        because:
            'People open the site and find years of races empty until the copier gets to them.',
      ),
      Choice(
        'save-both-then-copy',
        'Save to both. Then copy the old results, compare, and read from the new.',
        verdict: Verdict.fits,
        result: 'The 3 a.m. correction reaches both.',
        because:
            'Every change after midnight is saved to both. The copier only has to bring what was there before, and readers move last.',
        picture: Bars(
          'Hours after midnight, with saving to both first',
          unit: 'h',
          bars: [
            Bar('Saved to both', 0, 24, tone: Tone.good),
            Bar('Copy runs', 1, 10),
            Bar('Both compared', 10, 14),
            Bar('Pages read the new one', 14, 24),
          ],
          limit: Limit('Race 7 corrected', 3),
        ),
      ),
      Choice(
        'close-for-the-copy',
        'Close the site at midnight, copy, compare, and open on the new one.',
        verdict: Verdict.costs,
        result: 'Every result is right. Closed for thirteen hours.',
        because:
            'With nobody saving, nothing can slip past the copier. But nine hours of copying and four of comparing keep it shut until 1 p.m., while races are run.',
      ),
    ],
  ),
  takeaway:
      'Save to both stores before you copy. Move the readers only when the two match.',
  limit:
      'Deleted rows need extra care. A result deleted while the copy runs can come back, unless the new store also remembers that it was deleted.',
  alternative:
      'If the old database can send its log of changes to the new one, follow that log instead. Then the code that saves changes once, at the switch.',
  why: [
    Explanation(
      'What if the corrected race has not been copied yet?',
      'Each save sends the whole result, so the new database can store it as a new row. If a save sent only the changed field, there would be nothing to apply it to.',
    ),
    Explanation(
      'What if only one of the two saves works?',
      'The old database stays the one you trust until readers move. Note each save that fails on the new one, and repair that race before anyone reads there.',
    ),
    Explanation(
      'Has anyone done this at a large company?',
      'Stripe moved its subscriptions this way. It saved to both tables, copied the old records, and read from both to compare answers. Only then did it read from the new table.',
    ),
  ],
  twist: Scene(
    id: 'copier-writes-over-correction',
    story:
        'Saves now go to both, and the copy is running. At 3:00:00 the copier reads race 7. At 3:00:01 a correction is saved to both. At 3:00:02 the copier writes what it had read.',
    facts: [
      'The old database is always right.',
      'Comparing all results takes four hours.',
    ],
    question: 'How do you keep the correction in the new database?',
    choices: [
      Choice(
        'one-row-at-a-time',
        'Let the copier handle one result at a time instead of a thousand.',
        verdict: Verdict.breaks,
        result: 'Rarer, but a correction can still disappear.',
        because:
            'The gap between reading and writing shrinks to milliseconds. A correction can still land inside it.',
        onlyIf: 'a correction arrives between the read and the write',
      ),
      Choice(
        'add-only-if-missing',
        'Let the copier add a result only if the new database has none for that race.',
        verdict: Verdict.fits,
        result: 'The correction stays.',
        because:
            'The new database already holds race 7, saved a second earlier, so the copier skips it. Whatever got there first through a save is newer.',
        picture: Messages(
          'The copier arrives a second too late',
          actors: ['Copier', 'Old', 'New', 'Steward'],
          signals: [
            Signal(0, 1, 'Read race 7'),
            Signal(1, 0, 'Winner: Juno'),
            Signal(3, 1, 'Winner: Kestrel'),
            Signal(3, 2, 'Winner: Kestrel'),
            Signal(0, 2, 'Add if missing: Juno'),
            Signal(2, 0, 'Race 7 is here already', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'compare-and-recopy',
        'Let it happen. Afterwards, compare all results and copy the wrong ones again.',
        verdict: Verdict.costs,
        result: 'Right in the end, four hours later.',
        because:
            'You compare anyway, so race 7 is found. But the second copy has the same gap, so you compare again until a full pass finds nothing.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'three-days-the-old-one-missed',
      story:
          'On Monday a podcast host moves its listeners to a new database, and stops saving to the old one. On Thursday evening the new one starts timing out. Going back would lose three days of changes.',
      facts: [
        'The two databases matched on Monday. The fault appears only when thousands read at once.',
        'Saving to both adds 5 ms to a save, which nobody notices.',
      ],
      question: 'What should have happened on Monday?',
      choices: [
        Choice(
          'backup-before-switch',
          'Take a full backup of the old database just before switching.',
          verdict: Verdict.breaks,
          result: 'Going back still loses three days.',
          because:
              'The backup holds what the old database held on Monday. The old database itself still has that.',
        ),
        Choice(
          'readers-stay-on-old',
          'Save to both, and leave readers on the old one for a few more weeks.',
          verdict: Verdict.breaks,
          result: 'The same fault, a few weeks later.',
          because:
              'Nobody reads from the new database, so it looks healthy. The fault waits for the first evening when thousands do.',
        ),
        Choice(
          'readers-move-saves-stay',
          'Move readers to the new one, and save to both for a few more weeks.',
          verdict: Verdict.fits,
          result: 'On Thursday, readers go back. Nothing is lost.',
          because:
              'Real evenings test the new database while the old one stays complete. Stop saving to it once a few weeks pass without trouble.',
        ),
        Choice(
          'keep-a-list-of-changes',
          'Save only to the new one, and keep each change in a file to replay.',
          verdict: Verdict.costs,
          result: 'You can go back, but only after a replay.',
          because:
              'The changes are all there. But three days of them must be replayed on Thursday evening, while listeners wait.',
        ),
      ],
    ),
    Scene(
      id: 'forty-thousand-library-members',
      story:
          'A library is moving its 40,000 members to a new database. A developer plans to save to both, copy, compare, and then move the readers. He expects it to take three weeks.',
      facts: [
        'Copying and checking all members takes four minutes.',
        'Most nights nobody uses the site between 3 and 5 a.m.',
        'The library does not mind a short closure if it is announced.',
      ],
      question: 'How would you move the members?',
      choices: [
        Choice(
          'three-week-plan',
          'Follow his plan, so that the site never closes.',
          verdict: Verdict.costs,
          result: 'It works, after three weeks of building.',
          because:
              'The plan is sound. All it avoids is a closure of a few minutes, at an hour when almost nobody comes.',
        ),
        Choice(
          'close-at-four',
          'Announce a closure at 4 a.m. Close, copy, check, and open on the new one.',
          verdict: Verdict.fits,
          result: 'Done by 4:15. No member is missing.',
          because:
              'While the site is closed nothing changes, so one copy is enough. If the check fails, reopen on the old one and try another night.',
        ),
        Choice(
          'open-at-four',
          'Copy at 4 a.m. with the site open, then switch over.',
          verdict: Verdict.breaks,
          result: 'A new member or a late edit is missing.',
          because:
              'Anyone who joins or edits behind the copier is saved only in the old database, and nobody is told.',
          onlyIf: 'someone joins or edits during those four minutes',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Stripe: online migrations at scale',
      'https://stripe.com/blog/online-migrations',
    ),
  ],
);
