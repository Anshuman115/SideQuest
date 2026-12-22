import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/app/providers.dart';
import 'package:sidequest/app/sidequest_app.dart';
import 'package:sidequest/data/local/database.dart';
import 'package:sidequest/data/repositories/content_repository.dart';
import 'package:sidequest/data/seed_data.dart';
import 'package:sidequest/domain/ai_models.dart';
import 'package:sidequest/features/interview/interview_brain_screen.dart';
import 'package:sidequest/features/home/home_screen.dart';
import 'package:sidequest/features/brain/brain_screen.dart';
import 'package:sidequest/features/quest/quest_screen.dart';
import 'package:sidequest/features/quest/quest_architecture_catalog.dart';
import 'package:sidequest/features/settings/settings_screen.dart';
import 'package:sidequest/services/ai_mentor_service.dart';
import 'package:sidequest/services/ai_provider_client.dart';

void main() {
  testWidgets('shows the discovery feed', (tester) async {
    final db = SideQuestDatabase.forTesting(NativeDatabase.memory());
    await ContentRepository(db).seedIfEmpty();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const SideQuestApp(),
      ),
    );
    await tester.pump();

    expect(find.text('sidequest'), findsOneWidget);
    expect(find.textContaining('Make one system'), findsOneWidget);
    expect(find.text('Today'), findsNWidgets(2));
    expect(find.text('0/3 done'), findsOneWidget);

    await db.close();
  });

  testWidgets('opens with a swipeable short decision reel', (tester) async {
    final db = SideQuestDatabase.forTesting(NativeDatabase.memory());
    await ContentRepository(db).seedIfEmpty();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const SideQuestApp(),
      ),
    );
    await tester.pump();

    expect(find.text('Swipe one decision'), findsOneWidget);
    expect(find.text('Today'), findsNWidgets(2));
    expect(find.text('Reveal the trade-off'), findsOneWidget);
    final pager = tester.widget<PageView>(find.byType(PageView));
    expect(pager.scrollDirection, Axis.vertical);

    await db.close();
  });

  testWidgets('session recap gives one takeaway and a next action', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: const Scaffold(
          body: SessionRecapSheet(
            takeaway: 'Treat delivery as repeatable work.',
          ),
        ),
      ),
    );

    expect(find.text('Three decisions in'), findsOneWidget);
    expect(find.text('Treat delivery as repeatable work.'), findsOneWidget);
    expect(find.text('Keep scrolling'), findsOneWidget);
  });

  testWidgets('compact phone feed keeps every choice visible', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final db = SideQuestDatabase.forTesting(NativeDatabase.memory());
    await ContentRepository(db).seedIfEmpty();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const SideQuestApp(),
      ),
    );
    await tester.pump();

    expect(find.text('Reveal the trade-off'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await db.close();
  });

  testWidgets('extra narrow phone feed avoids layout overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final db = SideQuestDatabase.forTesting(NativeDatabase.memory());
    await ContentRepository(db).seedIfEmpty();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const SideQuestApp(),
      ),
    );
    await tester.pump();

    expect(find.text('Reveal the trade-off'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await db.close();
  });

  testWidgets('quest reveal explains the guess and exposes deep learning', (
    tester,
  ) async {
    final db = SideQuestDatabase.forTesting(NativeDatabase.memory());
    await ContentRepository(db).seedIfEmpty();
    final quest = quests.firstWhere(
      (candidate) => questArchitectures.containsKey(candidate.id),
    );
    final wrongOption = quest.options.firstWhere((option) => !option.isCorrect);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(home: QuestScreen(quest: quest)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(quest.question), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('HLD INTERVIEW FRAME'),
      250,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 10,
    );
    expect(find.text('HLD INTERVIEW FRAME'), findsOneWidget);
    expect(find.text('Capacity planning'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(wrongOption.label),
      300,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 10,
    );
    await tester.tap(find.text(wrongOption.label));
    await tester.scrollUntilVisible(find.text('Check my answer'), 250);
    await tester.drag(find.byType(ListView), const Offset(0, -80));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check my answer'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('NOT YET'), -300);
    expect(find.text('NOT YET'), findsOneWidget);
    expect(find.text(wrongOption.feedback), findsOneWidget);

    await tester.scrollUntilVisible(find.text('ARCHITECTURE'), 350);
    expect(find.text('ARCHITECTURE'), findsOneWidget);
    expect(find.textContaining('Simplified teaching flow'), findsOneWidget);
    final firstStep = questArchitectures[quest.id]!.first;
    await tester.scrollUntilVisible(find.text(firstStep.name), 200);
    await tester.drag(find.byType(ListView), const Offset(0, 100));
    await tester.pumpAndSettle();
    await tester.tap(find.text(firstStep.name));
    await tester.pumpAndSettle();
    expect(find.text(firstStep.role), findsOneWidget);
    Navigator.of(tester.element(find.text(firstStep.role))).pop();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('SOURCES'), 350);
    expect(find.text('SOURCES'), findsOneWidget);

    await db.close();
  });

  testWidgets('Interview Brain persists and displays Groq review feedback', (
    tester,
  ) async {
    final db = SideQuestDatabase.forTesting(NativeDatabase.memory());
    final service = AiMentorService.withClients(
      geminiClient: _FakeAiClient(AiProvider.gemini),
      groqClient: _FakeAiClient(AiProvider.groq),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          aiConfigurationProvider.overrideWith(
            (ref) => const AiConfiguration(
              provider: AiProvider.groq,
              groqApiKey: 'groq-key',
            ),
          ),
          aiMentorServiceProvider.overrideWithValue(service),
        ],
        child: const MaterialApp(home: InterviewBrainScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('WhatsApp'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Groq reviews each saved answer'),
      findsOneWidget,
    );
    expect(find.textContaining('Core flows:'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField),
      'Support one-to-one messages with durable offline delivery.',
    );
    await tester.scrollUntilVisible(
      find.text('Save and review with Groq'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(ListView), const Offset(0, -70));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save and review with Groq'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Developing'), findsOneWidget);
    expect(find.text('Useful start with clear scope.'), findsOneWidget);

    await db.close();
  });

  testWidgets('Interview Brain clearly marks answers saved without a key', (
    tester,
  ) async {
    final db = SideQuestDatabase.forTesting(NativeDatabase.memory());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: InterviewBrainScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dropbox'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Synchronize files.');
    await tester.scrollUntilVisible(
      find.text('Save without AI review'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(ListView), const Offset(0, -70));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save without AI review'));
    await tester.pumpAndSettle();

    expect(find.text('UNREVIEWED'), findsOneWidget);
    expect(find.textContaining('Add a Gemini key'), findsOneWidget);

    await db.close();
  });

  testWidgets('AI settings saves a provider-specific model selection', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gemini 3.6 Flash (Recommended)'), findsOneWidget);
    await tester.tap(find.text('Groq'));
    await tester.pumpAndSettle();
    expect(find.text('GPT-OSS 120B (Recommended)'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('GPT-OSS 20B').last);
    await tester.pumpAndSettle();
    expect(find.text('openai/gpt-oss-20b'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Save AI settings'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save AI settings'));
    await tester.pumpAndSettle();

    final saved = container.read(aiConfigurationProvider);
    expect(saved.provider, AiProvider.groq);
    expect(saved.groqModel, 'openai/gpt-oss-20b');
  });

  testWidgets('idea map starts empty instead of listing the full catalog', (
    tester,
  ) async {
    final db = SideQuestDatabase.forTesting(NativeDatabase.memory());
    await ContentRepository(db).seedIfEmpty();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: BrainScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Only ideas you have actually met appear here.'),
      findsOneWidget,
    );
    expect(
      find.text('Open one quest to start building your map.'),
      findsOneWidget,
    );
    expect(find.text('Horizontal scaling'), findsNothing);

    await db.close();
  });

  testWidgets('quest library gives search and topic filters', (tester) async {
    final db = SideQuestDatabase.forTesting(NativeDatabase.memory());
    await ContentRepository(db).seedIfEmpty();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(home: QuestLibraryScreen(onOpen: (_) {})),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pick a real system failure.'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('PAYMENTS'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'payment');
    await tester.pumpAndSettle();
    expect(find.textContaining('quests'), findsOneWidget);

    await db.close();
  });
}

class _FakeAiClient implements AiProviderClient {
  const _FakeAiClient(this.provider);

  @override
  final AiProvider provider;

  @override
  Future<AiCompletion> complete({
    required String apiKey,
    required String model,
    required String systemPrompt,
    required String userPrompt,
    Map<String, dynamic>? jsonSchema,
    int maxOutputTokens = 1200,
  }) async => AiCompletion(
    model: model,
    text: jsonEncode({
      'rating': 3,
      'summary': 'Useful start with clear scope.',
      'strengths': ['Named the core messaging flow.'],
      'gaps': ['Define measurable reliability targets.'],
      'incorrectAssumptions': <String>[],
      'followUp': 'What delivery guarantee is required?',
    }),
  );
}
