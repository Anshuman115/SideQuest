// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AnswersTable extends Answers with TableInfo<$AnswersTable, AnswerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnswersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sceneIdMeta = const VerificationMeta(
    'sceneId',
  );
  @override
  late final GeneratedColumn<String> sceneId = GeneratedColumn<String>(
    'scene_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _choiceIdMeta = const VerificationMeta(
    'choiceId',
  );
  @override
  late final GeneratedColumn<String> choiceId = GeneratedColumn<String>(
    'choice_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Verdict, String> verdict =
      GeneratedColumn<String>(
        'verdict',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Verdict>($AnswersTable.$converterverdict);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answeredAtMeta = const VerificationMeta(
    'answeredAt',
  );
  @override
  late final GeneratedColumn<DateTime> answeredAt = GeneratedColumn<DateTime>(
    'answered_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sceneId,
    choiceId,
    verdict,
    day,
    answeredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'answers';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnswerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('scene_id')) {
      context.handle(
        _sceneIdMeta,
        sceneId.isAcceptableOrUnknown(data['scene_id']!, _sceneIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sceneIdMeta);
    }
    if (data.containsKey('choice_id')) {
      context.handle(
        _choiceIdMeta,
        choiceId.isAcceptableOrUnknown(data['choice_id']!, _choiceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_choiceIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('answered_at')) {
      context.handle(
        _answeredAtMeta,
        answeredAt.isAcceptableOrUnknown(data['answered_at']!, _answeredAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnswerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnswerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sceneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scene_id'],
      )!,
      choiceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}choice_id'],
      )!,
      verdict: $AnswersTable.$converterverdict.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}verdict'],
        )!,
      ),
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      answeredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}answered_at'],
      )!,
    );
  }

  @override
  $AnswersTable createAlias(String alias) {
    return $AnswersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Verdict, String, String> $converterverdict =
      const EnumNameConverter<Verdict>(Verdict.values);
}

class AnswerRow extends DataClass implements Insertable<AnswerRow> {
  final int id;
  final String sceneId;
  final String choiceId;

  /// Kept with the answer, because a quest can be rewritten later.
  final Verdict verdict;

  /// Local date, as days since 1970.
  final int day;
  final DateTime answeredAt;
  const AnswerRow({
    required this.id,
    required this.sceneId,
    required this.choiceId,
    required this.verdict,
    required this.day,
    required this.answeredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['scene_id'] = Variable<String>(sceneId);
    map['choice_id'] = Variable<String>(choiceId);
    {
      map['verdict'] = Variable<String>(
        $AnswersTable.$converterverdict.toSql(verdict),
      );
    }
    map['day'] = Variable<int>(day);
    map['answered_at'] = Variable<DateTime>(answeredAt);
    return map;
  }

  AnswersCompanion toCompanion(bool nullToAbsent) {
    return AnswersCompanion(
      id: Value(id),
      sceneId: Value(sceneId),
      choiceId: Value(choiceId),
      verdict: Value(verdict),
      day: Value(day),
      answeredAt: Value(answeredAt),
    );
  }

  factory AnswerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnswerRow(
      id: serializer.fromJson<int>(json['id']),
      sceneId: serializer.fromJson<String>(json['sceneId']),
      choiceId: serializer.fromJson<String>(json['choiceId']),
      verdict: $AnswersTable.$converterverdict.fromJson(
        serializer.fromJson<String>(json['verdict']),
      ),
      day: serializer.fromJson<int>(json['day']),
      answeredAt: serializer.fromJson<DateTime>(json['answeredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sceneId': serializer.toJson<String>(sceneId),
      'choiceId': serializer.toJson<String>(choiceId),
      'verdict': serializer.toJson<String>(
        $AnswersTable.$converterverdict.toJson(verdict),
      ),
      'day': serializer.toJson<int>(day),
      'answeredAt': serializer.toJson<DateTime>(answeredAt),
    };
  }

  AnswerRow copyWith({
    int? id,
    String? sceneId,
    String? choiceId,
    Verdict? verdict,
    int? day,
    DateTime? answeredAt,
  }) => AnswerRow(
    id: id ?? this.id,
    sceneId: sceneId ?? this.sceneId,
    choiceId: choiceId ?? this.choiceId,
    verdict: verdict ?? this.verdict,
    day: day ?? this.day,
    answeredAt: answeredAt ?? this.answeredAt,
  );
  AnswerRow copyWithCompanion(AnswersCompanion data) {
    return AnswerRow(
      id: data.id.present ? data.id.value : this.id,
      sceneId: data.sceneId.present ? data.sceneId.value : this.sceneId,
      choiceId: data.choiceId.present ? data.choiceId.value : this.choiceId,
      verdict: data.verdict.present ? data.verdict.value : this.verdict,
      day: data.day.present ? data.day.value : this.day,
      answeredAt: data.answeredAt.present
          ? data.answeredAt.value
          : this.answeredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnswerRow(')
          ..write('id: $id, ')
          ..write('sceneId: $sceneId, ')
          ..write('choiceId: $choiceId, ')
          ..write('verdict: $verdict, ')
          ..write('day: $day, ')
          ..write('answeredAt: $answeredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sceneId, choiceId, verdict, day, answeredAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnswerRow &&
          other.id == this.id &&
          other.sceneId == this.sceneId &&
          other.choiceId == this.choiceId &&
          other.verdict == this.verdict &&
          other.day == this.day &&
          other.answeredAt == this.answeredAt);
}

class AnswersCompanion extends UpdateCompanion<AnswerRow> {
  final Value<int> id;
  final Value<String> sceneId;
  final Value<String> choiceId;
  final Value<Verdict> verdict;
  final Value<int> day;
  final Value<DateTime> answeredAt;
  const AnswersCompanion({
    this.id = const Value.absent(),
    this.sceneId = const Value.absent(),
    this.choiceId = const Value.absent(),
    this.verdict = const Value.absent(),
    this.day = const Value.absent(),
    this.answeredAt = const Value.absent(),
  });
  AnswersCompanion.insert({
    this.id = const Value.absent(),
    required String sceneId,
    required String choiceId,
    required Verdict verdict,
    required int day,
    this.answeredAt = const Value.absent(),
  }) : sceneId = Value(sceneId),
       choiceId = Value(choiceId),
       verdict = Value(verdict),
       day = Value(day);
  static Insertable<AnswerRow> custom({
    Expression<int>? id,
    Expression<String>? sceneId,
    Expression<String>? choiceId,
    Expression<String>? verdict,
    Expression<int>? day,
    Expression<DateTime>? answeredAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sceneId != null) 'scene_id': sceneId,
      if (choiceId != null) 'choice_id': choiceId,
      if (verdict != null) 'verdict': verdict,
      if (day != null) 'day': day,
      if (answeredAt != null) 'answered_at': answeredAt,
    });
  }

  AnswersCompanion copyWith({
    Value<int>? id,
    Value<String>? sceneId,
    Value<String>? choiceId,
    Value<Verdict>? verdict,
    Value<int>? day,
    Value<DateTime>? answeredAt,
  }) {
    return AnswersCompanion(
      id: id ?? this.id,
      sceneId: sceneId ?? this.sceneId,
      choiceId: choiceId ?? this.choiceId,
      verdict: verdict ?? this.verdict,
      day: day ?? this.day,
      answeredAt: answeredAt ?? this.answeredAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sceneId.present) {
      map['scene_id'] = Variable<String>(sceneId.value);
    }
    if (choiceId.present) {
      map['choice_id'] = Variable<String>(choiceId.value);
    }
    if (verdict.present) {
      map['verdict'] = Variable<String>(
        $AnswersTable.$converterverdict.toSql(verdict.value),
      );
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (answeredAt.present) {
      map['answered_at'] = Variable<DateTime>(answeredAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnswersCompanion(')
          ..write('id: $id, ')
          ..write('sceneId: $sceneId, ')
          ..write('choiceId: $choiceId, ')
          ..write('verdict: $verdict, ')
          ..write('day: $day, ')
          ..write('answeredAt: $answeredAt')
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

class $DesignAnswersTable extends DesignAnswers
    with TableInfo<$DesignAnswersTable, DesignAnswerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DesignAnswersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _briefIdMeta = const VerificationMeta(
    'briefId',
  );
  @override
  late final GeneratedColumn<String> briefId = GeneratedColumn<String>(
    'brief_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sectionMeta = const VerificationMeta(
    'section',
  );
  @override
  late final GeneratedColumn<String> section = GeneratedColumn<String>(
    'section',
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
  List<GeneratedColumn> get $columns => [briefId, section, content, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'design_answers';
  @override
  VerificationContext validateIntegrity(
    Insertable<DesignAnswerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('brief_id')) {
      context.handle(
        _briefIdMeta,
        briefId.isAcceptableOrUnknown(data['brief_id']!, _briefIdMeta),
      );
    } else if (isInserting) {
      context.missing(_briefIdMeta);
    }
    if (data.containsKey('section')) {
      context.handle(
        _sectionMeta,
        section.isAcceptableOrUnknown(data['section']!, _sectionMeta),
      );
    } else if (isInserting) {
      context.missing(_sectionMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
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
  Set<GeneratedColumn> get $primaryKey => {briefId, section};
  @override
  DesignAnswerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DesignAnswerRow(
      briefId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brief_id'],
      )!,
      section: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DesignAnswersTable createAlias(String alias) {
    return $DesignAnswersTable(attachedDatabase, alias);
  }
}

class DesignAnswerRow extends DataClass implements Insertable<DesignAnswerRow> {
  final String briefId;
  final String section;
  final String content;
  final DateTime updatedAt;
  const DesignAnswerRow({
    required this.briefId,
    required this.section,
    required this.content,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['brief_id'] = Variable<String>(briefId);
    map['section'] = Variable<String>(section);
    map['content'] = Variable<String>(content);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DesignAnswersCompanion toCompanion(bool nullToAbsent) {
    return DesignAnswersCompanion(
      briefId: Value(briefId),
      section: Value(section),
      content: Value(content),
      updatedAt: Value(updatedAt),
    );
  }

  factory DesignAnswerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DesignAnswerRow(
      briefId: serializer.fromJson<String>(json['briefId']),
      section: serializer.fromJson<String>(json['section']),
      content: serializer.fromJson<String>(json['content']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'briefId': serializer.toJson<String>(briefId),
      'section': serializer.toJson<String>(section),
      'content': serializer.toJson<String>(content),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DesignAnswerRow copyWith({
    String? briefId,
    String? section,
    String? content,
    DateTime? updatedAt,
  }) => DesignAnswerRow(
    briefId: briefId ?? this.briefId,
    section: section ?? this.section,
    content: content ?? this.content,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DesignAnswerRow copyWithCompanion(DesignAnswersCompanion data) {
    return DesignAnswerRow(
      briefId: data.briefId.present ? data.briefId.value : this.briefId,
      section: data.section.present ? data.section.value : this.section,
      content: data.content.present ? data.content.value : this.content,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DesignAnswerRow(')
          ..write('briefId: $briefId, ')
          ..write('section: $section, ')
          ..write('content: $content, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(briefId, section, content, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DesignAnswerRow &&
          other.briefId == this.briefId &&
          other.section == this.section &&
          other.content == this.content &&
          other.updatedAt == this.updatedAt);
}

class DesignAnswersCompanion extends UpdateCompanion<DesignAnswerRow> {
  final Value<String> briefId;
  final Value<String> section;
  final Value<String> content;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const DesignAnswersCompanion({
    this.briefId = const Value.absent(),
    this.section = const Value.absent(),
    this.content = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DesignAnswersCompanion.insert({
    required String briefId,
    required String section,
    required String content,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : briefId = Value(briefId),
       section = Value(section),
       content = Value(content);
  static Insertable<DesignAnswerRow> custom({
    Expression<String>? briefId,
    Expression<String>? section,
    Expression<String>? content,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (briefId != null) 'brief_id': briefId,
      if (section != null) 'section': section,
      if (content != null) 'content': content,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DesignAnswersCompanion copyWith({
    Value<String>? briefId,
    Value<String>? section,
    Value<String>? content,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return DesignAnswersCompanion(
      briefId: briefId ?? this.briefId,
      section: section ?? this.section,
      content: content ?? this.content,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (briefId.present) {
      map['brief_id'] = Variable<String>(briefId.value);
    }
    if (section.present) {
      map['section'] = Variable<String>(section.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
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
    return (StringBuffer('DesignAnswersCompanion(')
          ..write('briefId: $briefId, ')
          ..write('section: $section, ')
          ..write('content: $content, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DesignChecksTable extends DesignChecks
    with TableInfo<$DesignChecksTable, DesignCheckRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DesignChecksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _briefIdMeta = const VerificationMeta(
    'briefId',
  );
  @override
  late final GeneratedColumn<String> briefId = GeneratedColumn<String>(
    'brief_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sectionMeta = const VerificationMeta(
    'section',
  );
  @override
  late final GeneratedColumn<String> section = GeneratedColumn<String>(
    'section',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pointMeta = const VerificationMeta('point');
  @override
  late final GeneratedColumn<int> point = GeneratedColumn<int>(
    'point',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _coverageMeta = const VerificationMeta(
    'coverage',
  );
  @override
  late final GeneratedColumn<String> coverage = GeneratedColumn<String>(
    'coverage',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    briefId,
    section,
    point,
    coverage,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'design_checks';
  @override
  VerificationContext validateIntegrity(
    Insertable<DesignCheckRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('brief_id')) {
      context.handle(
        _briefIdMeta,
        briefId.isAcceptableOrUnknown(data['brief_id']!, _briefIdMeta),
      );
    } else if (isInserting) {
      context.missing(_briefIdMeta);
    }
    if (data.containsKey('section')) {
      context.handle(
        _sectionMeta,
        section.isAcceptableOrUnknown(data['section']!, _sectionMeta),
      );
    } else if (isInserting) {
      context.missing(_sectionMeta);
    }
    if (data.containsKey('point')) {
      context.handle(
        _pointMeta,
        point.isAcceptableOrUnknown(data['point']!, _pointMeta),
      );
    } else if (isInserting) {
      context.missing(_pointMeta);
    }
    if (data.containsKey('coverage')) {
      context.handle(
        _coverageMeta,
        coverage.isAcceptableOrUnknown(data['coverage']!, _coverageMeta),
      );
    } else if (isInserting) {
      context.missing(_coverageMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {briefId, section, point};
  @override
  DesignCheckRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DesignCheckRow(
      briefId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brief_id'],
      )!,
      section: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section'],
      )!,
      point: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}point'],
      )!,
      coverage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}coverage'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $DesignChecksTable createAlias(String alias) {
    return $DesignChecksTable(attachedDatabase, alias);
  }
}

class DesignCheckRow extends DataClass implements Insertable<DesignCheckRow> {
  final String briefId;
  final String section;
  final int point;
  final String coverage;
  final String? note;
  const DesignCheckRow({
    required this.briefId,
    required this.section,
    required this.point,
    required this.coverage,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['brief_id'] = Variable<String>(briefId);
    map['section'] = Variable<String>(section);
    map['point'] = Variable<int>(point);
    map['coverage'] = Variable<String>(coverage);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  DesignChecksCompanion toCompanion(bool nullToAbsent) {
    return DesignChecksCompanion(
      briefId: Value(briefId),
      section: Value(section),
      point: Value(point),
      coverage: Value(coverage),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory DesignCheckRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DesignCheckRow(
      briefId: serializer.fromJson<String>(json['briefId']),
      section: serializer.fromJson<String>(json['section']),
      point: serializer.fromJson<int>(json['point']),
      coverage: serializer.fromJson<String>(json['coverage']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'briefId': serializer.toJson<String>(briefId),
      'section': serializer.toJson<String>(section),
      'point': serializer.toJson<int>(point),
      'coverage': serializer.toJson<String>(coverage),
      'note': serializer.toJson<String?>(note),
    };
  }

  DesignCheckRow copyWith({
    String? briefId,
    String? section,
    int? point,
    String? coverage,
    Value<String?> note = const Value.absent(),
  }) => DesignCheckRow(
    briefId: briefId ?? this.briefId,
    section: section ?? this.section,
    point: point ?? this.point,
    coverage: coverage ?? this.coverage,
    note: note.present ? note.value : this.note,
  );
  DesignCheckRow copyWithCompanion(DesignChecksCompanion data) {
    return DesignCheckRow(
      briefId: data.briefId.present ? data.briefId.value : this.briefId,
      section: data.section.present ? data.section.value : this.section,
      point: data.point.present ? data.point.value : this.point,
      coverage: data.coverage.present ? data.coverage.value : this.coverage,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DesignCheckRow(')
          ..write('briefId: $briefId, ')
          ..write('section: $section, ')
          ..write('point: $point, ')
          ..write('coverage: $coverage, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(briefId, section, point, coverage, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DesignCheckRow &&
          other.briefId == this.briefId &&
          other.section == this.section &&
          other.point == this.point &&
          other.coverage == this.coverage &&
          other.note == this.note);
}

class DesignChecksCompanion extends UpdateCompanion<DesignCheckRow> {
  final Value<String> briefId;
  final Value<String> section;
  final Value<int> point;
  final Value<String> coverage;
  final Value<String?> note;
  final Value<int> rowid;
  const DesignChecksCompanion({
    this.briefId = const Value.absent(),
    this.section = const Value.absent(),
    this.point = const Value.absent(),
    this.coverage = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DesignChecksCompanion.insert({
    required String briefId,
    required String section,
    required int point,
    required String coverage,
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : briefId = Value(briefId),
       section = Value(section),
       point = Value(point),
       coverage = Value(coverage);
  static Insertable<DesignCheckRow> custom({
    Expression<String>? briefId,
    Expression<String>? section,
    Expression<int>? point,
    Expression<String>? coverage,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (briefId != null) 'brief_id': briefId,
      if (section != null) 'section': section,
      if (point != null) 'point': point,
      if (coverage != null) 'coverage': coverage,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DesignChecksCompanion copyWith({
    Value<String>? briefId,
    Value<String>? section,
    Value<int>? point,
    Value<String>? coverage,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return DesignChecksCompanion(
      briefId: briefId ?? this.briefId,
      section: section ?? this.section,
      point: point ?? this.point,
      coverage: coverage ?? this.coverage,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (briefId.present) {
      map['brief_id'] = Variable<String>(briefId.value);
    }
    if (section.present) {
      map['section'] = Variable<String>(section.value);
    }
    if (point.present) {
      map['point'] = Variable<int>(point.value);
    }
    if (coverage.present) {
      map['coverage'] = Variable<String>(coverage.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DesignChecksCompanion(')
          ..write('briefId: $briefId, ')
          ..write('section: $section, ')
          ..write('point: $point, ')
          ..write('coverage: $coverage, ')
          ..write('note: $note, ')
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
  late final $AnswersTable answers = $AnswersTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $DesignAnswersTable designAnswers = $DesignAnswersTable(this);
  late final $DesignChecksTable designChecks = $DesignChecksTable(this);
  late final $MentorMessagesTable mentorMessages = $MentorMessagesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    answers,
    appSettings,
    bookmarks,
    designAnswers,
    designChecks,
    mentorMessages,
  ];
}

typedef $$AnswersTableCreateCompanionBuilder =
    AnswersCompanion Function({
      Value<int> id,
      required String sceneId,
      required String choiceId,
      required Verdict verdict,
      required int day,
      Value<DateTime> answeredAt,
    });
typedef $$AnswersTableUpdateCompanionBuilder =
    AnswersCompanion Function({
      Value<int> id,
      Value<String> sceneId,
      Value<String> choiceId,
      Value<Verdict> verdict,
      Value<int> day,
      Value<DateTime> answeredAt,
    });

class $$AnswersTableFilterComposer
    extends Composer<_$SideQuestDatabase, $AnswersTable> {
  $$AnswersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sceneId => $composableBuilder(
    column: $table.sceneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get choiceId => $composableBuilder(
    column: $table.choiceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Verdict, Verdict, String> get verdict =>
      $composableBuilder(
        column: $table.verdict,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AnswersTableOrderingComposer
    extends Composer<_$SideQuestDatabase, $AnswersTable> {
  $$AnswersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sceneId => $composableBuilder(
    column: $table.sceneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get choiceId => $composableBuilder(
    column: $table.choiceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verdict => $composableBuilder(
    column: $table.verdict,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AnswersTableAnnotationComposer
    extends Composer<_$SideQuestDatabase, $AnswersTable> {
  $$AnswersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sceneId =>
      $composableBuilder(column: $table.sceneId, builder: (column) => column);

  GeneratedColumn<String> get choiceId =>
      $composableBuilder(column: $table.choiceId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Verdict, String> get verdict =>
      $composableBuilder(column: $table.verdict, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => column,
  );
}

class $$AnswersTableTableManager
    extends
        RootTableManager<
          _$SideQuestDatabase,
          $AnswersTable,
          AnswerRow,
          $$AnswersTableFilterComposer,
          $$AnswersTableOrderingComposer,
          $$AnswersTableAnnotationComposer,
          $$AnswersTableCreateCompanionBuilder,
          $$AnswersTableUpdateCompanionBuilder,
          (
            AnswerRow,
            BaseReferences<_$SideQuestDatabase, $AnswersTable, AnswerRow>,
          ),
          AnswerRow,
          PrefetchHooks Function()
        > {
  $$AnswersTableTableManager(_$SideQuestDatabase db, $AnswersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnswersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnswersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnswersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sceneId = const Value.absent(),
                Value<String> choiceId = const Value.absent(),
                Value<Verdict> verdict = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<DateTime> answeredAt = const Value.absent(),
              }) => AnswersCompanion(
                id: id,
                sceneId: sceneId,
                choiceId: choiceId,
                verdict: verdict,
                day: day,
                answeredAt: answeredAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sceneId,
                required String choiceId,
                required Verdict verdict,
                required int day,
                Value<DateTime> answeredAt = const Value.absent(),
              }) => AnswersCompanion.insert(
                id: id,
                sceneId: sceneId,
                choiceId: choiceId,
                verdict: verdict,
                day: day,
                answeredAt: answeredAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AnswersTableProcessedTableManager =
    ProcessedTableManager<
      _$SideQuestDatabase,
      $AnswersTable,
      AnswerRow,
      $$AnswersTableFilterComposer,
      $$AnswersTableOrderingComposer,
      $$AnswersTableAnnotationComposer,
      $$AnswersTableCreateCompanionBuilder,
      $$AnswersTableUpdateCompanionBuilder,
      (
        AnswerRow,
        BaseReferences<_$SideQuestDatabase, $AnswersTable, AnswerRow>,
      ),
      AnswerRow,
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
typedef $$DesignAnswersTableCreateCompanionBuilder =
    DesignAnswersCompanion Function({
      required String briefId,
      required String section,
      required String content,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$DesignAnswersTableUpdateCompanionBuilder =
    DesignAnswersCompanion Function({
      Value<String> briefId,
      Value<String> section,
      Value<String> content,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$DesignAnswersTableFilterComposer
    extends Composer<_$SideQuestDatabase, $DesignAnswersTable> {
  $$DesignAnswersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get briefId => $composableBuilder(
    column: $table.briefId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DesignAnswersTableOrderingComposer
    extends Composer<_$SideQuestDatabase, $DesignAnswersTable> {
  $$DesignAnswersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get briefId => $composableBuilder(
    column: $table.briefId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DesignAnswersTableAnnotationComposer
    extends Composer<_$SideQuestDatabase, $DesignAnswersTable> {
  $$DesignAnswersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get briefId =>
      $composableBuilder(column: $table.briefId, builder: (column) => column);

  GeneratedColumn<String> get section =>
      $composableBuilder(column: $table.section, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DesignAnswersTableTableManager
    extends
        RootTableManager<
          _$SideQuestDatabase,
          $DesignAnswersTable,
          DesignAnswerRow,
          $$DesignAnswersTableFilterComposer,
          $$DesignAnswersTableOrderingComposer,
          $$DesignAnswersTableAnnotationComposer,
          $$DesignAnswersTableCreateCompanionBuilder,
          $$DesignAnswersTableUpdateCompanionBuilder,
          (
            DesignAnswerRow,
            BaseReferences<
              _$SideQuestDatabase,
              $DesignAnswersTable,
              DesignAnswerRow
            >,
          ),
          DesignAnswerRow,
          PrefetchHooks Function()
        > {
  $$DesignAnswersTableTableManager(
    _$SideQuestDatabase db,
    $DesignAnswersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DesignAnswersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DesignAnswersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DesignAnswersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> briefId = const Value.absent(),
                Value<String> section = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DesignAnswersCompanion(
                briefId: briefId,
                section: section,
                content: content,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String briefId,
                required String section,
                required String content,
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DesignAnswersCompanion.insert(
                briefId: briefId,
                section: section,
                content: content,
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

typedef $$DesignAnswersTableProcessedTableManager =
    ProcessedTableManager<
      _$SideQuestDatabase,
      $DesignAnswersTable,
      DesignAnswerRow,
      $$DesignAnswersTableFilterComposer,
      $$DesignAnswersTableOrderingComposer,
      $$DesignAnswersTableAnnotationComposer,
      $$DesignAnswersTableCreateCompanionBuilder,
      $$DesignAnswersTableUpdateCompanionBuilder,
      (
        DesignAnswerRow,
        BaseReferences<
          _$SideQuestDatabase,
          $DesignAnswersTable,
          DesignAnswerRow
        >,
      ),
      DesignAnswerRow,
      PrefetchHooks Function()
    >;
typedef $$DesignChecksTableCreateCompanionBuilder =
    DesignChecksCompanion Function({
      required String briefId,
      required String section,
      required int point,
      required String coverage,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$DesignChecksTableUpdateCompanionBuilder =
    DesignChecksCompanion Function({
      Value<String> briefId,
      Value<String> section,
      Value<int> point,
      Value<String> coverage,
      Value<String?> note,
      Value<int> rowid,
    });

class $$DesignChecksTableFilterComposer
    extends Composer<_$SideQuestDatabase, $DesignChecksTable> {
  $$DesignChecksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get briefId => $composableBuilder(
    column: $table.briefId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get point => $composableBuilder(
    column: $table.point,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverage => $composableBuilder(
    column: $table.coverage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DesignChecksTableOrderingComposer
    extends Composer<_$SideQuestDatabase, $DesignChecksTable> {
  $$DesignChecksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get briefId => $composableBuilder(
    column: $table.briefId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get point => $composableBuilder(
    column: $table.point,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverage => $composableBuilder(
    column: $table.coverage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DesignChecksTableAnnotationComposer
    extends Composer<_$SideQuestDatabase, $DesignChecksTable> {
  $$DesignChecksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get briefId =>
      $composableBuilder(column: $table.briefId, builder: (column) => column);

  GeneratedColumn<String> get section =>
      $composableBuilder(column: $table.section, builder: (column) => column);

  GeneratedColumn<int> get point =>
      $composableBuilder(column: $table.point, builder: (column) => column);

  GeneratedColumn<String> get coverage =>
      $composableBuilder(column: $table.coverage, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$DesignChecksTableTableManager
    extends
        RootTableManager<
          _$SideQuestDatabase,
          $DesignChecksTable,
          DesignCheckRow,
          $$DesignChecksTableFilterComposer,
          $$DesignChecksTableOrderingComposer,
          $$DesignChecksTableAnnotationComposer,
          $$DesignChecksTableCreateCompanionBuilder,
          $$DesignChecksTableUpdateCompanionBuilder,
          (
            DesignCheckRow,
            BaseReferences<
              _$SideQuestDatabase,
              $DesignChecksTable,
              DesignCheckRow
            >,
          ),
          DesignCheckRow,
          PrefetchHooks Function()
        > {
  $$DesignChecksTableTableManager(
    _$SideQuestDatabase db,
    $DesignChecksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DesignChecksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DesignChecksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DesignChecksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> briefId = const Value.absent(),
                Value<String> section = const Value.absent(),
                Value<int> point = const Value.absent(),
                Value<String> coverage = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DesignChecksCompanion(
                briefId: briefId,
                section: section,
                point: point,
                coverage: coverage,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String briefId,
                required String section,
                required int point,
                required String coverage,
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DesignChecksCompanion.insert(
                briefId: briefId,
                section: section,
                point: point,
                coverage: coverage,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DesignChecksTableProcessedTableManager =
    ProcessedTableManager<
      _$SideQuestDatabase,
      $DesignChecksTable,
      DesignCheckRow,
      $$DesignChecksTableFilterComposer,
      $$DesignChecksTableOrderingComposer,
      $$DesignChecksTableAnnotationComposer,
      $$DesignChecksTableCreateCompanionBuilder,
      $$DesignChecksTableUpdateCompanionBuilder,
      (
        DesignCheckRow,
        BaseReferences<_$SideQuestDatabase, $DesignChecksTable, DesignCheckRow>,
      ),
      DesignCheckRow,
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
  $$AnswersTableTableManager get answers =>
      $$AnswersTableTableManager(_db, _db.answers);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$BookmarksTableTableManager get bookmarks =>
      $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$DesignAnswersTableTableManager get designAnswers =>
      $$DesignAnswersTableTableManager(_db, _db.designAnswers);
  $$DesignChecksTableTableManager get designChecks =>
      $$DesignChecksTableTableManager(_db, _db.designChecks);
  $$MentorMessagesTableTableManager get mentorMessages =>
      $$MentorMessagesTableTableManager(_db, _db.mentorMessages);
}
