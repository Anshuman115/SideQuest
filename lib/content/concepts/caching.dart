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
      'The two writes are not one transaction. Copies can differ after a partial failure, reordered writes or a direct database change. It also caches data nobody may read.',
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
      'Do not add locks for rarely used entries. Spreading expiry times helps when many keys expire together, not when one very busy key expires.',
);
