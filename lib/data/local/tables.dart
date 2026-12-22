import 'package:drift/drift.dart';

@DataClassName('ConceptRow')
class Concepts extends Table {
  TextColumn get id => text()();
  TextColumn get slug => text()();
  TextColumn get name => text()();
  TextColumn get category => text()();
  TextColumn get shortDefinition => text()();
  TextColumn get eli5Definition => text()();
  TextColumn get technicalDefinition => text()();
  TextColumn get whyItExists => text().withDefault(const Constant('[]'))();
  TextColumn get examples => text().withDefault(const Constant('[]'))();
  TextColumn get whenNotToUse => text().nullable()();
  IntColumn get color => integer()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ConceptRelationshipRow')
class ConceptRelationships extends Table {
  TextColumn get conceptId => text()();
  TextColumn get relatedConceptId => text()();
  TextColumn get relationshipType => text()();

  @override
  Set<Column> get primaryKey => {conceptId, relatedConceptId, relationshipType};
}

@DataClassName('SidequestRow')
class Sidequests extends Table {
  TextColumn get id => text()();
  TextColumn get slug => text()();
  TextColumn get title => text()();
  TextColumn get hook => text()();
  TextColumn get question => text()();
  TextColumn get answerExplanation => text()();
  TextColumn get eli5 => text()();
  TextColumn get engineeringExplanation => text()();
  IntColumn get difficulty => integer().withDefault(const Constant(2))();
  IntColumn get estimatedSeconds =>
      integer().withDefault(const Constant(180))();
  TextColumn get scaleTwist => text()();
  TextColumn get tradeoffs => text()();
  TextColumn get interviewFollowup => text().nullable()();
  TextColumn get verificationStatus => text()();
  TextColumn get sources => text().withDefault(const Constant('[]'))();
  TextColumn get eyebrow => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SidequestOptionRow')
class SidequestOptions extends Table {
  TextColumn get id => text()();
  TextColumn get sidequestId => text()();
  TextColumn get label => text()();
  TextColumn get explanation => text()();
  BoolColumn get isCorrect => boolean()();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SidequestConceptRow')
class SidequestConcepts extends Table {
  TextColumn get sidequestId => text()();
  TextColumn get conceptId => text()();

  @override
  Set<Column> get primaryKey => {sidequestId, conceptId};
}

/// Single local user per install; no userId column needed.
@DataClassName('UserConceptStateRow')
class UserConceptStates extends Table {
  TextColumn get conceptId => text()();
  IntColumn get exposureCount => integer().withDefault(const Constant(0))();
  IntColumn get correctAnswers => integer().withDefault(const Constant(0))();
  IntColumn get incorrectAnswers => integer().withDefault(const Constant(0))();
  RealColumn get masteryScore => real().withDefault(const Constant(0))();
  RealColumn get confidenceScore => real().withDefault(const Constant(0))();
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
  TextColumn get strengths => text()();
  TextColumn get gaps => text()();
  TextColumn get incorrectAssumptions => text()();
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
