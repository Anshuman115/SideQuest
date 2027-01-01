import '../concept.dart';

const idempotency = Concept(
  id: 'idempotency',
  name: 'Idempotency',
  summary: 'Doing the same request again has the same effect as doing it once.',
  how:
      'Setting a seat to booked by Meera is safe to repeat. Adding ₹100 is not. For actions like that, the client sends a unique key, and the server stores it with the result. A repeat with the same key gets the stored result back.',
  avoid:
      'A key works only if retries reuse it and the server remembers it. It does not stop two separate requests with different keys.',
);

const retriesAndBackoff = Concept(
  id: 'retries-and-backoff',
  name: 'Retries and backoff',
  summary:
      'Try a failed request again, waiting longer each time, a limited number of times.',
  how:
      'Wait about 1 second, then 2, then 4, and stop after a few tries. Add a random amount to each wait, called jitter. Then 500 phones that failed together do not all come back together.',
  avoid:
      'Do not retry requests that will fail the same way, such as bad input. Repeating a payment or order is safe only if the server can spot duplicates.',
);

const circuitBreaker = Concept(
  id: 'circuit-breaker',
  name: 'Circuit breaker',
  summary:
      'After too many failures, stop calling a broken service for a while and fail at once.',
  how:
      'The caller tracks recent results. If, say, half of the last 20 calls to a maps service fail, it stops calling for 30 seconds. Then it lets a trial call through. Success resumes normal calls, and failure starts another wait.',
  avoid:
      'It does not repair anything, and callers still need something to do when it is open. A poorly set limit can block a healthy service.',
);

const bulkheadPattern = Concept(
  id: 'bulkhead-pattern',
  name: 'Bulkhead pattern',
  summary:
      'Give each kind of work its own limited resources, so one slow part cannot use up everything.',
  how:
      "A booking server has 100 worker threads. At most 20 may wait on the SMS provider. When that provider hangs, those 20 are stuck, but 80 remain to sell tickets. The name comes from the walls that divide a ship's hull.",
  avoid:
      'Reserved capacity can sit idle while another part is short. With only one kind of work, there is little to separate.',
);

const gracefulDegradation = Concept(
  id: 'graceful-degradation',
  name: 'Graceful degradation',
  summary:
      'When one part fails, keep the main job working and drop or simplify the rest.',
  how:
      "If the recommendation service is down, a grocery app shows last week's popular items, or nothing in that box. The customer can still fill the basket and pay. The fallback is chosen and tested before the failure.",
  avoid:
      'Do not fake anything that must be correct, such as a balance or a permission check. It is better to refuse than to guess.',
);

const fencingToken = Concept(
  id: 'fencing-token',
  name: 'Fencing token',
  summary:
      'A number that rises each time a lock is granted, so storage can reject writes from an old holder.',
  how:
      'Worker A gets token 33, then freezes. Its lock expires, and worker B gets token 34 and writes. When A wakes and writes with 33, the storage sees it has already accepted 34 and refuses. ZooKeeper and etcd offer numbers usable as tokens.',
  avoid:
      'It works only if the protected resource checks the token on every write. A lock alone, including Redis Redlock, does not provide this.',
);

const chaosEngineering = Concept(
  id: 'chaos-engineering',
  name: 'Chaos engineering',
  summary:
      'Cause failures on purpose, in a controlled way, to learn whether the system copes as you expect.',
  how:
      'State what should happen first. For example, if one of three servers is killed, orders still succeed. Kill it for a small share of traffic, watch the numbers and be ready to stop. A surprise is a problem found on your own schedule.',
  avoid:
      'Do not start without monitoring, a way to stop and limits on who is affected. It only tests the failures you thought to try.',
);

const connectionPoolExhaustion = Concept(
  id: 'connection-pool-exhaustion',
  name: 'Connection pool exhaustion',
  summary:
      'Every shared connection to a database or service is busy, so new requests wait or fail.',
  how:
      'A server keeps 10 database connections and reuses them. If queries slow from 10 ms to 2 seconds, those 10 can finish only 5 queries each second. Requests arriving faster than that line up until they time out.',
  avoid:
      'A bigger pool is not always the fix. It can overload the database. Look for slow queries, long transactions and connections that are never returned.',
);

const thunderingHerd = Concept(
  id: 'thundering-herd',
  name: 'Thundering herd',
  summary:
      'Many clients act at the same instant and overload something that could have served them spread out.',
  how:
      'A chat server restarts and 50,000 phones reconnect in the same second. Or many timers fire at midnight. Random delays spread the arrivals. Spread over 60 seconds, that is about 830 connections each second instead of 50,000 at once.',
  avoid:
      'Random delay does not help if total demand is still above capacity. It also makes some users wait longer on purpose.',
);

const memoryPressureEviction = Concept(
  id: 'memory-pressure-eviction',
  name: 'Memory pressure eviction',
  summary:
      'When a machine runs low on memory, Kubernetes removes some running pods to protect the rest.',
  how:
      'The kubelet watches free memory. Below a set threshold, it evicts pods, considering first those using more than they requested, along with their priority. A pod that requested 200 MB and uses 900 MB is a likely choice.',
  avoid:
      'Requests are not limits. A container that exceeds its memory limit can be killed even when the machine has room. Eviction does not fix a leak.',
);

const ledgerReconciliation = Concept(
  id: 'ledger-reconciliation',
  name: 'Ledger reconciliation',
  summary:
      "Regularly compare your money records with the bank's or payment provider's, and investigate every difference.",
  how:
      "Each night a job matches your payments with the provider's settlement report by ID, amount and status. You show 1,204 paid orders and the report shows 1,203. The one missing payment goes on a list for a person or a safe automatic rule.",
  avoid:
      "It finds mistakes after they happen and does not prevent them. A record missing from today's report may only be late.",
);

const deadlinePropagation = Concept(
  id: 'deadline-propagation',
  name: 'Deadline propagation',
  summary:
      'Pass the time left for a request on to every service it calls, so nobody works after the caller gave up.',
  how:
      'The app waits 3 seconds. The first service spends 1 second, then calls the next with only 2 seconds allowed. If that time runs out, the next service can stop its query instead of finishing an answer nobody will read.',
  avoid:
      'Each service has to check the deadline and cancel its own work. Stopping does not undo writes already made, and a timeout does not prove failure.',
);

const tailLatency = Concept(
  id: 'tail-latency',
  name: 'Tail latency',
  summary:
      'The slowest few requests, which can be far slower than the typical one and still affect many users.',
  how:
      'A p99 of 2 seconds means 1 request in 100 takes at least that long. If a page makes 100 independent calls, each with that 1% chance, about 63% of page loads include at least one slow call.',
  avoid:
      'An average hides it. Sending backup requests to cut it adds load, and is safe only for work that can be repeated.',
);
