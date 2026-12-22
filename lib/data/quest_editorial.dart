import '../domain/models.dart';

// The hook is the discovery surface. It should read like a production
// incident first, then force the learner to name the HLD decision underneath.
const _hookOverrides = <String, String>{
  'upi-double-tap':
      'You tap Pay.\n\nThe bank debits your account.\n\nYour app times out before the response arrives.\n\nYou tap Pay again.\n\nHow do you prevent two successful payments?',
  'whatsapp-group':
      'You send one message to 1,024 people.\n\nSome are online. Some are offline. Some reconnect three hours later.\n\nDoes the server write 1,024 copies immediately, or does delivery happen somewhere else?',
  'celebrity-post':
      'A celebrity posts.\n\nTen million people open the app in minutes.\n\nThe post is tiny. One database row is not.\n\nWhat breaks first when one key becomes hotter than the rest of the database?',
  'concert-seat-lock':
      'IRCTC opens Tatkal at 10:00 AM.\n\n25 lakh people hit the button at 10:00:00.\n\nThere are 4 seats left.\n\nHow do 4 requests win without selling the same seat twice?',
  'push-notification-fanout-storm':
      'Zomato starts a sale.\n\n50 million phones need the notification.\n\nAre you really making 50 million Firebase calls at once?\n\nWhat absorbs the spike, and what happens when the provider throttles you?',
  'content-moderation-upload-pipeline':
      'Your upload limit is 5 MB.\n\nA 50 MB file is still streaming when the API gateway hits its 30-second timeout.\n\nThe client receives 200 OK before validation finishes.\n\nHow did that happen, and who owns the safety boundary?',
  'dropbox-sync-conflict':
      'You pause a movie on your phone and resume it on your TV at the exact same second.\n\nNetflix knew where you stopped.\n\nIs your phone constantly sending playback progress to a server for millions of viewers?\n\nWhat happens when both devices update while offline?',
  'search-autocomplete-latency':
      'You type three letters.\n\nSuggestions appear before your finger stops moving.\n\nAre they querying the primary database on every keystroke?\n\nWhat changes when millions of users search at once?',
  'flash-sale-inventory-oversell':
      'A flash sale has 100 units.\n\n50,000 buyers press Buy Now.\n\nThe database is healthy. The stock counter is the bottleneck.\n\nHow do you guarantee that the 101st reservation never becomes real?',
  'image-thumbnail-pipeline-scale':
      'One upload.\n\nThree image sizes.\n\nA million viewers.\n\nDo you resize on every request, or once in the background?',
  'queue-backpressure-flood':
      'The queue is durable and the messages are safe.\n\nThe queue still grows every minute.\n\nWorkers are processing slower than producers are publishing.\n\nWhen does durability become the outage?',
  'thundering-herd-restart-storm':
      'The network recovers.\n\nEvery service reconnects in the same second.\n\nThe database was healthy before the recovery and dead after it.\n\nWhy did recovery create the outage?',
  'multi-region-conflict-resolution':
      'A user in Mumbai edits a document.\n\nA user in Virginia edits the same paragraph one second later.\n\nBoth regions accept the write.\n\nWhich version is correct when replication catches up?',
  'load-balancer-choice':
      'Traffic is balanced.\n\nOne server is at 95% CPU while another sits at 12%.\n\nThe load balancer says everything is fine.\n\nWhat did it actually measure?',
  'distributed-trace-latency-spike':
      'Checkout p99 jumps from 200 ms to 4 seconds.\n\nThe app server is green. The database is green.\n\nSomewhere between the client and the payment provider, one hop is lying.\n\nHow do you find it without guessing?',
  'mobile-game-leaderboard-scale':
      'Ten million players update their scores continuously.\n\nShow rank 4,213,000 must still return instantly.\n\nDo you sort ten million rows every time someone opens the leaderboard?',
  'notification-digest-batching':
      'Forty people like your photo in ten minutes.\n\nOne push per like gets the app muted.\n\nOne push per day is too late.\n\nHow do you batch the right events without losing the meaning?',
  'api-versioning-mobile-break':
      'You rename one JSON field.\n\nThe web app is fine.\n\nA 14-month-old mobile app starts crashing in production.\n\nHow do you evolve an API without breaking clients you cannot force to update?',
  'grpc-vs-rest-internal':
      'A million internal calls cross your network every minute.\n\nThe services are fast. The payloads are not.\n\nIs JSON now the bottleneck, or are you optimizing the wrong hop?',
  'netflix-recommendation-serving':
      'The recommendation model takes six hours to train.\n\nThe homepage must load in 200 milliseconds.\n\nYou cannot run the heavy model for every request.\n\nWhere does the expensive work happen?',
  'payment-gateway-circuit-breaker':
      'The payment provider starts timing out.\n\nYour checkout retries every request.\n\nThe provider recovers, but your retry storm keeps it down.\n\nWhere does the circuit open, and who gets a safe answer?',
  'cdc-search-index-sync':
      'A customer changes their address.\n\nThe profile page shows the new value. Search still returns the old one.\n\nWhich system is the source of truth while the index catches up?',
  'replica-failover-lag':
      'The primary database fails.\n\nThe replica is promoted in seconds.\n\nA user refreshes and sees yesterday\'s data.\n\nHow much data did the failover silently lose?',
  'feature-flag-inconsistent-ux':
      'A feature flag turns on for half your users.\n\nOne request sees the new checkout. The next sees the old one.\n\nWhat does a consistent rollout mean when caches and regions disagree?',
  'chat-presence-status':
      'The green dot says online.\n\nThe phone lost Wi-Fi two minutes ago.\n\nMillions of users are watching that tiny status change.\n\nHow do you make presence feel real when the network never is?',
  'database-leader-crash':
      'The primary dies at 3 a.m.\n\nTwo replicas still believe they can accept writes.\n\nOnly one leader can commit the next history.\n\nHow does quorum choose safely?',
  'cache-cluster-resize':
      'You add one cache server.\n\nA naive hash moves almost every key.\n\nThe database gets hit by a wall of misses.\n\nHow do you scale the cache without creating the outage?',
  'cap-theorem-checkout':
      'The region link is down.\n\nBoth regions still receive checkout requests for the same inventory.\n\nDo you keep selling, or preserve one correct answer?',
  'connection-pool-exhaustion-spike':
      'Traffic goes up 3x during a flash sale.\n\nDatabase CPU is barely moving.\n\nEvery application connection is busy and new requests wait at the door.\n\nWhy is a healthy database still timing out?',
  'ab-test-experiment-store':
      'Variant A appears on the web. Variant B appears in push.\n\nThe same user received both experiences.\n\nHow do every service and every channel agree on one experiment bucket?',
  'click-analytics-write-heavy-ingestion':
      'A million clicks arrive every second.\n\nThe database has plenty of total capacity.\n\nOne viral link still turns a single counter row into a hot key.\n\nWhich write do you refuse to perform directly?',
  'webhook-exactly-once-illusion':
      'A webhook arrived twice.\n\nThe provider says exactly once.\n\nYour incident review found the webhook processed twice.\n\nWhich boundary actually guarantees what?',
};

const _titleOverrides = <String, String>{
  'push-notification-fanout-storm':
      '50 million phones need a sale alert. How does fan-out avoid a provider meltdown?',
  'webhook-exactly-once-illusion':
      'A webhook arrived twice. What keeps it safe?',
  'concert-seat-lock':
      '25 lakh requests hit four seats. Who gets through without an oversell?',
  'content-moderation-upload-pipeline':
      'A 50 MB upload got 200 OK before validation. Where did the safety boundary fail?',
  'dropbox-sync-conflict':
      'Two devices changed the same state offline. Which version wins?',
  'flash-sale-inventory-oversell':
      '100 units, 50,000 buyers. How do you stop the 101st sale?',
  'image-thumbnail-pipeline-scale':
      'One upload, three sizes, a million viewers. Resize once or forever?',
  'queue-backpressure-flood':
      'The queue is healthy, but its backlog never stops growing. What gives?',
  'thundering-herd-restart-storm':
      'Recovery brings every client back at once. How do you survive the herd?',
  'multi-region-conflict-resolution':
      'Two regions accept conflicting writes. Which one is allowed to win?',
  'distributed-trace-latency-spike':
      'Checkout is slow, but every dashboard is green. Which hop is lying?',
};

const _questionOverrides = <String, String>{
  'upi-double-tap': 'How do you make a payment retry safe?',
  'whatsapp-group': 'Where does message fan-out happen?',
  'celebrity-post': 'What breaks when one post gets millions of reads?',
  'rate-limiter-abuse': 'Where should a shared rate limit live?',
  'url-shortener-collisions': 'How do you create short IDs without collisions?',
  'instagram-explore-fanout':
      'Do you build the feed when a post is written or read?',
  'chat-presence-status':
      'How can an online status stay useful when networks fail?',
  'search-autocomplete-latency':
      'How do suggestions stay fast as traffic grows?',
  'concert-seat-lock':
      'How do four requests win four seats without an oversell?',
  'database-leader-crash': 'How does a cluster choose one safe leader?',
  'cache-cluster-resize': 'How do you add a cache node without a miss storm?',
  'cdn-video-thumbnails': 'Where should popular thumbnails be served from?',
  'load-balancer-choice': 'What should a load balancer measure before routing?',
  'replica-failover-lag':
      'What happens when a replica is promoted with stale data?',
  'cap-theorem-checkout':
      'During a partition, do you choose consistency or availability?',
  'cdc-search-index-sync': 'How does search catch up after a profile change?',
  'distributed-trace-latency-spike':
      'How do you find the slow hop in a green dashboard?',
  'payment-gateway-circuit-breaker':
      'When should checkout stop calling a failing provider?',
  'queue-backpressure-flood': 'What do you do when workers cannot keep up?',
  'webhook-exactly-once-illusion': 'Which boundary must deduplicate a webhook?',
  'push-notification-fanout-storm':
      'How do you send one alert to millions of phones?',
  'two-phase-commit-vs-saga':
      'When should a workflow compensate instead of block?',
  'split-brain-leader-election':
      'How does a cluster stop two leaders from writing?',
  'gossip-protocol-membership':
      'How do nodes learn who is alive without a full mesh?',
  'service-discovery-deploy-failure':
      'What happens when discovery serves a dead address?',
  'service-mesh-sidecar-latency': 'When does a sidecar hop cost too much?',
  'clock-skew-lock-ttl': 'What can clock drift do to a distributed lock?',
  'chaos-engineering-spof': 'How do you find a hidden single point of failure?',
  'blue-green-schema-break':
      'How do you change a schema while old code still runs?',
  'canary-release-regression': 'What makes a canary reveal a real regression?',
  'feature-flag-inconsistent-ux':
      'How does one user get one stable feature choice?',
  'api-versioning-mobile-break':
      'How do you change an API without breaking old phones?',
  'graphql-n-plus-one-scale':
      'Why does one GraphQL query become hundreds of database calls?',
  'grpc-vs-rest-internal':
      'When is a binary internal protocol worth the trade-off?',
  'mtls-rotation-outage':
      'How do you rotate service certificates without an outage?',
  'connection-pool-exhaustion-spike':
      'Why can a healthy database still time out?',
  'thundering-herd-restart-storm':
      'How do you stop every client reconnecting at once?',
};

const _optionOverrides = <String, String>{
  'idempotency-key': 'Reuse one idempotency key for the payment.',
  'depends-fanout': 'Store the message once. Fan out delivery separately.',
  'hot-partition-stampede':
      'The hot key overloads one partition and its cache path.',
  'shared-redis-counter': 'Use shared atomic state, such as Redis.',
  'sharded-id-generator': 'Use unique IDs with safe collision handling.',
  'precomputed-at-write':
      'Precompute normal feeds, then merge hot accounts at read time.',
  'websocket-connection-state':
      'Track sessions and publish presence to authorized subscribers.',
  'precomputed-prefix-index': 'Use a prefix index with a cached top-k result.',
  'distributed-lock-or-conditional-update':
      'Use an atomic reservation or conditional update.',
  'raft-majority-vote': 'Require a majority vote before a node becomes leader.',
  'consistent-hashing-ring': 'Use virtual nodes so only some keys move.',
  'cdn-edge-replication': 'Let a CDN cache thumbnails near the viewer.',
  'l4-vs-l7-visibility': 'L4 sees transport data. L7 can route by HTTP fields.',
  'replica-lag': 'The replica had not applied the latest write.',
  'cp-vs-ap-choice':
      'Choose per operation: wait for quorum or reconcile later.',
  'cdc-tails-wal': 'Tail the database log and update the index from events.',
  'shared-trace-id-spans':
      'Propagate one trace ID and record a span at each hop.',
  'circuit-breaker-fail-fast':
      'Set deadlines and fail fast when the provider is unhealthy.',
  'scale-and-signal-backpressure':
      'Slow or reject producers when workers fall behind.',
  'idempotent-handler-regardless':
      'Treat every webhook as repeatable and deduplicate it.',
  'parallel-batch-workers':
      'Queue durable fan-out jobs and process them with rate limits.',
  'saga-compensate':
      'Use local steps with a compensating action for each failure.',
  'quorum-majority': 'Only a quorum-backed candidate can become leader.',
  'gossip-random-peers': 'Share membership with a few random peers each round.',
  'stale-registry-entry': 'Remove dead targets and refresh endpoint state.',
  'sidecar-hop-overhead':
      'Count the extra proxy hop on both sides of every call.',
  'clock-disagreement': 'A paused holder can lose its lease before it writes.',
  'shared-hidden-dependency':
      'Find the shared config, DNS, or secrets dependency.',
  'shared-db-migration': 'Keep the old schema working until traffic moves.',
  'real-traffic-diversity': 'Canary with real traffic shapes, users, and load.',
  'deterministic-bucketing': 'Hash each user into one stable rollout bucket.',
};

String _shortOption(String value) {
  final clean = value.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (clean.length <= 78) return clean;
  final colon = clean.indexOf(':');
  if (colon >= 28 && colon <= 82) {
    return '${clean.substring(0, colon).trim()}.';
  }
  final semicolon = clean.indexOf(';');
  if (semicolon >= 28 && semicolon <= 82) {
    return '${clean.substring(0, semicolon).trim()}.';
  }
  final comma = clean.indexOf(',');
  if (comma >= 28 && comma <= 82) {
    return '${clean.substring(0, comma).trim()}.';
  }
  return '${clean.substring(0, 75).trimRight()}...';
}

String _shortQuestion(String value) {
  final clean = value.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (clean.length <= 100) return clean;
  for (final marker in [', and ', ' and how ', ' or ']) {
    final cut = clean.indexOf(marker, 42);
    if (cut > 0) return '${clean.substring(0, cut).trimRight()}?';
  }
  final sentence = clean.indexOf('.', 60);
  if (sentence > 0 && sentence <= 125) return clean.substring(0, sentence + 1);
  return '${clean.substring(0, 97).trimRight()}?';
}

String _paragraphize(String value) {
  final trimmed = value.trim();
  if (trimmed.contains('\n\n')) return trimmed;
  final normalized = trimmed.replaceAll(RegExp(r'[ \t]+'), ' ');
  final sentences = normalized
      .split(RegExp(r'(?<=[.!?])\s+'))
      .map((sentence) => sentence.trim())
      .where((sentence) => sentence.isNotEmpty)
      .toList();
  if (sentences.length < 2) return normalized;
  return sentences.join('\n\n');
}

String questStory(SideQuest quest) =>
    _hookOverrides[quest.id] ?? _paragraphize(quest.hook);

String questLead(SideQuest quest) {
  final first = questStory(quest)
      .split(RegExp(r'\n+'))
      .map((line) => line.trim())
      .firstWhere((line) => line.isNotEmpty, orElse: () => quest.title);
  return first;
}

SideQuest editorialQuest(SideQuest quest) => SideQuest(
  id: quest.id,
  slug: quest.slug,
  eyebrow: quest.eyebrow,
  title: _titleOverrides[quest.id] ?? quest.title,
  hook: questStory(quest),
  question: _questionOverrides[quest.id] ?? _shortQuestion(quest.question),
  estimate: quest.estimate,
  estimatedSeconds: quest.estimatedSeconds,
  difficulty: quest.difficulty,
  options: quest.options
      .map(
        (option) => QuestOption(
          _optionOverrides[option.id] ?? _shortOption(option.label),
          option.isCorrect,
          option.feedback,
          id: option.id,
          position: option.position,
        ),
      )
      .toList(growable: false),
  answer: quest.answer,
  eli5: quest.eli5,
  engineering: quest.engineering,
  concepts: quest.concepts,
  scaleTwist: quest.scaleTwist,
  tradeoff: quest.tradeoff,
  status: quest.status,
  sources: quest.sources,
  interviewFollowup: quest.interviewFollowup,
);
