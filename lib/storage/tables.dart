import 'dart:convert';

import 'package:drift/drift.dart';

class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

@DataClassName('UserConceptStateRow')
class UserConceptStates extends Table {
  TextColumn get conceptId => text()();
  IntColumn get correctAnswers => integer().withDefault(const Constant(0))();
  IntColumn get incorrectAnswers => integer().withDefault(const Constant(0))();
  DateTimeColumn get firstSeenAt => dateTime().nullable()();
  DateTimeColumn get lastSeenAt => dateTime().nullable()();
  DateTimeColumn get nextReviewAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {conceptId};
}

@DataClassName('UserSidequestInteractionRow')
class UserSidequestInteractions extends Table {
  TextColumn get sidequestId => text()();
  TextColumn get selectedOptionId => text().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get lastOpenedAt => dateTime().nullable()();
  IntColumn get reopenCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {sidequestId};
}

/// Small on-device values that are not part of learning history.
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

@DataClassName('DailyRecommendationRow')
class DailyRecommendations extends Table {
  TextColumn get dateKey => text()();
  IntColumn get position => integer()();
  TextColumn get sidequestId => text()();

  @override
  Set<Column> get primaryKey => {dateKey, position};
}

@DataClassName('InterviewSessionRow')
class InterviewSessions extends Table {
  TextColumn get id => text()();
  TextColumn get topic => text()();
  DateTimeColumn get startedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('InterviewMessageRow')
class InterviewMessages extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text()();
  IntColumn get step => integer()();
  TextColumn get content => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('InterviewReviewRow')
class InterviewReviews extends Table {
  TextColumn get sessionId => text()();
  IntColumn get step => integer()();
  TextColumn get provider => text()();
  TextColumn get model => text()();
  IntColumn get rating => integer()();
  TextColumn get summary => text()();
  TextColumn get strengths => text().map(const StringListConverter())();
  TextColumn get gaps => text().map(const StringListConverter())();
  TextColumn get incorrectAssumptions =>
      text().map(const StringListConverter())();
  TextColumn get followUp => text()();
  DateTimeColumn get reviewedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {sessionId, step};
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
