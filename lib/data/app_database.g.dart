// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ActivitiesTable extends Activities
    with TableInfo<$ActivitiesTable, ActivityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivitiesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _weekdaysMeta = const VerificationMeta(
    'weekdays',
  );
  @override
  late final GeneratedColumn<String> weekdays = GeneratedColumn<String>(
    'weekdays',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reminderHourMeta = const VerificationMeta(
    'reminderHour',
  );
  @override
  late final GeneratedColumn<int> reminderHour = GeneratedColumn<int>(
    'reminder_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reminderMinuteMeta = const VerificationMeta(
    'reminderMinute',
  );
  @override
  late final GeneratedColumn<int> reminderMinute = GeneratedColumn<int>(
    'reminder_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    weekdays,
    reminderHour,
    reminderMinute,
    isActive,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activities';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityRow> instance, {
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
    if (data.containsKey('weekdays')) {
      context.handle(
        _weekdaysMeta,
        weekdays.isAcceptableOrUnknown(data['weekdays']!, _weekdaysMeta),
      );
    } else if (isInserting) {
      context.missing(_weekdaysMeta);
    }
    if (data.containsKey('reminder_hour')) {
      context.handle(
        _reminderHourMeta,
        reminderHour.isAcceptableOrUnknown(
          data['reminder_hour']!,
          _reminderHourMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reminderHourMeta);
    }
    if (data.containsKey('reminder_minute')) {
      context.handle(
        _reminderMinuteMeta,
        reminderMinute.isAcceptableOrUnknown(
          data['reminder_minute']!,
          _reminderMinuteMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reminderMinuteMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActivityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      weekdays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weekdays'],
      )!,
      reminderHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_hour'],
      )!,
      reminderMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minute'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $ActivitiesTable createAlias(String alias) {
    return $ActivitiesTable(attachedDatabase, alias);
  }
}

class ActivityRow extends DataClass implements Insertable<ActivityRow> {
  final String id;
  final String name;

  /// Dias da semana separados por vírgula, de 1 (segunda) a 7 (domingo).
  final String weekdays;
  final int reminderHour;
  final int reminderMinute;
  final bool isActive;
  const ActivityRow({
    required this.id,
    required this.name,
    required this.weekdays,
    required this.reminderHour,
    required this.reminderMinute,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['weekdays'] = Variable<String>(weekdays);
    map['reminder_hour'] = Variable<int>(reminderHour);
    map['reminder_minute'] = Variable<int>(reminderMinute);
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  ActivitiesCompanion toCompanion(bool nullToAbsent) {
    return ActivitiesCompanion(
      id: Value(id),
      name: Value(name),
      weekdays: Value(weekdays),
      reminderHour: Value(reminderHour),
      reminderMinute: Value(reminderMinute),
      isActive: Value(isActive),
    );
  }

  factory ActivityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      weekdays: serializer.fromJson<String>(json['weekdays']),
      reminderHour: serializer.fromJson<int>(json['reminderHour']),
      reminderMinute: serializer.fromJson<int>(json['reminderMinute']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'weekdays': serializer.toJson<String>(weekdays),
      'reminderHour': serializer.toJson<int>(reminderHour),
      'reminderMinute': serializer.toJson<int>(reminderMinute),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  ActivityRow copyWith({
    String? id,
    String? name,
    String? weekdays,
    int? reminderHour,
    int? reminderMinute,
    bool? isActive,
  }) => ActivityRow(
    id: id ?? this.id,
    name: name ?? this.name,
    weekdays: weekdays ?? this.weekdays,
    reminderHour: reminderHour ?? this.reminderHour,
    reminderMinute: reminderMinute ?? this.reminderMinute,
    isActive: isActive ?? this.isActive,
  );
  ActivityRow copyWithCompanion(ActivitiesCompanion data) {
    return ActivityRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      weekdays: data.weekdays.present ? data.weekdays.value : this.weekdays,
      reminderHour: data.reminderHour.present
          ? data.reminderHour.value
          : this.reminderHour,
      reminderMinute: data.reminderMinute.present
          ? data.reminderMinute.value
          : this.reminderMinute,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('weekdays: $weekdays, ')
          ..write('reminderHour: $reminderHour, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, weekdays, reminderHour, reminderMinute, isActive);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.weekdays == this.weekdays &&
          other.reminderHour == this.reminderHour &&
          other.reminderMinute == this.reminderMinute &&
          other.isActive == this.isActive);
}

class ActivitiesCompanion extends UpdateCompanion<ActivityRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> weekdays;
  final Value<int> reminderHour;
  final Value<int> reminderMinute;
  final Value<bool> isActive;
  final Value<int> rowid;
  const ActivitiesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.weekdays = const Value.absent(),
    this.reminderHour = const Value.absent(),
    this.reminderMinute = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActivitiesCompanion.insert({
    required String id,
    required String name,
    required String weekdays,
    required int reminderHour,
    required int reminderMinute,
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       weekdays = Value(weekdays),
       reminderHour = Value(reminderHour),
       reminderMinute = Value(reminderMinute);
  static Insertable<ActivityRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? weekdays,
    Expression<int>? reminderHour,
    Expression<int>? reminderMinute,
    Expression<bool>? isActive,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (weekdays != null) 'weekdays': weekdays,
      if (reminderHour != null) 'reminder_hour': reminderHour,
      if (reminderMinute != null) 'reminder_minute': reminderMinute,
      if (isActive != null) 'is_active': isActive,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActivitiesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? weekdays,
    Value<int>? reminderHour,
    Value<int>? reminderMinute,
    Value<bool>? isActive,
    Value<int>? rowid,
  }) {
    return ActivitiesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      weekdays: weekdays ?? this.weekdays,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      isActive: isActive ?? this.isActive,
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
    if (weekdays.present) {
      map['weekdays'] = Variable<String>(weekdays.value);
    }
    if (reminderHour.present) {
      map['reminder_hour'] = Variable<int>(reminderHour.value);
    }
    if (reminderMinute.present) {
      map['reminder_minute'] = Variable<int>(reminderMinute.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivitiesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('weekdays: $weekdays, ')
          ..write('reminderHour: $reminderHour, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('isActive: $isActive, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FocusRecordsTable extends FocusRecords
    with TableInfo<$FocusRecordsTable, FocusRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FocusRecordsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plannedMinMeta = const VerificationMeta(
    'plannedMin',
  );
  @override
  late final GeneratedColumn<int> plannedMin = GeneratedColumn<int>(
    'planned_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualMinMeta = const VerificationMeta(
    'actualMin',
  );
  @override
  late final GeneratedColumn<int> actualMin = GeneratedColumn<int>(
    'actual_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _extensionMinMeta = const VerificationMeta(
    'extensionMin',
  );
  @override
  late final GeneratedColumn<int> extensionMin = GeneratedColumn<int>(
    'extension_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _interruptedMinMeta = const VerificationMeta(
    'interruptedMin',
  );
  @override
  late final GeneratedColumn<int> interruptedMin = GeneratedColumn<int>(
    'interrupted_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _breakSkippedMeta = const VerificationMeta(
    'breakSkipped',
  );
  @override
  late final GeneratedColumn<bool> breakSkipped = GeneratedColumn<bool>(
    'break_skipped',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("break_skipped" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    activityId,
    date,
    plannedMin,
    actualMin,
    extensionMin,
    interruptedMin,
    breakSkipped,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'focus_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<FocusRecordRow> instance, {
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
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_activityIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('planned_min')) {
      context.handle(
        _plannedMinMeta,
        plannedMin.isAcceptableOrUnknown(data['planned_min']!, _plannedMinMeta),
      );
    } else if (isInserting) {
      context.missing(_plannedMinMeta);
    }
    if (data.containsKey('actual_min')) {
      context.handle(
        _actualMinMeta,
        actualMin.isAcceptableOrUnknown(data['actual_min']!, _actualMinMeta),
      );
    } else if (isInserting) {
      context.missing(_actualMinMeta);
    }
    if (data.containsKey('extension_min')) {
      context.handle(
        _extensionMinMeta,
        extensionMin.isAcceptableOrUnknown(
          data['extension_min']!,
          _extensionMinMeta,
        ),
      );
    }
    if (data.containsKey('interrupted_min')) {
      context.handle(
        _interruptedMinMeta,
        interruptedMin.isAcceptableOrUnknown(
          data['interrupted_min']!,
          _interruptedMinMeta,
        ),
      );
    }
    if (data.containsKey('break_skipped')) {
      context.handle(
        _breakSkippedMeta,
        breakSkipped.isAcceptableOrUnknown(
          data['break_skipped']!,
          _breakSkippedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FocusRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FocusRecordRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      plannedMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}planned_min'],
      )!,
      actualMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_min'],
      )!,
      extensionMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}extension_min'],
      )!,
      interruptedMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interrupted_min'],
      )!,
      breakSkipped: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}break_skipped'],
      )!,
    );
  }

  @override
  $FocusRecordsTable createAlias(String alias) {
    return $FocusRecordsTable(attachedDatabase, alias);
  }
}

class FocusRecordRow extends DataClass implements Insertable<FocusRecordRow> {
  final String id;
  final String sessionId;
  final String activityId;
  final DateTime date;
  final int plannedMin;
  final int actualMin;
  final int extensionMin;
  final int interruptedMin;
  final bool breakSkipped;
  const FocusRecordRow({
    required this.id,
    required this.sessionId,
    required this.activityId,
    required this.date,
    required this.plannedMin,
    required this.actualMin,
    required this.extensionMin,
    required this.interruptedMin,
    required this.breakSkipped,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['activity_id'] = Variable<String>(activityId);
    map['date'] = Variable<DateTime>(date);
    map['planned_min'] = Variable<int>(plannedMin);
    map['actual_min'] = Variable<int>(actualMin);
    map['extension_min'] = Variable<int>(extensionMin);
    map['interrupted_min'] = Variable<int>(interruptedMin);
    map['break_skipped'] = Variable<bool>(breakSkipped);
    return map;
  }

  FocusRecordsCompanion toCompanion(bool nullToAbsent) {
    return FocusRecordsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      activityId: Value(activityId),
      date: Value(date),
      plannedMin: Value(plannedMin),
      actualMin: Value(actualMin),
      extensionMin: Value(extensionMin),
      interruptedMin: Value(interruptedMin),
      breakSkipped: Value(breakSkipped),
    );
  }

  factory FocusRecordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FocusRecordRow(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      activityId: serializer.fromJson<String>(json['activityId']),
      date: serializer.fromJson<DateTime>(json['date']),
      plannedMin: serializer.fromJson<int>(json['plannedMin']),
      actualMin: serializer.fromJson<int>(json['actualMin']),
      extensionMin: serializer.fromJson<int>(json['extensionMin']),
      interruptedMin: serializer.fromJson<int>(json['interruptedMin']),
      breakSkipped: serializer.fromJson<bool>(json['breakSkipped']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'activityId': serializer.toJson<String>(activityId),
      'date': serializer.toJson<DateTime>(date),
      'plannedMin': serializer.toJson<int>(plannedMin),
      'actualMin': serializer.toJson<int>(actualMin),
      'extensionMin': serializer.toJson<int>(extensionMin),
      'interruptedMin': serializer.toJson<int>(interruptedMin),
      'breakSkipped': serializer.toJson<bool>(breakSkipped),
    };
  }

  FocusRecordRow copyWith({
    String? id,
    String? sessionId,
    String? activityId,
    DateTime? date,
    int? plannedMin,
    int? actualMin,
    int? extensionMin,
    int? interruptedMin,
    bool? breakSkipped,
  }) => FocusRecordRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    activityId: activityId ?? this.activityId,
    date: date ?? this.date,
    plannedMin: plannedMin ?? this.plannedMin,
    actualMin: actualMin ?? this.actualMin,
    extensionMin: extensionMin ?? this.extensionMin,
    interruptedMin: interruptedMin ?? this.interruptedMin,
    breakSkipped: breakSkipped ?? this.breakSkipped,
  );
  FocusRecordRow copyWithCompanion(FocusRecordsCompanion data) {
    return FocusRecordRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      date: data.date.present ? data.date.value : this.date,
      plannedMin: data.plannedMin.present
          ? data.plannedMin.value
          : this.plannedMin,
      actualMin: data.actualMin.present ? data.actualMin.value : this.actualMin,
      extensionMin: data.extensionMin.present
          ? data.extensionMin.value
          : this.extensionMin,
      interruptedMin: data.interruptedMin.present
          ? data.interruptedMin.value
          : this.interruptedMin,
      breakSkipped: data.breakSkipped.present
          ? data.breakSkipped.value
          : this.breakSkipped,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FocusRecordRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('activityId: $activityId, ')
          ..write('date: $date, ')
          ..write('plannedMin: $plannedMin, ')
          ..write('actualMin: $actualMin, ')
          ..write('extensionMin: $extensionMin, ')
          ..write('interruptedMin: $interruptedMin, ')
          ..write('breakSkipped: $breakSkipped')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    activityId,
    date,
    plannedMin,
    actualMin,
    extensionMin,
    interruptedMin,
    breakSkipped,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FocusRecordRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.activityId == this.activityId &&
          other.date == this.date &&
          other.plannedMin == this.plannedMin &&
          other.actualMin == this.actualMin &&
          other.extensionMin == this.extensionMin &&
          other.interruptedMin == this.interruptedMin &&
          other.breakSkipped == this.breakSkipped);
}

class FocusRecordsCompanion extends UpdateCompanion<FocusRecordRow> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String> activityId;
  final Value<DateTime> date;
  final Value<int> plannedMin;
  final Value<int> actualMin;
  final Value<int> extensionMin;
  final Value<int> interruptedMin;
  final Value<bool> breakSkipped;
  final Value<int> rowid;
  const FocusRecordsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.activityId = const Value.absent(),
    this.date = const Value.absent(),
    this.plannedMin = const Value.absent(),
    this.actualMin = const Value.absent(),
    this.extensionMin = const Value.absent(),
    this.interruptedMin = const Value.absent(),
    this.breakSkipped = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FocusRecordsCompanion.insert({
    required String id,
    required String sessionId,
    required String activityId,
    required DateTime date,
    required int plannedMin,
    required int actualMin,
    this.extensionMin = const Value.absent(),
    this.interruptedMin = const Value.absent(),
    this.breakSkipped = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       activityId = Value(activityId),
       date = Value(date),
       plannedMin = Value(plannedMin),
       actualMin = Value(actualMin);
  static Insertable<FocusRecordRow> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? activityId,
    Expression<DateTime>? date,
    Expression<int>? plannedMin,
    Expression<int>? actualMin,
    Expression<int>? extensionMin,
    Expression<int>? interruptedMin,
    Expression<bool>? breakSkipped,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (activityId != null) 'activity_id': activityId,
      if (date != null) 'date': date,
      if (plannedMin != null) 'planned_min': plannedMin,
      if (actualMin != null) 'actual_min': actualMin,
      if (extensionMin != null) 'extension_min': extensionMin,
      if (interruptedMin != null) 'interrupted_min': interruptedMin,
      if (breakSkipped != null) 'break_skipped': breakSkipped,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FocusRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<String>? activityId,
    Value<DateTime>? date,
    Value<int>? plannedMin,
    Value<int>? actualMin,
    Value<int>? extensionMin,
    Value<int>? interruptedMin,
    Value<bool>? breakSkipped,
    Value<int>? rowid,
  }) {
    return FocusRecordsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      activityId: activityId ?? this.activityId,
      date: date ?? this.date,
      plannedMin: plannedMin ?? this.plannedMin,
      actualMin: actualMin ?? this.actualMin,
      extensionMin: extensionMin ?? this.extensionMin,
      interruptedMin: interruptedMin ?? this.interruptedMin,
      breakSkipped: breakSkipped ?? this.breakSkipped,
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
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (plannedMin.present) {
      map['planned_min'] = Variable<int>(plannedMin.value);
    }
    if (actualMin.present) {
      map['actual_min'] = Variable<int>(actualMin.value);
    }
    if (extensionMin.present) {
      map['extension_min'] = Variable<int>(extensionMin.value);
    }
    if (interruptedMin.present) {
      map['interrupted_min'] = Variable<int>(interruptedMin.value);
    }
    if (breakSkipped.present) {
      map['break_skipped'] = Variable<bool>(breakSkipped.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FocusRecordsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('activityId: $activityId, ')
          ..write('date: $date, ')
          ..write('plannedMin: $plannedMin, ')
          ..write('actualMin: $actualMin, ')
          ..write('extensionMin: $extensionMin, ')
          ..write('interruptedMin: $interruptedMin, ')
          ..write('breakSkipped: $breakSkipped, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ActivitiesTable activities = $ActivitiesTable(this);
  late final $FocusRecordsTable focusRecords = $FocusRecordsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    activities,
    focusRecords,
  ];
}

typedef $$ActivitiesTableCreateCompanionBuilder = ActivitiesCompanion Function({
  required String id,
  required String name,
  required String weekdays,
  required int reminderHour,
  required int reminderMinute,
  Value<bool> isActive,
  Value<int> rowid,
});
typedef $$ActivitiesTableUpdateCompanionBuilder = ActivitiesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> weekdays,
  Value<int> reminderHour,
  Value<int> reminderMinute,
  Value<bool> isActive,
  Value<int> rowid,
});

class $$ActivitiesTableFilterComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableFilterComposer({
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

  ColumnFilters<String> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActivitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableOrderingComposer({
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

  ColumnOrderings<String> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActivitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableAnnotationComposer({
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

  GeneratedColumn<String> get weekdays =>
      $composableBuilder(column: $table.weekdays, builder: (column) => column);

  GeneratedColumn<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);
}

class $$ActivitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActivitiesTable,
          ActivityRow,
          $$ActivitiesTableFilterComposer,
          $$ActivitiesTableOrderingComposer,
          $$ActivitiesTableAnnotationComposer,
          $$ActivitiesTableCreateCompanionBuilder,
          $$ActivitiesTableUpdateCompanionBuilder,
          (
            ActivityRow,
            BaseReferences<_$AppDatabase, $ActivitiesTable, ActivityRow>,
          ),
          ActivityRow,
          PrefetchHooks Function()
        > {
  $$ActivitiesTableTableManager(_$AppDatabase db, $ActivitiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> weekdays = const Value.absent(),
                Value<int> reminderHour = const Value.absent(),
                Value<int> reminderMinute = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivitiesCompanion(
                id: id,
                name: name,
                weekdays: weekdays,
                reminderHour: reminderHour,
                reminderMinute: reminderMinute,
                isActive: isActive,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String weekdays,
                required int reminderHour,
                required int reminderMinute,
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivitiesCompanion.insert(
                id: id,
                name: name,
                weekdays: weekdays,
                reminderHour: reminderHour,
                reminderMinute: reminderMinute,
                isActive: isActive,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActivitiesTable, ActivityRow>(table),
                  BaseReferences<_$AppDatabase, $ActivitiesTable, ActivityRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActivitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActivitiesTable,
      ActivityRow,
      $$ActivitiesTableFilterComposer,
      $$ActivitiesTableOrderingComposer,
      $$ActivitiesTableAnnotationComposer,
      $$ActivitiesTableCreateCompanionBuilder,
      $$ActivitiesTableUpdateCompanionBuilder,
      (
        ActivityRow,
        BaseReferences<_$AppDatabase, $ActivitiesTable, ActivityRow>,
      ),
      ActivityRow,
      PrefetchHooks Function()
    >;
typedef $$FocusRecordsTableCreateCompanionBuilder =
    FocusRecordsCompanion Function({
      required String id,
      required String sessionId,
      required String activityId,
      required DateTime date,
      required int plannedMin,
      required int actualMin,
      Value<int> extensionMin,
      Value<int> interruptedMin,
      Value<bool> breakSkipped,
      Value<int> rowid,
    });
typedef $$FocusRecordsTableUpdateCompanionBuilder =
    FocusRecordsCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<String> activityId,
      Value<DateTime> date,
      Value<int> plannedMin,
      Value<int> actualMin,
      Value<int> extensionMin,
      Value<int> interruptedMin,
      Value<bool> breakSkipped,
      Value<int> rowid,
    });

class $$FocusRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $FocusRecordsTable> {
  $$FocusRecordsTableFilterComposer({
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

  ColumnFilters<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plannedMin => $composableBuilder(
    column: $table.plannedMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualMin => $composableBuilder(
    column: $table.actualMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get extensionMin => $composableBuilder(
    column: $table.extensionMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get interruptedMin => $composableBuilder(
    column: $table.interruptedMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get breakSkipped => $composableBuilder(
    column: $table.breakSkipped,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FocusRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $FocusRecordsTable> {
  $$FocusRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plannedMin => $composableBuilder(
    column: $table.plannedMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualMin => $composableBuilder(
    column: $table.actualMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get extensionMin => $composableBuilder(
    column: $table.extensionMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get interruptedMin => $composableBuilder(
    column: $table.interruptedMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get breakSkipped => $composableBuilder(
    column: $table.breakSkipped,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FocusRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FocusRecordsTable> {
  $$FocusRecordsTableAnnotationComposer({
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

  GeneratedColumn<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get plannedMin => $composableBuilder(
    column: $table.plannedMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualMin =>
      $composableBuilder(column: $table.actualMin, builder: (column) => column);

  GeneratedColumn<int> get extensionMin => $composableBuilder(
    column: $table.extensionMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get interruptedMin => $composableBuilder(
    column: $table.interruptedMin,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get breakSkipped => $composableBuilder(
    column: $table.breakSkipped,
    builder: (column) => column,
  );
}

class $$FocusRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FocusRecordsTable,
          FocusRecordRow,
          $$FocusRecordsTableFilterComposer,
          $$FocusRecordsTableOrderingComposer,
          $$FocusRecordsTableAnnotationComposer,
          $$FocusRecordsTableCreateCompanionBuilder,
          $$FocusRecordsTableUpdateCompanionBuilder,
          (
            FocusRecordRow,
            BaseReferences<_$AppDatabase, $FocusRecordsTable, FocusRecordRow>,
          ),
          FocusRecordRow,
          PrefetchHooks Function()
        > {
  $$FocusRecordsTableTableManager(_$AppDatabase db, $FocusRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FocusRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FocusRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FocusRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> plannedMin = const Value.absent(),
                Value<int> actualMin = const Value.absent(),
                Value<int> extensionMin = const Value.absent(),
                Value<int> interruptedMin = const Value.absent(),
                Value<bool> breakSkipped = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FocusRecordsCompanion(
                id: id,
                sessionId: sessionId,
                activityId: activityId,
                date: date,
                plannedMin: plannedMin,
                actualMin: actualMin,
                extensionMin: extensionMin,
                interruptedMin: interruptedMin,
                breakSkipped: breakSkipped,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required String activityId,
                required DateTime date,
                required int plannedMin,
                required int actualMin,
                Value<int> extensionMin = const Value.absent(),
                Value<int> interruptedMin = const Value.absent(),
                Value<bool> breakSkipped = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FocusRecordsCompanion.insert(
                id: id,
                sessionId: sessionId,
                activityId: activityId,
                date: date,
                plannedMin: plannedMin,
                actualMin: actualMin,
                extensionMin: extensionMin,
                interruptedMin: interruptedMin,
                breakSkipped: breakSkipped,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FocusRecordsTable, FocusRecordRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FocusRecordsTable,
                    FocusRecordRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FocusRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FocusRecordsTable,
      FocusRecordRow,
      $$FocusRecordsTableFilterComposer,
      $$FocusRecordsTableOrderingComposer,
      $$FocusRecordsTableAnnotationComposer,
      $$FocusRecordsTableCreateCompanionBuilder,
      $$FocusRecordsTableUpdateCompanionBuilder,
      (
        FocusRecordRow,
        BaseReferences<_$AppDatabase, $FocusRecordsTable, FocusRecordRow>,
      ),
      FocusRecordRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ActivitiesTableTableManager get activities =>
      $$ActivitiesTableTableManager(_db, _db.activities);
  $$FocusRecordsTableTableManager get focusRecords =>
      $$FocusRecordsTableTableManager(_db, _db.focusRecords);
}
