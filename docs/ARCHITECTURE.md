# Architecture

SideQuest runs entirely on the device. There is no backend and no account. The only network calls are optional AI requests, sent straight to Gemini or Groq with the user's own key.

## Two kinds of data

**Curated content is code.** Quests and concepts are Dart constants in `lib/content`. A quest points at its concepts directly, so a missing concept is a compile error. Shipping a new build is how content changes.

**What the user did is data.** `lib/storage` holds it in Drift (SQLite), keyed by quest and concept ID. Those IDs must never change. A quest can be removed from the app and its history stays in the database.

```
Quest answer -> ConceptState -> rankQuests -> daily plan and feed
```

## Folders

Each feature folder holds its screens, its providers and its queries.

| Folder | What it owns |
| --- | --- |
| `content` | Quests, concepts and the catalog that lists them |
| `storage` | Drift tables, migrations and the database connection |
| `learning` | Answers, review dates and quest ranking |
| `ai` | Providers, keys, the HTTP client and AI Settings |
| `ui` | Colors and shared widgets |
| `saved`, `mentor`, `quest`, `history`, `ideas`, `library`, `interview`, `feed` | One feature each |
| `app` | Theme and the four tabs |

Imports point down. `content` and `storage` are at the bottom and use nothing else. `learning`, `ai` and `ui` come next. Features use all of those, and a feature screen may open another feature's screen, as the feed does with the library. `app` is at the top. The quest and concept screens link to each other, so they share the `quest` folder.

## Common changes

- **Add a quest:** add a file in `lib/content/quests` and list it in `lib/content/catalog.dart`. A test fails if you forget the second step.
- **Withdraw a quest:** set its `state` to `PublicationState.quarantined` and say why in `problem`. It then opens only from History and Saved.
- **Quest, choice and concept IDs** are stored on phones, so they never change. `test/fixtures/shipped_ids.txt` lists them. Add a line for each new one.
- **Add an AI model:** add it to `AiProvider` in `lib/ai/ai_provider.dart`. The first model is the default.
- **Add an AI provider:** add it to `AiProvider`, write its `AiProtocol`, then follow the compile errors.
- **Change a table:** edit `lib/storage/tables.dart`, raise `schemaVersion`, add a migration in `lib/storage/database.dart` and run `dart run build_runner build`.

## Learning and ranking

`ConceptState` holds right and wrong answers, when the concept was last seen and when it is due. Mastery is the share of right answers. The next review is in seven days above 70% mastery, three days above 40%, and one day otherwise.

`rankQuests` averages a score over a quest's concepts:

- new concepts score higher than known ones
- weak concepts score higher than strong ones
- concepts not seen for a while score higher, up to two weeks
- concepts seen in the last two days score lower

A completed quest leaves the feed until one of its concepts is due. Trying it again before then is practice and changes nothing.

`ProgressRepository.attempts` says where the user is with a quest: an earlier answer, a choice they have not checked yet, or a fresh start. Unchecked choices are kept in `app_settings` under `draft/<quest id>`.

## Feed

`feedProvider` builds the feed once each time Discover opens: today's plan of three quests, then the rest in ranked order. It does not follow progress live, because answering a quest would then remove the card being read. `daily_recommendations` stores the plan, so it stays the same all day.

## AI

`AiClient` checks the key, sends the request, retries 408, 429 and server errors up to three times, and turns every failure into an `AiException` with a message for the user. An `AiProtocol` only translates to and from one provider's wire format.

Interview reviews use a JSON schema, and the reply is checked again before it is saved. Changing an answer deletes its review, so feedback never describes old text. The mentor keeps a transcript for each quest and allows five questions a minute.

Keys and model choices live in the platform Keychain or Keystore through `AiSettingsStore`.
