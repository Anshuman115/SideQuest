# How the code is arranged

SideQuest runs entirely on the phone. There is no server and no account. The only network calls are AI requests, sent straight to the provider the person set up.

## Two kinds of data

**Quests are code.** Quests, ideas and design briefs are Dart constants. A quest points at its idea directly, so a missing idea does not compile. New content ships with a new build.

**What the person did is data.** `lib/storage` keeps it in Drift (SQLite). Each answer is one row that is never changed. Everything else about progress is worked out from those rows.

```
answers -> LearningRecord -> nextLesson -> Today
                          -> Progress, Explore
```

## Folders

| Folder | What it holds |
| --- | --- |
| `content` | Quests, ideas, pictures as data, and the catalog |
| `storage` | Tables, upgrades and the connection |
| `progress` | Answers, and what they say about each idea |
| `ui` | Theme, the colors and shapes of each topic, and small shared widgets |
| `pictures` | Draws the four kinds of picture |
| `ai` | Providers, keys and the HTTP client |
| `quest`, `concept` | The quest steps, and the page of one idea |
| `today`, `explore`, `notebook` | The three tabs. `notebook` is the Progress tab |
| `practice` | Designing a whole product |
| `mentor`, `reminders`, `settings` | One feature each |
| `app` | The tabs and the app itself |

Imports point down this table. `content` and `storage` know nothing about the rest. A feature may open the screen of another feature.

## A quest

Every quest has one main scene, one harder scene and two review scenes. A scene is a story, some facts, a question and three or four choices. Each choice has a verdict, a result and a picture:

- **Best fit** works with the facts given. Every scene has exactly one.
- **Works, at a cost** solves it, but costs more than it should.
- **Breaks** does not solve it.

`QuestFlow` holds the steps: decide, result, why, then the harder scene and its result. They are the same for every answer. `canOpen` says which steps can be opened from the top of the page: all of them up to the next question without an answer. The current step is saved after each tap in `app_settings` under `place/<scene id>`, so closing the app loses nothing.

## What comes next

`LearningRecord` gives each idea a strength and a day to come back. After each right answer in a row the wait grows: 1, 3, 7, 21, then 60 days. A wrong answer brings the idea back the next day. An answer given before its day counts only if it was wrong.

`nextLesson` picks three lessons a day, and at most two of them are reviews. Someone who keeps going has no limit until they stop. A review uses a story the person has not seen, when there is one. New quests start with the easiest level, from the topic met longest ago.

## Common changes

- **Add a quest:** add a file in `lib/content/quests`, list it in `lib/content/catalog.dart`, and add its ID to `test/fixtures/shipped_ids.txt`. The tests check the writing rules, the pictures and the lengths.
- **Quest, scene, choice and idea IDs** are stored on phones, so they never change. The names of `Verdict` are stored too.
- **Add an AI model:** add it to `AiProvider`. The first model is the default. Models of the provider `custom` come from the server's own list.
- **Change a table:** edit `lib/storage/tables.dart`, raise `schemaVersion`, add the upgrade, and run `dart run build_runner build`.

## AI

`AiClient` sends the request, tries again after 408, 429 and server errors, and turns every failure into an `AiException` with a message for the person, including the reason the server gave. An `AiProtocol` translates to one format. `OpenAiProtocol` serves Groq and every server a person adds. Those servers get only the model and the messages, because they disagree on everything else. They also get an `x-session-id` header, one value per conversation, because Command Code refuses a chat without it.

A question about a quest is stored only once its reply arrives. If it fails, the text stays in the box. A design check returns one mark and one note for each point of the checklist, and is thrown away if the text changed while it ran.

## Reminders

Android gets the next 14 reminders as single notifications. They are planned again when the app opens and after each answer, so a day with an answer has no reminder. If someone stays away for two weeks, the reminders stop.
