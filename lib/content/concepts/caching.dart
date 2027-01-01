import '../concept.dart';

const cacheAside = Concept(
  id: 'cache-aside',
  name: 'Cache aside',
  summary:
      'The application looks in the cache first, and on a miss reads the database and saves the answer for next time.',
  how:
      'A product page asks the cache for item 42. Nothing is there, so the app reads the database and stores the result for five minutes. Later requests are answered from the cache. When the price changes, the app updates the database and deletes the cached copy.',
  avoid:
      'Readers can still get old data, for example when a slow read saves an old value after the delete. Skip it if the database is already fast enough.',
);

const writeThroughCache = Concept(
  id: 'write-through-cache',
  name: 'Write-through cache',
  summary:
      'Every write goes to both the cache and the database before the caller is told it succeeded.',
  how:
      'A user changes their display name. The write path saves it in the database and in the cache, then replies. The next read finds the new name in the cache. Each write waits for both. If one of the two steps fails, the code must notice and repair or delete the cached copy.',
  avoid:
      'The two writes are not one transaction. Copies can differ after a partial failure, reordered writes or a direct database change. Reads must still be able to fill an empty entry.',
);

const cdn = Concept(
  id: 'cdn',
  name: 'Content delivery network',
  summary:
      'Servers in many places keep copies of your files, so users download them from somewhere nearby.',
  how:
      'A user in Chennai asks for a product photo. A nearby CDN server has it and answers without going to your server in another country. On a miss, it fetches the photo once and keeps it. A new file name, such as logo-v2.png, makes everyone get the new version.',
  avoid:
      'Do not cache private pages unless the cache key and headers keep users apart. A copy can stay old until it expires or you purge it.',
);

const cacheStampede = Concept(
  id: 'cache-stampede',
  name: 'Cache stampede',
  summary:
      'Many requests miss the same cache entry at once, and all of them hit the database together.',
  how:
      'The home page menu is cached for ten minutes and gets 2,000 requests a second. When it expires, hundreds of requests find nothing and run the same query. You can let one request rebuild it while others wait or use the old copy, or refresh it before it expires.',
  avoid:
      'Do not add locks for rarely used entries. If two people open such a page at once, two rebuilds do no harm.',
);

const cacheEviction = Concept(
  id: 'cache-eviction',
  name: 'Cache eviction',
  summary:
      'When a cache is full, a rule decides which entry is thrown out to make room for a new one.',
  how:
      'A map app keeps 500 map squares on the phone. If the rule is "least recently used", opening square 501 removes the one you looked at longest ago. If it is "least frequently used", the square you opened fewest times goes. Each rule guesses what you will open next.',
  avoid:
      'No rule fixes a cache that is too small for the entries in regular use. Many caches also estimate the order, so the entry that goes is not always the oldest.',
);

const cacheKey = Concept(
  id: 'cache-key',
  name: 'Cache key',
  summary:
      'The name a cached answer is stored under, made from everything that can change that answer.',
  how:
      'A shop caches delivery prices under country and weight, such as DE-2kg. Everyone sending a small parcel to Germany shares one entry. Leave out the country, and France gets a German price. Add the customer ID, and nobody shares anything.',
  avoid:
      'A key does not keep an answer up to date. That takes an expiry or a delete. Answers meant for one person rarely belong in a shared cache.',
);

const conditionalRequests = Concept(
  id: 'conditional-requests',
  name: 'Conditional requests',
  summary:
      'The client names the version it already has, and the server sends the full answer only if its own is different.',
  how:
      'A browser holds a style file labelled "v7". It asks again with If-None-Match: "v7". If nothing changed, the server replies 304 Not Modified, without the file. If it did change, the server replies 200 with the new file and its new label, called an ETag.',
  avoid:
      'Every check still costs a round trip, so on a slow network people wait even when nothing changed. With no network, the check cannot be made.',
);

const cacheWarming = Concept(
  id: 'cold-cache',
  name: 'Cold cache',
  summary:
      'A cache that is empty, or nearly so, sends almost every read to the database until it fills again.',
  how:
      'A cache answers 90 of every 100 reads, so the database sees 10. Empty it, and the database sees 100, ten times as many. To warm it, load the busiest entries first, or let traffic in slowly.',
  avoid:
      'Do not build warming for a cache that the database can do without. Loading everything in advance can fill memory with entries nobody wants.',
);
