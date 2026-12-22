import '../concepts/architecture.dart';
import '../concepts/messaging.dart';
import '../concepts/scalability.dart';
import '../concepts/storage.dart';
import '../picture.dart';
import '../quest.dart';

const clickAnalyticsWriteHeavyIngestion = Quest(
  title: 'One link, 20,000 clicks',
  domain: Domain.queues,
  level: 2,
  concept: writeHeavyIngestion,
  related: [appendOnlyLog, kafka, hotPartition],
  scene: Scene(
    id: 'click-analytics-write-heavy-ingestion',
    story:
        'A short link appears in a cricket final advert. People tap it, stare at a blank page for seconds, and give up.',
    facts: [
      'Clicks peak at 20,000 a second, nearly all on this one link.',
      'Each click adds 1 to the link\'s row before the visitor moves on.',
      'One row takes about 1,000 updates a second. The database is otherwise idle.',
      'The advertiser pays per click. The count may be a minute old.',
    ],
    question: 'How should the clicks be counted?',
    choices: [
      Choice(
        'bigger-counter-database',
        'Move the counter to a database server twice as powerful.',
        verdict: Verdict.breaks,
        result: 'At best 2,000 clicks a second get through, against 20,000.',
        because:
            'Twice the power does not change the rule. Updates to one row still go one after another.',
      ),
      Choice(
        'ten-counter-rows',
        'Split the counter over ten rows, and add them when read.',
        verdict: Verdict.breaks,
        result: 'Only half the clicks get through each second.',
        because:
            'Ten rows take about 10,000 updates a second. The queue of visitors keeps growing for as long as the peak lasts.',
        picture: Bars(
          'Updates each second at the peak',
          unit: 'a second',
          bars: [
            Bar.amount('One row can take', 1000),
            Bar.amount('Ten rows can take', 10000),
            Bar.amount('Clicks arriving', 20000, tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'totals-in-server-memory',
        'Count in each web server\'s memory, and save totals every ten seconds.',
        verdict: Verdict.costs,
        result: 'Fast. A crashed server takes its clicks with it.',
        because:
            'The row gets a few updates every ten seconds. But up to ten seconds of clicks exist only in memory, and each one is billable.',
        onlyIf: 'a server crashes between two saves',
      ),
      Choice(
        'append-then-add-in-batches',
        'Append each click to a replicated log, and add them up in batches.',
        verdict: Verdict.fits,
        result: 'Visitors move on at once. The clicks are safe.',
        because:
            'Adding a line to a log changes nothing already there, so thousands can be written together. A job reads ten seconds of lines and updates the row once.',
        picture: Messages(
          'Ten seconds at the peak',
          actors: ['Web', 'Log', 'Adder', 'Database'],
          signals: [
            Signal(0, 1, 'Append one click'),
            Signal(1, 0, 'Stored', tone: Tone.good),
            Signal.note(0, 'Sends visitor on'),
            Signal(1, 2, '200,000 clicks'),
            Signal(2, 3, 'Add 200,000', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Record each event as it arrives, and update the shared total later, once for many events.',
  limit:
      'The total trails the clicks. If an advert must stop at exactly its millionth click, a count that is seconds old is too late.',
  alternative:
      'If losing a few seconds of counts is acceptable, totals in server memory work and there is no log to run.',
  why: [
    Explanation(
      'Why is one row the limit on an idle database?',
      'Only one update can change a row at a time, and the next waits until it is saved. The other processors sit idle while the updates go in single file.',
    ),
    Explanation(
      'Will one viral link overload one part of the log?',
      'It can, if clicks are sent to parts of the log by link. A count does not care about order, so spread them over all the parts and add the results.',
    ),
    Explanation(
      'What else does the raw log give you?',
      'If a bug miscounts, you can read the clicks again and recount, for as long as the log keeps them. A single number on a row cannot be checked.',
    ),
  ],
  twist: Scene(
    id: 'click-adder-crashes',
    story:
        'The job adds 200,000 clicks to the row, then crashes before it saves how far it has read in the log. It restarts.',
    facts: [
      'The advertiser pays per click.',
      'The job saves its place in the log separately from the total.',
    ],
    question: 'How do you count each click once?',
    choices: [
      Choice(
        'save-place-before-adding',
        'Save its place in the log first, then add to the row.',
        verdict: Verdict.breaks,
        result: 'A whole batch of clicks can vanish.',
        because:
            'After a restart the job reads from the saved place, past clicks it never added.',
        onlyIf: 'it crashes between the two steps',
      ),
      Choice(
        'total-and-place-together',
        'Save the new total and its place in one database transaction.',
        verdict: Verdict.fits,
        result: 'Each click is counted once.',
        because:
            'Both are saved or neither is. After a restart, the job carries on from the place that matches the total.',
        picture: Messages(
          'A crash after the save',
          actors: ['Log', 'Adder', 'Database'],
          signals: [
            Signal(0, 1, 'Lines 1 to 200,000'),
            Signal(1, 2, 'Total and place, together', tone: Tone.good),
            Signal.note(1, 'Crashes, restarts'),
            Signal(2, 1, 'You are at line 200,000'),
            Signal(0, 1, 'Line 200,001 onwards'),
          ],
        ),
      ),
      Choice(
        'remember-every-click-id',
        'Save each click\'s ID with the total, in one transaction, and skip repeats.',
        verdict: Verdict.costs,
        result: 'Right totals, and a stored row for every click.',
        because:
            'Repeats are caught. But at peak that is 72 million new rows an hour, to do what one saved place can do.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'zombie-total-weekend',
      story:
          'A game\'s home screen shows how many zombies all players have beaten. During a weekend event, finishing a level starts to stall.',
      facts: [
        'Players beat 10,000 zombies a second. Each adds 1 to one row.',
        'That row takes about 1,000 updates a second.',
        'The total may be 30 seconds old, and slightly low.',
        'Two people run the game. They have no queue or log service.',
      ],
      question: 'How should the total be counted?',
      choices: [
        Choice(
          'zombie-log-service',
          'Set up a replicated log, and add the zombies up from it.',
          verdict: Verdict.costs,
          result: 'Crashes lose nothing, but there is a new system.',
          because:
              'It works. But two people now look after a log service to protect a number that may be slightly low.',
        ),
        Choice(
          'zombie-bigger-database',
          'Move to a database server twice as powerful.',
          verdict: Verdict.breaks,
          result: 'Finishing a level still stalls.',
          because:
              'Even twice the speed is 2,000 updates a second on that row, against 10,000 arriving.',
        ),
        Choice(
          'zombie-memory-sums',
          'Count in each game server\'s memory, and add the sums every five seconds.',
          verdict: Verdict.fits,
          result: 'Levels finish at once.',
          because:
              'The row gets a few updates every five seconds. A crash loses a few seconds of zombies, which this total can afford.',
        ),
      ],
    ),
    Scene(
      id: 'metro-gates-rush-hour',
      story:
          'At rush hour the gates at a metro\'s central station take seconds to open. Smaller stations are fine.',
      facts: [
        'Each tap saves the trip and adds 1 to its station\'s total.',
        'One row takes 100 updates a second. This station gets 400 taps a second.',
        'Every trip is billed. Staff totals may be a minute old.',
        'The database can take far more new rows a second than this.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'station-total-own-table',
          'Move the station totals to their own table, updated on each tap.',
          verdict: Verdict.breaks,
          result: 'The gates are just as slow.',
          because:
              'The total is still one row, and all 400 taps a second still line up to change it.',
        ),
        Choice(
          'save-trip-add-later',
          'Save only the trip, and add up station totals every 30 seconds.',
          verdict: Verdict.fits,
          result: 'Gates open at once. Totals trail slightly.',
          because:
              'Each tap adds its own new row, so no tap waits for another. One job updates each station total twice a minute.',
        ),
        Choice(
          'count-trips-on-screen-load',
          'Save only the trip, and count them all whenever staff look.',
          verdict: Verdict.costs,
          result: 'Fast gates. Each screen refresh recounts the day.',
          because:
              'Nothing is lost and no row is shared. But the count grows heavier with every trip, on every refresh.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL: a second update of a row waits for the first',
      'https://www.postgresql.org/docs/current/transaction-iso.html',
    ),
    Source(
      'Apache Kafka design: saving your place with your output',
      'https://kafka.apache.org/43/design/design/',
    ),
  ],
);
