import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sidequest/ai/ai_client.dart';
import 'package:sidequest/ai/ai_configuration.dart';
import 'package:sidequest/ai/ai_provider.dart';
import 'package:sidequest/reminders/reminder.dart';
import 'package:sidequest/storage/database.dart';
import 'package:sidequest/ui/theme.dart';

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
  Brightness brightness = Brightness.light,
}) async {
  FlutterSecureStorage.setMockInitialValues({});
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        notificationsProvider.overrideWithValue(FakeNotifications()),
        ...overrides,
      ],
      child: MaterialApp(theme: appTheme(brightness), home: screen),
    ),
  );
  await tester.pumpAndSettle();
}

class FakeNotifications implements DeviceNotifications {
  FakeNotifications({this.allows = true});
  final bool allows;
  var planned = <DateTime>[];

  @override
  bool get isAvailable => true;

  @override
  Future<bool> askPermission() async => allows;

  @override
  Future<bool> isAllowed() async => allows;

  @override
  Future<void> replaceAll(Iterable<DateTime> times) async =>
      planned = [...times];

  @override
  Future<void> cancelAll() async => planned = [];
}

/// The default test font draws every letter as a full square, about twice the
/// real width.
Future<void> loadFonts(WidgetTester tester) => tester.runAsync(() async {
  final familjen = FontLoader('Familjen Grotesk');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final file = File('assets/fonts/FamiljenGrotesk-$weight.ttf');
    familjen.addFont(file.readAsBytes().then(ByteData.sublistView));
  }
  await familjen.load();
  final icons = File(
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/'
    'material_fonts/MaterialIcons-Regular.otf',
  );
  await (FontLoader(
    'MaterialIcons',
  )..addFont(icons.readAsBytes().then(ByteData.sublistView))).load();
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
  String? model,
  String address = '',
}) => AiConfiguration(
  provider: provider,
  accounts: {
    provider: AiAccount(
      model: model ?? provider.defaultModel,
      apiKey: apiKey,
      address: address,
    ),
  },
);

/// A client that talks to [respond] instead of the network and never waits
/// between retries.
AiClient aiClient(Future<http.Response> Function(http.Request) respond) =>
    AiClient(httpClient: MockClient(respond), delay: (_) async {});

http.Response chatReply(String text, {String finishReason = 'stop'}) =>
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
