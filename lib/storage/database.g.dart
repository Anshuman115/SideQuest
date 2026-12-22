// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $UserConceptStatesTable extends UserConceptStates
    with TableInfo<$UserConceptStatesTable, UserConceptStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserConceptStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _conceptIdMeta = const VerificationMeta(
    'conceptId',
  );
  @override
  late final GeneratedColumn<String> conceptId = GeneratedColumn<String>(
    'concept_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctAnswersMeta = const VerificationMeta(
    'correctAnswers',
  );
  @override
  late final GeneratedColumn<int> correctAnswers = GeneratedColumn<int>(
    'correct_answers',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _incorrectAnswersMeta = const VerificationMeta(
    'incorrectAnswers',
  );
  @override
  late final GeneratedColumn<int> incorrectAnswers = GeneratedColumn<int>(
    'incorrect_answers',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _firstSeenAtMeta = const VerificationMeta(
    'firstSeenAt',
  );
  @override
  late final GeneratedColumn<DateTime> firstSeenAt = GeneratedColumn<DateTime>(
    'first_seen_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSeenAtMeta = const VerificationMeta(
    'lastSeenAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSeenAt = GeneratedColumn<DateTime>(
    'last_seen_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextReviewAtMeta = const VerificationMeta(
    'nextReviewAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextReviewAt = GeneratedColumn<DateTime>(
    'next_review_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    conceptId,
    correctAnswers,
    incorrectAnswers,
    firstSeenAt,
    lastSeenAt,
    nextReviewAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_concept_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserConceptStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('concept_id')) {
      context.handle(
        _conceptIdMeta,
        conceptId.isAcceptableOrUnknown(data['concept_id']!, _conceptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_conceptIdMeta);
    }
    if (data.containsKey('correct_answers')) {
      context.handle(
        _correctAnswersMeta,
        correctAnswers.isAcceptableOrUnknown(
          data['correct_answers']!,
          _correctAnswersMeta,
        ),
      );
    }
    if (data.containsKey('incorrect_answers')) {
      context.handle(
        _incorrectAnswersMeta,
        incorrectAnswers.isAcceptableOrUnknown(
          data['incorrect_answers']!,
          _incorrectAnswersMeta,
        ),
      );
    }
    if (data.containsKey('first_seen_at')) {
      context.handle(
        _firstSeenAtMeta,
        firstSeenAt.isAcceptableOrUnknown(
          data['first_seen_at']!,
          _firstSeenAtMeta,
        ),
      );
    }
    if (data.containsKey('last_seen_at')) {
      context.handle(
        _lastSeenAtMeta,
        lastSeenAt.isAcceptableOrUnknown(
          data['last_seen_at']!,
          _lastSeenAtMeta,
        ),
      );
    }
    if (data.containsKey('next_review_at')) {
      context.handle(
        _nextReviewAtMeta,
        nextReviewAt.isAcceptableOrUnknown(
          data['next_review_at']!,
          _nextReviewAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {conceptId};
  @override
  UserConceptStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserConceptStateRow(
      conceptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}concept_id'],
      )!,
      correctAnswers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_answers'],
      )!,
      incorrectAnswers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}incorrect_answers'],
      )!,
      firstSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_seen_at'],
      ),
      lastSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_seen_at'],
      ),
      nextReviewAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_review_at'],
      ),
    );
  }

  @override
  $UserConceptStatesTable createAlias(String alias) {
    return $UserConceptStatesTable(attachedDatabase, alias);
  }
}

class UserConceptStateRow extends DataClass
    implements Insertable<UserConceptStateRow> {
  final String conceptId;
  final int correctAnswers;
  final int incorrectAnswers;
  final DateTime? firstSeenAt;
  final DateTime? lastSeenAt;
  final DateTime? nextReviewAt;
  const UserConceptStateRow({
    required this.conceptId,
    required this.correctAnswers,
    required this.incorrectAnswers,
    this.firstSeenAt,
    this.lastSeenAt,
    this.nextReviewAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['concept_id'] = Variable<String>(conceptId);
    map['correct_answers'] = Variable<int>(correctAnswers);
    map['incorrect_answers'] = Variable<int>(incorrectAnswers);
    if (!nullToAbsent || firstSeenAt != null) {
      map['first_seen_at'] = Variable<DateTime>(firstSeenAt);
    }
    if (!nullToAbsent || lastSeenAt != null) {
      map['last_seen_at'] = Variable<DateTime>(lastSeenAt);
    }
    if (!nullToAbsent || nextReviewAt != null) {
      map['next_review_at'] = Variable<DateTime>(nextReviewAt);
    }
    return map;
  }

  UserConceptStatesCompanion toCompanion(bool nullToAbsent) {
    return UserConceptStatesCompanion(
      conceptId: Value(conceptId),
      correctAnswers: Value(correctAnswers),
      incorrectAnswers: Value(incorrectAnswers),
      firstSeenAt: firstSeenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(firstSeenAt),
      lastSeenAt: lastSeenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSeenAt),
      nextReviewAt: nextReviewAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextReviewAt),
    );
  }

  factory UserConceptStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserConceptStateRow(
      conceptId: serializer.fromJson<String>(json['conceptId']),
      correctAnswers: serializer.fromJson<int>(json['correctAnswers']),
      incorrectAnswers: serializer.fromJson<int>(json['incorrectAnswers']),
      firstSeenAt: serializer.fromJson<DateTime?>(json['firstSeenAt']),
      lastSeenAt: serializer.fromJson<DateTime?>(json['lastSeenAt']),
      nextReviewAt: serializer.fromJson<DateTime?>(json['nextReviewAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'conceptId': serializer.toJson<String>(conceptId),
      'correctAnswers': serializer.toJson<int>(correctAnswers),
      'incorrectAnswers': serializer.toJson<int>(incorrectAnswers),
      'firstSeenAt': serializer.toJson<DateTime?>(firstSeenAt),
      'lastSeenAt': serializer.toJson<DateTime?>(lastSeenAt),
      'nextReviewAt': serializer.toJson<DateTime?>(nextReviewAt),
    };
  }

  UserConceptStateRow copyWith({
    String? conceptId,
    int? correctAnswers,
    int? incorrectAnswers,
    Value<DateTime?> firstSeenAt = const Value.absent(),
    Value<DateTime?> lastSeenAt = const Value.absent(),
    Value<DateTime?> nextReviewAt = const Value.absent(),
  }) => UserConceptStateRow(
    conceptId: conceptId ?? this.conceptId,
    correctAnswers: correctAnswers ?? this.correctAnswers,
    incorrectAnswers: incorrectAnswers ?? this.incorrectAnswers,
    firstSeenAt: firstSeenAt.present ? firstSeenAt.value : this.firstSeenAt,
    lastSeenAt: lastSeenAt.present ? lastSeenAt.value : this.lastSeenAt,
    nextReviewAt: nextReviewAt.present ? nextReviewAt.value : this.nextReviewAt,
  );
  UserConceptStateRow copyWithCompanion(UserConceptStatesCompanion data) {
    return UserConceptStateRow(
      conceptId: data.conceptId.present ? data.conceptId.value : this.conceptId,
      correctAnswers: data.correctAnswers.present
          ? data.correctAnswers.value
          : this.correctAnswers,
      incorrectAnswers: data.incorrectAnswers.present
          ? data.incorrectAnswers.value
          : this.incorrectAnswers,
      firstSeenAt: data.firstSeenAt.present
          ? data.firstSeenAt.value
          : this.firstSeenAt,
      lastSeenAt: data.lastSeenAt.present
          ? data.lastSeenAt.value
          : this.lastSeenAt,
      nextReviewAt: data.nextReviewAt.present
          ? data.nextReviewAt.value
          : this.nextReviewAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserConceptStateRow(')
          ..write('conceptId: $conceptId, ')
          ..write('correctAnswers: $correctAnswers, ')
          ..write('incorrectAnswers: $incorrectAnswers, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('nextReviewAt: $nextReviewAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    conceptId,
    correctAnswers,
    incorrectAnswers,
    firstSeenAt,
    lastSeenAt,
    nextReviewAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserConceptStateRow &&
          other.conceptId == this.conceptId &&
          other.correctAnswers == this.correctAnswers &&
          other.incorrectAnswers == this.incorrectAnswers &&
          other.firstSeenAt == this.firstSeenAt &&
          other.lastSeenAt == this.lastSeenAt &&
          other.nextReviewAt == this.nextReviewAt);
}

class UserConceptStatesCompanion extends UpdateCompanion<UserConceptStateRow> {
  final Value<String> conceptId;
  final Value<int> correctAnswers;
  final Value<int> incorrectAnswers;
  final Value<DateTime?> firstSeenAt;
  final Value<DateTime?> lastSeenAt;
  final Value<DateTime?> nextReviewAt;
  final Value<int> rowid;
  const UserConceptStatesCompanion({
    this.conceptId = const Value.absent(),
    this.correctAnswers = const Value.absent(),
    this.incorrectAnswers = const Value.absent(),
    this.firstSeenAt = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.nextReviewAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserConceptStatesCompanion.insert({
    required String conceptId,
    this.correctAnswers = const Value.absent(),
    this.incorrectAnswers = const Value.absent(),
    this.firstSeenAt = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.nextReviewAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : conceptId = Value(conceptId);
  static Insertable<UserConceptStateRow> custom({
    Expression<String>? conceptId,
    Expression<int>? correctAnswers,
    Expression<int>? incorrectAnswers,
    Expression<DateTime>? firstSeenAt,
    Expression<DateTime>? lastSeenAt,
    Expression<DateTime>? nextReviewAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (conceptId != null) 'concept_id': conceptId,
      if (correctAnswers != null) 'correct_answers': correctAnswers,
      if (incorrectAnswers != null) 'incorrect_answers': incorrectAnswers,
      if (firstSeenAt != null) 'first_seen_at': firstSeenAt,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt,
      if (nextReviewAt != null) 'next_review_at': nextReviewAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserConceptStatesCompanion copyWith({
    Value<String>? conceptId,
    Value<int>? correctAnswers,
    Value<int>? incorrectAnswers,
    Value<DateTime?>? firstSeenAt,
    Value<DateTime?>? lastSeenAt,
    Value<DateTime?>? nextReviewAt,
    Value<int>? rowid,
  }) {
    return UserConceptStatesCompanion(
      conceptId: conceptId ?? this.conceptId,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      incorrectAnswers: incorrectAnswers ?? this.incorrectAnswers,
      firstSeenAt: firstSeenAt ?? this.firstSeenAt,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (conceptId.present) {
      map['concept_id'] = Variable<String>(conceptId.value);
    }
    if (correctAnswers.present) {
      map['correct_answers'] = Variable<int>(correctAnswers.value);
    }
    if (incorrectAnswers.present) {
      map['incorrect_answers'] = Variable<int>(incorrectAnswers.value);
    }
    if (firstSeenAt.present) {
      map['first_seen_at'] = Variable<DateTime>(firstSeenAt.value);
    }
    if (lastSeenAt.present) {
      map['last_seen_at'] = Variable<DateTime>(lastSeenAt.value);
    }
    if (nextReviewAt.present) {
      map['next_review_at'] = Variable<DateTime>(nextReviewAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserConceptStatesCompanion(')
          ..write('conceptId: $conceptId, ')
          ..write('correctAnswers: $correctAnswers, ')
          ..write('incorrectAnswers: $incorrectAnswers, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('nextReviewAt: $nextReviewAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserSidequestInteractionsTable extends UserSidequestInteractions
    with
        TableInfo<
          $UserSidequestInteractionsTable,
          UserSidequestInteractionRow
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserSidequestInteractionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sidequestIdMeta = const VerificationMeta(
    'sidequestId',
  );
  @override
  late final GeneratedColumn<String> sidequestId = GeneratedColumn<String>(
    'sidequest_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selectedOptionIdMeta = const VerificationMeta(
    'selectedOptionId',
  );
  @override
  late final GeneratedColumn<String> selectedOptionId = GeneratedColumn<String>(
    'selected_option_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastOpenedAtMeta = const VerificationMeta(
    'lastOpenedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastOpenedAt = GeneratedColumn<DateTime>(
    'last_opened_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reopenCountMeta = const VerificationMeta(
    'reopenCount',
  );
  @override
  late final GeneratedColumn<int> reopenCount = GeneratedColumn<int>(
    'reopen_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sidequestId,
    selectedOptionId,
    completedAt,
    lastOpenedAt,
    reopenCount,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_sidequest_interactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserSidequestInteractionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sidequest_id')) {
      context.handle(
        _sidequestIdMeta,
        sidequestId.isAcceptableOrUnknown(
          data['sidequest_id']!,
          _sidequestIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sidequestIdMeta);
    }
    if (data.containsKey('selected_option_id')) {
      context.handle(
        _selectedOptionIdMeta,
        selectedOptionId.isAcceptableOrUnknown(
          data['selected_option_id']!,
          _selectedOptionIdMeta,
        ),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_opened_at')) {
      context.handle(
        _lastOpenedAtMeta,
        lastOpenedAt.isAcceptableOrUnknown(
          data['last_opened_at']!,
          _lastOpenedAtMeta,
        ),
      );
    }
    if (data.containsKey('reopen_count')) {
      context.handle(
        _reopenCountMeta,
        reopenCount.isAcceptableOrUnknown(
          data['reopen_count']!,
          _reopenCountMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sidequestId};
  @override
  UserSidequestInteractionRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserSidequestInteractionRow(
      sidequestId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sidequest_id'],
      )!,
      selectedOptionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected_option_id'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      lastOpenedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_opened_at'],
      ),
      reopenCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reopen_count'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $UserSidequestInteractionsTable createAlias(String alias) {
    return $UserSidequestInteractionsTable(attachedDatabase, alias);
  }
}

class UserSidequestInteractionRow extends DataClass
    implements Insertable<UserSidequestInteractionRow> {
  final String sidequestId;
  final String? selectedOptionId;
  final DateTime? completedAt;
  final DateTime? lastOpenedAt;
  final int reopenCount;
  final DateTime createdAt;
  const UserSidequestInteractionRow({
    required this.sidequestId,
    this.selectedOptionId,
    this.completedAt,
    this.lastOpenedAt,
    required this.reopenCount,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sidequest_id'] = Variable<String>(sidequestId);
    if (!nullToAbsent || selectedOptionId != null) {
      map['selected_option_id'] = Variable<String>(selectedOptionId);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || lastOpenedAt != null) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt);
    }
    map['reopen_count'] = Variable<int>(reopenCount);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  UserSidequestInteractionsCompanion toCompanion(bool nullToAbsent) {
    return UserSidequestInteractionsCompanion(
      sidequestId: Value(sidequestId),
      selectedOptionId: selectedOptionId == null && nullToAbsent
          ? const Value.absent()
          : Value(selectedOptionId),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      lastOpenedAt: lastOpenedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastOpenedAt),
      reopenCount: Value(reopenCount),
      createdAt: Value(createdAt),
    );
  }

  factory UserSidequestInteractionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserSidequestInteractionRow(
      sidequestId: serializer.fromJson<String>(json['sidequestId']),
      selectedOptionId: serializer.fromJson<String?>(json['selectedOptionId']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      lastOpenedAt: serializer.fromJson<DateTime?>(json['lastOpenedAt']),
      reopenCount: serializer.fromJson<int>(json['reopenCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sidequestId': serializer.toJson<String>(sidequestId),
      'selectedOptionId': serializer.toJson<String?>(selectedOptionId),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'lastOpenedAt': serializer.toJson<DateTime?>(lastOpenedAt),
      'reopenCount': serializer.toJson<int>(reopenCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  UserSidequestInteractionRow copyWith({
    String? sidequestId,
    Value<String?> selectedOptionId = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
    Value<DateTime?> lastOpenedAt = const Value.absent(),
    int? reopenCount,
    DateTime? createdAt,
  }) => UserSidequestInteractionRow(
    sidequestId: sidequestId ?? this.sidequestId,
    selectedOptionId: selectedOptionId.present
        ? selectedOptionId.value
        : this.selectedOptionId,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    lastOpenedAt: lastOpenedAt.present ? lastOpenedAt.value : this.lastOpenedAt,
    reopenCount: reopenCount ?? this.reopenCount,
    createdAt: createdAt ?? this.createdAt,
  );
  UserSidequestInteractionRow copyWithCompanion(
    UserSidequestInteractionsCompanion data,
  ) {
    return UserSidequestInteractionRow(
      sidequestId: data.sidequestId.present
          ? data.sidequestId.value
          : this.sidequestId,
      selectedOptionId: data.selectedOptionId.present
          ? data.selectedOptionId.value
          : this.selectedOptionId,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      lastOpenedAt: data.lastOpenedAt.present
          ? data.lastOpenedAt.value
          : this.lastOpenedAt,
      reopenCount: data.reopenCount.present
          ? data.reopenCount.value
          : this.reopenCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserSidequestInteractionRow(')
          ..write('sidequestId: $sidequestId, ')
          ..write('selectedOptionId: $selectedOptionId, ')
          ..write('completedAt: $completedAt, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('reopenCount: $reopenCount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sidequestId,
    selectedOptionId,
    completedAt,
    lastOpenedAt,
    reopenCount,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserSidequestInteractionRow &&
          other.sidequestId == this.sidequestId &&
          other.selectedOptionId == this.selectedOptionId &&
          other.completedAt == this.completedAt &&
          other.lastOpenedAt == this.lastOpenedAt &&
          other.reopenCount == this.reopenCount &&
          other.createdAt == this.createdAt);
}

class UserSidequestInteractionsCompanion
    extends UpdateCompanion<UserSidequestInteractionRow> {
  final Value<String> sidequestId;
  final Value<String?> selectedOptionId;
  final Value<DateTime?> completedAt;
  final Value<DateTime?> lastOpenedAt;
  final Value<int> reopenCount;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const UserSidequestInteractionsCompanion({
    this.sidequestId = const Value.absent(),
    this.selectedOptionId = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.lastOpenedAt = const Value.absent(),
    this.reopenCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserSidequestInteractionsCompanion.insert({
    required String sidequestId,
    this.selectedOptionId = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.lastOpenedAt = const Value.absent(),
    this.reopenCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sidequestId = Value(sidequestId);
  static Insertable<UserSidequestInteractionRow> custom({
    Expression<String>? sidequestId,
    Expression<String>? selectedOptionId,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? lastOpenedAt,
    Expression<int>? reopenCount,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sidequestId != null) 'sidequest_id': sidequestId,
      if (selectedOptionId != null) 'selected_option_id': selectedOptionId,
      if (completedAt != null) 'completed_at': completedAt,
      if (lastOpenedAt != null) 'last_opened_at': lastOpenedAt,
      if (reopenCount != null) 'reopen_count': reopenCount,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserSidequestInteractionsCompanion copyWith({
    Value<String>? sidequestId,
    Value<String?>? selectedOptionId,
    Value<DateTime?>? completedAt,
    Value<DateTime?>? lastOpenedAt,
    Value<int>? reopenCount,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return UserSidequestInteractionsCompanion(
      sidequestId: sidequestId ?? this.sidequestId,
      selectedOptionId: selectedOptionId ?? this.selectedOptionId,
      completedAt: completedAt ?? this.completedAt,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
      reopenCount: reopenCount ?? this.reopenCount,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sidequestId.present) {
      map['sidequest_id'] = Variable<String>(sidequestId.value);
    }
    if (selectedOptionId.present) {
      map['selected_option_id'] = Variable<String>(selectedOptionId.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (lastOpenedAt.present) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt.value);
    }
    if (reopenCount.present) {
      map['reopen_count'] = Variable<int>(reopenCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserSidequestInteractionsCompanion(')
          ..write('sidequestId: $sidequestId, ')
          ..write('selectedOptionId: $selectedOptionId, ')
          ..write('completedAt: $completedAt, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('reopenCount: $reopenCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingRow extends DataClass implements Insertable<AppSettingRow> {
  final String key;
  final String value;
  final DateTime updatedAt;
  const AppSettingRow({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AppSettingRow copyWith({String? key, String? value, DateTime? updatedAt}) =>
      AppSettingRow(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AppSettingRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRow(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingRow &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookmarksTable extends Bookmarks
    with TableInfo<$BookmarksTable, BookmarkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sidequestIdMeta = const VerificationMeta(
    'sidequestId',
  );
  @override
  late final GeneratedColumn<String> sidequestId = GeneratedColumn<String>(
    'sidequest_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [sidequestId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookmarkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sidequest_id')) {
      context.handle(
        _sidequestIdMeta,
        sidequestId.isAcceptableOrUnknown(
          data['sidequest_id']!,
          _sidequestIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sidequestIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sidequestId};
  @override
  BookmarkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookmarkRow(
      sidequestId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sidequest_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BookmarksTable createAlias(String alias) {
    return $BookmarksTable(attachedDatabase, alias);
  }
}

class BookmarkRow extends DataClass implements Insertable<BookmarkRow> {
  final String sidequestId;
  final DateTime createdAt;
  const BookmarkRow({required this.sidequestId, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sidequest_id'] = Variable<String>(sidequestId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BookmarksCompanion toCompanion(bool nullToAbsent) {
    return BookmarksCompanion(
      sidequestId: Value(sidequestId),
      createdAt: Value(createdAt),
    );
  }

  factory BookmarkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookmarkRow(
      sidequestId: serializer.fromJson<String>(json['sidequestId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sidequestId': serializer.toJson<String>(sidequestId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BookmarkRow copyWith({String? sidequestId, DateTime? createdAt}) =>
      BookmarkRow(
        sidequestId: sidequestId ?? this.sidequestId,
        createdAt: createdAt ?? this.createdAt,
      );
  BookmarkRow copyWithCompanion(BookmarksCompanion data) {
    return BookmarkRow(
      sidequestId: data.sidequestId.present
          ? data.sidequestId.value
          : this.sidequestId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookmarkRow(')
          ..write('sidequestId: $sidequestId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sidequestId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookmarkRow &&
          other.sidequestId == this.sidequestId &&
          other.createdAt == this.createdAt);
}

class BookmarksCompanion extends UpdateCompanion<BookmarkRow> {
  final Value<String> sidequestId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const BookmarksCompanion({
    this.sidequestId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookmarksCompanion.insert({
    required String sidequestId,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sidequestId = Value(sidequestId);
  static Insertable<BookmarkRow> custom({
    Expression<String>? sidequestId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sidequestId != null) 'sidequest_id': sidequestId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookmarksCompanion copyWith({
    Value<String>? sidequestId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return BookmarksCompanion(
      sidequestId: sidequestId ?? this.sidequestId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sidequestId.present) {
      map['sidequest_id'] = Variable<String>(sidequestId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksCompanion(')
          ..write('sidequestId: $sidequestId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyRecommendationsTable extends DailyRecommendations
    with TableInfo<$DailyRecommendationsTable, DailyRecommendationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyRecommendationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sidequestIdMeta = const VerificationMeta(
    'sidequestId',
  );
  @override
  late final GeneratedColumn<String> sidequestId = GeneratedColumn<String>(
    'sidequest_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [dateKey, position, sidequestId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_recommendations';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyRecommendationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('sidequest_id')) {
      context.handle(
        _sidequestIdMeta,
        sidequestId.isAcceptableOrUnknown(
          data['sidequest_id']!,
          _sidequestIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sidequestIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dateKey, position};
  @override
  DailyRecommendationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyRecommendationRow(
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      sidequestId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sidequest_id'],
      )!,
    );
  }

  @override
  $DailyRecommendationsTable createAlias(String alias) {
    return $DailyRecommendationsTable(attachedDatabase, alias);
  }
}

class DailyRecommendationRow extends DataClass
    implements Insertable<DailyRecommendationRow> {
  final String dateKey;
  final int position;
  final String sidequestId;
  const DailyRecommendationRow({
    required this.dateKey,
    required this.position,
    required this.sidequestId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date_key'] = Variable<String>(dateKey);
    map['position'] = Variable<int>(position);
    map['sidequest_id'] = Variable<String>(sidequestId);
    return map;
  }

  DailyRecommendationsCompanion toCompanion(bool nullToAbsent) {
    return DailyRecommendationsCompanion(
      dateKey: Value(dateKey),
      position: Value(position),
      sidequestId: Value(sidequestId),
    );
  }

  factory DailyRecommendationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyRecommendationRow(
      dateKey: serializer.fromJson<String>(json['dateKey']),
      position: serializer.fromJson<int>(json['position']),
      sidequestId: serializer.fromJson<String>(json['sidequestId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dateKey': serializer.toJson<String>(dateKey),
      'position': serializer.toJson<int>(position),
      'sidequestId': serializer.toJson<String>(sidequestId),
    };
  }

  DailyRecommendationRow copyWith({
    String? dateKey,
    int? position,
    String? sidequestId,
  }) => DailyRecommendationRow(
    dateKey: dateKey ?? this.dateKey,
    position: position ?? this.position,
    sidequestId: sidequestId ?? this.sidequestId,
  );
  DailyRecommendationRow copyWithCompanion(DailyRecommendationsCompanion data) {
    return DailyRecommendationRow(
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      position: data.position.present ? data.position.value : this.position,
      sidequestId: data.sidequestId.present
          ? data.sidequestId.value
          : this.sidequestId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyRecommendationRow(')
          ..write('dateKey: $dateKey, ')
          ..write('position: $position, ')
          ..write('sidequestId: $sidequestId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(dateKey, position, sidequestId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyRecommendationRow &&
          other.dateKey == this.dateKey &&
          other.position == this.position &&
          other.sidequestId == this.sidequestId);
}

class DailyRecommendationsCompanion
    extends UpdateCompanion<DailyRecommendationRow> {
  final Value<String> dateKey;
  final Value<int> position;
  final Value<String> sidequestId;
  final Value<int> rowid;
  const DailyRecommendationsCompanion({
    this.dateKey = const Value.absent(),
    this.position = const Value.absent(),
    this.sidequestId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyRecommendationsCompanion.insert({
    required String dateKey,
    required int position,
    required String sidequestId,
    this.rowid = const Value.absent(),
  }) : dateKey = Value(dateKey),
       position = Value(position),
       sidequestId = Value(sidequestId);
  static Insertable<DailyRecommendationRow> custom({
    Expression<String>? dateKey,
    Expression<int>? position,
    Expression<String>? sidequestId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dateKey != null) 'date_key': dateKey,
      if (position != null) 'position': position,
      if (sidequestId != null) 'sidequest_id': sidequestId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyRecommendationsCompanion copyWith({
    Value<String>? dateKey,
    Value<int>? position,
    Value<String>? sidequestId,
    Value<int>? rowid,
  }) {
    return DailyRecommendationsCompanion(
      dateKey: dateKey ?? this.dateKey,
      position: position ?? this.position,
      sidequestId: sidequestId ?? this.sidequestId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (sidequestId.present) {
      map['sidequest_id'] = Variable<String>(sidequestId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyRecommendationsCompanion(')
          ..write('dateKey: $dateKey, ')
          ..write('position: $position, ')
          ..write('sidequestId: $sidequestId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InterviewSessionsTable extends InterviewSessions
    with TableInfo<$InterviewSessionsTable, InterviewSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InterviewSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _topicMeta = const VerificationMeta('topic');
  @override
  late final GeneratedColumn<String> topic = GeneratedColumn<String>(
    'topic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, topic, startedAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'interview_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<InterviewSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('topic')) {
      context.handle(
        _topicMeta,
        topic.isAcceptableOrUnknown(data['topic']!, _topicMeta),
      );
    } else if (isInserting) {
      context.missing(_topicMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InterviewSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InterviewSessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      topic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $InterviewSessionsTable createAlias(String alias) {
    return $InterviewSessionsTable(attachedDatabase, alias);
  }
}

class InterviewSessionRow extends DataClass
    implements Insertable<InterviewSessionRow> {
  final String id;
  final String topic;
  final DateTime startedAt;
  final DateTime updatedAt;
  const InterviewSessionRow({
    required this.id,
    required this.topic,
    required this.startedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['topic'] = Variable<String>(topic);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  InterviewSessionsCompanion toCompanion(bool nullToAbsent) {
    return InterviewSessionsCompanion(
      id: Value(id),
      topic: Value(topic),
      startedAt: Value(startedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory InterviewSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InterviewSessionRow(
      id: serializer.fromJson<String>(json['id']),
      topic: serializer.fromJson<String>(json['topic']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'topic': serializer.toJson<String>(topic),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  InterviewSessionRow copyWith({
    String? id,
    String? topic,
    DateTime? startedAt,
    DateTime? updatedAt,
  }) => InterviewSessionRow(
    id: id ?? this.id,
    topic: topic ?? this.topic,
    startedAt: startedAt ?? this.startedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  InterviewSessionRow copyWithCompanion(InterviewSessionsCompanion data) {
    return InterviewSessionRow(
      id: data.id.present ? data.id.value : this.id,
      topic: data.topic.present ? data.topic.value : this.topic,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InterviewSessionRow(')
          ..write('id: $id, ')
          ..write('topic: $topic, ')
          ..write('startedAt: $startedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, topic, startedAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InterviewSessionRow &&
          other.id == this.id &&
          other.topic == this.topic &&
          other.startedAt == this.startedAt &&
          other.updatedAt == this.updatedAt);
}

class InterviewSessionsCompanion extends UpdateCompanion<InterviewSessionRow> {
  final Value<String> id;
  final Value<String> topic;
  final Value<DateTime> startedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const InterviewSessionsCompanion({
    this.id = const Value.absent(),
    this.topic = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InterviewSessionsCompanion.insert({
    required String id,
    required String topic,
    this.startedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       topic = Value(topic);
  static Insertable<InterviewSessionRow> custom({
    Expression<String>? id,
    Expression<String>? topic,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (topic != null) 'topic': topic,
      if (startedAt != null) 'started_at': startedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InterviewSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? topic,
    Value<DateTime>? startedAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return InterviewSessionsCompanion(
      id: id ?? this.id,
      topic: topic ?? this.topic,
      startedAt: startedAt ?? this.startedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (topic.present) {
      map['topic'] = Variable<String>(topic.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InterviewSessionsCompanion(')
          ..write('id: $id, ')
          ..write('topic: $topic, ')
          ..write('startedAt: $startedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InterviewMessagesTable extends InterviewMessages
    with TableInfo<$InterviewMessagesTable, InterviewMessageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InterviewMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
    'step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    step,
    content,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'interview_messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<InterviewMessageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    } else if (isInserting) {
      context.missing(_stepMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InterviewMessageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InterviewMessageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $InterviewMessagesTable createAlias(String alias) {
    return $InterviewMessagesTable(attachedDatabase, alias);
  }
}

class InterviewMessageRow extends DataClass
    implements Insertable<InterviewMessageRow> {
  final String id;
  final String sessionId;
  final int step;
  final String content;
  final DateTime createdAt;
  const InterviewMessageRow({
    required this.id,
    required this.sessionId,
    required this.step,
    required this.content,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['step'] = Variable<int>(step);
    map['content'] = Variable<String>(content);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  InterviewMessagesCompanion toCompanion(bool nullToAbsent) {
    return InterviewMessagesCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      step: Value(step),
      content: Value(content),
      createdAt: Value(createdAt),
    );
  }

  factory InterviewMessageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InterviewMessageRow(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      step: serializer.fromJson<int>(json['step']),
      content: serializer.fromJson<String>(json['content']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'step': serializer.toJson<int>(step),
      'content': serializer.toJson<String>(content),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  InterviewMessageRow copyWith({
    String? id,
    String? sessionId,
    int? step,
    String? content,
    DateTime? createdAt,
  }) => InterviewMessageRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    step: step ?? this.step,
    content: content ?? this.content,
    createdAt: createdAt ?? this.createdAt,
  );
  InterviewMessageRow copyWithCompanion(InterviewMessagesCompanion data) {
    return InterviewMessageRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      step: data.step.present ? data.step.value : this.step,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InterviewMessageRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('step: $step, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, sessionId, step, content, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InterviewMessageRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.step == this.step &&
          other.content == this.content &&
          other.createdAt == this.createdAt);
}

class InterviewMessagesCompanion extends UpdateCompanion<InterviewMessageRow> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<int> step;
  final Value<String> content;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const InterviewMessagesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.step = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InterviewMessagesCompanion.insert({
    required String id,
    required String sessionId,
    required int step,
    required String content,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       step = Value(step),
       content = Value(content);
  static Insertable<InterviewMessageRow> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<int>? step,
    Expression<String>? content,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (step != null) 'step': step,
      if (content != null) 'content': content,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InterviewMessagesCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<int>? step,
    Value<String>? content,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return InterviewMessagesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      step: step ?? this.step,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InterviewMessagesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('step: $step, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InterviewReviewsTable extends InterviewReviews
    with TableInfo<$InterviewReviewsTable, InterviewReviewRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InterviewReviewsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
    'step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerMeta = const VerificationMeta(
    'provider',
  );
  @override
  late final GeneratedColumn<String> provider = GeneratedColumn<String>(
    'provider',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> strengths =
      GeneratedColumn<String>(
        'strengths',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($InterviewReviewsTable.$converterstrengths);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> gaps =
      GeneratedColumn<String>(
        'gaps',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($InterviewReviewsTable.$convertergaps);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  incorrectAssumptions =
      GeneratedColumn<String>(
        'incorrect_assumptions',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>(
        $InterviewReviewsTable.$converterincorrectAssumptions,
      );
  static const VerificationMeta _followUpMeta = const VerificationMeta(
    'followUp',
  );
  @override
  late final GeneratedColumn<String> followUp = GeneratedColumn<String>(
    'follow_up',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewedAtMeta = const VerificationMeta(
    'reviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> reviewedAt = GeneratedColumn<DateTime>(
    'reviewed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sessionId,
    step,
    provider,
    model,
    rating,
    summary,
    strengths,
    gaps,
    incorrectAssumptions,
    followUp,
    reviewedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'interview_reviews';
  @override
  VerificationContext validateIntegrity(
    Insertable<InterviewReviewRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    } else if (isInserting) {
      context.missing(_stepMeta);
    }
    if (data.containsKey('provider')) {
      context.handle(
        _providerMeta,
        provider.isAcceptableOrUnknown(data['provider']!, _providerMeta),
      );
    } else if (isInserting) {
      context.missing(_providerMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('follow_up')) {
      context.handle(
        _followUpMeta,
        followUp.isAcceptableOrUnknown(data['follow_up']!, _followUpMeta),
      );
    } else if (isInserting) {
      context.missing(_followUpMeta);
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
        _reviewedAtMeta,
        reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId, step};
  @override
  InterviewReviewRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InterviewReviewRow(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step'],
      )!,
      provider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      strengths: $InterviewReviewsTable.$converterstrengths.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}strengths'],
        )!,
      ),
      gaps: $InterviewReviewsTable.$convertergaps.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}gaps'],
        )!,
      ),
      incorrectAssumptions: $InterviewReviewsTable
          .$converterincorrectAssumptions
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}incorrect_assumptions'],
            )!,
          ),
      followUp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}follow_up'],
      )!,
      reviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reviewed_at'],
      )!,
    );
  }

  @override
  $InterviewReviewsTable createAlias(String alias) {
    return $InterviewReviewsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterstrengths =
      const StringListConverter();
  static TypeConverter<List<String>, String> $convertergaps =
      const StringListConverter();
  static TypeConverter<List<String>, String> $converterincorrectAssumptions =
      const StringListConverter();
}

class InterviewReviewRow extends DataClass
    implements Insertable<InterviewReviewRow> {
  final String sessionId;
  final int step;
  final String provider;
  final String model;
  final int rating;
  final String summary;
  final List<String> strengths;
  final List<String> gaps;
  final List<String> incorrectAssumptions;
  final String followUp;
  final DateTime reviewedAt;
  const InterviewReviewRow({
    required this.sessionId,
    required this.step,
    required this.provider,
    required this.model,
    required this.rating,
    required this.summary,
    required this.strengths,
    required this.gaps,
    required this.incorrectAssumptions,
    required this.followUp,
    required this.reviewedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    map['step'] = Variable<int>(step);
    map['provider'] = Variable<String>(provider);
    map['model'] = Variable<String>(model);
    map['rating'] = Variable<int>(rating);
    map['summary'] = Variable<String>(summary);
    {
      map['strengths'] = Variable<String>(
        $InterviewReviewsTable.$converterstrengths.toSql(strengths),
      );
    }
    {
      map['gaps'] = Variable<String>(
        $InterviewReviewsTable.$convertergaps.toSql(gaps),
      );
    }
    {
      map['incorrect_assumptions'] = Variable<String>(
        $InterviewReviewsTable.$converterincorrectAssumptions.toSql(
          incorrectAssumptions,
        ),
      );
    }
    map['follow_up'] = Variable<String>(followUp);
    map['reviewed_at'] = Variable<DateTime>(reviewedAt);
    return map;
  }

  InterviewReviewsCompanion toCompanion(bool nullToAbsent) {
    return InterviewReviewsCompanion(
      sessionId: Value(sessionId),
      step: Value(step),
      provider: Value(provider),
      model: Value(model),
      rating: Value(rating),
      summary: Value(summary),
      strengths: Value(strengths),
      gaps: Value(gaps),
      incorrectAssumptions: Value(incorrectAssumptions),
      followUp: Value(followUp),
      reviewedAt: Value(reviewedAt),
    );
  }

  factory InterviewReviewRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InterviewReviewRow(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      step: serializer.fromJson<int>(json['step']),
      provider: serializer.fromJson<String>(json['provider']),
      model: serializer.fromJson<String>(json['model']),
      rating: serializer.fromJson<int>(json['rating']),
      summary: serializer.fromJson<String>(json['summary']),
      strengths: serializer.fromJson<List<String>>(json['strengths']),
      gaps: serializer.fromJson<List<String>>(json['gaps']),
      incorrectAssumptions: serializer.fromJson<List<String>>(
        json['incorrectAssumptions'],
      ),
      followUp: serializer.fromJson<String>(json['followUp']),
      reviewedAt: serializer.fromJson<DateTime>(json['reviewedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'step': serializer.toJson<int>(step),
      'provider': serializer.toJson<String>(provider),
      'model': serializer.toJson<String>(model),
      'rating': serializer.toJson<int>(rating),
      'summary': serializer.toJson<String>(summary),
      'strengths': serializer.toJson<List<String>>(strengths),
      'gaps': serializer.toJson<List<String>>(gaps),
      'incorrectAssumptions': serializer.toJson<List<String>>(
        incorrectAssumptions,
      ),
      'followUp': serializer.toJson<String>(followUp),
      'reviewedAt': serializer.toJson<DateTime>(reviewedAt),
    };
  }

  InterviewReviewRow copyWith({
    String? sessionId,
    int? step,
    String? provider,
    String? model,
    int? rating,
    String? summary,
    List<String>? strengths,
    List<String>? gaps,
    List<String>? incorrectAssumptions,
    String? followUp,
    DateTime? reviewedAt,
  }) => InterviewReviewRow(
    sessionId: sessionId ?? this.sessionId,
    step: step ?? this.step,
    provider: provider ?? this.provider,
    model: model ?? this.model,
    rating: rating ?? this.rating,
    summary: summary ?? this.summary,
    strengths: strengths ?? this.strengths,
    gaps: gaps ?? this.gaps,
    incorrectAssumptions: incorrectAssumptions ?? this.incorrectAssumptions,
    followUp: followUp ?? this.followUp,
    reviewedAt: reviewedAt ?? this.reviewedAt,
  );
  InterviewReviewRow copyWithCompanion(InterviewReviewsCompanion data) {
    return InterviewReviewRow(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      step: data.step.present ? data.step.value : this.step,
      provider: data.provider.present ? data.provider.value : this.provider,
      model: data.model.present ? data.model.value : this.model,
      rating: data.rating.present ? data.rating.value : this.rating,
      summary: data.summary.present ? data.summary.value : this.summary,
      strengths: data.strengths.present ? data.strengths.value : this.strengths,
      gaps: data.gaps.present ? data.gaps.value : this.gaps,
      incorrectAssumptions: data.incorrectAssumptions.present
          ? data.incorrectAssumptions.value
          : this.incorrectAssumptions,
      followUp: data.followUp.present ? data.followUp.value : this.followUp,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InterviewReviewRow(')
          ..write('sessionId: $sessionId, ')
          ..write('step: $step, ')
          ..write('provider: $provider, ')
          ..write('model: $model, ')
          ..write('rating: $rating, ')
          ..write('summary: $summary, ')
          ..write('strengths: $strengths, ')
          ..write('gaps: $gaps, ')
          ..write('incorrectAssumptions: $incorrectAssumptions, ')
          ..write('followUp: $followUp, ')
          ..write('reviewedAt: $reviewedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sessionId,
    step,
    provider,
    model,
    rating,
    summary,
    strengths,
    gaps,
    incorrectAssumptions,
    followUp,
    reviewedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InterviewReviewRow &&
          other.sessionId == this.sessionId &&
          other.step == this.step &&
          other.provider == this.provider &&
          other.model == this.model &&
          other.rating == this.rating &&
          other.summary == this.summary &&
          other.strengths == this.strengths &&
          other.gaps == this.gaps &&
          other.incorrectAssumptions == this.incorrectAssumptions &&
          other.followUp == this.followUp &&
          other.reviewedAt == this.reviewedAt);
}

class InterviewReviewsCompanion extends UpdateCompanion<InterviewReviewRow> {
  final Value<String> sessionId;
  final Value<int> step;
  final Value<String> provider;
  final Value<String> model;
  final Value<int> rating;
  final Value<String> summary;
  final Value<List<String>> strengths;
  final Value<List<String>> gaps;
  final Value<List<String>> incorrectAssumptions;
  final Value<String> followUp;
  final Value<DateTime> reviewedAt;
  final Value<int> rowid;
  const InterviewReviewsCompanion({
    this.sessionId = const Value.absent(),
    this.step = const Value.absent(),
    this.provider = const Value.absent(),
    this.model = const Value.absent(),
    this.rating = const Value.absent(),
    this.summary = const Value.absent(),
    this.strengths = const Value.absent(),
    this.gaps = const Value.absent(),
    this.incorrectAssumptions = const Value.absent(),
    this.followUp = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InterviewReviewsCompanion.insert({
    required String sessionId,
    required int step,
    required String provider,
    required String model,
    required int rating,
    required String summary,
    required List<String> strengths,
    required List<String> gaps,
    required List<String> incorrectAssumptions,
    required String followUp,
    this.reviewedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       step = Value(step),
       provider = Value(provider),
       model = Value(model),
       rating = Value(rating),
       summary = Value(summary),
       strengths = Value(strengths),
       gaps = Value(gaps),
       incorrectAssumptions = Value(incorrectAssumptions),
       followUp = Value(followUp);
  static Insertable<InterviewReviewRow> custom({
    Expression<String>? sessionId,
    Expression<int>? step,
    Expression<String>? provider,
    Expression<String>? model,
    Expression<int>? rating,
    Expression<String>? summary,
    Expression<String>? strengths,
    Expression<String>? gaps,
    Expression<String>? incorrectAssumptions,
    Expression<String>? followUp,
    Expression<DateTime>? reviewedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (step != null) 'step': step,
      if (provider != null) 'provider': provider,
      if (model != null) 'model': model,
      if (rating != null) 'rating': rating,
      if (summary != null) 'summary': summary,
      if (strengths != null) 'strengths': strengths,
      if (gaps != null) 'gaps': gaps,
      if (incorrectAssumptions != null)
        'incorrect_assumptions': incorrectAssumptions,
      if (followUp != null) 'follow_up': followUp,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InterviewReviewsCompanion copyWith({
    Value<String>? sessionId,
    Value<int>? step,
    Value<String>? provider,
    Value<String>? model,
    Value<int>? rating,
    Value<String>? summary,
    Value<List<String>>? strengths,
    Value<List<String>>? gaps,
    Value<List<String>>? incorrectAssumptions,
    Value<String>? followUp,
    Value<DateTime>? reviewedAt,
    Value<int>? rowid,
  }) {
    return InterviewReviewsCompanion(
      sessionId: sessionId ?? this.sessionId,
      step: step ?? this.step,
      provider: provider ?? this.provider,
      model: model ?? this.model,
      rating: rating ?? this.rating,
      summary: summary ?? this.summary,
      strengths: strengths ?? this.strengths,
      gaps: gaps ?? this.gaps,
      incorrectAssumptions: incorrectAssumptions ?? this.incorrectAssumptions,
      followUp: followUp ?? this.followUp,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (provider.present) {
      map['provider'] = Variable<String>(provider.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (strengths.present) {
      map['strengths'] = Variable<String>(
        $InterviewReviewsTable.$converterstrengths.toSql(strengths.value),
      );
    }
    if (gaps.present) {
      map['gaps'] = Variable<String>(
        $InterviewReviewsTable.$convertergaps.toSql(gaps.value),
      );
    }
    if (incorrectAssumptions.present) {
      map['incorrect_assumptions'] = Variable<String>(
        $InterviewReviewsTable.$converterincorrectAssumptions.toSql(
          incorrectAssumptions.value,
        ),
      );
    }
    if (followUp.present) {
      map['follow_up'] = Variable<String>(followUp.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InterviewReviewsCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('step: $step, ')
          ..write('provider: $provider, ')
          ..write('model: $model, ')
          ..write('rating: $rating, ')
          ..write('summary: $summary, ')
          ..write('strengths: $strengths, ')
          ..write('gaps: $gaps, ')
          ..write('incorrectAssumptions: $incorrectAssumptions, ')
          ..write('followUp: $followUp, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MentorMessagesTable extends MentorMessages
    with TableInfo<$MentorMessagesTable, MentorMessageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MentorMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sidequestIdMeta = const VerificationMeta(
    'sidequestId',
  );
  @override
  late final GeneratedColumn<String> sidequestId = GeneratedColumn<String>(
    'sidequest_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sidequestId,
    role,
    content,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mentor_messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<MentorMessageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sidequest_id')) {
      context.handle(
        _sidequestIdMeta,
        sidequestId.isAcceptableOrUnknown(
          data['sidequest_id']!,
          _sidequestIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sidequestIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MentorMessageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MentorMessageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sidequestId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sidequest_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MentorMessagesTable createAlias(String alias) {
    return $MentorMessagesTable(attachedDatabase, alias);
  }
}

class MentorMessageRow extends DataClass
    implements Insertable<MentorMessageRow> {
  final String id;
  final String sidequestId;
  final String role;
  final String content;
  final DateTime createdAt;
  const MentorMessageRow({
    required this.id,
    required this.sidequestId,
    required this.role,
    required this.content,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sidequest_id'] = Variable<String>(sidequestId);
    map['role'] = Variable<String>(role);
    map['content'] = Variable<String>(content);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MentorMessagesCompanion toCompanion(bool nullToAbsent) {
    return MentorMessagesCompanion(
      id: Value(id),
      sidequestId: Value(sidequestId),
      role: Value(role),
      content: Value(content),
      createdAt: Value(createdAt),
    );
  }

  factory MentorMessageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MentorMessageRow(
      id: serializer.fromJson<String>(json['id']),
      sidequestId: serializer.fromJson<String>(json['sidequestId']),
      role: serializer.fromJson<String>(json['role']),
      content: serializer.fromJson<String>(json['content']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sidequestId': serializer.toJson<String>(sidequestId),
      'role': serializer.toJson<String>(role),
      'content': serializer.toJson<String>(content),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MentorMessageRow copyWith({
    String? id,
    String? sidequestId,
    String? role,
    String? content,
    DateTime? createdAt,
  }) => MentorMessageRow(
    id: id ?? this.id,
    sidequestId: sidequestId ?? this.sidequestId,
    role: role ?? this.role,
    content: content ?? this.content,
    createdAt: createdAt ?? this.createdAt,
  );
  MentorMessageRow copyWithCompanion(MentorMessagesCompanion data) {
    return MentorMessageRow(
      id: data.id.present ? data.id.value : this.id,
      sidequestId: data.sidequestId.present
          ? data.sidequestId.value
          : this.sidequestId,
      role: data.role.present ? data.role.value : this.role,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MentorMessageRow(')
          ..write('id: $id, ')
          ..write('sidequestId: $sidequestId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, sidequestId, role, content, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MentorMessageRow &&
          other.id == this.id &&
          other.sidequestId == this.sidequestId &&
          other.role == this.role &&
          other.content == this.content &&
          other.createdAt == this.createdAt);
}

class MentorMessagesCompanion extends UpdateCompanion<MentorMessageRow> {
  final Value<String> id;
  final Value<String> sidequestId;
  final Value<String> role;
  final Value<String> content;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const MentorMessagesCompanion({
    this.id = const Value.absent(),
    this.sidequestId = const Value.absent(),
    this.role = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MentorMessagesCompanion.insert({
    required String id,
    required String sidequestId,
    required String role,
    required String content,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sidequestId = Value(sidequestId),
       role = Value(role),
       content = Value(content);
  static Insertable<MentorMessageRow> custom({
    Expression<String>? id,
    Expression<String>? sidequestId,
    Expression<String>? role,
    Expression<String>? content,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sidequestId != null) 'sidequest_id': sidequestId,
      if (role != null) 'role': role,
      if (content != null) 'content': content,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MentorMessagesCompanion copyWith({
    Value<String>? id,
    Value<String>? sidequestId,
    Value<String>? role,
    Value<String>? content,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return MentorMessagesCompanion(
      id: id ?? this.id,
      sidequestId: sidequestId ?? this.sidequestId,
      role: role ?? this.role,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sidequestId.present) {
      map['sidequest_id'] = Variable<String>(sidequestId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MentorMessagesCompanion(')
          ..write('id: $id, ')
          ..write('sidequestId: $sidequestId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$SideQuestDatabase extends GeneratedDatabase {
  _$SideQuestDatabase(QueryExecutor e) : super(e);
  $SideQuestDatabaseManager get managers => $SideQuestDatabaseManager(this);
  late final $UserConceptStatesTable userConceptStates =
      $UserConceptStatesTable(this);
  late final $UserSidequestInteractionsTable userSidequestInteractions =
      $UserSidequestInteractionsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $DailyRecommendationsTable dailyRecommendations =
      $DailyRecommendationsTable(this);
  late final $InterviewSessionsTable interviewSessions =
      $InterviewSessionsTable(this);
  late final $InterviewMessagesTable interviewMessages =
      $InterviewMessagesTable(this);
  late final $InterviewReviewsTable interviewReviews = $InterviewReviewsTable(
    this,
  );
  late final $MentorMessagesTable mentorMessages = $MentorMessagesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    userConceptStates,
    userSidequestInteractions,
    appSettings,
    bookmarks,
    dailyRecommendations,
    interviewSessions,
    interviewMessages,
    interviewReviews,
    mentorMessages,
  ];
}

typedef $$UserConceptStatesTableCreateCompanionBuilder =
    UserConceptStatesCompanion Function({
      required String conceptId,
      Value<int> correctAnswers,
      Value<int> incorrectAnswers,
      Value<DateTime?> firstSeenAt,
      Value<DateTime?> lastSeenAt,
      Value<DateTime?> nextReviewAt,
      Value<int> rowid,
    });
typedef $$UserConceptStatesTableUpdateCompanionBuilder =
    UserConceptStatesCompanion Function({
      Value<String> conceptId,
      Value<int> correctAnswers,
      Value<int> incorrectAnswers,
      Value<DateTime?> firstSeenAt,
      Value<DateTime?> lastSeenAt,
      Value<DateTime?> nextReviewAt,
      Value<int> rowid,
    });

class $$UserConceptStatesTableFilterComposer
    extends Composer<_$SideQuestDatabase, $UserConceptStatesTable> {
  $$UserConceptStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get conceptId => $composableBuilder(
    column: $table.conceptId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctAnswers => $composableBuilder(
    column: $table.correctAnswers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get incorrectAnswers => $composableBuilder(
    column: $table.incorrectAnswers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextReviewAt => $composableBuilder(
    column: $table.nextReviewAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserConceptStatesTableOrderingComposer
    extends Composer<_$SideQuestDatabase, $UserConceptStatesTable> {
  $$UserConceptStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get conceptId => $composableBuilder(
    column: $table.conceptId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctAnswers => $composableBuilder(
    column: $table.correctAnswers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get incorrectAnswers => $composableBuilder(
    column: $table.incorrectAnswers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextReviewAt => $composableBuilder(
    column: $table.nextReviewAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserConceptStatesTableAnnotationComposer
    extends Composer<_$SideQuestDatabase, $UserConceptStatesTable> {
  $$UserConceptStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get conceptId =>
      $composableBuilder(column: $table.conceptId, builder: (column) => column);

  GeneratedColumn<int> get correctAnswers => $composableBuilder(
    column: $table.correctAnswers,
    builder: (column) => column,
  );

  GeneratedColumn<int> get incorrectAnswers => $composableBuilder(
    column: $table.incorrectAnswers,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextReviewAt => $composableBuilder(
    column: $table.nextReviewAt,
    builder: (column) => column,
  );
}

class $$UserConceptStatesTableTableManager
    extends
        RootTableManager<
          _$SideQuestDatabase,
          $UserConceptStatesTable,
          UserConceptStateRow,
          $$UserConceptStatesTableFilterComposer,
          $$UserConceptStatesTableOrderingComposer,
          $$UserConceptStatesTableAnnotationComposer,
          $$UserConceptStatesTableCreateCompanionBuilder,
          $$UserConceptStatesTableUpdateCompanionBuilder,
          (
            UserConceptStateRow,
            BaseReferences<
              _$SideQuestDatabase,
              $UserConceptStatesTable,
              UserConceptStateRow
            >,
          ),
          UserConceptStateRow,
          PrefetchHooks Function()
        > {
  $$UserConceptStatesTableTableManager(
    _$SideQuestDatabase db,
    $UserConceptStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserConceptStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserConceptStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserConceptStatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> conceptId = const Value.absent(),
                Value<int> correctAnswers = const Value.absent(),
                Value<int> incorrectAnswers = const Value.absent(),
                Value<DateTime?> firstSeenAt = const Value.absent(),
                Value<DateTime?> lastSeenAt = const Value.absent(),
                Value<DateTime?> nextReviewAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserConceptStatesCompanion(
                conceptId: conceptId,
                correctAnswers: correctAnswers,
                incorrectAnswers: incorrectAnswers,
                firstSeenAt: firstSeenAt,
                lastSeenAt: lastSeenAt,
                nextReviewAt: nextReviewAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String conceptId,
                Value<int> correctAnswers = const Value.absent(),
                Value<int> incorrectAnswers = const Value.absent(),
                Value<DateTime?> firstSeenAt = const Value.absent(),
                Value<DateTime?> lastSeenAt = const Value.absent(),
                Value<DateTime?> nextReviewAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserConceptStatesCompanion.insert(
                conceptId: conceptId,
                correctAnswers: correctAnswers,
                incorrectAnswers: incorrectAnswers,
                firstSeenAt: firstSeenAt,
                lastSeenAt: lastSeenAt,
                nextReviewAt: nextReviewAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserConceptStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$SideQuestDatabase,
      $UserConceptStatesTable,
      UserConceptStateRow,
      $$UserConceptStatesTableFilterComposer,
      $$UserConceptStatesTableOrderingComposer,
      $$UserConceptStatesTableAnnotationComposer,
      $$UserConceptStatesTableCreateCompanionBuilder,
      $$UserConceptStatesTableUpdateCompanionBuilder,
      (
        UserConceptStateRow,
        BaseReferences<
          _$SideQuestDatabase,
          $UserConceptStatesTable,
          UserConceptStateRow
        >,
      ),
      UserConceptStateRow,
      PrefetchHooks Function()
    >;
typedef $$UserSidequestInteractionsTableCreateCompanionBuilder =
    UserSidequestInteractionsCompanion Function({
      required String sidequestId,
      Value<String?> selectedOptionId,
      Value<DateTime?> completedAt,
      Value<DateTime?> lastOpenedAt,
      Value<int> reopenCount,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$UserSidequestInteractionsTableUpdateCompanionBuilder =
    UserSidequestInteractionsCompanion Function({
      Value<String> sidequestId,
      Value<String?> selectedOptionId,
      Value<DateTime?> completedAt,
      Value<DateTime?> lastOpenedAt,
      Value<int> reopenCount,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$UserSidequestInteractionsTableFilterComposer
    extends Composer<_$SideQuestDatabase, $UserSidequestInteractionsTable> {
  $$UserSidequestInteractionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sidequestId => $composableBuilder(
    column: $table.sidequestId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectedOptionId => $composableBuilder(
    column: $table.selectedOptionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reopenCount => $composableBuilder(
    column: $table.reopenCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserSidequestInteractionsTableOrderingComposer
    extends Composer<_$SideQuestDatabase, $UserSidequestInteractionsTable> {
  $$UserSidequestInteractionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sidequestId => $composableBuilder(
    column: $table.sidequestId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectedOptionId => $composableBuilder(
    column: $table.selectedOptionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reopenCount => $composableBuilder(
    column: $table.reopenCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserSidequestInteractionsTableAnnotationComposer
    extends Composer<_$SideQuestDatabase, $UserSidequestInteractionsTable> {
  $$UserSidequestInteractionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sidequestId => $composableBuilder(
    column: $table.sidequestId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get selectedOptionId => $composableBuilder(
    column: $table.selectedOptionId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reopenCount => $composableBuilder(
    column: $table.reopenCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$UserSidequestInteractionsTableTableManager
    extends
        RootTableManager<
          _$SideQuestDatabase,
          $UserSidequestInteractionsTable,
          UserSidequestInteractionRow,
          $$UserSidequestInteractionsTableFilterComposer,
          $$UserSidequestInteractionsTableOrderingComposer,
          $$UserSidequestInteractionsTableAnnotationComposer,
          $$UserSidequestInteractionsTableCreateCompanionBuilder,
          $$UserSidequestInteractionsTableUpdateCompanionBuilder,
          (
            UserSidequestInteractionRow,
            BaseReferences<
              _$SideQuestDatabase,
              $UserSidequestInteractionsTable,
              UserSidequestInteractionRow
            >,
          ),
          UserSidequestInteractionRow,
          PrefetchHooks Function()
        > {
  $$UserSidequestInteractionsTableTableManager(
    _$SideQuestDatabase db,
    $UserSidequestInteractionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserSidequestInteractionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$UserSidequestInteractionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$UserSidequestInteractionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> sidequestId = const Value.absent(),
                Value<String?> selectedOptionId = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime?> lastOpenedAt = const Value.absent(),
                Value<int> reopenCount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserSidequestInteractionsCompanion(
                sidequestId: sidequestId,
                selectedOptionId: selectedOptionId,
                completedAt: completedAt,
                lastOpenedAt: lastOpenedAt,
                reopenCount: reopenCount,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sidequestId,
                Value<String?> selectedOptionId = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime?> lastOpenedAt = const Value.absent(),
                Value<int> reopenCount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserSidequestInteractionsCompanion.insert(
                sidequestId: sidequestId,
                selectedOptionId: selectedOptionId,
                completedAt: completedAt,
                lastOpenedAt: lastOpenedAt,
                reopenCount: reopenCount,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserSidequestInteractionsTableProcessedTableManager =
    ProcessedTableManager<
      _$SideQuestDatabase,
      $UserSidequestInteractionsTable,
      UserSidequestInteractionRow,
      $$UserSidequestInteractionsTableFilterComposer,
      $$UserSidequestInteractionsTableOrderingComposer,
      $$UserSidequestInteractionsTableAnnotationComposer,
      $$UserSidequestInteractionsTableCreateCompanionBuilder,
      $$UserSidequestInteractionsTableUpdateCompanionBuilder,
      (
        UserSidequestInteractionRow,
        BaseReferences<
          _$SideQuestDatabase,
          $UserSidequestInteractionsTable,
          UserSidequestInteractionRow
        >,
      ),
      UserSidequestInteractionRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$SideQuestDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$SideQuestDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$SideQuestDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$SideQuestDatabase,
          $AppSettingsTable,
          AppSettingRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingRow,
            BaseReferences<
              _$SideQuestDatabase,
              $AppSettingsTable,
              AppSettingRow
            >,
          ),
          AppSettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(
    _$SideQuestDatabase db,
    $AppSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$SideQuestDatabase,
      $AppSettingsTable,
      AppSettingRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingRow,
        BaseReferences<_$SideQuestDatabase, $AppSettingsTable, AppSettingRow>,
      ),
      AppSettingRow,
      PrefetchHooks Function()
    >;
typedef $$BookmarksTableCreateCompanionBuilder =
    BookmarksCompanion Function({
      required String sidequestId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$BookmarksTableUpdateCompanionBuilder =
    BookmarksCompanion Function({
      Value<String> sidequestId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$BookmarksTableFilterComposer
    extends Composer<_$SideQuestDatabase, $BookmarksTable> {
  $$BookmarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sidequestId => $composableBuilder(
    column: $table.sidequestId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookmarksTableOrderingComposer
    extends Composer<_$SideQuestDatabase, $BookmarksTable> {
  $$BookmarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sidequestId => $composableBuilder(
    column: $table.sidequestId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookmarksTableAnnotationComposer
    extends Composer<_$SideQuestDatabase, $BookmarksTable> {
  $$BookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sidequestId => $composableBuilder(
    column: $table.sidequestId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BookmarksTableTableManager
    extends
        RootTableManager<
          _$SideQuestDatabase,
          $BookmarksTable,
          BookmarkRow,
          $$BookmarksTableFilterComposer,
          $$BookmarksTableOrderingComposer,
          $$BookmarksTableAnnotationComposer,
          $$BookmarksTableCreateCompanionBuilder,
          $$BookmarksTableUpdateCompanionBuilder,
          (
            BookmarkRow,
            BaseReferences<_$SideQuestDatabase, $BookmarksTable, BookmarkRow>,
          ),
          BookmarkRow,
          PrefetchHooks Function()
        > {
  $$BookmarksTableTableManager(_$SideQuestDatabase db, $BookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sidequestId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookmarksCompanion(
                sidequestId: sidequestId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sidequestId,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookmarksCompanion.insert(
                sidequestId: sidequestId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$SideQuestDatabase,
      $BookmarksTable,
      BookmarkRow,
      $$BookmarksTableFilterComposer,
      $$BookmarksTableOrderingComposer,
      $$BookmarksTableAnnotationComposer,
      $$BookmarksTableCreateCompanionBuilder,
      $$BookmarksTableUpdateCompanionBuilder,
      (
        BookmarkRow,
        BaseReferences<_$SideQuestDatabase, $BookmarksTable, BookmarkRow>,
      ),
      BookmarkRow,
      PrefetchHooks Function()
    >;
typedef $$DailyRecommendationsTableCreateCompanionBuilder =
    DailyRecommendationsCompanion Function({
      required String dateKey,
      required int position,
      required String sidequestId,
      Value<int> rowid,
    });
typedef $$DailyRecommendationsTableUpdateCompanionBuilder =
    DailyRecommendationsCompanion Function({
      Value<String> dateKey,
      Value<int> position,
      Value<String> sidequestId,
      Value<int> rowid,
    });

class $$DailyRecommendationsTableFilterComposer
    extends Composer<_$SideQuestDatabase, $DailyRecommendationsTable> {
  $$DailyRecommendationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sidequestId => $composableBuilder(
    column: $table.sidequestId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyRecommendationsTableOrderingComposer
    extends Composer<_$SideQuestDatabase, $DailyRecommendationsTable> {
  $$DailyRecommendationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sidequestId => $composableBuilder(
    column: $table.sidequestId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyRecommendationsTableAnnotationComposer
    extends Composer<_$SideQuestDatabase, $DailyRecommendationsTable> {
  $$DailyRecommendationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get sidequestId => $composableBuilder(
    column: $table.sidequestId,
    builder: (column) => column,
  );
}

class $$DailyRecommendationsTableTableManager
    extends
        RootTableManager<
          _$SideQuestDatabase,
          $DailyRecommendationsTable,
          DailyRecommendationRow,
          $$DailyRecommendationsTableFilterComposer,
          $$DailyRecommendationsTableOrderingComposer,
          $$DailyRecommendationsTableAnnotationComposer,
          $$DailyRecommendationsTableCreateCompanionBuilder,
          $$DailyRecommendationsTableUpdateCompanionBuilder,
          (
            DailyRecommendationRow,
            BaseReferences<
              _$SideQuestDatabase,
              $DailyRecommendationsTable,
              DailyRecommendationRow
            >,
          ),
          DailyRecommendationRow,
          PrefetchHooks Function()
        > {
  $$DailyRecommendationsTableTableManager(
    _$SideQuestDatabase db,
    $DailyRecommendationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyRecommendationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyRecommendationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DailyRecommendationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> dateKey = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> sidequestId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyRecommendationsCompanion(
                dateKey: dateKey,
                position: position,
                sidequestId: sidequestId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dateKey,
                required int position,
                required String sidequestId,
                Value<int> rowid = const Value.absent(),
              }) => DailyRecommendationsCompanion.insert(
                dateKey: dateKey,
                position: position,
                sidequestId: sidequestId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyRecommendationsTableProcessedTableManager =
    ProcessedTableManager<
      _$SideQuestDatabase,
      $DailyRecommendationsTable,
      DailyRecommendationRow,
      $$DailyRecommendationsTableFilterComposer,
      $$DailyRecommendationsTableOrderingComposer,
      $$DailyRecommendationsTableAnnotationComposer,
      $$DailyRecommendationsTableCreateCompanionBuilder,
      $$DailyRecommendationsTableUpdateCompanionBuilder,
      (
        DailyRecommendationRow,
        BaseReferences<
          _$SideQuestDatabase,
          $DailyRecommendationsTable,
          DailyRecommendationRow
        >,
      ),
      DailyRecommendationRow,
      PrefetchHooks Function()
    >;
typedef $$InterviewSessionsTableCreateCompanionBuilder =
    InterviewSessionsCompanion Function({
      required String id,
      required String topic,
      Value<DateTime> startedAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$InterviewSessionsTableUpdateCompanionBuilder =
    InterviewSessionsCompanion Function({
      Value<String> id,
      Value<String> topic,
      Value<DateTime> startedAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$InterviewSessionsTableFilterComposer
    extends Composer<_$SideQuestDatabase, $InterviewSessionsTable> {
  $$InterviewSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topic => $composableBuilder(
    column: $table.topic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InterviewSessionsTableOrderingComposer
    extends Composer<_$SideQuestDatabase, $InterviewSessionsTable> {
  $$InterviewSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topic => $composableBuilder(
    column: $table.topic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InterviewSessionsTableAnnotationComposer
    extends Composer<_$SideQuestDatabase, $InterviewSessionsTable> {
  $$InterviewSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get topic =>
      $composableBuilder(column: $table.topic, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$InterviewSessionsTableTableManager
    extends
        RootTableManager<
          _$SideQuestDatabase,
          $InterviewSessionsTable,
          InterviewSessionRow,
          $$InterviewSessionsTableFilterComposer,
          $$InterviewSessionsTableOrderingComposer,
          $$InterviewSessionsTableAnnotationComposer,
          $$InterviewSessionsTableCreateCompanionBuilder,
          $$InterviewSessionsTableUpdateCompanionBuilder,
          (
            InterviewSessionRow,
            BaseReferences<
              _$SideQuestDatabase,
              $InterviewSessionsTable,
              InterviewSessionRow
            >,
          ),
          InterviewSessionRow,
          PrefetchHooks Function()
        > {
  $$InterviewSessionsTableTableManager(
    _$SideQuestDatabase db,
    $InterviewSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InterviewSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InterviewSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InterviewSessionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> topic = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InterviewSessionsCompanion(
                id: id,
                topic: topic,
                startedAt: startedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String topic,
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InterviewSessionsCompanion.insert(
                id: id,
                topic: topic,
                startedAt: startedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InterviewSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$SideQuestDatabase,
      $InterviewSessionsTable,
      InterviewSessionRow,
      $$InterviewSessionsTableFilterComposer,
      $$InterviewSessionsTableOrderingComposer,
      $$InterviewSessionsTableAnnotationComposer,
      $$InterviewSessionsTableCreateCompanionBuilder,
      $$InterviewSessionsTableUpdateCompanionBuilder,
      (
        InterviewSessionRow,
        BaseReferences<
          _$SideQuestDatabase,
          $InterviewSessionsTable,
          InterviewSessionRow
        >,
      ),
      InterviewSessionRow,
      PrefetchHooks Function()
    >;
typedef $$InterviewMessagesTableCreateCompanionBuilder =
    InterviewMessagesCompanion Function({
      required String id,
      required String sessionId,
      required int step,
      required String content,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$InterviewMessagesTableUpdateCompanionBuilder =
    InterviewMessagesCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<int> step,
      Value<String> content,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$InterviewMessagesTableFilterComposer
    extends Composer<_$SideQuestDatabase, $InterviewMessagesTable> {
  $$InterviewMessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InterviewMessagesTableOrderingComposer
    extends Composer<_$SideQuestDatabase, $InterviewMessagesTable> {
  $$InterviewMessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InterviewMessagesTableAnnotationComposer
    extends Composer<_$SideQuestDatabase, $InterviewMessagesTable> {
  $$InterviewMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$InterviewMessagesTableTableManager
    extends
        RootTableManager<
          _$SideQuestDatabase,
          $InterviewMessagesTable,
          InterviewMessageRow,
          $$InterviewMessagesTableFilterComposer,
          $$InterviewMessagesTableOrderingComposer,
          $$InterviewMessagesTableAnnotationComposer,
          $$InterviewMessagesTableCreateCompanionBuilder,
          $$InterviewMessagesTableUpdateCompanionBuilder,
          (
            InterviewMessageRow,
            BaseReferences<
              _$SideQuestDatabase,
              $InterviewMessagesTable,
              InterviewMessageRow
            >,
          ),
          InterviewMessageRow,
          PrefetchHooks Function()
        > {
  $$InterviewMessagesTableTableManager(
    _$SideQuestDatabase db,
    $InterviewMessagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InterviewMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InterviewMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InterviewMessagesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<int> step = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InterviewMessagesCompanion(
                id: id,
                sessionId: sessionId,
                step: step,
                content: content,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required int step,
                required String content,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InterviewMessagesCompanion.insert(
                id: id,
                sessionId: sessionId,
                step: step,
                content: content,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InterviewMessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$SideQuestDatabase,
      $InterviewMessagesTable,
      InterviewMessageRow,
      $$InterviewMessagesTableFilterComposer,
      $$InterviewMessagesTableOrderingComposer,
      $$InterviewMessagesTableAnnotationComposer,
      $$InterviewMessagesTableCreateCompanionBuilder,
      $$InterviewMessagesTableUpdateCompanionBuilder,
      (
        InterviewMessageRow,
        BaseReferences<
          _$SideQuestDatabase,
          $InterviewMessagesTable,
          InterviewMessageRow
        >,
      ),
      InterviewMessageRow,
      PrefetchHooks Function()
    >;
typedef $$InterviewReviewsTableCreateCompanionBuilder =
    InterviewReviewsCompanion Function({
      required String sessionId,
      required int step,
      required String provider,
      required String model,
      required int rating,
      required String summary,
      required List<String> strengths,
      required List<String> gaps,
      required List<String> incorrectAssumptions,
      required String followUp,
      Value<DateTime> reviewedAt,
      Value<int> rowid,
    });
typedef $$InterviewReviewsTableUpdateCompanionBuilder =
    InterviewReviewsCompanion Function({
      Value<String> sessionId,
      Value<int> step,
      Value<String> provider,
      Value<String> model,
      Value<int> rating,
      Value<String> summary,
      Value<List<String>> strengths,
      Value<List<String>> gaps,
      Value<List<String>> incorrectAssumptions,
      Value<String> followUp,
      Value<DateTime> reviewedAt,
      Value<int> rowid,
    });

class $$InterviewReviewsTableFilterComposer
    extends Composer<_$SideQuestDatabase, $InterviewReviewsTable> {
  $$InterviewReviewsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get strengths => $composableBuilder(
    column: $table.strengths,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String> get gaps =>
      $composableBuilder(
        column: $table.gaps,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get incorrectAssumptions => $composableBuilder(
    column: $table.incorrectAssumptions,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get followUp => $composableBuilder(
    column: $table.followUp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InterviewReviewsTableOrderingComposer
    extends Composer<_$SideQuestDatabase, $InterviewReviewsTable> {
  $$InterviewReviewsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get strengths => $composableBuilder(
    column: $table.strengths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gaps => $composableBuilder(
    column: $table.gaps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get incorrectAssumptions => $composableBuilder(
    column: $table.incorrectAssumptions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get followUp => $composableBuilder(
    column: $table.followUp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InterviewReviewsTableAnnotationComposer
    extends Composer<_$SideQuestDatabase, $InterviewReviewsTable> {
  $$InterviewReviewsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<String> get provider =>
      $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get strengths =>
      $composableBuilder(column: $table.strengths, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get gaps =>
      $composableBuilder(column: $table.gaps, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String>
  get incorrectAssumptions => $composableBuilder(
    column: $table.incorrectAssumptions,
    builder: (column) => column,
  );

  GeneratedColumn<String> get followUp =>
      $composableBuilder(column: $table.followUp, builder: (column) => column);

  GeneratedColumn<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => column,
  );
}

class $$InterviewReviewsTableTableManager
    extends
        RootTableManager<
          _$SideQuestDatabase,
          $InterviewReviewsTable,
          InterviewReviewRow,
          $$InterviewReviewsTableFilterComposer,
          $$InterviewReviewsTableOrderingComposer,
          $$InterviewReviewsTableAnnotationComposer,
          $$InterviewReviewsTableCreateCompanionBuilder,
          $$InterviewReviewsTableUpdateCompanionBuilder,
          (
            InterviewReviewRow,
            BaseReferences<
              _$SideQuestDatabase,
              $InterviewReviewsTable,
              InterviewReviewRow
            >,
          ),
          InterviewReviewRow,
          PrefetchHooks Function()
        > {
  $$InterviewReviewsTableTableManager(
    _$SideQuestDatabase db,
    $InterviewReviewsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InterviewReviewsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InterviewReviewsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InterviewReviewsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<int> step = const Value.absent(),
                Value<String> provider = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<int> rating = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<List<String>> strengths = const Value.absent(),
                Value<List<String>> gaps = const Value.absent(),
                Value<List<String>> incorrectAssumptions = const Value.absent(),
                Value<String> followUp = const Value.absent(),
                Value<DateTime> reviewedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InterviewReviewsCompanion(
                sessionId: sessionId,
                step: step,
                provider: provider,
                model: model,
                rating: rating,
                summary: summary,
                strengths: strengths,
                gaps: gaps,
                incorrectAssumptions: incorrectAssumptions,
                followUp: followUp,
                reviewedAt: reviewedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                required int step,
                required String provider,
                required String model,
                required int rating,
                required String summary,
                required List<String> strengths,
                required List<String> gaps,
                required List<String> incorrectAssumptions,
                required String followUp,
                Value<DateTime> reviewedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InterviewReviewsCompanion.insert(
                sessionId: sessionId,
                step: step,
                provider: provider,
                model: model,
                rating: rating,
                summary: summary,
                strengths: strengths,
                gaps: gaps,
                incorrectAssumptions: incorrectAssumptions,
                followUp: followUp,
                reviewedAt: reviewedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InterviewReviewsTableProcessedTableManager =
    ProcessedTableManager<
      _$SideQuestDatabase,
      $InterviewReviewsTable,
      InterviewReviewRow,
      $$InterviewReviewsTableFilterComposer,
      $$InterviewReviewsTableOrderingComposer,
      $$InterviewReviewsTableAnnotationComposer,
      $$InterviewReviewsTableCreateCompanionBuilder,
      $$InterviewReviewsTableUpdateCompanionBuilder,
      (
        InterviewReviewRow,
        BaseReferences<
          _$SideQuestDatabase,
          $InterviewReviewsTable,
          InterviewReviewRow
        >,
      ),
      InterviewReviewRow,
      PrefetchHooks Function()
    >;
typedef $$MentorMessagesTableCreateCompanionBuilder =
    MentorMessagesCompanion Function({
      required String id,
      required String sidequestId,
      required String role,
      required String content,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$MentorMessagesTableUpdateCompanionBuilder =
    MentorMessagesCompanion Function({
      Value<String> id,
      Value<String> sidequestId,
      Value<String> role,
      Value<String> content,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$MentorMessagesTableFilterComposer
    extends Composer<_$SideQuestDatabase, $MentorMessagesTable> {
  $$MentorMessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sidequestId => $composableBuilder(
    column: $table.sidequestId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MentorMessagesTableOrderingComposer
    extends Composer<_$SideQuestDatabase, $MentorMessagesTable> {
  $$MentorMessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sidequestId => $composableBuilder(
    column: $table.sidequestId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MentorMessagesTableAnnotationComposer
    extends Composer<_$SideQuestDatabase, $MentorMessagesTable> {
  $$MentorMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sidequestId => $composableBuilder(
    column: $table.sidequestId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$MentorMessagesTableTableManager
    extends
        RootTableManager<
          _$SideQuestDatabase,
          $MentorMessagesTable,
          MentorMessageRow,
          $$MentorMessagesTableFilterComposer,
          $$MentorMessagesTableOrderingComposer,
          $$MentorMessagesTableAnnotationComposer,
          $$MentorMessagesTableCreateCompanionBuilder,
          $$MentorMessagesTableUpdateCompanionBuilder,
          (
            MentorMessageRow,
            BaseReferences<
              _$SideQuestDatabase,
              $MentorMessagesTable,
              MentorMessageRow
            >,
          ),
          MentorMessageRow,
          PrefetchHooks Function()
        > {
  $$MentorMessagesTableTableManager(
    _$SideQuestDatabase db,
    $MentorMessagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MentorMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MentorMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MentorMessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sidequestId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MentorMessagesCompanion(
                id: id,
                sidequestId: sidequestId,
                role: role,
                content: content,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sidequestId,
                required String role,
                required String content,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MentorMessagesCompanion.insert(
                id: id,
                sidequestId: sidequestId,
                role: role,
                content: content,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MentorMessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$SideQuestDatabase,
      $MentorMessagesTable,
      MentorMessageRow,
      $$MentorMessagesTableFilterComposer,
      $$MentorMessagesTableOrderingComposer,
      $$MentorMessagesTableAnnotationComposer,
      $$MentorMessagesTableCreateCompanionBuilder,
      $$MentorMessagesTableUpdateCompanionBuilder,
      (
        MentorMessageRow,
        BaseReferences<
          _$SideQuestDatabase,
          $MentorMessagesTable,
          MentorMessageRow
        >,
      ),
      MentorMessageRow,
      PrefetchHooks Function()
    >;

class $SideQuestDatabaseManager {
  final _$SideQuestDatabase _db;
  $SideQuestDatabaseManager(this._db);
  $$UserConceptStatesTableTableManager get userConceptStates =>
      $$UserConceptStatesTableTableManager(_db, _db.userConceptStates);
  $$UserSidequestInteractionsTableTableManager get userSidequestInteractions =>
      $$UserSidequestInteractionsTableTableManager(
        _db,
        _db.userSidequestInteractions,
      );
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$BookmarksTableTableManager get bookmarks =>
      $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$DailyRecommendationsTableTableManager get dailyRecommendations =>
      $$DailyRecommendationsTableTableManager(_db, _db.dailyRecommendations);
  $$InterviewSessionsTableTableManager get interviewSessions =>
      $$InterviewSessionsTableTableManager(_db, _db.interviewSessions);
  $$InterviewMessagesTableTableManager get interviewMessages =>
      $$InterviewMessagesTableTableManager(_db, _db.interviewMessages);
  $$InterviewReviewsTableTableManager get interviewReviews =>
      $$InterviewReviewsTableTableManager(_db, _db.interviewReviews);
  $$MentorMessagesTableTableManager get mentorMessages =>
      $$MentorMessagesTableTableManager(_db, _db.mentorMessages);
}
