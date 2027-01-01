import '../concept.dart';

const capTheorem = Concept(
  id: 'cap-theorem',
  name: 'CAP theorem',
  summary:
      'While a network break separates copies of data, you cannot keep every answer both up to date and available.',
  how:
      "A shop's database has copies in two cities and the link drops. A customer in one city asks for stock. The copy can refuse or wait, which keeps answers consistent. Or it can answer with what it has, which keeps it available but may be out of date.",
  avoid:
      'It only speaks about behaviour during a network split, and about strict meanings of consistent and available. Do not label a whole product with it.',
);

const backOfEnvelopeEstimation = Concept(
  id: 'back-of-envelope-estimation',
  name: 'Back-of-envelope estimation',
  summary:
      'Use round numbers and stated guesses to find the rough size of a problem before designing it.',
  how:
      'One million users each make 10 requests a day. That is 10 million requests, over about 100,000 seconds, so roughly 100 a second. If the peak is five times that, plan for 500. At 1 KB stored per request, that is about 10 GB a day.',
  avoid:
      'It is only as good as the guesses, so say them out loud. It does not replace load tests or real traffic numbers.',
);

const latencyVsThroughput = Concept(
  id: 'latency-vs-throughput',
  name: 'Latency vs throughput',
  summary:
      'Latency is how long one request takes, and throughput is how many get done each second.',
  how:
      'Writing 100 log lines to disk together saves 99 trips, so more lines are written each second. But the first line may wait 50 ms for the batch to fill. Measure slow cases too: a p99 of 2 seconds means 1 request in 100 takes longer than that.',
  avoid:
      'Do not batch if a person would notice the wait for the batch to fill. More throughput does not speed up a request that is slow on its own.',
);

const consistencyModels = Concept(
  id: 'consistency-models',
  name: 'Consistency models',
  summary:
      'Promises about what a read can see after a write, when data is kept in more than one place.',
  how:
      'After you change your photo, strong consistency means every later read sees the new one. Eventual consistency means a friend may see the old one for a while, though copies agree once writes stop. Causal consistency means nobody sees a reply before the message it answers.',
  avoid:
      'Do not demand the strongest promise everywhere, because it costs waiting and availability. A like count can lag. An account balance check usually cannot.',
);
