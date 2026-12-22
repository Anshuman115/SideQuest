// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ConceptsTable extends Concepts
    with TableInfo<$ConceptsTable, ConceptRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConceptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shortDefinitionMeta = const VerificationMeta(
    'shortDefinition',
  );
  @override
  late final GeneratedColumn<String> shortDefinition = GeneratedColumn<String>(
    'short_definition',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eli5DefinitionMeta = const VerificationMeta(
    'eli5Definition',
  );
  @override
  late final GeneratedColumn<String> eli5Definition = GeneratedColumn<String>(
    'eli5_definition',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _technicalDefinitionMeta =
      const VerificationMeta('technicalDefinition');
  @override
  late final GeneratedColumn<String> technicalDefinition =
      GeneratedColumn<String>(
        'technical_definition',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _whyItExistsMeta = const VerificationMeta(
    'whyItExists',
  );
  @override
  late final GeneratedColumn<String> whyItExists = GeneratedColumn<String>(
    'why_it_exists',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _examplesMeta = const VerificationMeta(
    'examples',
  );
  @override
  late final GeneratedColumn<String> examples = GeneratedColumn<String>(
    'examples',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _whenNotToUseMeta = const VerificationMeta(
    'whenNotToUse',
  );
  @override
  late final GeneratedColumn<String> whenNotToUse = GeneratedColumn<String>(
    'when_not_to_use',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  List<GeneratedColumn> get $columns => [
    id,
    slug,
    name,
    category,
    shortDefinition,
    eli5Definition,
    technicalDefinition,
    whyItExists,
    examples,
    whenNotToUse,
    color,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'concepts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConceptRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('short_definition')) {
      context.handle(
        _shortDefinitionMeta,
        shortDefinition.isAcceptableOrUnknown(
          data['short_definition']!,
          _shortDefinitionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_shortDefinitionMeta);
    }
    if (data.containsKey('eli5_definition')) {
      context.handle(
        _eli5DefinitionMeta,
        eli5Definition.isAcceptableOrUnknown(
          data['eli5_definition']!,
          _eli5DefinitionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_eli5DefinitionMeta);
    }
    if (data.containsKey('technical_definition')) {
      context.handle(
        _technicalDefinitionMeta,
        technicalDefinition.isAcceptableOrUnknown(
          data['technical_definition']!,
          _technicalDefinitionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_technicalDefinitionMeta);
    }
    if (data.containsKey('why_it_exists')) {
      context.handle(
        _whyItExistsMeta,
        whyItExists.isAcceptableOrUnknown(
          data['why_it_exists']!,
          _whyItExistsMeta,
        ),
      );
    }
    if (data.containsKey('examples')) {
      context.handle(
        _examplesMeta,
        examples.isAcceptableOrUnknown(data['examples']!, _examplesMeta),
      );
    }
    if (data.containsKey('when_not_to_use')) {
      context.handle(
        _whenNotToUseMeta,
        whenNotToUse.isAcceptableOrUnknown(
          data['when_not_to_use']!,
          _whenNotToUseMeta,
        ),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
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
  ConceptRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConceptRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      shortDefinition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_definition'],
      )!,
      eli5Definition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}eli5_definition'],
      )!,
      technicalDefinition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}technical_definition'],
      )!,
      whyItExists: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}why_it_exists'],
      )!,
      examples: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}examples'],
      )!,
      whenNotToUse: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}when_not_to_use'],
      ),
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ConceptsTable createAlias(String alias) {
    return $ConceptsTable(attachedDatabase, alias);
  }
}

class ConceptRow extends DataClass implements Insertable<ConceptRow> {
  final String id;
  final String slug;
  final String name;
  final String category;
  final String shortDefinition;
  final String eli5Definition;
  final String technicalDefinition;
  final String whyItExists;
  final String examples;
  final String? whenNotToUse;
  final int color;
  final DateTime updatedAt;
  const ConceptRow({
    required this.id,
    required this.slug,
    required this.name,
    required this.category,
    required this.shortDefinition,
    required this.eli5Definition,
    required this.technicalDefinition,
    required this.whyItExists,
    required this.examples,
    this.whenNotToUse,
    required this.color,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['slug'] = Variable<String>(slug);
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    map['short_definition'] = Variable<String>(shortDefinition);
    map['eli5_definition'] = Variable<String>(eli5Definition);
    map['technical_definition'] = Variable<String>(technicalDefinition);
    map['why_it_exists'] = Variable<String>(whyItExists);
    map['examples'] = Variable<String>(examples);
    if (!nullToAbsent || whenNotToUse != null) {
      map['when_not_to_use'] = Variable<String>(whenNotToUse);
    }
    map['color'] = Variable<int>(color);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ConceptsCompanion toCompanion(bool nullToAbsent) {
    return ConceptsCompanion(
      id: Value(id),
      slug: Value(slug),
      name: Value(name),
      category: Value(category),
      shortDefinition: Value(shortDefinition),
      eli5Definition: Value(eli5Definition),
      technicalDefinition: Value(technicalDefinition),
      whyItExists: Value(whyItExists),
      examples: Value(examples),
      whenNotToUse: whenNotToUse == null && nullToAbsent
          ? const Value.absent()
          : Value(whenNotToUse),
      color: Value(color),
      updatedAt: Value(updatedAt),
    );
  }

  factory ConceptRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConceptRow(
      id: serializer.fromJson<String>(json['id']),
      slug: serializer.fromJson<String>(json['slug']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      shortDefinition: serializer.fromJson<String>(json['shortDefinition']),
      eli5Definition: serializer.fromJson<String>(json['eli5Definition']),
      technicalDefinition: serializer.fromJson<String>(
        json['technicalDefinition'],
      ),
      whyItExists: serializer.fromJson<String>(json['whyItExists']),
      examples: serializer.fromJson<String>(json['examples']),
      whenNotToUse: serializer.fromJson<String?>(json['whenNotToUse']),
      color: serializer.fromJson<int>(json['color']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'slug': serializer.toJson<String>(slug),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'shortDefinition': serializer.toJson<String>(shortDefinition),
      'eli5Definition': serializer.toJson<String>(eli5Definition),
      'technicalDefinition': serializer.toJson<String>(technicalDefinition),
      'whyItExists': serializer.toJson<String>(whyItExists),
      'examples': serializer.toJson<String>(examples),
      'whenNotToUse': serializer.toJson<String?>(whenNotToUse),
      'color': serializer.toJson<int>(color),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ConceptRow copyWith({
    String? id,
    String? slug,
    String? name,
    String? category,
    String? shortDefinition,
    String? eli5Definition,
    String? technicalDefinition,
    String? whyItExists,
    String? examples,
    Value<String?> whenNotToUse = const Value.absent(),
    int? color,
    DateTime? updatedAt,
  }) => ConceptRow(
    id: id ?? this.id,
    slug: slug ?? this.slug,
    name: name ?? this.name,
    category: category ?? this.category,
    shortDefinition: shortDefinition ?? this.shortDefinition,
    eli5Definition: eli5Definition ?? this.eli5Definition,
    technicalDefinition: technicalDefinition ?? this.technicalDefinition,
    whyItExists: whyItExists ?? this.whyItExists,
    examples: examples ?? this.examples,
    whenNotToUse: whenNotToUse.present ? whenNotToUse.value : this.whenNotToUse,
    color: color ?? this.color,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ConceptRow copyWithCompanion(ConceptsCompanion data) {
    return ConceptRow(
      id: data.id.present ? data.id.value : this.id,
      slug: data.slug.present ? data.slug.value : this.slug,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      shortDefinition: data.shortDefinition.present
          ? data.shortDefinition.value
          : this.shortDefinition,
      eli5Definition: data.eli5Definition.present
          ? data.eli5Definition.value
          : this.eli5Definition,
      technicalDefinition: data.technicalDefinition.present
          ? data.technicalDefinition.value
          : this.technicalDefinition,
      whyItExists: data.whyItExists.present
          ? data.whyItExists.value
          : this.whyItExists,
      examples: data.examples.present ? data.examples.value : this.examples,
      whenNotToUse: data.whenNotToUse.present
          ? data.whenNotToUse.value
          : this.whenNotToUse,
      color: data.color.present ? data.color.value : this.color,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConceptRow(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('shortDefinition: $shortDefinition, ')
          ..write('eli5Definition: $eli5Definition, ')
          ..write('technicalDefinition: $technicalDefinition, ')
          ..write('whyItExists: $whyItExists, ')
          ..write('examples: $examples, ')
          ..write('whenNotToUse: $whenNotToUse, ')
          ..write('color: $color, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    slug,
    name,
    category,
    shortDefinition,
    eli5Definition,
    technicalDefinition,
    whyItExists,
    examples,
    whenNotToUse,
    color,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConceptRow &&
          other.id == this.id &&
          other.slug == this.slug &&
          other.name == this.name &&
          other.category == this.category &&
          other.shortDefinition == this.shortDefinition &&
          other.eli5Definition == this.eli5Definition &&
          other.technicalDefinition == this.technicalDefinition &&
          other.whyItExists == this.whyItExists &&
          other.examples == this.examples &&
          other.whenNotToUse == this.whenNotToUse &&
          other.color == this.color &&
          other.updatedAt == this.updatedAt);
}

class ConceptsCompanion extends UpdateCompanion<ConceptRow> {
  final Value<String> id;
  final Value<String> slug;
  final Value<String> name;
  final Value<String> category;
  final Value<String> shortDefinition;
  final Value<String> eli5Definition;
  final Value<String> technicalDefinition;
  final Value<String> whyItExists;
  final Value<String> examples;
  final Value<String?> whenNotToUse;
  final Value<int> color;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ConceptsCompanion({
    this.id = const Value.absent(),
    this.slug = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.shortDefinition = const Value.absent(),
    this.eli5Definition = const Value.absent(),
    this.technicalDefinition = const Value.absent(),
    this.whyItExists = const Value.absent(),
    this.examples = const Value.absent(),
    this.whenNotToUse = const Value.absent(),
    this.color = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConceptsCompanion.insert({
    required String id,
    required String slug,
    required String name,
    required String category,
    required String shortDefinition,
    required String eli5Definition,
    required String technicalDefinition,
    this.whyItExists = const Value.absent(),
    this.examples = const Value.absent(),
    this.whenNotToUse = const Value.absent(),
    required int color,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       slug = Value(slug),
       name = Value(name),
       category = Value(category),
       shortDefinition = Value(shortDefinition),
       eli5Definition = Value(eli5Definition),
       technicalDefinition = Value(technicalDefinition),
       color = Value(color);
  static Insertable<ConceptRow> custom({
    Expression<String>? id,
    Expression<String>? slug,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? shortDefinition,
    Expression<String>? eli5Definition,
    Expression<String>? technicalDefinition,
    Expression<String>? whyItExists,
    Expression<String>? examples,
    Expression<String>? whenNotToUse,
    Expression<int>? color,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (slug != null) 'slug': slug,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (shortDefinition != null) 'short_definition': shortDefinition,
      if (eli5Definition != null) 'eli5_definition': eli5Definition,
      if (technicalDefinition != null)
        'technical_definition': technicalDefinition,
      if (whyItExists != null) 'why_it_exists': whyItExists,
      if (examples != null) 'examples': examples,
      if (whenNotToUse != null) 'when_not_to_use': whenNotToUse,
      if (color != null) 'color': color,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConceptsCompanion copyWith({
    Value<String>? id,
    Value<String>? slug,
    Value<String>? name,
    Value<String>? category,
    Value<String>? shortDefinition,
    Value<String>? eli5Definition,
    Value<String>? technicalDefinition,
    Value<String>? whyItExists,
    Value<String>? examples,
    Value<String?>? whenNotToUse,
    Value<int>? color,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ConceptsCompanion(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      name: name ?? this.name,
      category: category ?? this.category,
      shortDefinition: shortDefinition ?? this.shortDefinition,
      eli5Definition: eli5Definition ?? this.eli5Definition,
      technicalDefinition: technicalDefinition ?? this.technicalDefinition,
      whyItExists: whyItExists ?? this.whyItExists,
      examples: examples ?? this.examples,
      whenNotToUse: whenNotToUse ?? this.whenNotToUse,
      color: color ?? this.color,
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
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (shortDefinition.present) {
      map['short_definition'] = Variable<String>(shortDefinition.value);
    }
    if (eli5Definition.present) {
      map['eli5_definition'] = Variable<String>(eli5Definition.value);
    }
    if (technicalDefinition.present) {
      map['technical_definition'] = Variable<String>(technicalDefinition.value);
    }
    if (whyItExists.present) {
      map['why_it_exists'] = Variable<String>(whyItExists.value);
    }
    if (examples.present) {
      map['examples'] = Variable<String>(examples.value);
    }
    if (whenNotToUse.present) {
      map['when_not_to_use'] = Variable<String>(whenNotToUse.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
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
    return (StringBuffer('ConceptsCompanion(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('shortDefinition: $shortDefinition, ')
          ..write('eli5Definition: $eli5Definition, ')
          ..write('technicalDefinition: $technicalDefinition, ')
          ..write('whyItExists: $whyItExists, ')
          ..write('examples: $examples, ')
          ..write('whenNotToUse: $whenNotToUse, ')
          ..write('color: $color, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConceptRelationshipsTable extends ConceptRelationships
    with TableInfo<$ConceptRelationshipsTable, ConceptRelationshipRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConceptRelationshipsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _relatedConceptIdMeta = const VerificationMeta(
    'relatedConceptId',
  );
  @override
  late final GeneratedColumn<String> relatedConceptId = GeneratedColumn<String>(
    'related_concept_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _relationshipTypeMeta = const VerificationMeta(
    'relationshipType',
  );
  @override
  late final GeneratedColumn<String> relationshipType = GeneratedColumn<String>(
    'relationship_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    conceptId,
    relatedConceptId,
    relationshipType,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'concept_relationships';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConceptRelationshipRow> instance, {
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
    if (data.containsKey('related_concept_id')) {
      context.handle(
        _relatedConceptIdMeta,
        relatedConceptId.isAcceptableOrUnknown(
          data['related_concept_id']!,
          _relatedConceptIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relatedConceptIdMeta);
    }
    if (data.containsKey('relationship_type')) {
      context.handle(
        _relationshipTypeMeta,
        relationshipType.isAcceptableOrUnknown(
          data['relationship_type']!,
          _relationshipTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relationshipTypeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {
    conceptId,
    relatedConceptId,
    relationshipType,
  };
  @override
  ConceptRelationshipRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConceptRelationshipRow(
      conceptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}concept_id'],
      )!,
      relatedConceptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}related_concept_id'],
      )!,
      relationshipType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relationship_type'],
      )!,
    );
  }

  @override
  $ConceptRelationshipsTable createAlias(String alias) {
    return $ConceptRelationshipsTable(attachedDatabase, alias);
  }
}

class ConceptRelationshipRow extends DataClass
    implements Insertable<ConceptRelationshipRow> {
  final String conceptId;
  final String relatedConceptId;
  final String relationshipType;
  const ConceptRelationshipRow({
    required this.conceptId,
    required this.relatedConceptId,
    required this.relationshipType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['concept_id'] = Variable<String>(conceptId);
    map['related_concept_id'] = Variable<String>(relatedConceptId);
    map['relationship_type'] = Variable<String>(relationshipType);
    return map;
  }

  ConceptRelationshipsCompanion toCompanion(bool nullToAbsent) {
    return ConceptRelationshipsCompanion(
      conceptId: Value(conceptId),
      relatedConceptId: Value(relatedConceptId),
      relationshipType: Value(relationshipType),
    );
  }

  factory ConceptRelationshipRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConceptRelationshipRow(
      conceptId: serializer.fromJson<String>(json['conceptId']),
      relatedConceptId: serializer.fromJson<String>(json['relatedConceptId']),
      relationshipType: serializer.fromJson<String>(json['relationshipType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'conceptId': serializer.toJson<String>(conceptId),
      'relatedConceptId': serializer.toJson<String>(relatedConceptId),
      'relationshipType': serializer.toJson<String>(relationshipType),
    };
  }

  ConceptRelationshipRow copyWith({
    String? conceptId,
    String? relatedConceptId,
    String? relationshipType,
  }) => ConceptRelationshipRow(
    conceptId: conceptId ?? this.conceptId,
    relatedConceptId: relatedConceptId ?? this.relatedConceptId,
    relationshipType: relationshipType ?? this.relationshipType,
  );
  ConceptRelationshipRow copyWithCompanion(ConceptRelationshipsCompanion data) {
    return ConceptRelationshipRow(
      conceptId: data.conceptId.present ? data.conceptId.value : this.conceptId,
      relatedConceptId: data.relatedConceptId.present
          ? data.relatedConceptId.value
          : this.relatedConceptId,
      relationshipType: data.relationshipType.present
          ? data.relationshipType.value
          : this.relationshipType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConceptRelationshipRow(')
          ..write('conceptId: $conceptId, ')
          ..write('relatedConceptId: $relatedConceptId, ')
          ..write('relationshipType: $relationshipType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(conceptId, relatedConceptId, relationshipType);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConceptRelationshipRow &&
          other.conceptId == this.conceptId &&
          other.relatedConceptId == this.relatedConceptId &&
          other.relationshipType == this.relationshipType);
}

class ConceptRelationshipsCompanion
    extends UpdateCompanion<ConceptRelationshipRow> {
  final Value<String> conceptId;
  final Value<String> relatedConceptId;
  final Value<String> relationshipType;
  final Value<int> rowid;
  const ConceptRelationshipsCompanion({
    this.conceptId = const Value.absent(),
    this.relatedConceptId = const Value.absent(),
    this.relationshipType = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConceptRelationshipsCompanion.insert({
    required String conceptId,
    required String relatedConceptId,
    required String relationshipType,
    this.rowid = const Value.absent(),
  }) : conceptId = Value(conceptId),
       relatedConceptId = Value(relatedConceptId),
       relationshipType = Value(relationshipType);
  static Insertable<ConceptRelationshipRow> custom({
    Expression<String>? conceptId,
    Expression<String>? relatedConceptId,
    Expression<String>? relationshipType,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (conceptId != null) 'concept_id': conceptId,
      if (relatedConceptId != null) 'related_concept_id': relatedConceptId,
      if (relationshipType != null) 'relationship_type': relationshipType,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConceptRelationshipsCompanion copyWith({
    Value<String>? conceptId,
    Value<String>? relatedConceptId,
    Value<String>? relationshipType,
    Value<int>? rowid,
  }) {
    return ConceptRelationshipsCompanion(
      conceptId: conceptId ?? this.conceptId,
      relatedConceptId: relatedConceptId ?? this.relatedConceptId,
      relationshipType: relationshipType ?? this.relationshipType,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (conceptId.present) {
      map['concept_id'] = Variable<String>(conceptId.value);
    }
    if (relatedConceptId.present) {
      map['related_concept_id'] = Variable<String>(relatedConceptId.value);
    }
    if (relationshipType.present) {
      map['relationship_type'] = Variable<String>(relationshipType.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConceptRelationshipsCompanion(')
          ..write('conceptId: $conceptId, ')
          ..write('relatedConceptId: $relatedConceptId, ')
          ..write('relationshipType: $relationshipType, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SidequestsTable extends Sidequests
    with TableInfo<$SidequestsTable, SidequestRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SidequestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hookMeta = const VerificationMeta('hook');
  @override
  late final GeneratedColumn<String> hook = GeneratedColumn<String>(
    'hook',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionMeta = const VerificationMeta(
    'question',
  );
  @override
  late final GeneratedColumn<String> question = GeneratedColumn<String>(
    'question',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerExplanationMeta = const VerificationMeta(
    'answerExplanation',
  );
  @override
  late final GeneratedColumn<String> answerExplanation =
      GeneratedColumn<String>(
        'answer_explanation',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _eli5Meta = const VerificationMeta('eli5');
  @override
  late final GeneratedColumn<String> eli5 = GeneratedColumn<String>(
    'eli5',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _engineeringExplanationMeta =
      const VerificationMeta('engineeringExplanation');
  @override
  late final GeneratedColumn<String> engineeringExplanation =
      GeneratedColumn<String>(
        'engineering_explanation',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<int> difficulty = GeneratedColumn<int>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _estimatedSecondsMeta = const VerificationMeta(
    'estimatedSeconds',
  );
  @override
  late final GeneratedColumn<int> estimatedSeconds = GeneratedColumn<int>(
    'estimated_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(180),
  );
  static const VerificationMeta _scaleTwistMeta = const VerificationMeta(
    'scaleTwist',
  );
  @override
  late final GeneratedColumn<String> scaleTwist = GeneratedColumn<String>(
    'scale_twist',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tradeoffsMeta = const VerificationMeta(
    'tradeoffs',
  );
  @override
  late final GeneratedColumn<String> tradeoffs = GeneratedColumn<String>(
    'tradeoffs',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _interviewFollowupMeta = const VerificationMeta(
    'interviewFollowup',
  );
  @override
  late final GeneratedColumn<String> interviewFollowup =
      GeneratedColumn<String>(
        'interview_followup',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _verificationStatusMeta =
      const VerificationMeta('verificationStatus');
  @override
  late final GeneratedColumn<String> verificationStatus =
      GeneratedColumn<String>(
        'verification_status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _sourcesMeta = const VerificationMeta(
    'sources',
  );
  @override
  late final GeneratedColumn<String> sources = GeneratedColumn<String>(
    'sources',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _eyebrowMeta = const VerificationMeta(
    'eyebrow',
  );
  @override
  late final GeneratedColumn<String> eyebrow = GeneratedColumn<String>(
    'eyebrow',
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
  List<GeneratedColumn> get $columns => [
    id,
    slug,
    title,
    hook,
    question,
    answerExplanation,
    eli5,
    engineeringExplanation,
    difficulty,
    estimatedSeconds,
    scaleTwist,
    tradeoffs,
    interviewFollowup,
    verificationStatus,
    sources,
    eyebrow,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sidequests';
  @override
  VerificationContext validateIntegrity(
    Insertable<SidequestRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('hook')) {
      context.handle(
        _hookMeta,
        hook.isAcceptableOrUnknown(data['hook']!, _hookMeta),
      );
    } else if (isInserting) {
      context.missing(_hookMeta);
    }
    if (data.containsKey('question')) {
      context.handle(
        _questionMeta,
        question.isAcceptableOrUnknown(data['question']!, _questionMeta),
      );
    } else if (isInserting) {
      context.missing(_questionMeta);
    }
    if (data.containsKey('answer_explanation')) {
      context.handle(
        _answerExplanationMeta,
        answerExplanation.isAcceptableOrUnknown(
          data['answer_explanation']!,
          _answerExplanationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_answerExplanationMeta);
    }
    if (data.containsKey('eli5')) {
      context.handle(
        _eli5Meta,
        eli5.isAcceptableOrUnknown(data['eli5']!, _eli5Meta),
      );
    } else if (isInserting) {
      context.missing(_eli5Meta);
    }
    if (data.containsKey('engineering_explanation')) {
      context.handle(
        _engineeringExplanationMeta,
        engineeringExplanation.isAcceptableOrUnknown(
          data['engineering_explanation']!,
          _engineeringExplanationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_engineeringExplanationMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('estimated_seconds')) {
      context.handle(
        _estimatedSecondsMeta,
        estimatedSeconds.isAcceptableOrUnknown(
          data['estimated_seconds']!,
          _estimatedSecondsMeta,
        ),
      );
    }
    if (data.containsKey('scale_twist')) {
      context.handle(
        _scaleTwistMeta,
        scaleTwist.isAcceptableOrUnknown(data['scale_twist']!, _scaleTwistMeta),
      );
    } else if (isInserting) {
      context.missing(_scaleTwistMeta);
    }
    if (data.containsKey('tradeoffs')) {
      context.handle(
        _tradeoffsMeta,
        tradeoffs.isAcceptableOrUnknown(data['tradeoffs']!, _tradeoffsMeta),
      );
    } else if (isInserting) {
      context.missing(_tradeoffsMeta);
    }
    if (data.containsKey('interview_followup')) {
      context.handle(
        _interviewFollowupMeta,
        interviewFollowup.isAcceptableOrUnknown(
          data['interview_followup']!,
          _interviewFollowupMeta,
        ),
      );
    }
    if (data.containsKey('verification_status')) {
      context.handle(
        _verificationStatusMeta,
        verificationStatus.isAcceptableOrUnknown(
          data['verification_status']!,
          _verificationStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_verificationStatusMeta);
    }
    if (data.containsKey('sources')) {
      context.handle(
        _sourcesMeta,
        sources.isAcceptableOrUnknown(data['sources']!, _sourcesMeta),
      );
    }
    if (data.containsKey('eyebrow')) {
      context.handle(
        _eyebrowMeta,
        eyebrow.isAcceptableOrUnknown(data['eyebrow']!, _eyebrowMeta),
      );
    } else if (isInserting) {
      context.missing(_eyebrowMeta);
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
  SidequestRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SidequestRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      hook: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hook'],
      )!,
      question: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question'],
      )!,
      answerExplanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answer_explanation'],
      )!,
      eli5: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}eli5'],
      )!,
      engineeringExplanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}engineering_explanation'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}difficulty'],
      )!,
      estimatedSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estimated_seconds'],
      )!,
      scaleTwist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scale_twist'],
      )!,
      tradeoffs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tradeoffs'],
      )!,
      interviewFollowup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}interview_followup'],
      ),
      verificationStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verification_status'],
      )!,
      sources: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sources'],
      )!,
      eyebrow: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}eyebrow'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SidequestsTable createAlias(String alias) {
    return $SidequestsTable(attachedDatabase, alias);
  }
}

class SidequestRow extends DataClass implements Insertable<SidequestRow> {
  final String id;
  final String slug;
  final String title;
  final String hook;
  final String question;
  final String answerExplanation;
  final String eli5;
  final String engineeringExplanation;
  final int difficulty;
  final int estimatedSeconds;
  final String scaleTwist;
  final String tradeoffs;
  final String? interviewFollowup;
  final String verificationStatus;
  final String sources;
  final String eyebrow;
  final DateTime updatedAt;
  const SidequestRow({
    required this.id,
    required this.slug,
    required this.title,
    required this.hook,
    required this.question,
    required this.answerExplanation,
    required this.eli5,
    required this.engineeringExplanation,
    required this.difficulty,
    required this.estimatedSeconds,
    required this.scaleTwist,
    required this.tradeoffs,
    this.interviewFollowup,
    required this.verificationStatus,
    required this.sources,
    required this.eyebrow,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['slug'] = Variable<String>(slug);
    map['title'] = Variable<String>(title);
    map['hook'] = Variable<String>(hook);
    map['question'] = Variable<String>(question);
    map['answer_explanation'] = Variable<String>(answerExplanation);
    map['eli5'] = Variable<String>(eli5);
    map['engineering_explanation'] = Variable<String>(engineeringExplanation);
    map['difficulty'] = Variable<int>(difficulty);
    map['estimated_seconds'] = Variable<int>(estimatedSeconds);
    map['scale_twist'] = Variable<String>(scaleTwist);
    map['tradeoffs'] = Variable<String>(tradeoffs);
    if (!nullToAbsent || interviewFollowup != null) {
      map['interview_followup'] = Variable<String>(interviewFollowup);
    }
    map['verification_status'] = Variable<String>(verificationStatus);
    map['sources'] = Variable<String>(sources);
    map['eyebrow'] = Variable<String>(eyebrow);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SidequestsCompanion toCompanion(bool nullToAbsent) {
    return SidequestsCompanion(
      id: Value(id),
      slug: Value(slug),
      title: Value(title),
      hook: Value(hook),
      question: Value(question),
      answerExplanation: Value(answerExplanation),
      eli5: Value(eli5),
      engineeringExplanation: Value(engineeringExplanation),
      difficulty: Value(difficulty),
      estimatedSeconds: Value(estimatedSeconds),
      scaleTwist: Value(scaleTwist),
      tradeoffs: Value(tradeoffs),
      interviewFollowup: interviewFollowup == null && nullToAbsent
          ? const Value.absent()
          : Value(interviewFollowup),
      verificationStatus: Value(verificationStatus),
      sources: Value(sources),
      eyebrow: Value(eyebrow),
      updatedAt: Value(updatedAt),
    );
  }

  factory SidequestRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SidequestRow(
      id: serializer.fromJson<String>(json['id']),
      slug: serializer.fromJson<String>(json['slug']),
      title: serializer.fromJson<String>(json['title']),
      hook: serializer.fromJson<String>(json['hook']),
      question: serializer.fromJson<String>(json['question']),
      answerExplanation: serializer.fromJson<String>(json['answerExplanation']),
      eli5: serializer.fromJson<String>(json['eli5']),
      engineeringExplanation: serializer.fromJson<String>(
        json['engineeringExplanation'],
      ),
      difficulty: serializer.fromJson<int>(json['difficulty']),
      estimatedSeconds: serializer.fromJson<int>(json['estimatedSeconds']),
      scaleTwist: serializer.fromJson<String>(json['scaleTwist']),
      tradeoffs: serializer.fromJson<String>(json['tradeoffs']),
      interviewFollowup: serializer.fromJson<String?>(
        json['interviewFollowup'],
      ),
      verificationStatus: serializer.fromJson<String>(
        json['verificationStatus'],
      ),
      sources: serializer.fromJson<String>(json['sources']),
      eyebrow: serializer.fromJson<String>(json['eyebrow']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'slug': serializer.toJson<String>(slug),
      'title': serializer.toJson<String>(title),
      'hook': serializer.toJson<String>(hook),
      'question': serializer.toJson<String>(question),
      'answerExplanation': serializer.toJson<String>(answerExplanation),
      'eli5': serializer.toJson<String>(eli5),
      'engineeringExplanation': serializer.toJson<String>(
        engineeringExplanation,
      ),
      'difficulty': serializer.toJson<int>(difficulty),
      'estimatedSeconds': serializer.toJson<int>(estimatedSeconds),
      'scaleTwist': serializer.toJson<String>(scaleTwist),
      'tradeoffs': serializer.toJson<String>(tradeoffs),
      'interviewFollowup': serializer.toJson<String?>(interviewFollowup),
      'verificationStatus': serializer.toJson<String>(verificationStatus),
      'sources': serializer.toJson<String>(sources),
      'eyebrow': serializer.toJson<String>(eyebrow),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SidequestRow copyWith({
    String? id,
    String? slug,
    String? title,
    String? hook,
    String? question,
    String? answerExplanation,
    String? eli5,
    String? engineeringExplanation,
    int? difficulty,
    int? estimatedSeconds,
    String? scaleTwist,
    String? tradeoffs,
    Value<String?> interviewFollowup = const Value.absent(),
    String? verificationStatus,
    String? sources,
    String? eyebrow,
    DateTime? updatedAt,
  }) => SidequestRow(
    id: id ?? this.id,
    slug: slug ?? this.slug,
    title: title ?? this.title,
    hook: hook ?? this.hook,
    question: question ?? this.question,
    answerExplanation: answerExplanation ?? this.answerExplanation,
    eli5: eli5 ?? this.eli5,
    engineeringExplanation:
        engineeringExplanation ?? this.engineeringExplanation,
    difficulty: difficulty ?? this.difficulty,
    estimatedSeconds: estimatedSeconds ?? this.estimatedSeconds,
    scaleTwist: scaleTwist ?? this.scaleTwist,
    tradeoffs: tradeoffs ?? this.tradeoffs,
    interviewFollowup: interviewFollowup.present
        ? interviewFollowup.value
        : this.interviewFollowup,
    verificationStatus: verificationStatus ?? this.verificationStatus,
    sources: sources ?? this.sources,
    eyebrow: eyebrow ?? this.eyebrow,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SidequestRow copyWithCompanion(SidequestsCompanion data) {
    return SidequestRow(
      id: data.id.present ? data.id.value : this.id,
      slug: data.slug.present ? data.slug.value : this.slug,
      title: data.title.present ? data.title.value : this.title,
      hook: data.hook.present ? data.hook.value : this.hook,
      question: data.question.present ? data.question.value : this.question,
      answerExplanation: data.answerExplanation.present
          ? data.answerExplanation.value
          : this.answerExplanation,
      eli5: data.eli5.present ? data.eli5.value : this.eli5,
      engineeringExplanation: data.engineeringExplanation.present
          ? data.engineeringExplanation.value
          : this.engineeringExplanation,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      estimatedSeconds: data.estimatedSeconds.present
          ? data.estimatedSeconds.value
          : this.estimatedSeconds,
      scaleTwist: data.scaleTwist.present
          ? data.scaleTwist.value
          : this.scaleTwist,
      tradeoffs: data.tradeoffs.present ? data.tradeoffs.value : this.tradeoffs,
      interviewFollowup: data.interviewFollowup.present
          ? data.interviewFollowup.value
          : this.interviewFollowup,
      verificationStatus: data.verificationStatus.present
          ? data.verificationStatus.value
          : this.verificationStatus,
      sources: data.sources.present ? data.sources.value : this.sources,
      eyebrow: data.eyebrow.present ? data.eyebrow.value : this.eyebrow,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SidequestRow(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('title: $title, ')
          ..write('hook: $hook, ')
          ..write('question: $question, ')
          ..write('answerExplanation: $answerExplanation, ')
          ..write('eli5: $eli5, ')
          ..write('engineeringExplanation: $engineeringExplanation, ')
          ..write('difficulty: $difficulty, ')
          ..write('estimatedSeconds: $estimatedSeconds, ')
          ..write('scaleTwist: $scaleTwist, ')
          ..write('tradeoffs: $tradeoffs, ')
          ..write('interviewFollowup: $interviewFollowup, ')
          ..write('verificationStatus: $verificationStatus, ')
          ..write('sources: $sources, ')
          ..write('eyebrow: $eyebrow, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    slug,
    title,
    hook,
    question,
    answerExplanation,
    eli5,
    engineeringExplanation,
    difficulty,
    estimatedSeconds,
    scaleTwist,
    tradeoffs,
    interviewFollowup,
    verificationStatus,
    sources,
    eyebrow,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SidequestRow &&
          other.id == this.id &&
          other.slug == this.slug &&
          other.title == this.title &&
          other.hook == this.hook &&
          other.question == this.question &&
          other.answerExplanation == this.answerExplanation &&
          other.eli5 == this.eli5 &&
          other.engineeringExplanation == this.engineeringExplanation &&
          other.difficulty == this.difficulty &&
          other.estimatedSeconds == this.estimatedSeconds &&
          other.scaleTwist == this.scaleTwist &&
          other.tradeoffs == this.tradeoffs &&
          other.interviewFollowup == this.interviewFollowup &&
          other.verificationStatus == this.verificationStatus &&
          other.sources == this.sources &&
          other.eyebrow == this.eyebrow &&
          other.updatedAt == this.updatedAt);
}

class SidequestsCompanion extends UpdateCompanion<SidequestRow> {
  final Value<String> id;
  final Value<String> slug;
  final Value<String> title;
  final Value<String> hook;
  final Value<String> question;
  final Value<String> answerExplanation;
  final Value<String> eli5;
  final Value<String> engineeringExplanation;
  final Value<int> difficulty;
  final Value<int> estimatedSeconds;
  final Value<String> scaleTwist;
  final Value<String> tradeoffs;
  final Value<String?> interviewFollowup;
  final Value<String> verificationStatus;
  final Value<String> sources;
  final Value<String> eyebrow;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SidequestsCompanion({
    this.id = const Value.absent(),
    this.slug = const Value.absent(),
    this.title = const Value.absent(),
    this.hook = const Value.absent(),
    this.question = const Value.absent(),
    this.answerExplanation = const Value.absent(),
    this.eli5 = const Value.absent(),
    this.engineeringExplanation = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.estimatedSeconds = const Value.absent(),
    this.scaleTwist = const Value.absent(),
    this.tradeoffs = const Value.absent(),
    this.interviewFollowup = const Value.absent(),
    this.verificationStatus = const Value.absent(),
    this.sources = const Value.absent(),
    this.eyebrow = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SidequestsCompanion.insert({
    required String id,
    required String slug,
    required String title,
    required String hook,
    required String question,
    required String answerExplanation,
    required String eli5,
    required String engineeringExplanation,
    this.difficulty = const Value.absent(),
    this.estimatedSeconds = const Value.absent(),
    required String scaleTwist,
    required String tradeoffs,
    this.interviewFollowup = const Value.absent(),
    required String verificationStatus,
    this.sources = const Value.absent(),
    required String eyebrow,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       slug = Value(slug),
       title = Value(title),
       hook = Value(hook),
       question = Value(question),
       answerExplanation = Value(answerExplanation),
       eli5 = Value(eli5),
       engineeringExplanation = Value(engineeringExplanation),
       scaleTwist = Value(scaleTwist),
       tradeoffs = Value(tradeoffs),
       verificationStatus = Value(verificationStatus),
       eyebrow = Value(eyebrow);
  static Insertable<SidequestRow> custom({
    Expression<String>? id,
    Expression<String>? slug,
    Expression<String>? title,
    Expression<String>? hook,
    Expression<String>? question,
    Expression<String>? answerExplanation,
    Expression<String>? eli5,
    Expression<String>? engineeringExplanation,
    Expression<int>? difficulty,
    Expression<int>? estimatedSeconds,
    Expression<String>? scaleTwist,
    Expression<String>? tradeoffs,
    Expression<String>? interviewFollowup,
    Expression<String>? verificationStatus,
    Expression<String>? sources,
    Expression<String>? eyebrow,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (slug != null) 'slug': slug,
      if (title != null) 'title': title,
      if (hook != null) 'hook': hook,
      if (question != null) 'question': question,
      if (answerExplanation != null) 'answer_explanation': answerExplanation,
      if (eli5 != null) 'eli5': eli5,
      if (engineeringExplanation != null)
        'engineering_explanation': engineeringExplanation,
      if (difficulty != null) 'difficulty': difficulty,
      if (estimatedSeconds != null) 'estimated_seconds': estimatedSeconds,
      if (scaleTwist != null) 'scale_twist': scaleTwist,
      if (tradeoffs != null) 'tradeoffs': tradeoffs,
      if (interviewFollowup != null) 'interview_followup': interviewFollowup,
      if (verificationStatus != null) 'verification_status': verificationStatus,
      if (sources != null) 'sources': sources,
      if (eyebrow != null) 'eyebrow': eyebrow,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SidequestsCompanion copyWith({
    Value<String>? id,
    Value<String>? slug,
    Value<String>? title,
    Value<String>? hook,
    Value<String>? question,
    Value<String>? answerExplanation,
    Value<String>? eli5,
    Value<String>? engineeringExplanation,
    Value<int>? difficulty,
    Value<int>? estimatedSeconds,
    Value<String>? scaleTwist,
    Value<String>? tradeoffs,
    Value<String?>? interviewFollowup,
    Value<String>? verificationStatus,
    Value<String>? sources,
    Value<String>? eyebrow,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SidequestsCompanion(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      title: title ?? this.title,
      hook: hook ?? this.hook,
      question: question ?? this.question,
      answerExplanation: answerExplanation ?? this.answerExplanation,
      eli5: eli5 ?? this.eli5,
      engineeringExplanation:
          engineeringExplanation ?? this.engineeringExplanation,
      difficulty: difficulty ?? this.difficulty,
      estimatedSeconds: estimatedSeconds ?? this.estimatedSeconds,
      scaleTwist: scaleTwist ?? this.scaleTwist,
      tradeoffs: tradeoffs ?? this.tradeoffs,
      interviewFollowup: interviewFollowup ?? this.interviewFollowup,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      sources: sources ?? this.sources,
      eyebrow: eyebrow ?? this.eyebrow,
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
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (hook.present) {
      map['hook'] = Variable<String>(hook.value);
    }
    if (question.present) {
      map['question'] = Variable<String>(question.value);
    }
    if (answerExplanation.present) {
      map['answer_explanation'] = Variable<String>(answerExplanation.value);
    }
    if (eli5.present) {
      map['eli5'] = Variable<String>(eli5.value);
    }
    if (engineeringExplanation.present) {
      map['engineering_explanation'] = Variable<String>(
        engineeringExplanation.value,
      );
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<int>(difficulty.value);
    }
    if (estimatedSeconds.present) {
      map['estimated_seconds'] = Variable<int>(estimatedSeconds.value);
    }
    if (scaleTwist.present) {
      map['scale_twist'] = Variable<String>(scaleTwist.value);
    }
    if (tradeoffs.present) {
      map['tradeoffs'] = Variable<String>(tradeoffs.value);
    }
    if (interviewFollowup.present) {
      map['interview_followup'] = Variable<String>(interviewFollowup.value);
    }
    if (verificationStatus.present) {
      map['verification_status'] = Variable<String>(verificationStatus.value);
    }
    if (sources.present) {
      map['sources'] = Variable<String>(sources.value);
    }
    if (eyebrow.present) {
      map['eyebrow'] = Variable<String>(eyebrow.value);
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
    return (StringBuffer('SidequestsCompanion(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('title: $title, ')
          ..write('hook: $hook, ')
          ..write('question: $question, ')
          ..write('answerExplanation: $answerExplanation, ')
          ..write('eli5: $eli5, ')
          ..write('engineeringExplanation: $engineeringExplanation, ')
          ..write('difficulty: $difficulty, ')
          ..write('estimatedSeconds: $estimatedSeconds, ')
          ..write('scaleTwist: $scaleTwist, ')
          ..write('tradeoffs: $tradeoffs, ')
          ..write('interviewFollowup: $interviewFollowup, ')
          ..write('verificationStatus: $verificationStatus, ')
          ..write('sources: $sources, ')
          ..write('eyebrow: $eyebrow, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SidequestOptionsTable extends SidequestOptions
    with TableInfo<$SidequestOptionsTable, SidequestOptionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SidequestOptionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _explanationMeta = const VerificationMeta(
    'explanation',
  );
  @override
  late final GeneratedColumn<String> explanation = GeneratedColumn<String>(
    'explanation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCorrectMeta = const VerificationMeta(
    'isCorrect',
  );
  @override
  late final GeneratedColumn<bool> isCorrect = GeneratedColumn<bool>(
    'is_correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_correct" IN (0, 1))',
    ),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sidequestId,
    label,
    explanation,
    isCorrect,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sidequest_options';
  @override
  VerificationContext validateIntegrity(
    Insertable<SidequestOptionRow> instance, {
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
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('explanation')) {
      context.handle(
        _explanationMeta,
        explanation.isAcceptableOrUnknown(
          data['explanation']!,
          _explanationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_explanationMeta);
    }
    if (data.containsKey('is_correct')) {
      context.handle(
        _isCorrectMeta,
        isCorrect.isAcceptableOrUnknown(data['is_correct']!, _isCorrectMeta),
      );
    } else if (isInserting) {
      context.missing(_isCorrectMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SidequestOptionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SidequestOptionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sidequestId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sidequest_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      explanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation'],
      )!,
      isCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_correct'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $SidequestOptionsTable createAlias(String alias) {
    return $SidequestOptionsTable(attachedDatabase, alias);
  }
}

class SidequestOptionRow extends DataClass
    implements Insertable<SidequestOptionRow> {
  final String id;
  final String sidequestId;
  final String label;
  final String explanation;
  final bool isCorrect;
  final int position;
  const SidequestOptionRow({
    required this.id,
    required this.sidequestId,
    required this.label,
    required this.explanation,
    required this.isCorrect,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sidequest_id'] = Variable<String>(sidequestId);
    map['label'] = Variable<String>(label);
    map['explanation'] = Variable<String>(explanation);
    map['is_correct'] = Variable<bool>(isCorrect);
    map['position'] = Variable<int>(position);
    return map;
  }

  SidequestOptionsCompanion toCompanion(bool nullToAbsent) {
    return SidequestOptionsCompanion(
      id: Value(id),
      sidequestId: Value(sidequestId),
      label: Value(label),
      explanation: Value(explanation),
      isCorrect: Value(isCorrect),
      position: Value(position),
    );
  }

  factory SidequestOptionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SidequestOptionRow(
      id: serializer.fromJson<String>(json['id']),
      sidequestId: serializer.fromJson<String>(json['sidequestId']),
      label: serializer.fromJson<String>(json['label']),
      explanation: serializer.fromJson<String>(json['explanation']),
      isCorrect: serializer.fromJson<bool>(json['isCorrect']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sidequestId': serializer.toJson<String>(sidequestId),
      'label': serializer.toJson<String>(label),
      'explanation': serializer.toJson<String>(explanation),
      'isCorrect': serializer.toJson<bool>(isCorrect),
      'position': serializer.toJson<int>(position),
    };
  }

  SidequestOptionRow copyWith({
    String? id,
    String? sidequestId,
    String? label,
    String? explanation,
    bool? isCorrect,
    int? position,
  }) => SidequestOptionRow(
    id: id ?? this.id,
    sidequestId: sidequestId ?? this.sidequestId,
    label: label ?? this.label,
    explanation: explanation ?? this.explanation,
    isCorrect: isCorrect ?? this.isCorrect,
    position: position ?? this.position,
  );
  SidequestOptionRow copyWithCompanion(SidequestOptionsCompanion data) {
    return SidequestOptionRow(
      id: data.id.present ? data.id.value : this.id,
      sidequestId: data.sidequestId.present
          ? data.sidequestId.value
          : this.sidequestId,
      label: data.label.present ? data.label.value : this.label,
      explanation: data.explanation.present
          ? data.explanation.value
          : this.explanation,
      isCorrect: data.isCorrect.present ? data.isCorrect.value : this.isCorrect,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SidequestOptionRow(')
          ..write('id: $id, ')
          ..write('sidequestId: $sidequestId, ')
          ..write('label: $label, ')
          ..write('explanation: $explanation, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sidequestId, label, explanation, isCorrect, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SidequestOptionRow &&
          other.id == this.id &&
          other.sidequestId == this.sidequestId &&
          other.label == this.label &&
          other.explanation == this.explanation &&
          other.isCorrect == this.isCorrect &&
          other.position == this.position);
}

class SidequestOptionsCompanion extends UpdateCompanion<SidequestOptionRow> {
  final Value<String> id;
  final Value<String> sidequestId;
  final Value<String> label;
  final Value<String> explanation;
  final Value<bool> isCorrect;
  final Value<int> position;
  final Value<int> rowid;
  const SidequestOptionsCompanion({
    this.id = const Value.absent(),
    this.sidequestId = const Value.absent(),
    this.label = const Value.absent(),
    this.explanation = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SidequestOptionsCompanion.insert({
    required String id,
    required String sidequestId,
    required String label,
    required String explanation,
    required bool isCorrect,
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sidequestId = Value(sidequestId),
       label = Value(label),
       explanation = Value(explanation),
       isCorrect = Value(isCorrect),
       position = Value(position);
  static Insertable<SidequestOptionRow> custom({
    Expression<String>? id,
    Expression<String>? sidequestId,
    Expression<String>? label,
    Expression<String>? explanation,
    Expression<bool>? isCorrect,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sidequestId != null) 'sidequest_id': sidequestId,
      if (label != null) 'label': label,
      if (explanation != null) 'explanation': explanation,
      if (isCorrect != null) 'is_correct': isCorrect,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SidequestOptionsCompanion copyWith({
    Value<String>? id,
    Value<String>? sidequestId,
    Value<String>? label,
    Value<String>? explanation,
    Value<bool>? isCorrect,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return SidequestOptionsCompanion(
      id: id ?? this.id,
      sidequestId: sidequestId ?? this.sidequestId,
      label: label ?? this.label,
      explanation: explanation ?? this.explanation,
      isCorrect: isCorrect ?? this.isCorrect,
      position: position ?? this.position,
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
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (explanation.present) {
      map['explanation'] = Variable<String>(explanation.value);
    }
    if (isCorrect.present) {
      map['is_correct'] = Variable<bool>(isCorrect.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SidequestOptionsCompanion(')
          ..write('id: $id, ')
          ..write('sidequestId: $sidequestId, ')
          ..write('label: $label, ')
          ..write('explanation: $explanation, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SidequestConceptsTable extends SidequestConcepts
    with TableInfo<$SidequestConceptsTable, SidequestConceptRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SidequestConceptsTable(this.attachedDatabase, [this._alias]);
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
  @override
  List<GeneratedColumn> get $columns => [sidequestId, conceptId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sidequest_concepts';
  @override
  VerificationContext validateIntegrity(
    Insertable<SidequestConceptRow> instance, {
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
    if (data.containsKey('concept_id')) {
      context.handle(
        _conceptIdMeta,
        conceptId.isAcceptableOrUnknown(data['concept_id']!, _conceptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_conceptIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sidequestId, conceptId};
  @override
  SidequestConceptRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SidequestConceptRow(
      sidequestId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sidequest_id'],
      )!,
      conceptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}concept_id'],
      )!,
    );
  }

  @override
  $SidequestConceptsTable createAlias(String alias) {
    return $SidequestConceptsTable(attachedDatabase, alias);
  }
}

class SidequestConceptRow extends DataClass
    implements Insertable<SidequestConceptRow> {
  final String sidequestId;
  final String conceptId;
  const SidequestConceptRow({
    required this.sidequestId,
    required this.conceptId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sidequest_id'] = Variable<String>(sidequestId);
    map['concept_id'] = Variable<String>(conceptId);
    return map;
  }

  SidequestConceptsCompanion toCompanion(bool nullToAbsent) {
    return SidequestConceptsCompanion(
      sidequestId: Value(sidequestId),
      conceptId: Value(conceptId),
    );
  }

  factory SidequestConceptRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SidequestConceptRow(
      sidequestId: serializer.fromJson<String>(json['sidequestId']),
      conceptId: serializer.fromJson<String>(json['conceptId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sidequestId': serializer.toJson<String>(sidequestId),
      'conceptId': serializer.toJson<String>(conceptId),
    };
  }

  SidequestConceptRow copyWith({String? sidequestId, String? conceptId}) =>
      SidequestConceptRow(
        sidequestId: sidequestId ?? this.sidequestId,
        conceptId: conceptId ?? this.conceptId,
      );
  SidequestConceptRow copyWithCompanion(SidequestConceptsCompanion data) {
    return SidequestConceptRow(
      sidequestId: data.sidequestId.present
          ? data.sidequestId.value
          : this.sidequestId,
      conceptId: data.conceptId.present ? data.conceptId.value : this.conceptId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SidequestConceptRow(')
          ..write('sidequestId: $sidequestId, ')
          ..write('conceptId: $conceptId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sidequestId, conceptId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SidequestConceptRow &&
          other.sidequestId == this.sidequestId &&
          other.conceptId == this.conceptId);
}

class SidequestConceptsCompanion extends UpdateCompanion<SidequestConceptRow> {
  final Value<String> sidequestId;
  final Value<String> conceptId;
  final Value<int> rowid;
  const SidequestConceptsCompanion({
    this.sidequestId = const Value.absent(),
    this.conceptId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SidequestConceptsCompanion.insert({
    required String sidequestId,
    required String conceptId,
    this.rowid = const Value.absent(),
  }) : sidequestId = Value(sidequestId),
       conceptId = Value(conceptId);
  static Insertable<SidequestConceptRow> custom({
    Expression<String>? sidequestId,
    Expression<String>? conceptId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sidequestId != null) 'sidequest_id': sidequestId,
      if (conceptId != null) 'concept_id': conceptId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SidequestConceptsCompanion copyWith({
    Value<String>? sidequestId,
    Value<String>? conceptId,
    Value<int>? rowid,
  }) {
    return SidequestConceptsCompanion(
      sidequestId: sidequestId ?? this.sidequestId,
      conceptId: conceptId ?? this.conceptId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sidequestId.present) {
      map['sidequest_id'] = Variable<String>(sidequestId.value);
    }
    if (conceptId.present) {
      map['concept_id'] = Variable<String>(conceptId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SidequestConceptsCompanion(')
          ..write('sidequestId: $sidequestId, ')
          ..write('conceptId: $conceptId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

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
  static const VerificationMeta _exposureCountMeta = const VerificationMeta(
    'exposureCount',
  );
  @override
  late final GeneratedColumn<int> exposureCount = GeneratedColumn<int>(
    'exposure_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _masteryScoreMeta = const VerificationMeta(
    'masteryScore',
  );
  @override
  late final GeneratedColumn<double> masteryScore = GeneratedColumn<double>(
    'mastery_score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _confidenceScoreMeta = const VerificationMeta(
    'confidenceScore',
  );
  @override
  late final GeneratedColumn<double> confidenceScore = GeneratedColumn<double>(
    'confidence_score',
    aliasedName,
    false,
    type: DriftSqlType.double,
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
    exposureCount,
    correctAnswers,
    incorrectAnswers,
    masteryScore,
    confidenceScore,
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
    if (data.containsKey('exposure_count')) {
      context.handle(
        _exposureCountMeta,
        exposureCount.isAcceptableOrUnknown(
          data['exposure_count']!,
          _exposureCountMeta,
        ),
      );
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
    if (data.containsKey('mastery_score')) {
      context.handle(
        _masteryScoreMeta,
        masteryScore.isAcceptableOrUnknown(
          data['mastery_score']!,
          _masteryScoreMeta,
        ),
      );
    }
    if (data.containsKey('confidence_score')) {
      context.handle(
        _confidenceScoreMeta,
        confidenceScore.isAcceptableOrUnknown(
          data['confidence_score']!,
          _confidenceScoreMeta,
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
      exposureCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exposure_count'],
      )!,
      correctAnswers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_answers'],
      )!,
      incorrectAnswers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}incorrect_answers'],
      )!,
      masteryScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}mastery_score'],
      )!,
      confidenceScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence_score'],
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
  final int exposureCount;
  final int correctAnswers;
  final int incorrectAnswers;
  final double masteryScore;
  final double confidenceScore;
  final DateTime? firstSeenAt;
  final DateTime? lastSeenAt;
  final DateTime? nextReviewAt;
  const UserConceptStateRow({
    required this.conceptId,
    required this.exposureCount,
    required this.correctAnswers,
    required this.incorrectAnswers,
    required this.masteryScore,
    required this.confidenceScore,
    this.firstSeenAt,
    this.lastSeenAt,
    this.nextReviewAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['concept_id'] = Variable<String>(conceptId);
    map['exposure_count'] = Variable<int>(exposureCount);
    map['correct_answers'] = Variable<int>(correctAnswers);
    map['incorrect_answers'] = Variable<int>(incorrectAnswers);
    map['mastery_score'] = Variable<double>(masteryScore);
    map['confidence_score'] = Variable<double>(confidenceScore);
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
      exposureCount: Value(exposureCount),
      correctAnswers: Value(correctAnswers),
      incorrectAnswers: Value(incorrectAnswers),
      masteryScore: Value(masteryScore),
      confidenceScore: Value(confidenceScore),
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
      exposureCount: serializer.fromJson<int>(json['exposureCount']),
      correctAnswers: serializer.fromJson<int>(json['correctAnswers']),
      incorrectAnswers: serializer.fromJson<int>(json['incorrectAnswers']),
      masteryScore: serializer.fromJson<double>(json['masteryScore']),
      confidenceScore: serializer.fromJson<double>(json['confidenceScore']),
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
      'exposureCount': serializer.toJson<int>(exposureCount),
      'correctAnswers': serializer.toJson<int>(correctAnswers),
      'incorrectAnswers': serializer.toJson<int>(incorrectAnswers),
      'masteryScore': serializer.toJson<double>(masteryScore),
      'confidenceScore': serializer.toJson<double>(confidenceScore),
      'firstSeenAt': serializer.toJson<DateTime?>(firstSeenAt),
      'lastSeenAt': serializer.toJson<DateTime?>(lastSeenAt),
      'nextReviewAt': serializer.toJson<DateTime?>(nextReviewAt),
    };
  }

  UserConceptStateRow copyWith({
    String? conceptId,
    int? exposureCount,
    int? correctAnswers,
    int? incorrectAnswers,
    double? masteryScore,
    double? confidenceScore,
    Value<DateTime?> firstSeenAt = const Value.absent(),
    Value<DateTime?> lastSeenAt = const Value.absent(),
    Value<DateTime?> nextReviewAt = const Value.absent(),
  }) => UserConceptStateRow(
    conceptId: conceptId ?? this.conceptId,
    exposureCount: exposureCount ?? this.exposureCount,
    correctAnswers: correctAnswers ?? this.correctAnswers,
    incorrectAnswers: incorrectAnswers ?? this.incorrectAnswers,
    masteryScore: masteryScore ?? this.masteryScore,
    confidenceScore: confidenceScore ?? this.confidenceScore,
    firstSeenAt: firstSeenAt.present ? firstSeenAt.value : this.firstSeenAt,
    lastSeenAt: lastSeenAt.present ? lastSeenAt.value : this.lastSeenAt,
    nextReviewAt: nextReviewAt.present ? nextReviewAt.value : this.nextReviewAt,
  );
  UserConceptStateRow copyWithCompanion(UserConceptStatesCompanion data) {
    return UserConceptStateRow(
      conceptId: data.conceptId.present ? data.conceptId.value : this.conceptId,
      exposureCount: data.exposureCount.present
          ? data.exposureCount.value
          : this.exposureCount,
      correctAnswers: data.correctAnswers.present
          ? data.correctAnswers.value
          : this.correctAnswers,
      incorrectAnswers: data.incorrectAnswers.present
          ? data.incorrectAnswers.value
          : this.incorrectAnswers,
      masteryScore: data.masteryScore.present
          ? data.masteryScore.value
          : this.masteryScore,
      confidenceScore: data.confidenceScore.present
          ? data.confidenceScore.value
          : this.confidenceScore,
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
          ..write('exposureCount: $exposureCount, ')
          ..write('correctAnswers: $correctAnswers, ')
          ..write('incorrectAnswers: $incorrectAnswers, ')
          ..write('masteryScore: $masteryScore, ')
          ..write('confidenceScore: $confidenceScore, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('nextReviewAt: $nextReviewAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    conceptId,
    exposureCount,
    correctAnswers,
    incorrectAnswers,
    masteryScore,
    confidenceScore,
    firstSeenAt,
    lastSeenAt,
    nextReviewAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserConceptStateRow &&
          other.conceptId == this.conceptId &&
          other.exposureCount == this.exposureCount &&
          other.correctAnswers == this.correctAnswers &&
          other.incorrectAnswers == this.incorrectAnswers &&
          other.masteryScore == this.masteryScore &&
          other.confidenceScore == this.confidenceScore &&
          other.firstSeenAt == this.firstSeenAt &&
          other.lastSeenAt == this.lastSeenAt &&
          other.nextReviewAt == this.nextReviewAt);
}

class UserConceptStatesCompanion extends UpdateCompanion<UserConceptStateRow> {
  final Value<String> conceptId;
  final Value<int> exposureCount;
  final Value<int> correctAnswers;
  final Value<int> incorrectAnswers;
  final Value<double> masteryScore;
  final Value<double> confidenceScore;
  final Value<DateTime?> firstSeenAt;
  final Value<DateTime?> lastSeenAt;
  final Value<DateTime?> nextReviewAt;
  final Value<int> rowid;
  const UserConceptStatesCompanion({
    this.conceptId = const Value.absent(),
    this.exposureCount = const Value.absent(),
    this.correctAnswers = const Value.absent(),
    this.incorrectAnswers = const Value.absent(),
    this.masteryScore = const Value.absent(),
    this.confidenceScore = const Value.absent(),
    this.firstSeenAt = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.nextReviewAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserConceptStatesCompanion.insert({
    required String conceptId,
    this.exposureCount = const Value.absent(),
    this.correctAnswers = const Value.absent(),
    this.incorrectAnswers = const Value.absent(),
    this.masteryScore = const Value.absent(),
    this.confidenceScore = const Value.absent(),
    this.firstSeenAt = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.nextReviewAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : conceptId = Value(conceptId);
  static Insertable<UserConceptStateRow> custom({
    Expression<String>? conceptId,
    Expression<int>? exposureCount,
    Expression<int>? correctAnswers,
    Expression<int>? incorrectAnswers,
    Expression<double>? masteryScore,
    Expression<double>? confidenceScore,
    Expression<DateTime>? firstSeenAt,
    Expression<DateTime>? lastSeenAt,
    Expression<DateTime>? nextReviewAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (conceptId != null) 'concept_id': conceptId,
      if (exposureCount != null) 'exposure_count': exposureCount,
      if (correctAnswers != null) 'correct_answers': correctAnswers,
      if (incorrectAnswers != null) 'incorrect_answers': incorrectAnswers,
      if (masteryScore != null) 'mastery_score': masteryScore,
      if (confidenceScore != null) 'confidence_score': confidenceScore,
      if (firstSeenAt != null) 'first_seen_at': firstSeenAt,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt,
      if (nextReviewAt != null) 'next_review_at': nextReviewAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserConceptStatesCompanion copyWith({
    Value<String>? conceptId,
    Value<int>? exposureCount,
    Value<int>? correctAnswers,
    Value<int>? incorrectAnswers,
    Value<double>? masteryScore,
    Value<double>? confidenceScore,
    Value<DateTime?>? firstSeenAt,
    Value<DateTime?>? lastSeenAt,
    Value<DateTime?>? nextReviewAt,
    Value<int>? rowid,
  }) {
    return UserConceptStatesCompanion(
      conceptId: conceptId ?? this.conceptId,
      exposureCount: exposureCount ?? this.exposureCount,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      incorrectAnswers: incorrectAnswers ?? this.incorrectAnswers,
      masteryScore: masteryScore ?? this.masteryScore,
      confidenceScore: confidenceScore ?? this.confidenceScore,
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
    if (exposureCount.present) {
      map['exposure_count'] = Variable<int>(exposureCount.value);
    }
    if (correctAnswers.present) {
      map['correct_answers'] = Variable<int>(correctAnswers.value);
    }
    if (incorrectAnswers.present) {
      map['incorrect_answers'] = Variable<int>(incorrectAnswers.value);
    }
    if (masteryScore.present) {
      map['mastery_score'] = Variable<double>(masteryScore.value);
    }
    if (confidenceScore.present) {
      map['confidence_score'] = Variable<double>(confidenceScore.value);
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
          ..write('exposureCount: $exposureCount, ')
          ..write('correctAnswers: $correctAnswers, ')
          ..write('incorrectAnswers: $incorrectAnswers, ')
          ..write('masteryScore: $masteryScore, ')
          ..write('confidenceScore: $confidenceScore, ')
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
  static const VerificationMeta _strengthsMeta = const VerificationMeta(
    'strengths',
  );
  @override
  late final GeneratedColumn<String> strengths = GeneratedColumn<String>(
    'strengths',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gapsMeta = const VerificationMeta('gaps');
  @override
  late final GeneratedColumn<String> gaps = GeneratedColumn<String>(
    'gaps',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _incorrectAssumptionsMeta =
      const VerificationMeta('incorrectAssumptions');
  @override
  late final GeneratedColumn<String> incorrectAssumptions =
      GeneratedColumn<String>(
        'incorrect_assumptions',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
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
    if (data.containsKey('strengths')) {
      context.handle(
        _strengthsMeta,
        strengths.isAcceptableOrUnknown(data['strengths']!, _strengthsMeta),
      );
    } else if (isInserting) {
      context.missing(_strengthsMeta);
    }
    if (data.containsKey('gaps')) {
      context.handle(
        _gapsMeta,
        gaps.isAcceptableOrUnknown(data['gaps']!, _gapsMeta),
      );
    } else if (isInserting) {
      context.missing(_gapsMeta);
    }
    if (data.containsKey('incorrect_assumptions')) {
      context.handle(
        _incorrectAssumptionsMeta,
        incorrectAssumptions.isAcceptableOrUnknown(
          data['incorrect_assumptions']!,
          _incorrectAssumptionsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_incorrectAssumptionsMeta);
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
      strengths: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}strengths'],
      )!,
      gaps: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gaps'],
      )!,
      incorrectAssumptions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}incorrect_assumptions'],
      )!,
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
}

class InterviewReviewRow extends DataClass
    implements Insertable<InterviewReviewRow> {
  final String sessionId;
  final int step;
  final String provider;
  final String model;
  final int rating;
  final String summary;
  final String strengths;
  final String gaps;
  final String incorrectAssumptions;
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
    map['strengths'] = Variable<String>(strengths);
    map['gaps'] = Variable<String>(gaps);
    map['incorrect_assumptions'] = Variable<String>(incorrectAssumptions);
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
      strengths: serializer.fromJson<String>(json['strengths']),
      gaps: serializer.fromJson<String>(json['gaps']),
      incorrectAssumptions: serializer.fromJson<String>(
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
      'strengths': serializer.toJson<String>(strengths),
      'gaps': serializer.toJson<String>(gaps),
      'incorrectAssumptions': serializer.toJson<String>(incorrectAssumptions),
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
    String? strengths,
    String? gaps,
    String? incorrectAssumptions,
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
  final Value<String> strengths;
  final Value<String> gaps;
  final Value<String> incorrectAssumptions;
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
    required String strengths,
    required String gaps,
    required String incorrectAssumptions,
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
    Value<String>? strengths,
    Value<String>? gaps,
    Value<String>? incorrectAssumptions,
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
      map['strengths'] = Variable<String>(strengths.value);
    }
    if (gaps.present) {
      map['gaps'] = Variable<String>(gaps.value);
    }
    if (incorrectAssumptions.present) {
      map['incorrect_assumptions'] = Variable<String>(
        incorrectAssumptions.value,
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
  late final $ConceptsTable concepts = $ConceptsTable(this);
  late final $ConceptRelationshipsTable conceptRelationships =
      $ConceptRelationshipsTable(this);
  late final $SidequestsTable sidequests = $SidequestsTable(this);
  late final $SidequestOptionsTable sidequestOptions = $SidequestOptionsTable(
    this,
  );
  late final $SidequestConceptsTable sidequestConcepts =
      $SidequestConceptsTable(this);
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
    concepts,
    conceptRelationships,
    sidequests,
    sidequestOptions,
    sidequestConcepts,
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

typedef $$ConceptsTableCreateCompanionBuilder =
    ConceptsCompanion Function({
      required String id,
      required String slug,
      required String name,
      required String category,
      required String shortDefinition,
      required String eli5Definition,
      required String technicalDefinition,
      Value<String> whyItExists,
      Value<String> examples,
      Value<String?> whenNotToUse,
      required int color,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$ConceptsTableUpdateCompanionBuilder =
    ConceptsCompanion Function({
      Value<String> id,
      Value<String> slug,
      Value<String> name,
      Value<String> category,
      Value<String> shortDefinition,
      Value<String> eli5Definition,
      Value<String> technicalDefinition,
      Value<String> whyItExists,
      Value<String> examples,
      Value<String?> whenNotToUse,
      Value<int> color,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ConceptsTableFilterComposer
    extends Composer<_$SideQuestDatabase, $ConceptsTable> {
  $$ConceptsTableFilterComposer({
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

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortDefinition => $composableBuilder(
    column: $table.shortDefinition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eli5Definition => $composableBuilder(
    column: $table.eli5Definition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get technicalDefinition => $composableBuilder(
    column: $table.technicalDefinition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get whyItExists => $composableBuilder(
    column: $table.whyItExists,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get examples => $composableBuilder(
    column: $table.examples,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get whenNotToUse => $composableBuilder(
    column: $table.whenNotToUse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConceptsTableOrderingComposer
    extends Composer<_$SideQuestDatabase, $ConceptsTable> {
  $$ConceptsTableOrderingComposer({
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

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortDefinition => $composableBuilder(
    column: $table.shortDefinition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eli5Definition => $composableBuilder(
    column: $table.eli5Definition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get technicalDefinition => $composableBuilder(
    column: $table.technicalDefinition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get whyItExists => $composableBuilder(
    column: $table.whyItExists,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get examples => $composableBuilder(
    column: $table.examples,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get whenNotToUse => $composableBuilder(
    column: $table.whenNotToUse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConceptsTableAnnotationComposer
    extends Composer<_$SideQuestDatabase, $ConceptsTable> {
  $$ConceptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get shortDefinition => $composableBuilder(
    column: $table.shortDefinition,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eli5Definition => $composableBuilder(
    column: $table.eli5Definition,
    builder: (column) => column,
  );

  GeneratedColumn<String> get technicalDefinition => $composableBuilder(
    column: $table.technicalDefinition,
    builder: (column) => column,
  );

  GeneratedColumn<String> get whyItExists => $composableBuilder(
    column: $table.whyItExists,
    builder: (column) => column,
  );

  GeneratedColumn<String> get examples =>
      $composableBuilder(column: $table.examples, builder: (column) => column);

  GeneratedColumn<String> get whenNotToUse => $composableBuilder(
    column: $table.whenNotToUse,
    builder: (column) => column,
  );

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ConceptsTableTableManager
    extends
        RootTableManager<
          _$SideQuestDatabase,
          $ConceptsTable,
          ConceptRow,
          $$ConceptsTableFilterComposer,
          $$ConceptsTableOrderingComposer,
          $$ConceptsTableAnnotationComposer,
          $$ConceptsTableCreateCompanionBuilder,
          $$ConceptsTableUpdateCompanionBuilder,
          (
            ConceptRow,
            BaseReferences<_$SideQuestDatabase, $ConceptsTable, ConceptRow>,
          ),
          ConceptRow,
          PrefetchHooks Function()
        > {
  $$ConceptsTableTableManager(_$SideQuestDatabase db, $ConceptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConceptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConceptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConceptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> shortDefinition = const Value.absent(),
                Value<String> eli5Definition = const Value.absent(),
                Value<String> technicalDefinition = const Value.absent(),
                Value<String> whyItExists = const Value.absent(),
                Value<String> examples = const Value.absent(),
                Value<String?> whenNotToUse = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConceptsCompanion(
                id: id,
                slug: slug,
                name: name,
                category: category,
                shortDefinition: shortDefinition,
                eli5Definition: eli5Definition,
                technicalDefinition: technicalDefinition,
                whyItExists: whyItExists,
                examples: examples,
                whenNotToUse: whenNotToUse,
                color: color,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String slug,
                required String name,
                required String category,
                required String shortDefinition,
                required String eli5Definition,
                required String technicalDefinition,
                Value<String> whyItExists = const Value.absent(),
                Value<String> examples = const Value.absent(),
                Value<String?> whenNotToUse = const Value.absent(),
                required int color,
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConceptsCompanion.insert(
                id: id,
                slug: slug,
                name: name,
                category: category,
                shortDefinition: shortDefinition,
                eli5Definition: eli5Definition,
                technicalDefinition: technicalDefinition,
                whyItExists: whyItExists,
                examples: examples,
                whenNotToUse: whenNotToUse,
                color: color,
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

typedef $$ConceptsTableProcessedTableManager =
    ProcessedTableManager<
      _$SideQuestDatabase,
      $ConceptsTable,
      ConceptRow,
      $$ConceptsTableFilterComposer,
      $$ConceptsTableOrderingComposer,
      $$ConceptsTableAnnotationComposer,
      $$ConceptsTableCreateCompanionBuilder,
      $$ConceptsTableUpdateCompanionBuilder,
      (
        ConceptRow,
        BaseReferences<_$SideQuestDatabase, $ConceptsTable, ConceptRow>,
      ),
      ConceptRow,
      PrefetchHooks Function()
    >;
typedef $$ConceptRelationshipsTableCreateCompanionBuilder =
    ConceptRelationshipsCompanion Function({
      required String conceptId,
      required String relatedConceptId,
      required String relationshipType,
      Value<int> rowid,
    });
typedef $$ConceptRelationshipsTableUpdateCompanionBuilder =
    ConceptRelationshipsCompanion Function({
      Value<String> conceptId,
      Value<String> relatedConceptId,
      Value<String> relationshipType,
      Value<int> rowid,
    });

class $$ConceptRelationshipsTableFilterComposer
    extends Composer<_$SideQuestDatabase, $ConceptRelationshipsTable> {
  $$ConceptRelationshipsTableFilterComposer({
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

  ColumnFilters<String> get relatedConceptId => $composableBuilder(
    column: $table.relatedConceptId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relationshipType => $composableBuilder(
    column: $table.relationshipType,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConceptRelationshipsTableOrderingComposer
    extends Composer<_$SideQuestDatabase, $ConceptRelationshipsTable> {
  $$ConceptRelationshipsTableOrderingComposer({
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

  ColumnOrderings<String> get relatedConceptId => $composableBuilder(
    column: $table.relatedConceptId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relationshipType => $composableBuilder(
    column: $table.relationshipType,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConceptRelationshipsTableAnnotationComposer
    extends Composer<_$SideQuestDatabase, $ConceptRelationshipsTable> {
  $$ConceptRelationshipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get conceptId =>
      $composableBuilder(column: $table.conceptId, builder: (column) => column);

  GeneratedColumn<String> get relatedConceptId => $composableBuilder(
    column: $table.relatedConceptId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get relationshipType => $composableBuilder(
    column: $table.relationshipType,
    builder: (column) => column,
  );
}

class $$ConceptRelationshipsTableTableManager
    extends
        RootTableManager<
          _$SideQuestDatabase,
          $ConceptRelationshipsTable,
          ConceptRelationshipRow,
          $$ConceptRelationshipsTableFilterComposer,
          $$ConceptRelationshipsTableOrderingComposer,
          $$ConceptRelationshipsTableAnnotationComposer,
          $$ConceptRelationshipsTableCreateCompanionBuilder,
          $$ConceptRelationshipsTableUpdateCompanionBuilder,
          (
            ConceptRelationshipRow,
            BaseReferences<
              _$SideQuestDatabase,
              $ConceptRelationshipsTable,
              ConceptRelationshipRow
            >,
          ),
          ConceptRelationshipRow,
          PrefetchHooks Function()
        > {
  $$ConceptRelationshipsTableTableManager(
    _$SideQuestDatabase db,
    $ConceptRelationshipsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConceptRelationshipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConceptRelationshipsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ConceptRelationshipsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> conceptId = const Value.absent(),
                Value<String> relatedConceptId = const Value.absent(),
                Value<String> relationshipType = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConceptRelationshipsCompanion(
                conceptId: conceptId,
                relatedConceptId: relatedConceptId,
                relationshipType: relationshipType,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String conceptId,
                required String relatedConceptId,
                required String relationshipType,
                Value<int> rowid = const Value.absent(),
              }) => ConceptRelationshipsCompanion.insert(
                conceptId: conceptId,
                relatedConceptId: relatedConceptId,
                relationshipType: relationshipType,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConceptRelationshipsTableProcessedTableManager =
    ProcessedTableManager<
      _$SideQuestDatabase,
      $ConceptRelationshipsTable,
      ConceptRelationshipRow,
      $$ConceptRelationshipsTableFilterComposer,
      $$ConceptRelationshipsTableOrderingComposer,
      $$ConceptRelationshipsTableAnnotationComposer,
      $$ConceptRelationshipsTableCreateCompanionBuilder,
      $$ConceptRelationshipsTableUpdateCompanionBuilder,
      (
        ConceptRelationshipRow,
        BaseReferences<
          _$SideQuestDatabase,
          $ConceptRelationshipsTable,
          ConceptRelationshipRow
        >,
      ),
      ConceptRelationshipRow,
      PrefetchHooks Function()
    >;
typedef $$SidequestsTableCreateCompanionBuilder =
    SidequestsCompanion Function({
      required String id,
      required String slug,
      required String title,
      required String hook,
      required String question,
      required String answerExplanation,
      required String eli5,
      required String engineeringExplanation,
      Value<int> difficulty,
      Value<int> estimatedSeconds,
      required String scaleTwist,
      required String tradeoffs,
      Value<String?> interviewFollowup,
      required String verificationStatus,
      Value<String> sources,
      required String eyebrow,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$SidequestsTableUpdateCompanionBuilder =
    SidequestsCompanion Function({
      Value<String> id,
      Value<String> slug,
      Value<String> title,
      Value<String> hook,
      Value<String> question,
      Value<String> answerExplanation,
      Value<String> eli5,
      Value<String> engineeringExplanation,
      Value<int> difficulty,
      Value<int> estimatedSeconds,
      Value<String> scaleTwist,
      Value<String> tradeoffs,
      Value<String?> interviewFollowup,
      Value<String> verificationStatus,
      Value<String> sources,
      Value<String> eyebrow,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$SidequestsTableFilterComposer
    extends Composer<_$SideQuestDatabase, $SidequestsTable> {
  $$SidequestsTableFilterComposer({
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

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hook => $composableBuilder(
    column: $table.hook,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get question => $composableBuilder(
    column: $table.question,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answerExplanation => $composableBuilder(
    column: $table.answerExplanation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eli5 => $composableBuilder(
    column: $table.eli5,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get engineeringExplanation => $composableBuilder(
    column: $table.engineeringExplanation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get estimatedSeconds => $composableBuilder(
    column: $table.estimatedSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scaleTwist => $composableBuilder(
    column: $table.scaleTwist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tradeoffs => $composableBuilder(
    column: $table.tradeoffs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get interviewFollowup => $composableBuilder(
    column: $table.interviewFollowup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sources => $composableBuilder(
    column: $table.sources,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eyebrow => $composableBuilder(
    column: $table.eyebrow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SidequestsTableOrderingComposer
    extends Composer<_$SideQuestDatabase, $SidequestsTable> {
  $$SidequestsTableOrderingComposer({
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

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hook => $composableBuilder(
    column: $table.hook,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get question => $composableBuilder(
    column: $table.question,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answerExplanation => $composableBuilder(
    column: $table.answerExplanation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eli5 => $composableBuilder(
    column: $table.eli5,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get engineeringExplanation => $composableBuilder(
    column: $table.engineeringExplanation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estimatedSeconds => $composableBuilder(
    column: $table.estimatedSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scaleTwist => $composableBuilder(
    column: $table.scaleTwist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tradeoffs => $composableBuilder(
    column: $table.tradeoffs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get interviewFollowup => $composableBuilder(
    column: $table.interviewFollowup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sources => $composableBuilder(
    column: $table.sources,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eyebrow => $composableBuilder(
    column: $table.eyebrow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SidequestsTableAnnotationComposer
    extends Composer<_$SideQuestDatabase, $SidequestsTable> {
  $$SidequestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get hook =>
      $composableBuilder(column: $table.hook, builder: (column) => column);

  GeneratedColumn<String> get question =>
      $composableBuilder(column: $table.question, builder: (column) => column);

  GeneratedColumn<String> get answerExplanation => $composableBuilder(
    column: $table.answerExplanation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eli5 =>
      $composableBuilder(column: $table.eli5, builder: (column) => column);

  GeneratedColumn<String> get engineeringExplanation => $composableBuilder(
    column: $table.engineeringExplanation,
    builder: (column) => column,
  );

  GeneratedColumn<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<int> get estimatedSeconds => $composableBuilder(
    column: $table.estimatedSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scaleTwist => $composableBuilder(
    column: $table.scaleTwist,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tradeoffs =>
      $composableBuilder(column: $table.tradeoffs, builder: (column) => column);

  GeneratedColumn<String> get interviewFollowup => $composableBuilder(
    column: $table.interviewFollowup,
    builder: (column) => column,
  );

  GeneratedColumn<String> get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sources =>
      $composableBuilder(column: $table.sources, builder: (column) => column);

  GeneratedColumn<String> get eyebrow =>
      $composableBuilder(column: $table.eyebrow, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SidequestsTableTableManager
    extends
        RootTableManager<
          _$SideQuestDatabase,
          $SidequestsTable,
          SidequestRow,
          $$SidequestsTableFilterComposer,
          $$SidequestsTableOrderingComposer,
          $$SidequestsTableAnnotationComposer,
          $$SidequestsTableCreateCompanionBuilder,
          $$SidequestsTableUpdateCompanionBuilder,
          (
            SidequestRow,
            BaseReferences<_$SideQuestDatabase, $SidequestsTable, SidequestRow>,
          ),
          SidequestRow,
          PrefetchHooks Function()
        > {
  $$SidequestsTableTableManager(_$SideQuestDatabase db, $SidequestsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SidequestsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SidequestsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SidequestsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> hook = const Value.absent(),
                Value<String> question = const Value.absent(),
                Value<String> answerExplanation = const Value.absent(),
                Value<String> eli5 = const Value.absent(),
                Value<String> engineeringExplanation = const Value.absent(),
                Value<int> difficulty = const Value.absent(),
                Value<int> estimatedSeconds = const Value.absent(),
                Value<String> scaleTwist = const Value.absent(),
                Value<String> tradeoffs = const Value.absent(),
                Value<String?> interviewFollowup = const Value.absent(),
                Value<String> verificationStatus = const Value.absent(),
                Value<String> sources = const Value.absent(),
                Value<String> eyebrow = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SidequestsCompanion(
                id: id,
                slug: slug,
                title: title,
                hook: hook,
                question: question,
                answerExplanation: answerExplanation,
                eli5: eli5,
                engineeringExplanation: engineeringExplanation,
                difficulty: difficulty,
                estimatedSeconds: estimatedSeconds,
                scaleTwist: scaleTwist,
                tradeoffs: tradeoffs,
                interviewFollowup: interviewFollowup,
                verificationStatus: verificationStatus,
                sources: sources,
                eyebrow: eyebrow,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String slug,
                required String title,
                required String hook,
                required String question,
                required String answerExplanation,
                required String eli5,
                required String engineeringExplanation,
                Value<int> difficulty = const Value.absent(),
                Value<int> estimatedSeconds = const Value.absent(),
                required String scaleTwist,
                required String tradeoffs,
                Value<String?> interviewFollowup = const Value.absent(),
                required String verificationStatus,
                Value<String> sources = const Value.absent(),
                required String eyebrow,
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SidequestsCompanion.insert(
                id: id,
                slug: slug,
                title: title,
                hook: hook,
                question: question,
                answerExplanation: answerExplanation,
                eli5: eli5,
                engineeringExplanation: engineeringExplanation,
                difficulty: difficulty,
                estimatedSeconds: estimatedSeconds,
                scaleTwist: scaleTwist,
                tradeoffs: tradeoffs,
                interviewFollowup: interviewFollowup,
                verificationStatus: verificationStatus,
                sources: sources,
                eyebrow: eyebrow,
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

typedef $$SidequestsTableProcessedTableManager =
    ProcessedTableManager<
      _$SideQuestDatabase,
      $SidequestsTable,
      SidequestRow,
      $$SidequestsTableFilterComposer,
      $$SidequestsTableOrderingComposer,
      $$SidequestsTableAnnotationComposer,
      $$SidequestsTableCreateCompanionBuilder,
      $$SidequestsTableUpdateCompanionBuilder,
      (
        SidequestRow,
        BaseReferences<_$SideQuestDatabase, $SidequestsTable, SidequestRow>,
      ),
      SidequestRow,
      PrefetchHooks Function()
    >;
typedef $$SidequestOptionsTableCreateCompanionBuilder =
    SidequestOptionsCompanion Function({
      required String id,
      required String sidequestId,
      required String label,
      required String explanation,
      required bool isCorrect,
      required int position,
      Value<int> rowid,
    });
typedef $$SidequestOptionsTableUpdateCompanionBuilder =
    SidequestOptionsCompanion Function({
      Value<String> id,
      Value<String> sidequestId,
      Value<String> label,
      Value<String> explanation,
      Value<bool> isCorrect,
      Value<int> position,
      Value<int> rowid,
    });

class $$SidequestOptionsTableFilterComposer
    extends Composer<_$SideQuestDatabase, $SidequestOptionsTable> {
  $$SidequestOptionsTableFilterComposer({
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

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SidequestOptionsTableOrderingComposer
    extends Composer<_$SideQuestDatabase, $SidequestOptionsTable> {
  $$SidequestOptionsTableOrderingComposer({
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

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SidequestOptionsTableAnnotationComposer
    extends Composer<_$SideQuestDatabase, $SidequestOptionsTable> {
  $$SidequestOptionsTableAnnotationComposer({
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

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCorrect =>
      $composableBuilder(column: $table.isCorrect, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$SidequestOptionsTableTableManager
    extends
        RootTableManager<
          _$SideQuestDatabase,
          $SidequestOptionsTable,
          SidequestOptionRow,
          $$SidequestOptionsTableFilterComposer,
          $$SidequestOptionsTableOrderingComposer,
          $$SidequestOptionsTableAnnotationComposer,
          $$SidequestOptionsTableCreateCompanionBuilder,
          $$SidequestOptionsTableUpdateCompanionBuilder,
          (
            SidequestOptionRow,
            BaseReferences<
              _$SideQuestDatabase,
              $SidequestOptionsTable,
              SidequestOptionRow
            >,
          ),
          SidequestOptionRow,
          PrefetchHooks Function()
        > {
  $$SidequestOptionsTableTableManager(
    _$SideQuestDatabase db,
    $SidequestOptionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SidequestOptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SidequestOptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SidequestOptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sidequestId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> explanation = const Value.absent(),
                Value<bool> isCorrect = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SidequestOptionsCompanion(
                id: id,
                sidequestId: sidequestId,
                label: label,
                explanation: explanation,
                isCorrect: isCorrect,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sidequestId,
                required String label,
                required String explanation,
                required bool isCorrect,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => SidequestOptionsCompanion.insert(
                id: id,
                sidequestId: sidequestId,
                label: label,
                explanation: explanation,
                isCorrect: isCorrect,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SidequestOptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$SideQuestDatabase,
      $SidequestOptionsTable,
      SidequestOptionRow,
      $$SidequestOptionsTableFilterComposer,
      $$SidequestOptionsTableOrderingComposer,
      $$SidequestOptionsTableAnnotationComposer,
      $$SidequestOptionsTableCreateCompanionBuilder,
      $$SidequestOptionsTableUpdateCompanionBuilder,
      (
        SidequestOptionRow,
        BaseReferences<
          _$SideQuestDatabase,
          $SidequestOptionsTable,
          SidequestOptionRow
        >,
      ),
      SidequestOptionRow,
      PrefetchHooks Function()
    >;
typedef $$SidequestConceptsTableCreateCompanionBuilder =
    SidequestConceptsCompanion Function({
      required String sidequestId,
      required String conceptId,
      Value<int> rowid,
    });
typedef $$SidequestConceptsTableUpdateCompanionBuilder =
    SidequestConceptsCompanion Function({
      Value<String> sidequestId,
      Value<String> conceptId,
      Value<int> rowid,
    });

class $$SidequestConceptsTableFilterComposer
    extends Composer<_$SideQuestDatabase, $SidequestConceptsTable> {
  $$SidequestConceptsTableFilterComposer({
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

  ColumnFilters<String> get conceptId => $composableBuilder(
    column: $table.conceptId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SidequestConceptsTableOrderingComposer
    extends Composer<_$SideQuestDatabase, $SidequestConceptsTable> {
  $$SidequestConceptsTableOrderingComposer({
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

  ColumnOrderings<String> get conceptId => $composableBuilder(
    column: $table.conceptId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SidequestConceptsTableAnnotationComposer
    extends Composer<_$SideQuestDatabase, $SidequestConceptsTable> {
  $$SidequestConceptsTableAnnotationComposer({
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

  GeneratedColumn<String> get conceptId =>
      $composableBuilder(column: $table.conceptId, builder: (column) => column);
}

class $$SidequestConceptsTableTableManager
    extends
        RootTableManager<
          _$SideQuestDatabase,
          $SidequestConceptsTable,
          SidequestConceptRow,
          $$SidequestConceptsTableFilterComposer,
          $$SidequestConceptsTableOrderingComposer,
          $$SidequestConceptsTableAnnotationComposer,
          $$SidequestConceptsTableCreateCompanionBuilder,
          $$SidequestConceptsTableUpdateCompanionBuilder,
          (
            SidequestConceptRow,
            BaseReferences<
              _$SideQuestDatabase,
              $SidequestConceptsTable,
              SidequestConceptRow
            >,
          ),
          SidequestConceptRow,
          PrefetchHooks Function()
        > {
  $$SidequestConceptsTableTableManager(
    _$SideQuestDatabase db,
    $SidequestConceptsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SidequestConceptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SidequestConceptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SidequestConceptsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> sidequestId = const Value.absent(),
                Value<String> conceptId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SidequestConceptsCompanion(
                sidequestId: sidequestId,
                conceptId: conceptId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sidequestId,
                required String conceptId,
                Value<int> rowid = const Value.absent(),
              }) => SidequestConceptsCompanion.insert(
                sidequestId: sidequestId,
                conceptId: conceptId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SidequestConceptsTableProcessedTableManager =
    ProcessedTableManager<
      _$SideQuestDatabase,
      $SidequestConceptsTable,
      SidequestConceptRow,
      $$SidequestConceptsTableFilterComposer,
      $$SidequestConceptsTableOrderingComposer,
      $$SidequestConceptsTableAnnotationComposer,
      $$SidequestConceptsTableCreateCompanionBuilder,
      $$SidequestConceptsTableUpdateCompanionBuilder,
      (
        SidequestConceptRow,
        BaseReferences<
          _$SideQuestDatabase,
          $SidequestConceptsTable,
          SidequestConceptRow
        >,
      ),
      SidequestConceptRow,
      PrefetchHooks Function()
    >;
typedef $$UserConceptStatesTableCreateCompanionBuilder =
    UserConceptStatesCompanion Function({
      required String conceptId,
      Value<int> exposureCount,
      Value<int> correctAnswers,
      Value<int> incorrectAnswers,
      Value<double> masteryScore,
      Value<double> confidenceScore,
      Value<DateTime?> firstSeenAt,
      Value<DateTime?> lastSeenAt,
      Value<DateTime?> nextReviewAt,
      Value<int> rowid,
    });
typedef $$UserConceptStatesTableUpdateCompanionBuilder =
    UserConceptStatesCompanion Function({
      Value<String> conceptId,
      Value<int> exposureCount,
      Value<int> correctAnswers,
      Value<int> incorrectAnswers,
      Value<double> masteryScore,
      Value<double> confidenceScore,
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

  ColumnFilters<int> get exposureCount => $composableBuilder(
    column: $table.exposureCount,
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

  ColumnFilters<double> get masteryScore => $composableBuilder(
    column: $table.masteryScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidenceScore => $composableBuilder(
    column: $table.confidenceScore,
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

  ColumnOrderings<int> get exposureCount => $composableBuilder(
    column: $table.exposureCount,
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

  ColumnOrderings<double> get masteryScore => $composableBuilder(
    column: $table.masteryScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidenceScore => $composableBuilder(
    column: $table.confidenceScore,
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

  GeneratedColumn<int> get exposureCount => $composableBuilder(
    column: $table.exposureCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correctAnswers => $composableBuilder(
    column: $table.correctAnswers,
    builder: (column) => column,
  );

  GeneratedColumn<int> get incorrectAnswers => $composableBuilder(
    column: $table.incorrectAnswers,
    builder: (column) => column,
  );

  GeneratedColumn<double> get masteryScore => $composableBuilder(
    column: $table.masteryScore,
    builder: (column) => column,
  );

  GeneratedColumn<double> get confidenceScore => $composableBuilder(
    column: $table.confidenceScore,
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
                Value<int> exposureCount = const Value.absent(),
                Value<int> correctAnswers = const Value.absent(),
                Value<int> incorrectAnswers = const Value.absent(),
                Value<double> masteryScore = const Value.absent(),
                Value<double> confidenceScore = const Value.absent(),
                Value<DateTime?> firstSeenAt = const Value.absent(),
                Value<DateTime?> lastSeenAt = const Value.absent(),
                Value<DateTime?> nextReviewAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserConceptStatesCompanion(
                conceptId: conceptId,
                exposureCount: exposureCount,
                correctAnswers: correctAnswers,
                incorrectAnswers: incorrectAnswers,
                masteryScore: masteryScore,
                confidenceScore: confidenceScore,
                firstSeenAt: firstSeenAt,
                lastSeenAt: lastSeenAt,
                nextReviewAt: nextReviewAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String conceptId,
                Value<int> exposureCount = const Value.absent(),
                Value<int> correctAnswers = const Value.absent(),
                Value<int> incorrectAnswers = const Value.absent(),
                Value<double> masteryScore = const Value.absent(),
                Value<double> confidenceScore = const Value.absent(),
                Value<DateTime?> firstSeenAt = const Value.absent(),
                Value<DateTime?> lastSeenAt = const Value.absent(),
                Value<DateTime?> nextReviewAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserConceptStatesCompanion.insert(
                conceptId: conceptId,
                exposureCount: exposureCount,
                correctAnswers: correctAnswers,
                incorrectAnswers: incorrectAnswers,
                masteryScore: masteryScore,
                confidenceScore: confidenceScore,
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
      required String strengths,
      required String gaps,
      required String incorrectAssumptions,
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
      Value<String> strengths,
      Value<String> gaps,
      Value<String> incorrectAssumptions,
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

  ColumnFilters<String> get strengths => $composableBuilder(
    column: $table.strengths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gaps => $composableBuilder(
    column: $table.gaps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get incorrectAssumptions => $composableBuilder(
    column: $table.incorrectAssumptions,
    builder: (column) => ColumnFilters(column),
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

  GeneratedColumn<String> get strengths =>
      $composableBuilder(column: $table.strengths, builder: (column) => column);

  GeneratedColumn<String> get gaps =>
      $composableBuilder(column: $table.gaps, builder: (column) => column);

  GeneratedColumn<String> get incorrectAssumptions => $composableBuilder(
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
                Value<String> strengths = const Value.absent(),
                Value<String> gaps = const Value.absent(),
                Value<String> incorrectAssumptions = const Value.absent(),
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
                required String strengths,
                required String gaps,
                required String incorrectAssumptions,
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
  $$ConceptsTableTableManager get concepts =>
      $$ConceptsTableTableManager(_db, _db.concepts);
  $$ConceptRelationshipsTableTableManager get conceptRelationships =>
      $$ConceptRelationshipsTableTableManager(_db, _db.conceptRelationships);
  $$SidequestsTableTableManager get sidequests =>
      $$SidequestsTableTableManager(_db, _db.sidequests);
  $$SidequestOptionsTableTableManager get sidequestOptions =>
      $$SidequestOptionsTableTableManager(_db, _db.sidequestOptions);
  $$SidequestConceptsTableTableManager get sidequestConcepts =>
      $$SidequestConceptsTableTableManager(_db, _db.sidequestConcepts);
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
