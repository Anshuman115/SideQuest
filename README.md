# SideQuest

**Learn system design one question at a time.**

A Flutter app for short, curiosity-led system-design scenarios. The UI is a feed, not a course: make a guess, see the reasoning, then use the idea in the next problem.

## Included

- Mobile-first dark UI with a daily discovery feed
- Guess → short answer → simple version → deeper detail loop
- Each quest says if it was checked, and withdrawn quests say what was wrong
- Reusable idea entries and an idea map
- Dozens of focused interview-style problems across payments, data, messaging, reliability, and scale
- Fully on-device: progress lives in a local Drift (SQLite) database. No backend, account, or server setup
- Persistent History with opened, completed, saved, and due-for-review filters
- Spaced review: completed quests return only when a linked concept is due
- Stable daily SideQuest plans, related questions, and resumable Interview Brain sessions
- Persistent AI mentor transcripts with an on-device five-requests-per-minute guard
- Optional Gemini or Groq mentor using **your own** API keys, entered in AI Settings and stored only on-device in Keychain or Keystore
- Gemini or Groq review for every Interview Brain answer, with a persisted 1-5 rating, strengths, gaps, incorrect assumptions, and interviewer follow-up

## Run

```bash
flutter pub get
flutter run
```

That is all you need. There is no build-time config or server. Content ships in the app as Dart code, one file per quest in `lib/content/quests`.

## Learning history

Opening or answering a SideQuest records its latest-open time, reopen count, chosen answer, and completion time locally. Swiping past it does not. A choice you have not checked yet is kept if you leave. Discover presents a compact daily set, while History keeps every opened quest accessible and sorts it by most recent activity.

Completed SideQuests are removed from the normal discovery stream until one of their concepts becomes due for review. This keeps the feed fresh without losing anything the user has seen.

## AI mentor and interview review (optional)

Choose Gemini or Groq in **AI Settings**, select a model, then add the matching personal key:

1. Gemini: [aistudio.google.com/apikey](https://aistudio.google.com/apikey)
2. Groq: [console.groq.com/keys](https://console.groq.com/keys)
3. Paste the key, save the settings, and use **Test Gemini** or **Test Groq**.

The production-safe model choices are Gemini 3.6 Flash, Gemini 3.5 Flash-Lite, GPT-OSS 120B, and GPT-OSS 20B. The stronger model is selected by default for each provider; the smaller option prioritizes speed and cost. Each provider keeps its own model selection.

Keys are stored with `flutter_secure_storage`. Requests go directly from the phone to `generativelanguage.googleapis.com` or `api.groq.com`; SideQuest has no server. Using your own key avoids sharing one app-wide secret, but a compromised phone or modified client can still extract a client-side key. Use conservative provider quotas.

Interview answers are saved first. A successful structured review is validated locally and stored in Drift. Failed or unavailable reviews remain visibly marked **UNREVIEWED** and can be retried without losing the answer.

See [architecture notes](docs/ARCHITECTURE.md).

## Validation

```bash
flutter analyze
flutter test
dart run tool/check_content.dart
```
