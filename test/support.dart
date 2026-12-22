import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sidequest/ai/ai_client.dart';
import 'package:sidequest/ai/ai_configuration.dart';
import 'package:sidequest/ai/ai_provider.dart';
import 'package:sidequest/storage/database.dart';

SideQuestDatabase openTestDatabase() {
  final database = SideQuestDatabase.forTesting(NativeDatabase.memory());
  addTearDown(database.close);
  return database;
}

/// `setSurfaceSize` would leave `MediaQuery` at the default size, so a screen
/// would lay itself out for a phone it is not on.
void useScreenSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  required SideQuestDatabase database,
  List<Override> overrides = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(database), ...overrides],
      child: MaterialApp(
        theme: ThemeData.dark(),
        home: Material(child: screen),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The default test font draws every letter as a full square, about twice the
/// real width. Android shows Roboto.
Future<void> loadRoboto(WidgetTester tester) => tester.runAsync(() async {
  final fonts =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold', 'Black']) {
    final bytes = File('$fonts/Roboto-$weight.ttf').readAsBytes();
    loader.addFont(bytes.then(ByteData.sublistView));
  }
  await loader.load();
});

/// Drift closes a query stream with a zero-length timer, which must run before
/// the test ends.
Future<void> closeScreen(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 1));
}

Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

AiConfiguration configured(
  AiProvider provider, {
  String apiKey = 'key',
  AiModel? model,
}) => AiConfiguration(
  provider: provider,
  accounts: {
    provider: AiAccount(model: model ?? provider.defaultModel, apiKey: apiKey),
  },
);

/// A client that talks to [respond] instead of the network and never waits
/// between retries.
AiClient aiClient(Future<http.Response> Function(http.Request) respond) =>
    AiClient(httpClient: MockClient(respond), delay: (_) async {});

http.Response groqReply(String text, {String finishReason = 'stop'}) =>
    http.Response(
      jsonEncode({
        'choices': [
          {
            'finish_reason': finishReason,
            'message': {'content': text},
          },
        ],
      }),
      200,
    );

http.Response geminiReply(String text, {String finishReason = 'STOP'}) =>
    http.Response(
      jsonEncode({
        'candidates': [
          {
            'finishReason': finishReason,
            'content': {
              'parts': [
                {'text': text},
              ],
            },
          },
        ],
      }),
      200,
    );

Map<String, Object?> reviewJson({Object? rating = 3}) => {
  'rating': rating,
  'summary': 'Useful start with clear scope.',
  'strengths': ['Named the core messaging flow.'],
  'gaps': ['Define measurable reliability targets.'],
  'incorrectAssumptions': <String>[],
  'followUp': 'What delivery guarantee is required?',
};
