import 'package:drift/drift.dart';

import '../content/quest.dart';

/// Every answer ever given. Rows are only added, and progress is worked out
/// from them.
@DataClassName('AnswerRow')
class Answers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sceneId => text()();
  TextColumn get choiceId => text()();

  /// Kept with the answer, because a quest can be rewritten later.
  TextColumn get verdict => textEnum<Verdict>()();

  /// Local date, as days since 1970.
  IntColumn get day => integer()();
  DateTimeColumn get answeredAt => dateTime().withDefault(currentDateAndTime)();
}

/// Small values that are not part of the learning record.
@DataClassName('AppSettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('BookmarkRow')
class Bookmarks extends Table {
  TextColumn get sidequestId => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {sidequestId};
}

/// What someone wrote for one section of a design brief.
@DataClassName('DesignAnswerRow')
class DesignAnswers extends Table {
  TextColumn get briefId => text()();
  TextColumn get section => text()();
  TextColumn get content => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {briefId, section};
}

/// How well a section covers one point of its checklist.
@DataClassName('DesignCheckRow')
class DesignChecks extends Table {
  TextColumn get briefId => text()();
  TextColumn get section => text()();
  IntColumn get point => integer()();
  TextColumn get coverage => text()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {briefId, section, point};
}

@DataClassName('MentorMessageRow')
class MentorMessages extends Table {
  TextColumn get id => text()();
  TextColumn get sidequestId => text()();
  TextColumn get role => text()();
  TextColumn get content => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
