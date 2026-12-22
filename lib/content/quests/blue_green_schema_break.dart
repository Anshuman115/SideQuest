import '../concepts/architecture.dart';
import '../picture.dart';
import '../quest.dart';

const blueGreenSchemaBreak = Quest(
  title: 'The rename that broke bookings',
  domain: Domain.releases,
  level: 2,
  concept: blueGreenDeployment,
  related: [onlineSchemaChange],
  scene: Scene(
    id: 'blue-green-schema-break',
    story:
        'A salon booking site runs its old version, blue, with the new one, green, ready beside it. An engineer renames the phone column to mobile for green. Customers are still on blue, and every booking now fails.',
    facts: [
      'Blue and green read and write the same database.',
      'After moving to green, you want a day to switch back.',
      'Customers book at all hours.',
    ],
    question: 'How should the new column name have been released?',
    choices: [
      Choice(
        'rename-at-switch',
        'Run the rename at the moment you move customers to green.',
        verdict: Verdict.breaks,
        result: 'Your way back to blue is gone.',
        because:
            'Blue still asks for phone. Switching back means renaming again in the middle of an emergency, and that rename breaks green.',
        picture: Holders('After moving to green', [
          Holder('Database', ['Has mobile, no phone']),
          Holder('Green', ['Asks for mobile']),
          Holder('Blue, your way back', ['Asks for phone'], tone: Tone.bad),
        ]),
      ),
      Choice(
        'copy-database',
        'Copy the database once for green, with the new name.',
        verdict: Verdict.breaks,
        result: 'Green is missing bookings made after the copy.',
        because:
            'Customers keep booking on blue while you prepare. Those rows never reach the copy, and switching back would lose whatever green took.',
      ),
      Choice(
        'write-both-columns',
        'Add a mobile column. Green writes both names and still reads phone.',
        verdict: Verdict.fits,
        result: 'Bookings work on blue, on green and back again.',
        because:
            'Blue finds phone as before. Green keeps it correct, so you can return at any time. After blue is retired, copy the old values and move reads.',
        picture: Messages(
          'Switching to green, then back',
          actors: ['Blue', 'Database', 'Green'],
          signals: [
            Signal.note(1, 'Has phone and mobile'),
            Signal(0, 1, 'Booking: phone'),
            Signal(2, 1, 'Booking: phone and mobile'),
            Signal(0, 1, 'Back on blue: read phone'),
            Signal(1, 0, 'Every number is there', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'close-and-rename',
        'Close the site for ten minutes, rename, and open on green.',
        verdict: Verdict.costs,
        result: 'It works, after ten minutes with no bookings.',
        because:
            'No old code meets the new name. But customers are turned away, and going back to blue needs a second closure to undo the rename.',
      ),
    ],
  ),
  takeaway:
      'While two versions share a database, make only changes both can live with. Remove the old shape later.',
  limit:
      'Writing two columns adds code and a cleanup job. If nobody finishes the cleanup, both names stay for years.',
  alternative:
      'If a short closure is acceptable and you will never need blue again, renaming during it is much less work.',
  why: [
    Explanation(
      "Blue's code did not change. Why did it break?",
      'The database under it did. Blue asks for a column called phone, and after the rename there is no column with that name.',
    ),
    Explanation(
      'When do old rows get their mobile value?',
      'After blue is retired. Copy phone into mobile wherever the two differ, a small batch at a time. Only then release code that reads mobile.',
    ),
    Explanation(
      'Is this only about renames?',
      'No. Dropping a column, changing its type, or requiring a new one can each break the version that does not expect it.',
    ),
  ],
  twist: Scene(
    id: 'green-becomes-the-way-back',
    story:
        'Blue is retired and green is live. You have copied every phone value into mobile. The next version, which reads mobile, is ready to go out.',
    facts: [
      'If the new version misbehaves, you switch back to green.',
      'Green reads phone and writes both columns.',
    ],
    question: 'What should the new version write?',
    choices: [
      Choice(
        'write-mobile-only',
        'Only mobile, because nothing in the new version reads phone.',
        verdict: Verdict.breaks,
        result: 'Back on green, new numbers are missing.',
        because:
            'Green still reads phone. Bookings taken by the new version never filled it.',
        onlyIf: 'you switch back to green',
        picture: Holders('One booking, taken by the new version', [
          Holder('Database row', ['mobile: filled', 'phone: empty']),
          Holder('Green, after return', [
            'Reads phone and finds nothing',
          ], tone: Tone.bad),
        ]),
      ),
      Choice(
        'keep-writing-both',
        'Both columns. Drop phone in a later release.',
        verdict: Verdict.fits,
        result: 'You can return to green and lose nothing.',
        because:
            'Green is now the version you may return to, so what it reads must stay correct. Drop phone once no version you might return to reads or writes it.',
      ),
      Choice(
        'drop-phone-now',
        'Only mobile, and drop phone in this release to finish the job.',
        verdict: Verdict.breaks,
        result: 'Every booking on green fails after a return.',
        because:
            'Green asks for a column that has gone. It is the first mistake again, one release later.',
        onlyIf: 'you switch back to green',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'cart-format-two-versions',
      story:
          "A grocery app keeps each shopper's basket in a cache. The new version saves baskets in a new format. In a test, you switch back to the old version, and anyone who used the new one gets an error.",
      facts: [
        'Both versions use the same cache.',
        'Shoppers must keep their baskets through any switch.',
      ],
      question: 'How should the new format be introduced?',
      choices: [
        Choice(
          'clear-on-switch',
          'Empty the cache at the moment of every switch.',
          verdict: Verdict.breaks,
          result: "Every shopper's basket is emptied.",
          because:
              'The errors stop, because there is nothing left to read. The baskets were the thing to keep.',
        ),
        Choice(
          'read-both-first',
          'First release code that reads both formats. Write the new one later.',
          verdict: Verdict.fits,
          result: 'Baskets load on either version.',
          because:
              'When the new format first appears, the version you would return to already understands it.',
        ),
        Choice(
          'separate-caches',
          'Give each version a cache of its own.',
          verdict: Verdict.breaks,
          result: 'Baskets vanish when shoppers change version.',
          because:
              'Nothing crashes, but a basket saved by one version is not in the cache the other one reads.',
        ),
      ],
    ),
    Scene(
      id: 'required-column-blocks-old',
      story:
          "A gym's new version gives each member a referral code. Its release adds the column, fills in a code for everyone, and makes the column required. Sign-ups on the old version, still live, start failing.",
      facts: [
        'Both versions share the database.',
        'The database rejects a code that another member already has.',
        'You may need to go back to the old version.',
      ],
      question: 'How should the column have been added?',
      choices: [
        Choice(
          'optional-until-retired',
          'Leave it optional until nobody can return to the old version.',
          verdict: Verdict.fits,
          result: 'Both versions sign members up.',
          because:
              'The old version ignores the column, so the new one must cope with members who have no code. Once the old one is gone for good, fill the gaps, then require it.',
        ),
        Choice(
          'require-after-switch',
          'Make it required just after moving everyone to the new version.',
          verdict: Verdict.breaks,
          result: 'Going back stops all sign-ups.',
          because:
              'The rule stays in the database when the code goes back, and the old version cannot meet it.',
          onlyIf: 'you need to go back to the old version',
        ),
        Choice(
          'one-fixed-default',
          'Give the column one fixed default code, so old sign-ups have a value.',
          verdict: Verdict.breaks,
          result: 'The second sign-up on the old version fails.',
          because:
              'Every member the old version adds gets the same code, and codes may not repeat.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Martin Fowler, Blue Green Deployment',
      'https://martinfowler.com/bliki/BlueGreenDeployment.html',
    ),
    Source(
      'Danilo Sato, Parallel Change',
      'https://martinfowler.com/bliki/ParallelChange.html',
    ),
  ],
);
