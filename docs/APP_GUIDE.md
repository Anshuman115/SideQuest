# SideQuest: Product and Technical Guide

## What SideQuest is

SideQuest is a mobile app that helps software engineers build system-design intuition through short, curiosity-led engineering stories. Its promise is simple: open the app for a few minutes, encounter a question worth thinking about, and leave with a real engineering concept that will be useful in production work and interviews.

The product deliberately avoids the shape of a course. There are no chapters, long videos, curriculum percentages, or generic dashboard cards. The visible experience is a discovery feed. The hidden system is a structured learning engine that observes which concepts a person has encountered, where their reasoning is weak, and what they should see next.

The central idea is that repeated, contextual exposure teaches better than memorising definitions. A user may first meet idempotency in a double-tapped payment, later in a Kafka consumer crash, and later again in a webhook retry. Each story feels independent. Underneath, all three strengthen the same concept.

## Who it is for

SideQuest is designed for engineers with roughly one to five years of experience. They know APIs, databases, frontend or backend basics, and common cloud terms, but may not yet reason naturally about distributed systems, reliability, scale, consistency, or infrastructure trade-offs.

It is not intended to replace deep study or real system-design practice. It makes deep study easier by building vocabulary, intuition, and the habit of asking the right follow-up questions.

## The user experience

### Discovery feed

The home screen shows a small daily set of SideQuests. Each is a real-world question rather than a lesson title. For example:

- You tap PAY twice because the app froze. Why are you not charged twice?
- You send one group message. How many database writes happen?
- A celebrity post receives ten million views in minutes. What breaks first?

The feed is intentionally compact. The product should feel useful while having coffee, not demanding during a busy day.

### SideQuest loop

Every SideQuest follows a progressive disclosure flow:

1. **Hook.** A short scenario establishes the tension.
2. **Guess.** The user chooses a plausible answer before reading an explanation. Wrong answers represent common misconceptions.
3. **Short answer.** The app explains the correct idea and labels how certain it is.
4. **Simple version.** A short analogy makes the idea easier to remember.
5. **How it works.** The deeper section adds the terms, data flow, failure cases, and implementation choices needed for an interview.
6. **Architecture.** A compact flow shows the system path at a glance.
7. **Ideas.** Important terms become reusable entries in the idea map.
8. **When it gets big.** One assumption changes, forcing the user to reason again.
9. **What you give up.** The app shows the cost of the choice instead of pretending there is one universal answer.

This structure is important. Reading an explanation can create the illusion of understanding. Making a guess before the reveal creates a useful point of comparison and gives the recommendation engine a signal about mastery.

### Your idea map

The idea map shows only concepts you have actually met. It groups them by areas such as reliability, messaging, caching, databases, and scalability. Each idea moves through simple states such as developing, comfortable, and strong.

### Saved quests

Users can save questions and return to them. After a reveal, SideQuest also shows a few related quests so the next step has context.

### AI mentor

Gemini or Groq provides contextual assistance, not the product’s main interface. After a reveal, users can ask questions such as “Explain this like I am 10”, “Why Kafka instead of Redis?”, or “What changes at 100 million users?” The request contains the current SideQuest title, engineering explanation, and concepts so the response stays grounded in the topic.

Interview Brain submits each saved answer to the selected provider for structured review. The result includes a 1-5 rating, strengths, gaps, incorrect assumptions, and one interviewer follow-up. Reviews are validated before persistence. An answer is explicitly labelled unreviewed if no key is configured or the provider fails.

## Why concepts have their own records

Terms are not written only inside prose. Each concept is its own record with a name, category, short definition, simple explanation, technical explanation, examples, reasons for existence, and guidance on when not to use the idea.

Each SideQuest links to two to five concepts. This avoids duplicate definitions and makes it possible to measure learning across contexts. Idempotency can appear in a payment story and a webhook story, and answering either one updates the same concept.

This design is the reason SideQuest can appear to be a collection of interesting stories while still building a coherent learning path.

## Personalisation and recommendation

`user_concept_states` keeps the information needed to personalise learning: correct and incorrect answers, last seen time, and next review time. Mastery is the share of correct answers.

The ranking lives in `lib/learning/rank_quests.dart`. It prefers concepts that are new, weak, or due for review, and avoids immediately repeating concepts that were just encountered. This is intentionally deterministic, explainable, and testable. It can later be replaced by a more advanced system without changing the feed.

## Content quality and factual accuracy

SideQuest must not present guesses about proprietary systems as facts. Each SideQuest carries one of three verification states:

- `SOURCE-BACKED`: supported by public company or engineering sources.
- `ENGINEERING REASONING`: a reasonable scalable implementation, clearly described as inference.
- `TEACHING EXAMPLE`: a teaching architecture designed to show a valid approach.

Curated structured content powers the feed. AI does not generate a new SideQuest every time a user swipes. AI is used for contextual explanations and interview-answer feedback; generated content intended for the feed must be validated, reviewed, and stored before publication.

## System architecture

### Flutter client

SideQuest is a local-first Flutter application. The code is split by feature:

```
lib/content      quests and concepts, written as Dart code
lib/storage      Drift tables and migrations
lib/learning     answers, review dates and ranking
lib/ai           providers, keys, HTTP client and settings
lib/ui           colors and shared widgets
lib/app          theme and tabs
lib/<feature>    feed, quest, library, history, saved, ideas, mentor, interview
```

Curated content ships inside the app, so editorial corrections arrive with an update. Drift, backed by SQLite, stores only what the user did: answers, history, bookmarks, daily plans, interview sessions, and mentor chats. See `docs/ARCHITECTURE.md` for how the parts fit together.

There is no account, hosted database, Supabase dependency, or Docker service. The app works after `flutter run` with no server configuration.

### Local data model

Important tables include:

- `user_concept_states`: answers and review dates for each concept.
- `user_sidequest_interactions`: latest-open, reopen, answer, and completion history.
- `bookmarks`: saved SideQuests.
- `daily_recommendations`: the stable three-quest plan for each local day.
- `interview_sessions` and `interview_messages`: resumable Interview Brain practice.
- `interview_reviews`: validated, provider-labelled feedback for saved answers.
- `mentor_messages`: locally persisted AI mentor conversations.
- `app_settings`: small values such as the feed position.

The installation is the user boundary, so local tables do not need a remote user ID or synchronization policy.

### Gemini and Groq integration

Both providers are optional. The user selects a provider and model, then enters personal keys in AI Settings. `flutter_secure_storage` keeps the keys and both model selections in the platform Keychain or Keystore. The app sends requests directly to the selected provider over HTTPS.

Gemini offers `gemini-3.6-flash` and `gemini-3.5-flash-lite`. Groq offers `openai/gpt-oss-120b` and `openai/gpt-oss-20b`. Only stable models compatible with structured interview feedback appear in the chooser. The selected model powers both mentor chat and Interview Brain. Feedback uses strict structured output and local field validation. Transient 408, 429, and server errors receive capped retries.

Keys are never bundled into the app and are never sent to a SideQuest-operated server. Sending a personal key directly from the phone is not as safe as using a trusted backend because a compromised device or modified client may extract it. Users should apply conservative provider quotas.

## Running the app

```bash
flutter pub get
flutter run
```

The full app works without AI. To enable mentor and interview reviews, create a Gemini or Groq key and save it through AI Settings.

## Current implementation

The repository currently contains:

- 58 curated SideQuests and reusable concept records.
- Guess feedback, progressive reveals, provenance labels, and direct sources.
- Persistent history, bookmarks, daily recommendations, spaced review, and related questions.
- Resumable Interview Brain sessions with persisted Gemini or Groq reviews.
- Optional AI mentoring with persistent local transcripts.
- Automated content-quality, recommendation, persistence, and widget tests.

The product deliberately excludes cloud sync and authentication. Uninstalling the app or clearing its local storage removes learning history and saved AI keys.
