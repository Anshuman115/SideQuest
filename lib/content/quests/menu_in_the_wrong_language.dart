import '../concepts/caching.dart';
import '../picture.dart';
import '../quest.dart';

const menuInTheWrongLanguage = Quest(
  title: 'Room service, in Finnish',
  domain: Domain.caching,
  level: 1,
  concept: cacheKey,
  related: [cacheAside, cdn],
  scene: Scene(
    id: 'menu-in-the-wrong-language',
    story:
        "A hotel in Lyon shows its room service menu in each guest's own language. One evening a French guest opens it and reads Finnish. An hour later, every guest gets Korean.",
    facts: [
      "The server picks the language from what the guest's phone asks for.",
      'A finished menu is cached under its address, lyon/menu, for an hour.',
      'Making a menu takes 2 seconds.',
      'The hotel has 300 guests. The menu exists in 12 languages.',
    ],
    question: 'How does each guest get the right language?',
    choices: [
      Choice(
        'menu-per-country',
        'Cache one menu for each country that guests come from.',
        verdict: Verdict.breaks,
        result: 'Some guests still read the wrong language.',
        because:
            'Say two guests come from Switzerland, and one reads German and the other French. Whoever opens the menu first decides for both.',
        onlyIf: 'two guests from one country read different languages',
        picture: Messages(
          'Two guests from Switzerland',
          actors: ['Reads German', 'Cache', 'Reads French'],
          signals: [
            Signal(0, 1, 'Menu for Switzerland?'),
            Signal.note(1, 'Nothing here'),
            Signal(0, 1, 'Keep it: German text'),
            Signal(2, 1, 'Menu for Switzerland?'),
            Signal(1, 2, 'German text', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'menu-per-guest',
        'Cache a separate menu for each guest.',
        verdict: Verdict.costs,
        result: 'Right language. The first look takes 2 seconds.',
        because:
            "Nobody can use a menu that was made for someone else. That is up to 300 menus an hour, when there are only 12 different ones.",
      ),
      Choice(
        'menu-per-language',
        'Cache one menu for each language.',
        verdict: Verdict.fits,
        result: 'Right language. 12 menus an hour at most.',
        because:
            'The menu is now stored under its address and its language. The first Finnish guest waits 2 seconds, and the other Finnish guests do not.',
        picture: Holders('What the cache holds later that evening', [
          Holder('lyon/menu, Finnish', [
            'The menu in Finnish',
          ], tone: Tone.good),
          Holder('lyon/menu, French', ['The menu in French'], tone: Tone.good),
          Holder('lyon/menu, Korean', ['The menu in Korean'], tone: Tone.good),
        ]),
      ),
      Choice(
        'clear-on-new-language',
        'When a guest asks in another language, clear the menu and make it again.',
        verdict: Verdict.costs,
        result: 'Right language. At dinner nearly everyone waits.',
        because:
            'There is room for one menu. A Korean guest clears the French one, and the next French guest clears the Korean one. Each time costs 2 seconds.',
      ),
    ],
  ),
  takeaway:
      'Store an answer under everything that changes it, and under nothing else.',
  limit:
      'It is right only until someone adds another input. If prices later depend on the type of room, two rooms share one price until the name changes too.',
  alternative:
      "If an answer is useful to one person only, keep it on that person's phone, or do not cache it at all.",
  why: [
    Explanation(
      'Why did the cache not notice?',
      'It knows nothing about menus. It was given a name, lyon/menu, and returned what was stored under that name. Two requests with the same name get the same answer, whoever sends them.',
    ),
    Explanation(
      'How do I find what else belongs in the name?',
      'Look at everything the code reads while it makes the answer: the address, the language, the currency, the time zone, who is logged in. If changing it changes the answer, it belongs in the name.',
    ),
    Explanation(
      'Do web caches do this by themselves?',
      'Only if you tell them. By default they go by the address. The server can add a Vary header to its reply, such as Vary: Accept-Language. A cache that follows it reuses the reply only for matching requests. Check yours first. Cloudflare, for example, ignores Vary until you set it up.',
    ),
  ],
  twist: Scene(
    id: 'two-hundred-french-menus',
    story:
        'You store each menu under the language setting that the phone sends. Every guest can read it now. But the cache holds 240 menus for 300 guests, and nearly everyone waits 2 seconds.',
    facts: [
      'A phone sends a list, favourite first, such as "fr-CH, fr, en". Lists differ a lot between guests.',
      'The server uses the first language on the list that the menu has.',
    ],
    question: 'What should each menu be stored under?',
    choices: [
      Choice(
        'first-language-listed',
        "The first language on the phone's list.",
        verdict: Verdict.breaks,
        result: 'Some guests get the wrong language again.',
        because:
            'Say the menu has no Basque. A guest with "eu, es" gets Spanish, stored under Basque. The next guest has "eu, fr", and gets Spanish instead of French.',
        onlyIf: 'two lists start with a language the menu lacks',
      ),
      Choice(
        'language-that-was-used',
        'The language that the server picks for that list.',
        verdict: Verdict.fits,
        result: 'At most 12 menus, shared by all 300 guests.',
        because:
            'The guest with "fr-CH, fr, en" and the guest with "fr, de" both end up with French, so they share one menu.',
        picture: Holders('Three guests, two stored menus', [
          Holder('"fr-CH, fr, en"', ['Uses the French menu'], tone: Tone.good),
          Holder('"fr, de"', ['Uses the French menu'], tone: Tone.good),
          Holder('"eu, es"', ['Uses the Spanish menu'], tone: Tone.good),
        ]),
      ),
      Choice(
        'sorted-language-list',
        'The whole list, sorted from A to Z first.',
        verdict: Verdict.breaks,
        result: 'Fewer menus, some in the wrong language.',
        because:
            'Sorting makes "en, fr" and "fr, en" the same. One of those two guests wanted English and the other wanted French.',
        onlyIf: 'two guests list the same languages in a different order',
      ),
      Choice(
        'whole-list-for-a-day',
        'The whole list, but keep each menu for a day instead of an hour.',
        verdict: Verdict.breaks,
        result: 'Right language. Nearly everyone still waits.',
        because:
            'A guest who comes back finds the menu ready. But most lists belong to one guest, so nobody has made that menu before their first look.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'team-eleven-week-two',
      story:
          'A volleyball site shows how each team did each week. The page for team 11, week 2 shows the score of a match that team 11 never played.',
      facts: [
        'Results are cached under the team number followed by the week number.',
        'With the cache switched off, the page is right.',
      ],
      question: 'What do you change?',
      choices: [
        Choice(
          'clear-after-each-score',
          'Clear the cached results each time a new score comes in.',
          verdict: Verdict.breaks,
          result: 'The wrong score comes back.',
          because:
              'The page for team 1, week 12 is stored under the same number, 112. Whichever of the two is opened first after a clear decides what both show.',
          onlyIf: 'someone opens the other page first',
        ),
        Choice(
          'hash-the-numbers',
          'Put the joined number through a hash, and store under the result.',
          verdict: Verdict.breaks,
          result: "Still team 1's score.",
          because:
              'Both pages feed "112" into the hash. The same input gives the same output.',
        ),
        Choice(
          'mark-between-numbers',
          'Store results under the two numbers with a dash between them.',
          verdict: Verdict.fits,
          result: 'Each team gets its own score.',
          because:
              'Team 11 in week 2 and team 1 in week 12 both used to become "112". Now one is "11-2" and the other "1-12".',
        ),
      ],
    ),
    Scene(
      id: 'wind-forecast-per-metre',
      story:
          'A sailing app caches wind forecasts under the position of the boat. The cache fills up every hour, yet almost every request still goes on to the slow weather model.',
      facts: [
        'Phones send a position to five decimals, which is about a metre, such as 43.29512, 5.36478.',
        'The model has one answer for each 3 km square of sea, and a new one every hour.',
        'On a busy day, 200 boats sail in the same square.',
      ],
      question: 'What should each forecast be stored under?',
      choices: [
        Choice(
          'rounded-to-degrees',
          'The position rounded to whole degrees, and the hour.',
          verdict: Verdict.breaks,
          result: 'Some boats get the wind from 80 km away.',
          because:
              'One degree of latitude is about 111 km. Everyone in that area gets the forecast of whoever asked first.',
          onlyIf: 'the first boat to ask was far away',
        ),
        Choice(
          'boat-and-hour',
          'The ID of the boat, and the hour.',
          verdict: Verdict.breaks,
          result: 'A moving boat keeps the wind it left behind.',
          because:
              'The boat crosses into the next square and still gets the first forecast. And 200 boats side by side share nothing.',
          onlyIf: 'the boat leaves its square within the hour',
        ),
        Choice(
          'rounded-to-two-decimals',
          'The position rounded to two decimals, and the hour.',
          verdict: Verdict.costs,
          result: 'Mostly right, with about ten times the slow requests.',
          because:
              "That is a patch of about 1 km, and roughly ten of them fit in one square. A patch on the edge of two squares gives some boats the neighbour's wind.",
        ),
        Choice(
          'model-square-and-hour',
          "The model's square that the boat is in, and the hour.",
          verdict: Verdict.fits,
          result: 'One slow request an hour for 200 boats.',
          because:
              'All of them would get the same answer from the model anyway, so they can share one copy.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'RFC 9111, HTTP caching: cache keys and Vary',
      'https://www.rfc-editor.org/rfc/rfc9111',
    ),
    Source(
      'MDN: HTTP caching (Vary)',
      'https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/Caching',
    ),
    Source(
      'Cloudflare: cache control (Vary is off by default)',
      'https://developers.cloudflare.com/cache/concepts/cache-control/',
    ),
  ],
);
