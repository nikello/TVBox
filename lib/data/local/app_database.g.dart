// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TrackerConfigsTable extends TrackerConfigs
    with TableInfo<$TrackerConfigsTable, TrackerConfigRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackerConfigsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _baseUrlMeta = const VerificationMeta(
    'baseUrl',
  );
  @override
  late final GeneratedColumn<String> baseUrl = GeneratedColumn<String>(
    'base_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mirrorsJsonMeta = const VerificationMeta(
    'mirrorsJson',
  );
  @override
  late final GeneratedColumn<String> mirrorsJson = GeneratedColumn<String>(
    'mirrors_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('preset'),
  );
  static const VerificationMeta _authConfigJsonMeta = const VerificationMeta(
    'authConfigJson',
  );
  @override
  late final GeneratedColumn<String> authConfigJson = GeneratedColumn<String>(
    'auth_config_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ru'),
  );
  static const VerificationMeta _categoriesJsonMeta = const VerificationMeta(
    'categoriesJson',
  );
  @override
  late final GeneratedColumn<String> categoriesJson = GeneratedColumn<String>(
    'categories_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _rateLimitMsMeta = const VerificationMeta(
    'rateLimitMs',
  );
  @override
  late final GeneratedColumn<int> rateLimitMs = GeneratedColumn<int>(
    'rate_limit_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(500),
  );
  static const VerificationMeta _timeoutMsMeta = const VerificationMeta(
    'timeoutMs',
  );
  @override
  late final GeneratedColumn<int> timeoutMs = GeneratedColumn<int>(
    'timeout_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10000),
  );
  static const VerificationMeta _searchUrlTemplateMeta = const VerificationMeta(
    'searchUrlTemplate',
  );
  @override
  late final GeneratedColumn<String> searchUrlTemplate =
      GeneratedColumn<String>(
        'search_url_template',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _selectorsJsonMeta = const VerificationMeta(
    'selectorsJson',
  );
  @override
  late final GeneratedColumn<String> selectorsJson = GeneratedColumn<String>(
    'selectors_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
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
    name,
    baseUrl,
    mirrorsJson,
    type,
    authConfigJson,
    isEnabled,
    priority,
    language,
    categoriesJson,
    rateLimitMs,
    timeoutMs,
    searchUrlTemplate,
    selectorsJson,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracker_configs';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackerConfigRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('base_url')) {
      context.handle(
        _baseUrlMeta,
        baseUrl.isAcceptableOrUnknown(data['base_url']!, _baseUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_baseUrlMeta);
    }
    if (data.containsKey('mirrors_json')) {
      context.handle(
        _mirrorsJsonMeta,
        mirrorsJson.isAcceptableOrUnknown(
          data['mirrors_json']!,
          _mirrorsJsonMeta,
        ),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('auth_config_json')) {
      context.handle(
        _authConfigJsonMeta,
        authConfigJson.isAcceptableOrUnknown(
          data['auth_config_json']!,
          _authConfigJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('categories_json')) {
      context.handle(
        _categoriesJsonMeta,
        categoriesJson.isAcceptableOrUnknown(
          data['categories_json']!,
          _categoriesJsonMeta,
        ),
      );
    }
    if (data.containsKey('rate_limit_ms')) {
      context.handle(
        _rateLimitMsMeta,
        rateLimitMs.isAcceptableOrUnknown(
          data['rate_limit_ms']!,
          _rateLimitMsMeta,
        ),
      );
    }
    if (data.containsKey('timeout_ms')) {
      context.handle(
        _timeoutMsMeta,
        timeoutMs.isAcceptableOrUnknown(data['timeout_ms']!, _timeoutMsMeta),
      );
    }
    if (data.containsKey('search_url_template')) {
      context.handle(
        _searchUrlTemplateMeta,
        searchUrlTemplate.isAcceptableOrUnknown(
          data['search_url_template']!,
          _searchUrlTemplateMeta,
        ),
      );
    }
    if (data.containsKey('selectors_json')) {
      context.handle(
        _selectorsJsonMeta,
        selectorsJson.isAcceptableOrUnknown(
          data['selectors_json']!,
          _selectorsJsonMeta,
        ),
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
  TrackerConfigRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackerConfigRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      baseUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_url'],
      )!,
      mirrorsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mirrors_json'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      authConfigJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}auth_config_json'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      categoriesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categories_json'],
      )!,
      rateLimitMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rate_limit_ms'],
      )!,
      timeoutMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timeout_ms'],
      )!,
      searchUrlTemplate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_url_template'],
      ),
      selectorsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selectors_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TrackerConfigsTable createAlias(String alias) {
    return $TrackerConfigsTable(attachedDatabase, alias);
  }
}

class TrackerConfigRow extends DataClass
    implements Insertable<TrackerConfigRow> {
  final String id;
  final String name;
  final String baseUrl;
  final String mirrorsJson;
  final String type;
  final String authConfigJson;
  final bool isEnabled;
  final int priority;
  final String language;
  final String categoriesJson;
  final int rateLimitMs;
  final int timeoutMs;
  final String? searchUrlTemplate;
  final String selectorsJson;
  final DateTime updatedAt;
  const TrackerConfigRow({
    required this.id,
    required this.name,
    required this.baseUrl,
    required this.mirrorsJson,
    required this.type,
    required this.authConfigJson,
    required this.isEnabled,
    required this.priority,
    required this.language,
    required this.categoriesJson,
    required this.rateLimitMs,
    required this.timeoutMs,
    this.searchUrlTemplate,
    required this.selectorsJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['base_url'] = Variable<String>(baseUrl);
    map['mirrors_json'] = Variable<String>(mirrorsJson);
    map['type'] = Variable<String>(type);
    map['auth_config_json'] = Variable<String>(authConfigJson);
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['priority'] = Variable<int>(priority);
    map['language'] = Variable<String>(language);
    map['categories_json'] = Variable<String>(categoriesJson);
    map['rate_limit_ms'] = Variable<int>(rateLimitMs);
    map['timeout_ms'] = Variable<int>(timeoutMs);
    if (!nullToAbsent || searchUrlTemplate != null) {
      map['search_url_template'] = Variable<String>(searchUrlTemplate);
    }
    map['selectors_json'] = Variable<String>(selectorsJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  TrackerConfigsCompanion toCompanion(bool nullToAbsent) {
    return TrackerConfigsCompanion(
      id: Value(id),
      name: Value(name),
      baseUrl: Value(baseUrl),
      mirrorsJson: Value(mirrorsJson),
      type: Value(type),
      authConfigJson: Value(authConfigJson),
      isEnabled: Value(isEnabled),
      priority: Value(priority),
      language: Value(language),
      categoriesJson: Value(categoriesJson),
      rateLimitMs: Value(rateLimitMs),
      timeoutMs: Value(timeoutMs),
      searchUrlTemplate: searchUrlTemplate == null && nullToAbsent
          ? const Value.absent()
          : Value(searchUrlTemplate),
      selectorsJson: Value(selectorsJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory TrackerConfigRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackerConfigRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      baseUrl: serializer.fromJson<String>(json['baseUrl']),
      mirrorsJson: serializer.fromJson<String>(json['mirrorsJson']),
      type: serializer.fromJson<String>(json['type']),
      authConfigJson: serializer.fromJson<String>(json['authConfigJson']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      priority: serializer.fromJson<int>(json['priority']),
      language: serializer.fromJson<String>(json['language']),
      categoriesJson: serializer.fromJson<String>(json['categoriesJson']),
      rateLimitMs: serializer.fromJson<int>(json['rateLimitMs']),
      timeoutMs: serializer.fromJson<int>(json['timeoutMs']),
      searchUrlTemplate: serializer.fromJson<String?>(
        json['searchUrlTemplate'],
      ),
      selectorsJson: serializer.fromJson<String>(json['selectorsJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'baseUrl': serializer.toJson<String>(baseUrl),
      'mirrorsJson': serializer.toJson<String>(mirrorsJson),
      'type': serializer.toJson<String>(type),
      'authConfigJson': serializer.toJson<String>(authConfigJson),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'priority': serializer.toJson<int>(priority),
      'language': serializer.toJson<String>(language),
      'categoriesJson': serializer.toJson<String>(categoriesJson),
      'rateLimitMs': serializer.toJson<int>(rateLimitMs),
      'timeoutMs': serializer.toJson<int>(timeoutMs),
      'searchUrlTemplate': serializer.toJson<String?>(searchUrlTemplate),
      'selectorsJson': serializer.toJson<String>(selectorsJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  TrackerConfigRow copyWith({
    String? id,
    String? name,
    String? baseUrl,
    String? mirrorsJson,
    String? type,
    String? authConfigJson,
    bool? isEnabled,
    int? priority,
    String? language,
    String? categoriesJson,
    int? rateLimitMs,
    int? timeoutMs,
    Value<String?> searchUrlTemplate = const Value.absent(),
    String? selectorsJson,
    DateTime? updatedAt,
  }) => TrackerConfigRow(
    id: id ?? this.id,
    name: name ?? this.name,
    baseUrl: baseUrl ?? this.baseUrl,
    mirrorsJson: mirrorsJson ?? this.mirrorsJson,
    type: type ?? this.type,
    authConfigJson: authConfigJson ?? this.authConfigJson,
    isEnabled: isEnabled ?? this.isEnabled,
    priority: priority ?? this.priority,
    language: language ?? this.language,
    categoriesJson: categoriesJson ?? this.categoriesJson,
    rateLimitMs: rateLimitMs ?? this.rateLimitMs,
    timeoutMs: timeoutMs ?? this.timeoutMs,
    searchUrlTemplate: searchUrlTemplate.present
        ? searchUrlTemplate.value
        : this.searchUrlTemplate,
    selectorsJson: selectorsJson ?? this.selectorsJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TrackerConfigRow copyWithCompanion(TrackerConfigsCompanion data) {
    return TrackerConfigRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      baseUrl: data.baseUrl.present ? data.baseUrl.value : this.baseUrl,
      mirrorsJson: data.mirrorsJson.present
          ? data.mirrorsJson.value
          : this.mirrorsJson,
      type: data.type.present ? data.type.value : this.type,
      authConfigJson: data.authConfigJson.present
          ? data.authConfigJson.value
          : this.authConfigJson,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      priority: data.priority.present ? data.priority.value : this.priority,
      language: data.language.present ? data.language.value : this.language,
      categoriesJson: data.categoriesJson.present
          ? data.categoriesJson.value
          : this.categoriesJson,
      rateLimitMs: data.rateLimitMs.present
          ? data.rateLimitMs.value
          : this.rateLimitMs,
      timeoutMs: data.timeoutMs.present ? data.timeoutMs.value : this.timeoutMs,
      searchUrlTemplate: data.searchUrlTemplate.present
          ? data.searchUrlTemplate.value
          : this.searchUrlTemplate,
      selectorsJson: data.selectorsJson.present
          ? data.selectorsJson.value
          : this.selectorsJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackerConfigRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('mirrorsJson: $mirrorsJson, ')
          ..write('type: $type, ')
          ..write('authConfigJson: $authConfigJson, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('priority: $priority, ')
          ..write('language: $language, ')
          ..write('categoriesJson: $categoriesJson, ')
          ..write('rateLimitMs: $rateLimitMs, ')
          ..write('timeoutMs: $timeoutMs, ')
          ..write('searchUrlTemplate: $searchUrlTemplate, ')
          ..write('selectorsJson: $selectorsJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    baseUrl,
    mirrorsJson,
    type,
    authConfigJson,
    isEnabled,
    priority,
    language,
    categoriesJson,
    rateLimitMs,
    timeoutMs,
    searchUrlTemplate,
    selectorsJson,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackerConfigRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.baseUrl == this.baseUrl &&
          other.mirrorsJson == this.mirrorsJson &&
          other.type == this.type &&
          other.authConfigJson == this.authConfigJson &&
          other.isEnabled == this.isEnabled &&
          other.priority == this.priority &&
          other.language == this.language &&
          other.categoriesJson == this.categoriesJson &&
          other.rateLimitMs == this.rateLimitMs &&
          other.timeoutMs == this.timeoutMs &&
          other.searchUrlTemplate == this.searchUrlTemplate &&
          other.selectorsJson == this.selectorsJson &&
          other.updatedAt == this.updatedAt);
}

class TrackerConfigsCompanion extends UpdateCompanion<TrackerConfigRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> baseUrl;
  final Value<String> mirrorsJson;
  final Value<String> type;
  final Value<String> authConfigJson;
  final Value<bool> isEnabled;
  final Value<int> priority;
  final Value<String> language;
  final Value<String> categoriesJson;
  final Value<int> rateLimitMs;
  final Value<int> timeoutMs;
  final Value<String?> searchUrlTemplate;
  final Value<String> selectorsJson;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const TrackerConfigsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.baseUrl = const Value.absent(),
    this.mirrorsJson = const Value.absent(),
    this.type = const Value.absent(),
    this.authConfigJson = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.priority = const Value.absent(),
    this.language = const Value.absent(),
    this.categoriesJson = const Value.absent(),
    this.rateLimitMs = const Value.absent(),
    this.timeoutMs = const Value.absent(),
    this.searchUrlTemplate = const Value.absent(),
    this.selectorsJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackerConfigsCompanion.insert({
    required String id,
    required String name,
    required String baseUrl,
    this.mirrorsJson = const Value.absent(),
    this.type = const Value.absent(),
    this.authConfigJson = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.priority = const Value.absent(),
    this.language = const Value.absent(),
    this.categoriesJson = const Value.absent(),
    this.rateLimitMs = const Value.absent(),
    this.timeoutMs = const Value.absent(),
    this.searchUrlTemplate = const Value.absent(),
    this.selectorsJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       baseUrl = Value(baseUrl);
  static Insertable<TrackerConfigRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? baseUrl,
    Expression<String>? mirrorsJson,
    Expression<String>? type,
    Expression<String>? authConfigJson,
    Expression<bool>? isEnabled,
    Expression<int>? priority,
    Expression<String>? language,
    Expression<String>? categoriesJson,
    Expression<int>? rateLimitMs,
    Expression<int>? timeoutMs,
    Expression<String>? searchUrlTemplate,
    Expression<String>? selectorsJson,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (baseUrl != null) 'base_url': baseUrl,
      if (mirrorsJson != null) 'mirrors_json': mirrorsJson,
      if (type != null) 'type': type,
      if (authConfigJson != null) 'auth_config_json': authConfigJson,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (priority != null) 'priority': priority,
      if (language != null) 'language': language,
      if (categoriesJson != null) 'categories_json': categoriesJson,
      if (rateLimitMs != null) 'rate_limit_ms': rateLimitMs,
      if (timeoutMs != null) 'timeout_ms': timeoutMs,
      if (searchUrlTemplate != null) 'search_url_template': searchUrlTemplate,
      if (selectorsJson != null) 'selectors_json': selectorsJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackerConfigsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? baseUrl,
    Value<String>? mirrorsJson,
    Value<String>? type,
    Value<String>? authConfigJson,
    Value<bool>? isEnabled,
    Value<int>? priority,
    Value<String>? language,
    Value<String>? categoriesJson,
    Value<int>? rateLimitMs,
    Value<int>? timeoutMs,
    Value<String?>? searchUrlTemplate,
    Value<String>? selectorsJson,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return TrackerConfigsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      baseUrl: baseUrl ?? this.baseUrl,
      mirrorsJson: mirrorsJson ?? this.mirrorsJson,
      type: type ?? this.type,
      authConfigJson: authConfigJson ?? this.authConfigJson,
      isEnabled: isEnabled ?? this.isEnabled,
      priority: priority ?? this.priority,
      language: language ?? this.language,
      categoriesJson: categoriesJson ?? this.categoriesJson,
      rateLimitMs: rateLimitMs ?? this.rateLimitMs,
      timeoutMs: timeoutMs ?? this.timeoutMs,
      searchUrlTemplate: searchUrlTemplate ?? this.searchUrlTemplate,
      selectorsJson: selectorsJson ?? this.selectorsJson,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (baseUrl.present) {
      map['base_url'] = Variable<String>(baseUrl.value);
    }
    if (mirrorsJson.present) {
      map['mirrors_json'] = Variable<String>(mirrorsJson.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (authConfigJson.present) {
      map['auth_config_json'] = Variable<String>(authConfigJson.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (categoriesJson.present) {
      map['categories_json'] = Variable<String>(categoriesJson.value);
    }
    if (rateLimitMs.present) {
      map['rate_limit_ms'] = Variable<int>(rateLimitMs.value);
    }
    if (timeoutMs.present) {
      map['timeout_ms'] = Variable<int>(timeoutMs.value);
    }
    if (searchUrlTemplate.present) {
      map['search_url_template'] = Variable<String>(searchUrlTemplate.value);
    }
    if (selectorsJson.present) {
      map['selectors_json'] = Variable<String>(selectorsJson.value);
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
    return (StringBuffer('TrackerConfigsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('mirrorsJson: $mirrorsJson, ')
          ..write('type: $type, ')
          ..write('authConfigJson: $authConfigJson, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('priority: $priority, ')
          ..write('language: $language, ')
          ..write('categoriesJson: $categoriesJson, ')
          ..write('rateLimitMs: $rateLimitMs, ')
          ..write('timeoutMs: $timeoutMs, ')
          ..write('searchUrlTemplate: $searchUrlTemplate, ')
          ..write('selectorsJson: $selectorsJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SearchHistoryEntriesTable extends SearchHistoryEntries
    with TableInfo<$SearchHistoryEntriesTable, SearchHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SearchHistoryEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _queryMeta = const VerificationMeta('query');
  @override
  late final GeneratedColumn<String> query = GeneratedColumn<String>(
    'query',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackerIdMeta = const VerificationMeta(
    'trackerId',
  );
  @override
  late final GeneratedColumn<String> trackerId = GeneratedColumn<String>(
    'tracker_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _searchedAtMeta = const VerificationMeta(
    'searchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> searchedAt = GeneratedColumn<DateTime>(
    'searched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, query, trackerId, searchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'search_history_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SearchHistoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('query')) {
      context.handle(
        _queryMeta,
        query.isAcceptableOrUnknown(data['query']!, _queryMeta),
      );
    } else if (isInserting) {
      context.missing(_queryMeta);
    }
    if (data.containsKey('tracker_id')) {
      context.handle(
        _trackerIdMeta,
        trackerId.isAcceptableOrUnknown(data['tracker_id']!, _trackerIdMeta),
      );
    }
    if (data.containsKey('searched_at')) {
      context.handle(
        _searchedAtMeta,
        searchedAt.isAcceptableOrUnknown(data['searched_at']!, _searchedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SearchHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SearchHistoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      query: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}query'],
      )!,
      trackerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tracker_id'],
      ),
      searchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}searched_at'],
      )!,
    );
  }

  @override
  $SearchHistoryEntriesTable createAlias(String alias) {
    return $SearchHistoryEntriesTable(attachedDatabase, alias);
  }
}

class SearchHistoryRow extends DataClass
    implements Insertable<SearchHistoryRow> {
  final int id;
  final String query;
  final String? trackerId;
  final DateTime searchedAt;
  const SearchHistoryRow({
    required this.id,
    required this.query,
    this.trackerId,
    required this.searchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['query'] = Variable<String>(query);
    if (!nullToAbsent || trackerId != null) {
      map['tracker_id'] = Variable<String>(trackerId);
    }
    map['searched_at'] = Variable<DateTime>(searchedAt);
    return map;
  }

  SearchHistoryEntriesCompanion toCompanion(bool nullToAbsent) {
    return SearchHistoryEntriesCompanion(
      id: Value(id),
      query: Value(query),
      trackerId: trackerId == null && nullToAbsent
          ? const Value.absent()
          : Value(trackerId),
      searchedAt: Value(searchedAt),
    );
  }

  factory SearchHistoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SearchHistoryRow(
      id: serializer.fromJson<int>(json['id']),
      query: serializer.fromJson<String>(json['query']),
      trackerId: serializer.fromJson<String?>(json['trackerId']),
      searchedAt: serializer.fromJson<DateTime>(json['searchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'query': serializer.toJson<String>(query),
      'trackerId': serializer.toJson<String?>(trackerId),
      'searchedAt': serializer.toJson<DateTime>(searchedAt),
    };
  }

  SearchHistoryRow copyWith({
    int? id,
    String? query,
    Value<String?> trackerId = const Value.absent(),
    DateTime? searchedAt,
  }) => SearchHistoryRow(
    id: id ?? this.id,
    query: query ?? this.query,
    trackerId: trackerId.present ? trackerId.value : this.trackerId,
    searchedAt: searchedAt ?? this.searchedAt,
  );
  SearchHistoryRow copyWithCompanion(SearchHistoryEntriesCompanion data) {
    return SearchHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      query: data.query.present ? data.query.value : this.query,
      trackerId: data.trackerId.present ? data.trackerId.value : this.trackerId,
      searchedAt: data.searchedAt.present
          ? data.searchedAt.value
          : this.searchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SearchHistoryRow(')
          ..write('id: $id, ')
          ..write('query: $query, ')
          ..write('trackerId: $trackerId, ')
          ..write('searchedAt: $searchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, query, trackerId, searchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SearchHistoryRow &&
          other.id == this.id &&
          other.query == this.query &&
          other.trackerId == this.trackerId &&
          other.searchedAt == this.searchedAt);
}

class SearchHistoryEntriesCompanion extends UpdateCompanion<SearchHistoryRow> {
  final Value<int> id;
  final Value<String> query;
  final Value<String?> trackerId;
  final Value<DateTime> searchedAt;
  const SearchHistoryEntriesCompanion({
    this.id = const Value.absent(),
    this.query = const Value.absent(),
    this.trackerId = const Value.absent(),
    this.searchedAt = const Value.absent(),
  });
  SearchHistoryEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String query,
    this.trackerId = const Value.absent(),
    this.searchedAt = const Value.absent(),
  }) : query = Value(query);
  static Insertable<SearchHistoryRow> custom({
    Expression<int>? id,
    Expression<String>? query,
    Expression<String>? trackerId,
    Expression<DateTime>? searchedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (query != null) 'query': query,
      if (trackerId != null) 'tracker_id': trackerId,
      if (searchedAt != null) 'searched_at': searchedAt,
    });
  }

  SearchHistoryEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? query,
    Value<String?>? trackerId,
    Value<DateTime>? searchedAt,
  }) {
    return SearchHistoryEntriesCompanion(
      id: id ?? this.id,
      query: query ?? this.query,
      trackerId: trackerId ?? this.trackerId,
      searchedAt: searchedAt ?? this.searchedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (query.present) {
      map['query'] = Variable<String>(query.value);
    }
    if (trackerId.present) {
      map['tracker_id'] = Variable<String>(trackerId.value);
    }
    if (searchedAt.present) {
      map['searched_at'] = Variable<DateTime>(searchedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SearchHistoryEntriesCompanion(')
          ..write('id: $id, ')
          ..write('query: $query, ')
          ..write('trackerId: $trackerId, ')
          ..write('searchedAt: $searchedAt')
          ..write(')'))
        .toString();
  }
}

class $WatchProgressEntriesTable extends WatchProgressEntries
    with TableInfo<$WatchProgressEntriesTable, WatchProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WatchProgressEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<String> mediaId = GeneratedColumn<String>(
    'media_id',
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
  static const VerificationMeta _posterUrlMeta = const VerificationMeta(
    'posterUrl',
  );
  @override
  late final GeneratedColumn<String> posterUrl = GeneratedColumn<String>(
    'poster_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _torrentIdMeta = const VerificationMeta(
    'torrentId',
  );
  @override
  late final GeneratedColumn<String> torrentId = GeneratedColumn<String>(
    'torrent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileIndexMeta = const VerificationMeta(
    'fileIndex',
  );
  @override
  late final GeneratedColumn<int> fileIndex = GeneratedColumn<int>(
    'file_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionSecondsMeta = const VerificationMeta(
    'positionSeconds',
  );
  @override
  late final GeneratedColumn<int> positionSeconds = GeneratedColumn<int>(
    'position_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _seasonMeta = const VerificationMeta('season');
  @override
  late final GeneratedColumn<int> season = GeneratedColumn<int>(
    'season',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _episodeMeta = const VerificationMeta(
    'episode',
  );
  @override
  late final GeneratedColumn<int> episode = GeneratedColumn<int>(
    'episode',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
    mediaId,
    title,
    posterUrl,
    torrentId,
    fileIndex,
    fileName,
    positionSeconds,
    durationSeconds,
    season,
    episode,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'watch_progress_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<WatchProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('poster_url')) {
      context.handle(
        _posterUrlMeta,
        posterUrl.isAcceptableOrUnknown(data['poster_url']!, _posterUrlMeta),
      );
    }
    if (data.containsKey('torrent_id')) {
      context.handle(
        _torrentIdMeta,
        torrentId.isAcceptableOrUnknown(data['torrent_id']!, _torrentIdMeta),
      );
    }
    if (data.containsKey('file_index')) {
      context.handle(
        _fileIndexMeta,
        fileIndex.isAcceptableOrUnknown(data['file_index']!, _fileIndexMeta),
      );
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    }
    if (data.containsKey('position_seconds')) {
      context.handle(
        _positionSecondsMeta,
        positionSeconds.isAcceptableOrUnknown(
          data['position_seconds']!,
          _positionSecondsMeta,
        ),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('season')) {
      context.handle(
        _seasonMeta,
        season.isAcceptableOrUnknown(data['season']!, _seasonMeta),
      );
    }
    if (data.containsKey('episode')) {
      context.handle(
        _episodeMeta,
        episode.isAcceptableOrUnknown(data['episode']!, _episodeMeta),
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
  Set<GeneratedColumn> get $primaryKey => {mediaId};
  @override
  WatchProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WatchProgressRow(
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      posterUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poster_url'],
      ),
      torrentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}torrent_id'],
      ),
      fileIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_index'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      ),
      positionSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position_seconds'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      season: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}season'],
      ),
      episode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}episode'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WatchProgressEntriesTable createAlias(String alias) {
    return $WatchProgressEntriesTable(attachedDatabase, alias);
  }
}

class WatchProgressRow extends DataClass
    implements Insertable<WatchProgressRow> {
  final String mediaId;
  final String title;
  final String? posterUrl;
  final String? torrentId;
  final int fileIndex;
  final String? fileName;
  final int positionSeconds;
  final int durationSeconds;
  final int? season;
  final int? episode;
  final DateTime updatedAt;
  const WatchProgressRow({
    required this.mediaId,
    required this.title,
    this.posterUrl,
    this.torrentId,
    required this.fileIndex,
    this.fileName,
    required this.positionSeconds,
    required this.durationSeconds,
    this.season,
    this.episode,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['media_id'] = Variable<String>(mediaId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || posterUrl != null) {
      map['poster_url'] = Variable<String>(posterUrl);
    }
    if (!nullToAbsent || torrentId != null) {
      map['torrent_id'] = Variable<String>(torrentId);
    }
    map['file_index'] = Variable<int>(fileIndex);
    if (!nullToAbsent || fileName != null) {
      map['file_name'] = Variable<String>(fileName);
    }
    map['position_seconds'] = Variable<int>(positionSeconds);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    if (!nullToAbsent || season != null) {
      map['season'] = Variable<int>(season);
    }
    if (!nullToAbsent || episode != null) {
      map['episode'] = Variable<int>(episode);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WatchProgressEntriesCompanion toCompanion(bool nullToAbsent) {
    return WatchProgressEntriesCompanion(
      mediaId: Value(mediaId),
      title: Value(title),
      posterUrl: posterUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(posterUrl),
      torrentId: torrentId == null && nullToAbsent
          ? const Value.absent()
          : Value(torrentId),
      fileIndex: Value(fileIndex),
      fileName: fileName == null && nullToAbsent
          ? const Value.absent()
          : Value(fileName),
      positionSeconds: Value(positionSeconds),
      durationSeconds: Value(durationSeconds),
      season: season == null && nullToAbsent
          ? const Value.absent()
          : Value(season),
      episode: episode == null && nullToAbsent
          ? const Value.absent()
          : Value(episode),
      updatedAt: Value(updatedAt),
    );
  }

  factory WatchProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WatchProgressRow(
      mediaId: serializer.fromJson<String>(json['mediaId']),
      title: serializer.fromJson<String>(json['title']),
      posterUrl: serializer.fromJson<String?>(json['posterUrl']),
      torrentId: serializer.fromJson<String?>(json['torrentId']),
      fileIndex: serializer.fromJson<int>(json['fileIndex']),
      fileName: serializer.fromJson<String?>(json['fileName']),
      positionSeconds: serializer.fromJson<int>(json['positionSeconds']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      season: serializer.fromJson<int?>(json['season']),
      episode: serializer.fromJson<int?>(json['episode']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mediaId': serializer.toJson<String>(mediaId),
      'title': serializer.toJson<String>(title),
      'posterUrl': serializer.toJson<String?>(posterUrl),
      'torrentId': serializer.toJson<String?>(torrentId),
      'fileIndex': serializer.toJson<int>(fileIndex),
      'fileName': serializer.toJson<String?>(fileName),
      'positionSeconds': serializer.toJson<int>(positionSeconds),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'season': serializer.toJson<int?>(season),
      'episode': serializer.toJson<int?>(episode),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WatchProgressRow copyWith({
    String? mediaId,
    String? title,
    Value<String?> posterUrl = const Value.absent(),
    Value<String?> torrentId = const Value.absent(),
    int? fileIndex,
    Value<String?> fileName = const Value.absent(),
    int? positionSeconds,
    int? durationSeconds,
    Value<int?> season = const Value.absent(),
    Value<int?> episode = const Value.absent(),
    DateTime? updatedAt,
  }) => WatchProgressRow(
    mediaId: mediaId ?? this.mediaId,
    title: title ?? this.title,
    posterUrl: posterUrl.present ? posterUrl.value : this.posterUrl,
    torrentId: torrentId.present ? torrentId.value : this.torrentId,
    fileIndex: fileIndex ?? this.fileIndex,
    fileName: fileName.present ? fileName.value : this.fileName,
    positionSeconds: positionSeconds ?? this.positionSeconds,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    season: season.present ? season.value : this.season,
    episode: episode.present ? episode.value : this.episode,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WatchProgressRow copyWithCompanion(WatchProgressEntriesCompanion data) {
    return WatchProgressRow(
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      title: data.title.present ? data.title.value : this.title,
      posterUrl: data.posterUrl.present ? data.posterUrl.value : this.posterUrl,
      torrentId: data.torrentId.present ? data.torrentId.value : this.torrentId,
      fileIndex: data.fileIndex.present ? data.fileIndex.value : this.fileIndex,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      positionSeconds: data.positionSeconds.present
          ? data.positionSeconds.value
          : this.positionSeconds,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      season: data.season.present ? data.season.value : this.season,
      episode: data.episode.present ? data.episode.value : this.episode,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WatchProgressRow(')
          ..write('mediaId: $mediaId, ')
          ..write('title: $title, ')
          ..write('posterUrl: $posterUrl, ')
          ..write('torrentId: $torrentId, ')
          ..write('fileIndex: $fileIndex, ')
          ..write('fileName: $fileName, ')
          ..write('positionSeconds: $positionSeconds, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('season: $season, ')
          ..write('episode: $episode, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    mediaId,
    title,
    posterUrl,
    torrentId,
    fileIndex,
    fileName,
    positionSeconds,
    durationSeconds,
    season,
    episode,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WatchProgressRow &&
          other.mediaId == this.mediaId &&
          other.title == this.title &&
          other.posterUrl == this.posterUrl &&
          other.torrentId == this.torrentId &&
          other.fileIndex == this.fileIndex &&
          other.fileName == this.fileName &&
          other.positionSeconds == this.positionSeconds &&
          other.durationSeconds == this.durationSeconds &&
          other.season == this.season &&
          other.episode == this.episode &&
          other.updatedAt == this.updatedAt);
}

class WatchProgressEntriesCompanion extends UpdateCompanion<WatchProgressRow> {
  final Value<String> mediaId;
  final Value<String> title;
  final Value<String?> posterUrl;
  final Value<String?> torrentId;
  final Value<int> fileIndex;
  final Value<String?> fileName;
  final Value<int> positionSeconds;
  final Value<int> durationSeconds;
  final Value<int?> season;
  final Value<int?> episode;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WatchProgressEntriesCompanion({
    this.mediaId = const Value.absent(),
    this.title = const Value.absent(),
    this.posterUrl = const Value.absent(),
    this.torrentId = const Value.absent(),
    this.fileIndex = const Value.absent(),
    this.fileName = const Value.absent(),
    this.positionSeconds = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.season = const Value.absent(),
    this.episode = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WatchProgressEntriesCompanion.insert({
    required String mediaId,
    required String title,
    this.posterUrl = const Value.absent(),
    this.torrentId = const Value.absent(),
    this.fileIndex = const Value.absent(),
    this.fileName = const Value.absent(),
    this.positionSeconds = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.season = const Value.absent(),
    this.episode = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : mediaId = Value(mediaId),
       title = Value(title);
  static Insertable<WatchProgressRow> custom({
    Expression<String>? mediaId,
    Expression<String>? title,
    Expression<String>? posterUrl,
    Expression<String>? torrentId,
    Expression<int>? fileIndex,
    Expression<String>? fileName,
    Expression<int>? positionSeconds,
    Expression<int>? durationSeconds,
    Expression<int>? season,
    Expression<int>? episode,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (mediaId != null) 'media_id': mediaId,
      if (title != null) 'title': title,
      if (posterUrl != null) 'poster_url': posterUrl,
      if (torrentId != null) 'torrent_id': torrentId,
      if (fileIndex != null) 'file_index': fileIndex,
      if (fileName != null) 'file_name': fileName,
      if (positionSeconds != null) 'position_seconds': positionSeconds,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (season != null) 'season': season,
      if (episode != null) 'episode': episode,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WatchProgressEntriesCompanion copyWith({
    Value<String>? mediaId,
    Value<String>? title,
    Value<String?>? posterUrl,
    Value<String?>? torrentId,
    Value<int>? fileIndex,
    Value<String?>? fileName,
    Value<int>? positionSeconds,
    Value<int>? durationSeconds,
    Value<int?>? season,
    Value<int?>? episode,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WatchProgressEntriesCompanion(
      mediaId: mediaId ?? this.mediaId,
      title: title ?? this.title,
      posterUrl: posterUrl ?? this.posterUrl,
      torrentId: torrentId ?? this.torrentId,
      fileIndex: fileIndex ?? this.fileIndex,
      fileName: fileName ?? this.fileName,
      positionSeconds: positionSeconds ?? this.positionSeconds,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      season: season ?? this.season,
      episode: episode ?? this.episode,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mediaId.present) {
      map['media_id'] = Variable<String>(mediaId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (posterUrl.present) {
      map['poster_url'] = Variable<String>(posterUrl.value);
    }
    if (torrentId.present) {
      map['torrent_id'] = Variable<String>(torrentId.value);
    }
    if (fileIndex.present) {
      map['file_index'] = Variable<int>(fileIndex.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (positionSeconds.present) {
      map['position_seconds'] = Variable<int>(positionSeconds.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (season.present) {
      map['season'] = Variable<int>(season.value);
    }
    if (episode.present) {
      map['episode'] = Variable<int>(episode.value);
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
    return (StringBuffer('WatchProgressEntriesCompanion(')
          ..write('mediaId: $mediaId, ')
          ..write('title: $title, ')
          ..write('posterUrl: $posterUrl, ')
          ..write('torrentId: $torrentId, ')
          ..write('fileIndex: $fileIndex, ')
          ..write('fileName: $fileName, ')
          ..write('positionSeconds: $positionSeconds, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('season: $season, ')
          ..write('episode: $episode, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FavoriteEntriesTable extends FavoriteEntries
    with TableInfo<$FavoriteEntriesTable, FavoriteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoriteEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<String> mediaId = GeneratedColumn<String>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaJsonMeta = const VerificationMeta(
    'mediaJson',
  );
  @override
  late final GeneratedColumn<String> mediaJson = GeneratedColumn<String>(
    'media_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [mediaId, mediaJson, addedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorite_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<FavoriteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('media_json')) {
      context.handle(
        _mediaJsonMeta,
        mediaJson.isAcceptableOrUnknown(data['media_json']!, _mediaJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaJsonMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mediaId};
  @override
  FavoriteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FavoriteRow(
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_id'],
      )!,
      mediaJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_json'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $FavoriteEntriesTable createAlias(String alias) {
    return $FavoriteEntriesTable(attachedDatabase, alias);
  }
}

class FavoriteRow extends DataClass implements Insertable<FavoriteRow> {
  final String mediaId;
  final String mediaJson;
  final DateTime addedAt;
  const FavoriteRow({
    required this.mediaId,
    required this.mediaJson,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['media_id'] = Variable<String>(mediaId);
    map['media_json'] = Variable<String>(mediaJson);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  FavoriteEntriesCompanion toCompanion(bool nullToAbsent) {
    return FavoriteEntriesCompanion(
      mediaId: Value(mediaId),
      mediaJson: Value(mediaJson),
      addedAt: Value(addedAt),
    );
  }

  factory FavoriteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FavoriteRow(
      mediaId: serializer.fromJson<String>(json['mediaId']),
      mediaJson: serializer.fromJson<String>(json['mediaJson']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mediaId': serializer.toJson<String>(mediaId),
      'mediaJson': serializer.toJson<String>(mediaJson),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  FavoriteRow copyWith({
    String? mediaId,
    String? mediaJson,
    DateTime? addedAt,
  }) => FavoriteRow(
    mediaId: mediaId ?? this.mediaId,
    mediaJson: mediaJson ?? this.mediaJson,
    addedAt: addedAt ?? this.addedAt,
  );
  FavoriteRow copyWithCompanion(FavoriteEntriesCompanion data) {
    return FavoriteRow(
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      mediaJson: data.mediaJson.present ? data.mediaJson.value : this.mediaJson,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteRow(')
          ..write('mediaId: $mediaId, ')
          ..write('mediaJson: $mediaJson, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(mediaId, mediaJson, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FavoriteRow &&
          other.mediaId == this.mediaId &&
          other.mediaJson == this.mediaJson &&
          other.addedAt == this.addedAt);
}

class FavoriteEntriesCompanion extends UpdateCompanion<FavoriteRow> {
  final Value<String> mediaId;
  final Value<String> mediaJson;
  final Value<DateTime> addedAt;
  final Value<int> rowid;
  const FavoriteEntriesCompanion({
    this.mediaId = const Value.absent(),
    this.mediaJson = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FavoriteEntriesCompanion.insert({
    required String mediaId,
    required String mediaJson,
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : mediaId = Value(mediaId),
       mediaJson = Value(mediaJson);
  static Insertable<FavoriteRow> custom({
    Expression<String>? mediaId,
    Expression<String>? mediaJson,
    Expression<DateTime>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (mediaId != null) 'media_id': mediaId,
      if (mediaJson != null) 'media_json': mediaJson,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FavoriteEntriesCompanion copyWith({
    Value<String>? mediaId,
    Value<String>? mediaJson,
    Value<DateTime>? addedAt,
    Value<int>? rowid,
  }) {
    return FavoriteEntriesCompanion(
      mediaId: mediaId ?? this.mediaId,
      mediaJson: mediaJson ?? this.mediaJson,
      addedAt: addedAt ?? this.addedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mediaId.present) {
      map['media_id'] = Variable<String>(mediaId.value);
    }
    if (mediaJson.present) {
      map['media_json'] = Variable<String>(mediaJson.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteEntriesCompanion(')
          ..write('mediaId: $mediaId, ')
          ..write('mediaJson: $mediaJson, ')
          ..write('addedAt: $addedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsEntriesTable extends AppSettingsEntries
    with TableInfo<$AppSettingsEntriesTable, AppSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _settingsJsonMeta = const VerificationMeta(
    'settingsJson',
  );
  @override
  late final GeneratedColumn<String> settingsJson = GeneratedColumn<String>(
    'settings_json',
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
  List<GeneratedColumn> get $columns => [id, settingsJson, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('settings_json')) {
      context.handle(
        _settingsJsonMeta,
        settingsJson.isAcceptableOrUnknown(
          data['settings_json']!,
          _settingsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_settingsJsonMeta);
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
  AppSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      settingsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}settings_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppSettingsEntriesTable createAlias(String alias) {
    return $AppSettingsEntriesTable(attachedDatabase, alias);
  }
}

class AppSettingsRow extends DataClass implements Insertable<AppSettingsRow> {
  final int id;
  final String settingsJson;
  final DateTime updatedAt;
  const AppSettingsRow({
    required this.id,
    required this.settingsJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['settings_json'] = Variable<String>(settingsJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AppSettingsEntriesCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsEntriesCompanion(
      id: Value(id),
      settingsJson: Value(settingsJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      settingsJson: serializer.fromJson<String>(json['settingsJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'settingsJson': serializer.toJson<String>(settingsJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AppSettingsRow copyWith({
    int? id,
    String? settingsJson,
    DateTime? updatedAt,
  }) => AppSettingsRow(
    id: id ?? this.id,
    settingsJson: settingsJson ?? this.settingsJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AppSettingsRow copyWithCompanion(AppSettingsEntriesCompanion data) {
    return AppSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      settingsJson: data.settingsJson.present
          ? data.settingsJson.value
          : this.settingsJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRow(')
          ..write('id: $id, ')
          ..write('settingsJson: $settingsJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, settingsJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsRow &&
          other.id == this.id &&
          other.settingsJson == this.settingsJson &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsEntriesCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<int> id;
  final Value<String> settingsJson;
  final Value<DateTime> updatedAt;
  const AppSettingsEntriesCompanion({
    this.id = const Value.absent(),
    this.settingsJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  AppSettingsEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String settingsJson,
    this.updatedAt = const Value.absent(),
  }) : settingsJson = Value(settingsJson);
  static Insertable<AppSettingsRow> custom({
    Expression<int>? id,
    Expression<String>? settingsJson,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (settingsJson != null) 'settings_json': settingsJson,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  AppSettingsEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? settingsJson,
    Value<DateTime>? updatedAt,
  }) {
    return AppSettingsEntriesCompanion(
      id: id ?? this.id,
      settingsJson: settingsJson ?? this.settingsJson,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (settingsJson.present) {
      map['settings_json'] = Variable<String>(settingsJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsEntriesCompanion(')
          ..write('id: $id, ')
          ..write('settingsJson: $settingsJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TrackerConfigsTable trackerConfigs = $TrackerConfigsTable(this);
  late final $SearchHistoryEntriesTable searchHistoryEntries =
      $SearchHistoryEntriesTable(this);
  late final $WatchProgressEntriesTable watchProgressEntries =
      $WatchProgressEntriesTable(this);
  late final $FavoriteEntriesTable favoriteEntries = $FavoriteEntriesTable(
    this,
  );
  late final $AppSettingsEntriesTable appSettingsEntries =
      $AppSettingsEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    trackerConfigs,
    searchHistoryEntries,
    watchProgressEntries,
    favoriteEntries,
    appSettingsEntries,
  ];
}

typedef $$TrackerConfigsTableCreateCompanionBuilder =
    TrackerConfigsCompanion Function({
      required String id,
      required String name,
      required String baseUrl,
      Value<String> mirrorsJson,
      Value<String> type,
      Value<String> authConfigJson,
      Value<bool> isEnabled,
      Value<int> priority,
      Value<String> language,
      Value<String> categoriesJson,
      Value<int> rateLimitMs,
      Value<int> timeoutMs,
      Value<String?> searchUrlTemplate,
      Value<String> selectorsJson,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$TrackerConfigsTableUpdateCompanionBuilder =
    TrackerConfigsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> baseUrl,
      Value<String> mirrorsJson,
      Value<String> type,
      Value<String> authConfigJson,
      Value<bool> isEnabled,
      Value<int> priority,
      Value<String> language,
      Value<String> categoriesJson,
      Value<int> rateLimitMs,
      Value<int> timeoutMs,
      Value<String?> searchUrlTemplate,
      Value<String> selectorsJson,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$TrackerConfigsTableFilterComposer
    extends Composer<_$AppDatabase, $TrackerConfigsTable> {
  $$TrackerConfigsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseUrl => $composableBuilder(
    column: $table.baseUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mirrorsJson => $composableBuilder(
    column: $table.mirrorsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authConfigJson => $composableBuilder(
    column: $table.authConfigJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoriesJson => $composableBuilder(
    column: $table.categoriesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rateLimitMs => $composableBuilder(
    column: $table.rateLimitMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timeoutMs => $composableBuilder(
    column: $table.timeoutMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchUrlTemplate => $composableBuilder(
    column: $table.searchUrlTemplate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectorsJson => $composableBuilder(
    column: $table.selectorsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrackerConfigsTableOrderingComposer
    extends Composer<_$AppDatabase, $TrackerConfigsTable> {
  $$TrackerConfigsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseUrl => $composableBuilder(
    column: $table.baseUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mirrorsJson => $composableBuilder(
    column: $table.mirrorsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authConfigJson => $composableBuilder(
    column: $table.authConfigJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoriesJson => $composableBuilder(
    column: $table.categoriesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rateLimitMs => $composableBuilder(
    column: $table.rateLimitMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timeoutMs => $composableBuilder(
    column: $table.timeoutMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchUrlTemplate => $composableBuilder(
    column: $table.searchUrlTemplate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectorsJson => $composableBuilder(
    column: $table.selectorsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrackerConfigsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrackerConfigsTable> {
  $$TrackerConfigsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get baseUrl =>
      $composableBuilder(column: $table.baseUrl, builder: (column) => column);

  GeneratedColumn<String> get mirrorsJson => $composableBuilder(
    column: $table.mirrorsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get authConfigJson => $composableBuilder(
    column: $table.authConfigJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get categoriesJson => $composableBuilder(
    column: $table.categoriesJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rateLimitMs => $composableBuilder(
    column: $table.rateLimitMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get timeoutMs =>
      $composableBuilder(column: $table.timeoutMs, builder: (column) => column);

  GeneratedColumn<String> get searchUrlTemplate => $composableBuilder(
    column: $table.searchUrlTemplate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get selectorsJson => $composableBuilder(
    column: $table.selectorsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$TrackerConfigsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrackerConfigsTable,
          TrackerConfigRow,
          $$TrackerConfigsTableFilterComposer,
          $$TrackerConfigsTableOrderingComposer,
          $$TrackerConfigsTableAnnotationComposer,
          $$TrackerConfigsTableCreateCompanionBuilder,
          $$TrackerConfigsTableUpdateCompanionBuilder,
          (
            TrackerConfigRow,
            BaseReferences<
              _$AppDatabase,
              $TrackerConfigsTable,
              TrackerConfigRow
            >,
          ),
          TrackerConfigRow,
          PrefetchHooks Function()
        > {
  $$TrackerConfigsTableTableManager(
    _$AppDatabase db,
    $TrackerConfigsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrackerConfigsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrackerConfigsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrackerConfigsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> baseUrl = const Value.absent(),
                Value<String> mirrorsJson = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> authConfigJson = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> categoriesJson = const Value.absent(),
                Value<int> rateLimitMs = const Value.absent(),
                Value<int> timeoutMs = const Value.absent(),
                Value<String?> searchUrlTemplate = const Value.absent(),
                Value<String> selectorsJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackerConfigsCompanion(
                id: id,
                name: name,
                baseUrl: baseUrl,
                mirrorsJson: mirrorsJson,
                type: type,
                authConfigJson: authConfigJson,
                isEnabled: isEnabled,
                priority: priority,
                language: language,
                categoriesJson: categoriesJson,
                rateLimitMs: rateLimitMs,
                timeoutMs: timeoutMs,
                searchUrlTemplate: searchUrlTemplate,
                selectorsJson: selectorsJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String baseUrl,
                Value<String> mirrorsJson = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> authConfigJson = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> categoriesJson = const Value.absent(),
                Value<int> rateLimitMs = const Value.absent(),
                Value<int> timeoutMs = const Value.absent(),
                Value<String?> searchUrlTemplate = const Value.absent(),
                Value<String> selectorsJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackerConfigsCompanion.insert(
                id: id,
                name: name,
                baseUrl: baseUrl,
                mirrorsJson: mirrorsJson,
                type: type,
                authConfigJson: authConfigJson,
                isEnabled: isEnabled,
                priority: priority,
                language: language,
                categoriesJson: categoriesJson,
                rateLimitMs: rateLimitMs,
                timeoutMs: timeoutMs,
                searchUrlTemplate: searchUrlTemplate,
                selectorsJson: selectorsJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrackerConfigsTable, TrackerConfigRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TrackerConfigsTable,
                    TrackerConfigRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrackerConfigsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrackerConfigsTable,
      TrackerConfigRow,
      $$TrackerConfigsTableFilterComposer,
      $$TrackerConfigsTableOrderingComposer,
      $$TrackerConfigsTableAnnotationComposer,
      $$TrackerConfigsTableCreateCompanionBuilder,
      $$TrackerConfigsTableUpdateCompanionBuilder,
      (
        TrackerConfigRow,
        BaseReferences<_$AppDatabase, $TrackerConfigsTable, TrackerConfigRow>,
      ),
      TrackerConfigRow,
      PrefetchHooks Function()
    >;
typedef $$SearchHistoryEntriesTableCreateCompanionBuilder =
    SearchHistoryEntriesCompanion Function({
      Value<int> id,
      required String query,
      Value<String?> trackerId,
      Value<DateTime> searchedAt,
    });
typedef $$SearchHistoryEntriesTableUpdateCompanionBuilder =
    SearchHistoryEntriesCompanion Function({
      Value<int> id,
      Value<String> query,
      Value<String?> trackerId,
      Value<DateTime> searchedAt,
    });

class $$SearchHistoryEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SearchHistoryEntriesTable> {
  $$SearchHistoryEntriesTableFilterComposer({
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

  ColumnFilters<String> get query => $composableBuilder(
    column: $table.query,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackerId => $composableBuilder(
    column: $table.trackerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get searchedAt => $composableBuilder(
    column: $table.searchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SearchHistoryEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SearchHistoryEntriesTable> {
  $$SearchHistoryEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get query => $composableBuilder(
    column: $table.query,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackerId => $composableBuilder(
    column: $table.trackerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get searchedAt => $composableBuilder(
    column: $table.searchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SearchHistoryEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SearchHistoryEntriesTable> {
  $$SearchHistoryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get query =>
      $composableBuilder(column: $table.query, builder: (column) => column);

  GeneratedColumn<String> get trackerId =>
      $composableBuilder(column: $table.trackerId, builder: (column) => column);

  GeneratedColumn<DateTime> get searchedAt => $composableBuilder(
    column: $table.searchedAt,
    builder: (column) => column,
  );
}

class $$SearchHistoryEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SearchHistoryEntriesTable,
          SearchHistoryRow,
          $$SearchHistoryEntriesTableFilterComposer,
          $$SearchHistoryEntriesTableOrderingComposer,
          $$SearchHistoryEntriesTableAnnotationComposer,
          $$SearchHistoryEntriesTableCreateCompanionBuilder,
          $$SearchHistoryEntriesTableUpdateCompanionBuilder,
          (
            SearchHistoryRow,
            BaseReferences<
              _$AppDatabase,
              $SearchHistoryEntriesTable,
              SearchHistoryRow
            >,
          ),
          SearchHistoryRow,
          PrefetchHooks Function()
        > {
  $$SearchHistoryEntriesTableTableManager(
    _$AppDatabase db,
    $SearchHistoryEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SearchHistoryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SearchHistoryEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SearchHistoryEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> query = const Value.absent(),
                Value<String?> trackerId = const Value.absent(),
                Value<DateTime> searchedAt = const Value.absent(),
              }) => SearchHistoryEntriesCompanion(
                id: id,
                query: query,
                trackerId: trackerId,
                searchedAt: searchedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String query,
                Value<String?> trackerId = const Value.absent(),
                Value<DateTime> searchedAt = const Value.absent(),
              }) => SearchHistoryEntriesCompanion.insert(
                id: id,
                query: query,
                trackerId: trackerId,
                searchedAt: searchedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SearchHistoryEntriesTable, SearchHistoryRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $SearchHistoryEntriesTable,
                    SearchHistoryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SearchHistoryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SearchHistoryEntriesTable,
      SearchHistoryRow,
      $$SearchHistoryEntriesTableFilterComposer,
      $$SearchHistoryEntriesTableOrderingComposer,
      $$SearchHistoryEntriesTableAnnotationComposer,
      $$SearchHistoryEntriesTableCreateCompanionBuilder,
      $$SearchHistoryEntriesTableUpdateCompanionBuilder,
      (
        SearchHistoryRow,
        BaseReferences<
          _$AppDatabase,
          $SearchHistoryEntriesTable,
          SearchHistoryRow
        >,
      ),
      SearchHistoryRow,
      PrefetchHooks Function()
    >;
typedef $$WatchProgressEntriesTableCreateCompanionBuilder =
    WatchProgressEntriesCompanion Function({
      required String mediaId,
      required String title,
      Value<String?> posterUrl,
      Value<String?> torrentId,
      Value<int> fileIndex,
      Value<String?> fileName,
      Value<int> positionSeconds,
      Value<int> durationSeconds,
      Value<int?> season,
      Value<int?> episode,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$WatchProgressEntriesTableUpdateCompanionBuilder =
    WatchProgressEntriesCompanion Function({
      Value<String> mediaId,
      Value<String> title,
      Value<String?> posterUrl,
      Value<String?> torrentId,
      Value<int> fileIndex,
      Value<String?> fileName,
      Value<int> positionSeconds,
      Value<int> durationSeconds,
      Value<int?> season,
      Value<int?> episode,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$WatchProgressEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $WatchProgressEntriesTable> {
  $$WatchProgressEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get posterUrl => $composableBuilder(
    column: $table.posterUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get torrentId => $composableBuilder(
    column: $table.torrentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileIndex => $composableBuilder(
    column: $table.fileIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get positionSeconds => $composableBuilder(
    column: $table.positionSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get season => $composableBuilder(
    column: $table.season,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get episode => $composableBuilder(
    column: $table.episode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WatchProgressEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $WatchProgressEntriesTable> {
  $$WatchProgressEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get posterUrl => $composableBuilder(
    column: $table.posterUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get torrentId => $composableBuilder(
    column: $table.torrentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileIndex => $composableBuilder(
    column: $table.fileIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get positionSeconds => $composableBuilder(
    column: $table.positionSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get season => $composableBuilder(
    column: $table.season,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get episode => $composableBuilder(
    column: $table.episode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WatchProgressEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WatchProgressEntriesTable> {
  $$WatchProgressEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mediaId =>
      $composableBuilder(column: $table.mediaId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get posterUrl =>
      $composableBuilder(column: $table.posterUrl, builder: (column) => column);

  GeneratedColumn<String> get torrentId =>
      $composableBuilder(column: $table.torrentId, builder: (column) => column);

  GeneratedColumn<int> get fileIndex =>
      $composableBuilder(column: $table.fileIndex, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<int> get positionSeconds => $composableBuilder(
    column: $table.positionSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get season =>
      $composableBuilder(column: $table.season, builder: (column) => column);

  GeneratedColumn<int> get episode =>
      $composableBuilder(column: $table.episode, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WatchProgressEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WatchProgressEntriesTable,
          WatchProgressRow,
          $$WatchProgressEntriesTableFilterComposer,
          $$WatchProgressEntriesTableOrderingComposer,
          $$WatchProgressEntriesTableAnnotationComposer,
          $$WatchProgressEntriesTableCreateCompanionBuilder,
          $$WatchProgressEntriesTableUpdateCompanionBuilder,
          (
            WatchProgressRow,
            BaseReferences<
              _$AppDatabase,
              $WatchProgressEntriesTable,
              WatchProgressRow
            >,
          ),
          WatchProgressRow,
          PrefetchHooks Function()
        > {
  $$WatchProgressEntriesTableTableManager(
    _$AppDatabase db,
    $WatchProgressEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WatchProgressEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WatchProgressEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WatchProgressEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> mediaId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> posterUrl = const Value.absent(),
                Value<String?> torrentId = const Value.absent(),
                Value<int> fileIndex = const Value.absent(),
                Value<String?> fileName = const Value.absent(),
                Value<int> positionSeconds = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<int?> season = const Value.absent(),
                Value<int?> episode = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WatchProgressEntriesCompanion(
                mediaId: mediaId,
                title: title,
                posterUrl: posterUrl,
                torrentId: torrentId,
                fileIndex: fileIndex,
                fileName: fileName,
                positionSeconds: positionSeconds,
                durationSeconds: durationSeconds,
                season: season,
                episode: episode,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String mediaId,
                required String title,
                Value<String?> posterUrl = const Value.absent(),
                Value<String?> torrentId = const Value.absent(),
                Value<int> fileIndex = const Value.absent(),
                Value<String?> fileName = const Value.absent(),
                Value<int> positionSeconds = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<int?> season = const Value.absent(),
                Value<int?> episode = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WatchProgressEntriesCompanion.insert(
                mediaId: mediaId,
                title: title,
                posterUrl: posterUrl,
                torrentId: torrentId,
                fileIndex: fileIndex,
                fileName: fileName,
                positionSeconds: positionSeconds,
                durationSeconds: durationSeconds,
                season: season,
                episode: episode,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WatchProgressEntriesTable, WatchProgressRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $WatchProgressEntriesTable,
                    WatchProgressRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WatchProgressEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WatchProgressEntriesTable,
      WatchProgressRow,
      $$WatchProgressEntriesTableFilterComposer,
      $$WatchProgressEntriesTableOrderingComposer,
      $$WatchProgressEntriesTableAnnotationComposer,
      $$WatchProgressEntriesTableCreateCompanionBuilder,
      $$WatchProgressEntriesTableUpdateCompanionBuilder,
      (
        WatchProgressRow,
        BaseReferences<
          _$AppDatabase,
          $WatchProgressEntriesTable,
          WatchProgressRow
        >,
      ),
      WatchProgressRow,
      PrefetchHooks Function()
    >;
typedef $$FavoriteEntriesTableCreateCompanionBuilder =
    FavoriteEntriesCompanion Function({
      required String mediaId,
      required String mediaJson,
      Value<DateTime> addedAt,
      Value<int> rowid,
    });
typedef $$FavoriteEntriesTableUpdateCompanionBuilder =
    FavoriteEntriesCompanion Function({
      Value<String> mediaId,
      Value<String> mediaJson,
      Value<DateTime> addedAt,
      Value<int> rowid,
    });

class $$FavoriteEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $FavoriteEntriesTable> {
  $$FavoriteEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaJson => $composableBuilder(
    column: $table.mediaJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FavoriteEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $FavoriteEntriesTable> {
  $$FavoriteEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaJson => $composableBuilder(
    column: $table.mediaJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FavoriteEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavoriteEntriesTable> {
  $$FavoriteEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mediaId =>
      $composableBuilder(column: $table.mediaId, builder: (column) => column);

  GeneratedColumn<String> get mediaJson =>
      $composableBuilder(column: $table.mediaJson, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);
}

class $$FavoriteEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavoriteEntriesTable,
          FavoriteRow,
          $$FavoriteEntriesTableFilterComposer,
          $$FavoriteEntriesTableOrderingComposer,
          $$FavoriteEntriesTableAnnotationComposer,
          $$FavoriteEntriesTableCreateCompanionBuilder,
          $$FavoriteEntriesTableUpdateCompanionBuilder,
          (
            FavoriteRow,
            BaseReferences<_$AppDatabase, $FavoriteEntriesTable, FavoriteRow>,
          ),
          FavoriteRow,
          PrefetchHooks Function()
        > {
  $$FavoriteEntriesTableTableManager(
    _$AppDatabase db,
    $FavoriteEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoriteEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoriteEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoriteEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> mediaId = const Value.absent(),
                Value<String> mediaJson = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoriteEntriesCompanion(
                mediaId: mediaId,
                mediaJson: mediaJson,
                addedAt: addedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String mediaId,
                required String mediaJson,
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoriteEntriesCompanion.insert(
                mediaId: mediaId,
                mediaJson: mediaJson,
                addedAt: addedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FavoriteEntriesTable, FavoriteRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FavoriteEntriesTable,
                    FavoriteRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FavoriteEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavoriteEntriesTable,
      FavoriteRow,
      $$FavoriteEntriesTableFilterComposer,
      $$FavoriteEntriesTableOrderingComposer,
      $$FavoriteEntriesTableAnnotationComposer,
      $$FavoriteEntriesTableCreateCompanionBuilder,
      $$FavoriteEntriesTableUpdateCompanionBuilder,
      (
        FavoriteRow,
        BaseReferences<_$AppDatabase, $FavoriteEntriesTable, FavoriteRow>,
      ),
      FavoriteRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsEntriesTableCreateCompanionBuilder =
    AppSettingsEntriesCompanion Function({
      Value<int> id,
      required String settingsJson,
      Value<DateTime> updatedAt,
    });
typedef $$AppSettingsEntriesTableUpdateCompanionBuilder =
    AppSettingsEntriesCompanion Function({
      Value<int> id,
      Value<String> settingsJson,
      Value<DateTime> updatedAt,
    });

class $$AppSettingsEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsEntriesTable> {
  $$AppSettingsEntriesTableFilterComposer({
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

  ColumnFilters<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsEntriesTable> {
  $$AppSettingsEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsEntriesTable> {
  $$AppSettingsEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppSettingsEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsEntriesTable,
          AppSettingsRow,
          $$AppSettingsEntriesTableFilterComposer,
          $$AppSettingsEntriesTableOrderingComposer,
          $$AppSettingsEntriesTableAnnotationComposer,
          $$AppSettingsEntriesTableCreateCompanionBuilder,
          $$AppSettingsEntriesTableUpdateCompanionBuilder,
          (
            AppSettingsRow,
            BaseReferences<
              _$AppDatabase,
              $AppSettingsEntriesTable,
              AppSettingsRow
            >,
          ),
          AppSettingsRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsEntriesTableTableManager(
    _$AppDatabase db,
    $AppSettingsEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> settingsJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => AppSettingsEntriesCompanion(
                id: id,
                settingsJson: settingsJson,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String settingsJson,
                Value<DateTime> updatedAt = const Value.absent(),
              }) => AppSettingsEntriesCompanion.insert(
                id: id,
                settingsJson: settingsJson,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsEntriesTable, AppSettingsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsEntriesTable,
                    AppSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsEntriesTable,
      AppSettingsRow,
      $$AppSettingsEntriesTableFilterComposer,
      $$AppSettingsEntriesTableOrderingComposer,
      $$AppSettingsEntriesTableAnnotationComposer,
      $$AppSettingsEntriesTableCreateCompanionBuilder,
      $$AppSettingsEntriesTableUpdateCompanionBuilder,
      (
        AppSettingsRow,
        BaseReferences<_$AppDatabase, $AppSettingsEntriesTable, AppSettingsRow>,
      ),
      AppSettingsRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TrackerConfigsTableTableManager get trackerConfigs =>
      $$TrackerConfigsTableTableManager(_db, _db.trackerConfigs);
  $$SearchHistoryEntriesTableTableManager get searchHistoryEntries =>
      $$SearchHistoryEntriesTableTableManager(_db, _db.searchHistoryEntries);
  $$WatchProgressEntriesTableTableManager get watchProgressEntries =>
      $$WatchProgressEntriesTableTableManager(_db, _db.watchProgressEntries);
  $$FavoriteEntriesTableTableManager get favoriteEntries =>
      $$FavoriteEntriesTableTableManager(_db, _db.favoriteEntries);
  $$AppSettingsEntriesTableTableManager get appSettingsEntries =>
      $$AppSettingsEntriesTableTableManager(_db, _db.appSettingsEntries);
}
