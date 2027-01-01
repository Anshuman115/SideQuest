import '../concept.dart';

const invertedIndex = Concept(
  id: 'inverted-index',
  name: 'Inverted index',
  summary:
      'For every word, a list of the documents that contain it, so a search does not have to read every document.',
  how:
      'A help desk files each ticket under every word in it. "Refund" leads to tickets 12, 88 and 140. "Late" leads to 88 and 301. A search for both compares two short lists and finds 88. When a ticket is saved, its number is added to the list of each of its words.',
  avoid:
      'Every edit to a document must also update its lists, so saving gets slower. For a few thousand short documents, reading them all is simpler.',
);

const storingFutureTimes = Concept(
  id: 'storing-local-time',
  name: 'Storing local time',
  summary:
      'Save a future appointment as the wall clock time and the place, and work out the exact moment later.',
  how:
      'A dentist in Rome books 09:00 for next May. Save "09:00, 12 May, Europe/Rome". The time zone database knows when Rome changes its clocks. From it, the app works out that 09:00 there is 07:00 UTC in May and 08:00 UTC in January.',
  avoid:
      'Do not use it for things that already happened. A payment or a log line is an exact moment, so save UTC.',
);

const tablePartitioning = Concept(
  id: 'table-partitioning',
  name: 'Table partitioning',
  summary:
      'Split one big table into pieces by a column such as date, so a whole piece can be dropped or skipped.',
  how:
      'A web shop keeps page views in one piece per week. A report on last week reads one piece. Removing a week drops its piece, without touching rows one by one. The database picks the right piece from the date, so queries still name one table.',
  avoid:
      'It does not help when the rows to delete are scattered over all the pieces. Someone must also create each new piece in time, or saving fails.',
);

const streamingResults = Concept(
  id: 'streaming-results',
  name: 'Streaming results',
  summary:
      'Send a large answer in small parts as you read it, so memory holds one part at a time.',
  how:
      'A bank statement has 900,000 lines. The program asks the database for 500 lines, writes them to the reply, drops them and asks for the next 500. Memory stays flat however long the statement is, and the first lines arrive at once.',
  avoid:
      'A slow reader keeps the database busy for the whole download. If everyone wants the same file, build it once and share it.',
);

const distinctCounting = Concept(
  id: 'counting-distinct',
  name: 'Counting distinct',
  summary:
      'Count different people or things once each, using full lists or small summaries that can be merged.',
  how:
      'Two shops had 100 and 80 customers. Together that is anything from 100 to 180, and the two counts cannot tell you. Merge the lists and you know. A HyperLogLog replaces each list with about 12 KB in Redis, merges the same way, and is usually within 1 or 2%.',
  avoid:
      'A summary gives an estimate and cannot name anyone. If you will only ever ask about one day at a time, a plain count for that day is enough.',
);
