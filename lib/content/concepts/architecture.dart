import '../concept.dart';

const fanOutOnWrite = Concept(
  id: 'fan-out-on-write',
  name: 'Fan-out on write',
  summary:
      "When someone posts, copy the post into every follower's feed right away, so opening a feed is a cheap read.",
  how:
      "A background worker finds the followers and adds the post to each one's feed list. A reader then loads one ready list. The cost moves to posting. A shop with 500 followers causes 500 small writes. An account with 10 million followers causes 10 million, so many apps merge those accounts' posts at read time.",
  avoid:
      'Do not use it for accounts with huge follower counts, or for feeds few people open. It also does not make a post appear everywhere at once.',
);

const eventDrivenArchitecture = Concept(
  id: 'event-driven-architecture',
  name: 'Event-driven architecture',
  summary:
      'Services announce what happened, and other services react, so the sender does not need to know who is listening.',
  how:
      'The order service publishes "order placed" to a broker, a server that stores and delivers messages. Billing sends an invoice. The warehouse starts packing. Adding a loyalty points service means adding one more subscriber, with no change to the order service. Each reader may be seconds behind and may see a message twice.',
  avoid:
      'Do not use it when the caller needs an answer now, such as whether a password is correct. It makes one request harder to trace across services.',
);

const changeDataCapture = Concept(
  id: 'change-data-capture',
  name: 'Change data capture',
  summary:
      "Read the database's own log of changes and send each inserted, updated or deleted row to other systems.",
  how:
      "A tool such as Debezium follows the log the database already writes. When a product's price changes from 90 to 100, it emits an event for that row, and the search index updates. The application writes to the database as before, and nobody has to poll the table every minute.",
  avoid:
      'It reports row changes, not why they happened. Table changes can break readers. Events arrive after a delay and can be repeated.',
);

const microservices = Concept(
  id: 'microservices',
  name: 'Microservices',
  summary:
      'Split an application into small services that are deployed separately, each owning its own data and job.',
  how:
      'A food delivery app might run orders, payments and menus as separate services. The payments team can release on Tuesday without releasing menus. The price is that a function call becomes a network call that can be slow or fail, and one database transaction no longer covers an order and its payment.',
  avoid:
      'Do not start here with one small team and a young product. One well organised application is easier to build, test and debug.',
);

const serviceDiscovery = Concept(
  id: 'service-discovery',
  name: 'Service discovery',
  summary:
      'A way for one service to find the current addresses of another while machines come and go.',
  how:
      'Each running copy is recorded in a registry, and copies that fail health checks are taken out. A caller either asks the registry and picks a copy, or calls one stable name that forwards for it. In Kubernetes, the name payments can stay the same while the three copies behind it are replaced.',
  avoid:
      'The list can be out of date for a few seconds, so callers still need timeouts and retries. Do not build your own if your platform has one.',
);

const serviceMesh = Concept(
  id: 'service-mesh',
  name: 'Service mesh',
  summary:
      'Small proxies next to every service handle the traffic between services, with rules set in one place.',
  how:
      'Every call leaves through a proxy and arrives through another. The proxies can encrypt it, check who is calling, set a timeout, retry and record how long it took. To move 5 percent of traffic to a new version, you change the rules, not the application code. Istio and Linkerd are two examples.',
  avoid:
      'Not worth running for a handful of services. It adds delay, memory use and one more system to operate. It cannot know whether a retried payment is safe.',
);

const sidecarProxy = Concept(
  id: 'sidecar-proxy',
  name: 'Sidecar proxy',
  summary:
      'A helper process that runs beside a service and handles its network traffic, so the application code does not have to.',
  how:
      "The application sends a plain request. The sidecar on the same machine or pod encrypts it, sends it and records the result. The receiving side's sidecar decrypts it. A shop's old billing program gets encrypted connections without a code change. One call between two such services passes through two extra proxies.",
  avoid:
      'Do not add one to every service without measuring the extra memory, CPU and delay. A shared gateway or a library may be enough.',
);

const blueGreenDeployment = Concept(
  id: 'blue-green-deployment',
  name: 'Blue-green deployment',
  summary:
      'Run the old and new versions side by side, then move all traffic to the new one at once.',
  how:
      'Blue serves users. You deploy the new version to green, a second full set of servers, and test it there. Then the load balancer points to green. If orders start failing, you point it back to blue within seconds. Both versions usually share one database, so the database changes must work for both.',
  avoid:
      'It needs double the servers for a while. Switching back does not undo data the new version wrote. Every user meets a new bug at once.',
);

const canaryRelease = Concept(
  id: 'canary-release',
  name: 'Canary release',
  summary:
      'Give a new version a small share of real traffic first, and widen it only if it behaves well.',
  how:
      'Send 2 percent of requests to the new version. Compare its errors, speed and business numbers with the old one over the same time. If checkout errors rise from 0.1 to 3 percent, send everyone back to the old version. If nothing changes, go to 10, then 50, then 100 percent.',
  avoid:
      'It cannot catch a bug the small share never triggers, such as a month-end job. Both versions run together, so they must agree on data formats.',
);

const featureFlags = Concept(
  id: 'feature-flags',
  name: 'Feature flags',
  summary:
      'A switch in the code that turns a feature on or off for chosen users without a new deployment.',
  how:
      'The code asks whether this user gets the new checkout. The answer comes from settings you can change while the app runs. You can show it to your own staff, then to 10 percent of users, and turn it off in seconds. Servers and phones may take a while to notice the change.',
  avoid:
      'It does not undo data the feature already wrote. Give every temporary flag an owner and a removal date, or old paths pile up untested.',
);

const apiVersioning = Concept(
  id: 'api-versioning',
  name: 'API versioning',
  summary:
      'Change an API without breaking the apps that still expect the old behaviour.',
  how:
      'Adding an optional field is usually safe. Renaming price to amount is not, so the server offers /v2/orders and keeps /v1/orders working. A phone app installed two years ago may still call version 1. Watch how much traffic each version gets before you remove one.',
  avoid:
      'Do not make a new version for every small addition. Each live version is more code to test and fix.',
);

const graphqlNPlusOne = Concept(
  id: 'graphql-n-plus-one',
  name: 'GraphQL N+1 problem',
  summary:
      'A list of N items causes one extra database query for each item, on top of the query for the list.',
  how:
      "A query asks for 50 posts and each post's author. One lookup fetches the posts, then the author resolver (the function that fills that field) runs 50 times. A batching loader, such as DataLoader, collects the 50 IDs and fetches them together. 51 queries become 2.",
  avoid:
      "Batching is not needed for a single item. Keep loaders to one request, or one user may be served data loaded with another user's permissions.",
);

const coldStartLatency = Concept(
  id: 'cold-start-latency',
  name: 'Cold start latency',
  summary:
      'The extra wait when a request arrives and a new copy of your function or container has to start first.',
  how:
      'The platform has to set up an environment, load your code, start the language runtime and run your setup code. Only then is the request handled. On AWS Lambda this takes from under 100 ms to over a second. Smaller packages help. Keeping copies warm helps too, but you pay for them.',
  avoid:
      'Do not pay for warm copies when a slow first request does not matter, such as a nightly report. Warm copies do not cover a burst beyond their number.',
);

const containerOrchestration = Concept(
  id: 'container-orchestration',
  name: 'Container orchestration',
  summary:
      'Software that decides which machine runs each container, restarts failed ones and keeps the requested number running.',
  how:
      'You declare what you want, such as four copies of the web server with 1 GB of memory each. Kubernetes places them on machines with room. If a machine dies, it starts replacements elsewhere. A container that goes over its memory limit is killed and can be restarted.',
  avoid:
      'It does not fix a program that crashes on every start. For one small app on one or two machines, a hosting service is usually less work.',
);

const fanOutOnRead = Concept(
  id: 'fan-out-on-read',
  name: 'Fan-out on read',
  summary:
      'Build a feed when someone opens it, by fetching recent posts from everyone they follow and merging them.',
  how:
      'A post is stored once. When Meena opens her feed, the server asks for the latest posts from the 300 accounts she follows, sorts them and returns the top 20. Posting is cheap even for a star with millions of followers. Every feed load does the gathering again.',
  avoid:
      'Avoid it when feeds are opened far more often than posts are written and follow lists are long. One slow data server can delay the whole feed.',
);

const clientSidePrediction = Concept(
  id: 'client-side-prediction',
  name: 'Client-side prediction',
  summary:
      'The game on your screen acts on your input at once, then corrects itself when the server answers.',
  how:
      "You press forward and your player moves immediately, while the input travels to the server. With a 100 ms round trip, waiting would feel heavy. When the server's position arrives, the game starts from it and replays the inputs the server has not handled yet. Small differences are smoothed out.",
  avoid:
      'It does not decide what really happened. Do not predict results that are painful to take back, such as a kill or a prize.',
);

const writeHeavyIngestion = Concept(
  id: 'write-heavy-ingestion',
  name: 'Write-heavy ingestion pipeline',
  summary:
      'Accept a flood of small events by saving them quickly in batches and doing the heavy work later.',
  how:
      'A game sends 50,000 click events a second. The server appends them to a log such as Kafka and replies. Workers read them in batches of thousands, write them to storage and update totals. A dashboard may run a few seconds behind, but the spike does not stall the game.',
  avoid:
      'Not for writes that must be checked before you say yes, such as taking the last seat. The buffer can fill if workers stay slower than traffic.',
);

const reservationHoldPattern = Concept(
  id: 'reservation-hold-pattern',
  name: 'Reservation hold pattern',
  summary:
      'Set an item aside for a short time while a buyer pays, and release it if they do not.',
  how:
      "When Ravi starts checkout for seat 14C, one database update marks it held only if it is still free, with a ten minute expiry. A second buyer's update changes nothing, so they are told it is taken. Payment turns the hold into a sale. An expired hold frees the seat.",
  avoid:
      'A payment can succeed after the hold expired, so plan for a refund or a recheck. Do not hold stock that is effectively unlimited.',
);

const recommendationServingLayer = Concept(
  id: 'recommendation-serving-layer',
  name: 'Recommendation serving layer',
  summary:
      'The live part of a recommender, which picks and ranks items for a user within a tight time limit.',
  how:
      'Models are trained beforehand. At request time, a fast search picks a few hundred likely items from millions. A second model ranks only those, using fresh facts such as what is in stock. A shop might allow 100 ms in total and show popular items if ranking is too slow.',
  avoid:
      'Do not build one for a small catalogue where a sorted list works. Ranking cannot recommend what the first step never picked.',
);

const contentModerationPipeline = Concept(
  id: 'content-moderation-pipeline',
  name: 'Content moderation pipeline',
  summary:
      'A series of checks that screens uploads with software first and sends unclear cases to people.',
  how:
      'A photo upload is compared with fingerprints of known banned images, and a match is blocked. A model then scores the rest. A score of 0.98 might be removed, 0.60 sent to a reviewer and 0.05 published. Some checks finish before the photo is visible and others run afterwards.',
  avoid:
      'Software makes mistakes both ways, so serious penalties need human review and a way to appeal. It will miss new kinds of abuse.',
);

const sealedBidAuction = Concept(
  id: 'sealed-bid-auction',
  name: 'Sealed-bid real-time auction',
  summary:
      'Buyers each send one hidden price before a deadline, and the best valid bid wins.',
  how:
      'An ad exchange asks several buyers about one ad slot and waits, for example, 100 ms. Bids of 40, 55 and 70 arrive. A later bid of 90 is ignored. In a first price auction the winner pays 70. In a second price auction the winner pays about 55.',
  avoid:
      'Not needed when one buyer has already agreed a fixed price. Hidden bids do not stop buyers or the seller from cheating in other ways.',
);

const surgePricingCalculation = Concept(
  id: 'surge-pricing-calculation',
  name: 'Surge pricing calculation',
  summary:
      'Raise the price in an area while more people are asking for rides than drivers can serve.',
  how:
      'The city is cut into small zones. Every few seconds, each zone compares ride requests with free drivers. If 30 riders face 10 drivers, the multiplier might rise to 1.6. Smoothing and a cap stop wild jumps. The rider is quoted a price that holds for a short time.',
  avoid:
      'Do not react to tiny samples, such as two requests and no driver. A higher price cannot create drivers at once, and may be capped by law.',
);

const experimentAssignmentService = Concept(
  id: 'experiment-assignment-service',
  name: 'Experiment assignment service',
  summary:
      'It decides which version of an A/B test each user sees, and gives the same answer everywhere.',
  how:
      'Hash the user ID with the experiment ID into a number from 0 to 99. Numbers 0 to 49 get the old button and 50 to 99 get the new one. Web, app and server compute the same answer without looking anything up. Record who actually saw each version for later analysis.',
  avoid:
      'Changing the ranges or the ID mid test can move users between versions. Assignment alone does not show that a result is more than chance.',
);

const gameStateAuthority = Concept(
  id: 'game-state-authority',
  name: 'Authoritative server state',
  summary:
      "The server keeps the real game state, and players' devices only send what the player is trying to do.",
  how:
      'A device sends "move left", not "I am now at this spot". The server applies the rules, such as a top speed of 5 metres a second, updates the world and sends it back to everyone. A modified game that claims to be across the map is ignored.',
  avoid:
      'It does not stop every cheat, such as software that aims for the player. It costs server power and adds delay that the game has to hide.',
);

const dispatchMatchingAlgorithm = Concept(
  id: 'dispatch-matching-algorithm',
  name: 'Real-time dispatch matching',
  summary:
      'Choose which driver or courier gets each new request, quickly and using where everyone is now.',
  how:
      'Find free drivers nearby, then score them by pickup time and other facts, such as how long they have waited. The closest driver across a river may be ten minutes away. Some systems collect requests for a few seconds and match them together. If a driver declines, the next one is asked.',
  avoid:
      'Do not judge it by straight line distance alone. Waiting to match in groups adds delay and helps little when there are few requests.',
);

const cronSchedulingService = Concept(
  id: 'cron-scheduling-service',
  name: 'Distributed cron scheduling',
  summary:
      'Run timed jobs from a group of servers, so one server dying does not stop the schedule.',
  how:
      'Job times are stored in a shared database. At 02:00, several schedulers look for due jobs, and one claims the billing job by updating its row. The claim expires if that server dies, and another takes over. The job records which invoices it sent, so a second run skips them.',
  avoid:
      'It does not promise a job runs exactly once or exactly on time. A crash can cause a repeat or a miss, so each job must be safe to repeat.',
);

const onlineSchemaChange = Concept(
  id: 'online-schema-change',
  name: 'Online schema change',
  summary:
      'Change the shape of a large table while the application keeps reading and writing it.',
  how:
      'To change a column in a table of 400 million orders, a tool can build a new empty table in the new shape. It copies rows in small batches, replays writes that arrive meanwhile, then swaps the table names. gh-ost does this for MySQL. It can slow down when the database is busy.',
  avoid:
      'It needs spare disk space and can take days, and the swap still needs a brief lock. Skip it if your database can make that change instantly.',
);
