# SideQuest

**Practice system design decisions, a few minutes a day.**

You read a short story about a product in trouble. You choose what to do. The app shows what happens next, with a picture, and tells you why. The next day the same idea comes back in a different story.

## What is inside

- 78 quests across payments, data, caching, queues, reliability, networking, releases, security and real time
- A second, harder question in each quest, where one fact changes and the best answer may change too
- Two review stories for each quest, so you practice the idea and not the wording
- Eight products to design from start to finish, with a checklist for each part
- A Progress tab with every idea you have met, your saved quests and your past answers
- One reminder a day, only if you ask for it
- Light and dark themes, screen reader support and large text

Everything works offline. There is no account and no server. Progress stays on the phone.

## Run it

```bash
flutter pub get
flutter run
```

There is nothing to configure.

## AI, if you want it

With an AI provider of your own you can ask questions about a quest and have a design checked. Set it up under **Progress, Settings, AI provider**.

- Gemini keys: [aistudio.google.com/apikey](https://aistudio.google.com/apikey)
- Groq keys: [console.groq.com/keys](https://console.groq.com/keys)
- Anything else that works like the OpenAI API: choose **Other**, type its address and key, then pick a model from its list. This covers OpenAI, OpenRouter, xAI (Grok), DeepSeek, and Ollama or LM Studio on your own computer. An address on the internet needs `https://`.

The key is kept in the Android Keystore or the iOS Keychain. Requests go straight from the phone to the provider, and only when you ask.

## Check a change

```bash
flutter analyze
flutter test
dart run tool/check_content.dart
```

## Build a release

Release builds are signed with the key named in `android/key.properties`. That file and the key are not in git. Keep a copy of both somewhere safe. Without them you cannot update an app that people have installed.

```properties
storeFile=../sidequest-release.jks
storePassword=...
keyAlias=...
keyPassword=...
```

```bash
flutter build apk --release
```

You do not need that to publish. Raise `version` in `pubspec.yaml`, commit to `main`, then push a tag with the same version:

```bash
git tag v2.3.0
git push origin v2.3.0
```

GitHub tests, builds, signs and publishes the APK. It keeps its own copy of the key in the repository secrets `ANDROID_KEYSTORE_BASE64` and `ANDROID_KEYSTORE_PASSWORD`.

More detail: [what the app does](docs/APP_GUIDE.md) and [how the code is arranged](docs/ARCHITECTURE.md).

## License

- **Code:** [MIT](LICENSE). Use it for anything, and keep the license text.
- **Quests, ideas and design briefs:** [CC BY-NC-SA 4.0](LICENSE-CONTENT). Share and adapt them with credit and under the same license, but not commercially. They are in `lib/content/quests`, `lib/content/concepts` and `lib/practice/briefs`.
- **Familjen Grotesk:** [SIL Open Font License](assets/fonts/OFL.txt).
