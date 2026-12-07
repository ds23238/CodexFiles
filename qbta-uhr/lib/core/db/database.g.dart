// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AlarmsTable extends Alarms with TableInfo<$AlarmsTable, AlarmRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlarmsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _hourMeta = const VerificationMeta('hour');
  @override
  late final GeneratedColumn<int> hour = GeneratedColumn<int>(
    'hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minuteMeta = const VerificationMeta('minute');
  @override
  late final GeneratedColumn<int> minute = GeneratedColumn<int>(
    'minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekdaysMeta = const VerificationMeta(
    'weekdays',
  );
  @override
  late final GeneratedColumn<int> weekdays = GeneratedColumn<int>(
    'weekdays',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _oneShotDateMeta = const VerificationMeta(
    'oneShotDate',
  );
  @override
  late final GeneratedColumn<int> oneShotDate = GeneratedColumn<int>(
    'one_shot_date',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _soundIdMeta = const VerificationMeta(
    'soundId',
  );
  @override
  late final GeneratedColumn<String> soundId = GeneratedColumn<String>(
    'sound_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(Alarm.defaultSoundId),
  );
  static const VerificationMeta _vibrateMeta = const VerificationMeta(
    'vibrate',
  );
  @override
  late final GeneratedColumn<bool> vibrate = GeneratedColumn<bool>(
    'vibrate',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("vibrate" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _gradualVolumeSMeta = const VerificationMeta(
    'gradualVolumeS',
  );
  @override
  late final GeneratedColumn<int> gradualVolumeS = GeneratedColumn<int>(
    'gradual_volume_s',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _snoozeMinMeta = const VerificationMeta(
    'snoozeMin',
  );
  @override
  late final GeneratedColumn<int> snoozeMin = GeneratedColumn<int>(
    'snooze_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _skipUntilMeta = const VerificationMeta(
    'skipUntil',
  );
  @override
  late final GeneratedColumn<int> skipUntil = GeneratedColumn<int>(
    'skip_until',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _snoozedUntilMeta = const VerificationMeta(
    'snoozedUntil',
  );
  @override
  late final GeneratedColumn<int> snoozedUntil = GeneratedColumn<int>(
    'snoozed_until',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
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
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    hour,
    minute,
    weekdays,
    oneShotDate,
    enabled,
    label,
    soundId,
    vibrate,
    gradualVolumeS,
    snoozeMin,
    skipUntil,
    snoozedUntil,
    sortOrder,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alarms';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlarmRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('hour')) {
      context.handle(
        _hourMeta,
        hour.isAcceptableOrUnknown(data['hour']!, _hourMeta),
      );
    } else if (isInserting) {
      context.missing(_hourMeta);
    }
    if (data.containsKey('minute')) {
      context.handle(
        _minuteMeta,
        minute.isAcceptableOrUnknown(data['minute']!, _minuteMeta),
      );
    } else if (isInserting) {
      context.missing(_minuteMeta);
    }
    if (data.containsKey('weekdays')) {
      context.handle(
        _weekdaysMeta,
        weekdays.isAcceptableOrUnknown(data['weekdays']!, _weekdaysMeta),
      );
    }
    if (data.containsKey('one_shot_date')) {
      context.handle(
        _oneShotDateMeta,
        oneShotDate.isAcceptableOrUnknown(
          data['one_shot_date']!,
          _oneShotDateMeta,
        ),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('sound_id')) {
      context.handle(
        _soundIdMeta,
        soundId.isAcceptableOrUnknown(data['sound_id']!, _soundIdMeta),
      );
    }
    if (data.containsKey('vibrate')) {
      context.handle(
        _vibrateMeta,
        vibrate.isAcceptableOrUnknown(data['vibrate']!, _vibrateMeta),
      );
    }
    if (data.containsKey('gradual_volume_s')) {
      context.handle(
        _gradualVolumeSMeta,
        gradualVolumeS.isAcceptableOrUnknown(
          data['gradual_volume_s']!,
          _gradualVolumeSMeta,
        ),
      );
    }
    if (data.containsKey('snooze_min')) {
      context.handle(
        _snoozeMinMeta,
        snoozeMin.isAcceptableOrUnknown(data['snooze_min']!, _snoozeMinMeta),
      );
    }
    if (data.containsKey('skip_until')) {
      context.handle(
        _skipUntilMeta,
        skipUntil.isAcceptableOrUnknown(data['skip_until']!, _skipUntilMeta),
      );
    }
    if (data.containsKey('snoozed_until')) {
      context.handle(
        _snoozedUntilMeta,
        snoozedUntil.isAcceptableOrUnknown(
          data['snoozed_until']!,
          _snoozedUntilMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AlarmRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlarmRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      hour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hour'],
      )!,
      minute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute'],
      )!,
      weekdays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekdays'],
      )!,
      oneShotDate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}one_shot_date'],
      ),
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      soundId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sound_id'],
      )!,
      vibrate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}vibrate'],
      )!,
      gradualVolumeS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gradual_volume_s'],
      )!,
      snoozeMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}snooze_min'],
      ),
      skipUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}skip_until'],
      ),
      snoozedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}snoozed_until'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AlarmsTable createAlias(String alias) {
    return $AlarmsTable(attachedDatabase, alias);
  }
}

class AlarmRow extends DataClass implements Insertable<AlarmRow> {
  final int id;
  final int hour;
  final int minute;
  final int weekdays;
  final int? oneShotDate;
  final bool enabled;
  final String label;
  final String soundId;
  final bool vibrate;
  final int gradualVolumeS;
  final int? snoozeMin;
  final int? skipUntil;
  final int? snoozedUntil;
  final int sortOrder;
  final int createdAt;
  final int updatedAt;
  const AlarmRow({
    required this.id,
    required this.hour,
    required this.minute,
    required this.weekdays,
    this.oneShotDate,
    required this.enabled,
    required this.label,
    required this.soundId,
    required this.vibrate,
    required this.gradualVolumeS,
    this.snoozeMin,
    this.skipUntil,
    this.snoozedUntil,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['hour'] = Variable<int>(hour);
    map['minute'] = Variable<int>(minute);
    map['weekdays'] = Variable<int>(weekdays);
    if (!nullToAbsent || oneShotDate != null) {
      map['one_shot_date'] = Variable<int>(oneShotDate);
    }
    map['enabled'] = Variable<bool>(enabled);
    map['label'] = Variable<String>(label);
    map['sound_id'] = Variable<String>(soundId);
    map['vibrate'] = Variable<bool>(vibrate);
    map['gradual_volume_s'] = Variable<int>(gradualVolumeS);
    if (!nullToAbsent || snoozeMin != null) {
      map['snooze_min'] = Variable<int>(snoozeMin);
    }
    if (!nullToAbsent || skipUntil != null) {
      map['skip_until'] = Variable<int>(skipUntil);
    }
    if (!nullToAbsent || snoozedUntil != null) {
      map['snoozed_until'] = Variable<int>(snoozedUntil);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AlarmsCompanion toCompanion(bool nullToAbsent) {
    return AlarmsCompanion(
      id: Value(id),
      hour: Value(hour),
      minute: Value(minute),
      weekdays: Value(weekdays),
      oneShotDate: oneShotDate == null && nullToAbsent
          ? const Value.absent()
          : Value(oneShotDate),
      enabled: Value(enabled),
      label: Value(label),
      soundId: Value(soundId),
      vibrate: Value(vibrate),
      gradualVolumeS: Value(gradualVolumeS),
      snoozeMin: snoozeMin == null && nullToAbsent
          ? const Value.absent()
          : Value(snoozeMin),
      skipUntil: skipUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(skipUntil),
      snoozedUntil: snoozedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(snoozedUntil),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AlarmRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlarmRow(
      id: serializer.fromJson<int>(json['id']),
      hour: serializer.fromJson<int>(json['hour']),
      minute: serializer.fromJson<int>(json['minute']),
      weekdays: serializer.fromJson<int>(json['weekdays']),
      oneShotDate: serializer.fromJson<int?>(json['oneShotDate']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      label: serializer.fromJson<String>(json['label']),
      soundId: serializer.fromJson<String>(json['soundId']),
      vibrate: serializer.fromJson<bool>(json['vibrate']),
      gradualVolumeS: serializer.fromJson<int>(json['gradualVolumeS']),
      snoozeMin: serializer.fromJson<int?>(json['snoozeMin']),
      skipUntil: serializer.fromJson<int?>(json['skipUntil']),
      snoozedUntil: serializer.fromJson<int?>(json['snoozedUntil']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'hour': serializer.toJson<int>(hour),
      'minute': serializer.toJson<int>(minute),
      'weekdays': serializer.toJson<int>(weekdays),
      'oneShotDate': serializer.toJson<int?>(oneShotDate),
      'enabled': serializer.toJson<bool>(enabled),
      'label': serializer.toJson<String>(label),
      'soundId': serializer.toJson<String>(soundId),
      'vibrate': serializer.toJson<bool>(vibrate),
      'gradualVolumeS': serializer.toJson<int>(gradualVolumeS),
      'snoozeMin': serializer.toJson<int?>(snoozeMin),
      'skipUntil': serializer.toJson<int?>(skipUntil),
      'snoozedUntil': serializer.toJson<int?>(snoozedUntil),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AlarmRow copyWith({
    int? id,
    int? hour,
    int? minute,
    int? weekdays,
    Value<int?> oneShotDate = const Value.absent(),
    bool? enabled,
    String? label,
    String? soundId,
    bool? vibrate,
    int? gradualVolumeS,
    Value<int?> snoozeMin = const Value.absent(),
    Value<int?> skipUntil = const Value.absent(),
    Value<int?> snoozedUntil = const Value.absent(),
    int? sortOrder,
    int? createdAt,
    int? updatedAt,
  }) => AlarmRow(
    id: id ?? this.id,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
    weekdays: weekdays ?? this.weekdays,
    oneShotDate: oneShotDate.present ? oneShotDate.value : this.oneShotDate,
    enabled: enabled ?? this.enabled,
    label: label ?? this.label,
    soundId: soundId ?? this.soundId,
    vibrate: vibrate ?? this.vibrate,
    gradualVolumeS: gradualVolumeS ?? this.gradualVolumeS,
    snoozeMin: snoozeMin.present ? snoozeMin.value : this.snoozeMin,
    skipUntil: skipUntil.present ? skipUntil.value : this.skipUntil,
    snoozedUntil: snoozedUntil.present ? snoozedUntil.value : this.snoozedUntil,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AlarmRow copyWithCompanion(AlarmsCompanion data) {
    return AlarmRow(
      id: data.id.present ? data.id.value : this.id,
      hour: data.hour.present ? data.hour.value : this.hour,
      minute: data.minute.present ? data.minute.value : this.minute,
      weekdays: data.weekdays.present ? data.weekdays.value : this.weekdays,
      oneShotDate: data.oneShotDate.present
          ? data.oneShotDate.value
          : this.oneShotDate,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      label: data.label.present ? data.label.value : this.label,
      soundId: data.soundId.present ? data.soundId.value : this.soundId,
      vibrate: data.vibrate.present ? data.vibrate.value : this.vibrate,
      gradualVolumeS: data.gradualVolumeS.present
          ? data.gradualVolumeS.value
          : this.gradualVolumeS,
      snoozeMin: data.snoozeMin.present ? data.snoozeMin.value : this.snoozeMin,
      skipUntil: data.skipUntil.present ? data.skipUntil.value : this.skipUntil,
      snoozedUntil: data.snoozedUntil.present
          ? data.snoozedUntil.value
          : this.snoozedUntil,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlarmRow(')
          ..write('id: $id, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute, ')
          ..write('weekdays: $weekdays, ')
          ..write('oneShotDate: $oneShotDate, ')
          ..write('enabled: $enabled, ')
          ..write('label: $label, ')
          ..write('soundId: $soundId, ')
          ..write('vibrate: $vibrate, ')
          ..write('gradualVolumeS: $gradualVolumeS, ')
          ..write('snoozeMin: $snoozeMin, ')
          ..write('skipUntil: $skipUntil, ')
          ..write('snoozedUntil: $snoozedUntil, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    hour,
    minute,
    weekdays,
    oneShotDate,
    enabled,
    label,
    soundId,
    vibrate,
    gradualVolumeS,
    snoozeMin,
    skipUntil,
    snoozedUntil,
    sortOrder,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlarmRow &&
          other.id == this.id &&
          other.hour == this.hour &&
          other.minute == this.minute &&
          other.weekdays == this.weekdays &&
          other.oneShotDate == this.oneShotDate &&
          other.enabled == this.enabled &&
          other.label == this.label &&
          other.soundId == this.soundId &&
          other.vibrate == this.vibrate &&
          other.gradualVolumeS == this.gradualVolumeS &&
          other.snoozeMin == this.snoozeMin &&
          other.skipUntil == this.skipUntil &&
          other.snoozedUntil == this.snoozedUntil &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AlarmsCompanion extends UpdateCompanion<AlarmRow> {
  final Value<int> id;
  final Value<int> hour;
  final Value<int> minute;
  final Value<int> weekdays;
  final Value<int?> oneShotDate;
  final Value<bool> enabled;
  final Value<String> label;
  final Value<String> soundId;
  final Value<bool> vibrate;
  final Value<int> gradualVolumeS;
  final Value<int?> snoozeMin;
  final Value<int?> skipUntil;
  final Value<int?> snoozedUntil;
  final Value<int> sortOrder;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  const AlarmsCompanion({
    this.id = const Value.absent(),
    this.hour = const Value.absent(),
    this.minute = const Value.absent(),
    this.weekdays = const Value.absent(),
    this.oneShotDate = const Value.absent(),
    this.enabled = const Value.absent(),
    this.label = const Value.absent(),
    this.soundId = const Value.absent(),
    this.vibrate = const Value.absent(),
    this.gradualVolumeS = const Value.absent(),
    this.snoozeMin = const Value.absent(),
    this.skipUntil = const Value.absent(),
    this.snoozedUntil = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  AlarmsCompanion.insert({
    this.id = const Value.absent(),
    required int hour,
    required int minute,
    this.weekdays = const Value.absent(),
    this.oneShotDate = const Value.absent(),
    this.enabled = const Value.absent(),
    this.label = const Value.absent(),
    this.soundId = const Value.absent(),
    this.vibrate = const Value.absent(),
    this.gradualVolumeS = const Value.absent(),
    this.snoozeMin = const Value.absent(),
    this.skipUntil = const Value.absent(),
    this.snoozedUntil = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required int createdAt,
    required int updatedAt,
  }) : hour = Value(hour),
       minute = Value(minute),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AlarmRow> custom({
    Expression<int>? id,
    Expression<int>? hour,
    Expression<int>? minute,
    Expression<int>? weekdays,
    Expression<int>? oneShotDate,
    Expression<bool>? enabled,
    Expression<String>? label,
    Expression<String>? soundId,
    Expression<bool>? vibrate,
    Expression<int>? gradualVolumeS,
    Expression<int>? snoozeMin,
    Expression<int>? skipUntil,
    Expression<int>? snoozedUntil,
    Expression<int>? sortOrder,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (hour != null) 'hour': hour,
      if (minute != null) 'minute': minute,
      if (weekdays != null) 'weekdays': weekdays,
      if (oneShotDate != null) 'one_shot_date': oneShotDate,
      if (enabled != null) 'enabled': enabled,
      if (label != null) 'label': label,
      if (soundId != null) 'sound_id': soundId,
      if (vibrate != null) 'vibrate': vibrate,
      if (gradualVolumeS != null) 'gradual_volume_s': gradualVolumeS,
      if (snoozeMin != null) 'snooze_min': snoozeMin,
      if (skipUntil != null) 'skip_until': skipUntil,
      if (snoozedUntil != null) 'snoozed_until': snoozedUntil,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  AlarmsCompanion copyWith({
    Value<int>? id,
    Value<int>? hour,
    Value<int>? minute,
    Value<int>? weekdays,
    Value<int?>? oneShotDate,
    Value<bool>? enabled,
    Value<String>? label,
    Value<String>? soundId,
    Value<bool>? vibrate,
    Value<int>? gradualVolumeS,
    Value<int?>? snoozeMin,
    Value<int?>? skipUntil,
    Value<int?>? snoozedUntil,
    Value<int>? sortOrder,
    Value<int>? createdAt,
    Value<int>? updatedAt,
  }) {
    return AlarmsCompanion(
      id: id ?? this.id,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      weekdays: weekdays ?? this.weekdays,
      oneShotDate: oneShotDate ?? this.oneShotDate,
      enabled: enabled ?? this.enabled,
      label: label ?? this.label,
      soundId: soundId ?? this.soundId,
      vibrate: vibrate ?? this.vibrate,
      gradualVolumeS: gradualVolumeS ?? this.gradualVolumeS,
      snoozeMin: snoozeMin ?? this.snoozeMin,
      skipUntil: skipUntil ?? this.skipUntil,
      snoozedUntil: snoozedUntil ?? this.snoozedUntil,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (hour.present) {
      map['hour'] = Variable<int>(hour.value);
    }
    if (minute.present) {
      map['minute'] = Variable<int>(minute.value);
    }
    if (weekdays.present) {
      map['weekdays'] = Variable<int>(weekdays.value);
    }
    if (oneShotDate.present) {
      map['one_shot_date'] = Variable<int>(oneShotDate.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (soundId.present) {
      map['sound_id'] = Variable<String>(soundId.value);
    }
    if (vibrate.present) {
      map['vibrate'] = Variable<bool>(vibrate.value);
    }
    if (gradualVolumeS.present) {
      map['gradual_volume_s'] = Variable<int>(gradualVolumeS.value);
    }
    if (snoozeMin.present) {
      map['snooze_min'] = Variable<int>(snoozeMin.value);
    }
    if (skipUntil.present) {
      map['skip_until'] = Variable<int>(skipUntil.value);
    }
    if (snoozedUntil.present) {
      map['snoozed_until'] = Variable<int>(snoozedUntil.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlarmsCompanion(')
          ..write('id: $id, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute, ')
          ..write('weekdays: $weekdays, ')
          ..write('oneShotDate: $oneShotDate, ')
          ..write('enabled: $enabled, ')
          ..write('label: $label, ')
          ..write('soundId: $soundId, ')
          ..write('vibrate: $vibrate, ')
          ..write('gradualVolumeS: $gradualVolumeS, ')
          ..write('snoozeMin: $snoozeMin, ')
          ..write('skipUntil: $skipUntil, ')
          ..write('snoozedUntil: $snoozedUntil, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $WorldClocksTable extends WorldClocks
    with TableInfo<$WorldClocksTable, WorldClockRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorldClocksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _tzIdMeta = const VerificationMeta('tzId');
  @override
  late final GeneratedColumn<String> tzId = GeneratedColumn<String>(
    'tz_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cityIdMeta = const VerificationMeta('cityId');
  @override
  late final GeneratedColumn<int> cityId = GeneratedColumn<int>(
    'city_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tzId,
    cityId,
    displayName,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'world_clocks';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorldClockRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tz_id')) {
      context.handle(
        _tzIdMeta,
        tzId.isAcceptableOrUnknown(data['tz_id']!, _tzIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tzIdMeta);
    }
    if (data.containsKey('city_id')) {
      context.handle(
        _cityIdMeta,
        cityId.isAcceptableOrUnknown(data['city_id']!, _cityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cityIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorldClockRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorldClockRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tzId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tz_id'],
      )!,
      cityId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}city_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $WorldClocksTable createAlias(String alias) {
    return $WorldClocksTable(attachedDatabase, alias);
  }
}

class WorldClockRow extends DataClass implements Insertable<WorldClockRow> {
  final int id;
  final String tzId;
  final int cityId;
  final String displayName;
  final int sortOrder;
  const WorldClockRow({
    required this.id,
    required this.tzId,
    required this.cityId,
    required this.displayName,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tz_id'] = Variable<String>(tzId);
    map['city_id'] = Variable<int>(cityId);
    map['display_name'] = Variable<String>(displayName);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  WorldClocksCompanion toCompanion(bool nullToAbsent) {
    return WorldClocksCompanion(
      id: Value(id),
      tzId: Value(tzId),
      cityId: Value(cityId),
      displayName: Value(displayName),
      sortOrder: Value(sortOrder),
    );
  }

  factory WorldClockRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorldClockRow(
      id: serializer.fromJson<int>(json['id']),
      tzId: serializer.fromJson<String>(json['tzId']),
      cityId: serializer.fromJson<int>(json['cityId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tzId': serializer.toJson<String>(tzId),
      'cityId': serializer.toJson<int>(cityId),
      'displayName': serializer.toJson<String>(displayName),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  WorldClockRow copyWith({
    int? id,
    String? tzId,
    int? cityId,
    String? displayName,
    int? sortOrder,
  }) => WorldClockRow(
    id: id ?? this.id,
    tzId: tzId ?? this.tzId,
    cityId: cityId ?? this.cityId,
    displayName: displayName ?? this.displayName,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  WorldClockRow copyWithCompanion(WorldClocksCompanion data) {
    return WorldClockRow(
      id: data.id.present ? data.id.value : this.id,
      tzId: data.tzId.present ? data.tzId.value : this.tzId,
      cityId: data.cityId.present ? data.cityId.value : this.cityId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorldClockRow(')
          ..write('id: $id, ')
          ..write('tzId: $tzId, ')
          ..write('cityId: $cityId, ')
          ..write('displayName: $displayName, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, tzId, cityId, displayName, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorldClockRow &&
          other.id == this.id &&
          other.tzId == this.tzId &&
          other.cityId == this.cityId &&
          other.displayName == this.displayName &&
          other.sortOrder == this.sortOrder);
}

class WorldClocksCompanion extends UpdateCompanion<WorldClockRow> {
  final Value<int> id;
  final Value<String> tzId;
  final Value<int> cityId;
  final Value<String> displayName;
  final Value<int> sortOrder;
  const WorldClocksCompanion({
    this.id = const Value.absent(),
    this.tzId = const Value.absent(),
    this.cityId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  WorldClocksCompanion.insert({
    this.id = const Value.absent(),
    required String tzId,
    required int cityId,
    required String displayName,
    this.sortOrder = const Value.absent(),
  }) : tzId = Value(tzId),
       cityId = Value(cityId),
       displayName = Value(displayName);
  static Insertable<WorldClockRow> custom({
    Expression<int>? id,
    Expression<String>? tzId,
    Expression<int>? cityId,
    Expression<String>? displayName,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tzId != null) 'tz_id': tzId,
      if (cityId != null) 'city_id': cityId,
      if (displayName != null) 'display_name': displayName,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  WorldClocksCompanion copyWith({
    Value<int>? id,
    Value<String>? tzId,
    Value<int>? cityId,
    Value<String>? displayName,
    Value<int>? sortOrder,
  }) {
    return WorldClocksCompanion(
      id: id ?? this.id,
      tzId: tzId ?? this.tzId,
      cityId: cityId ?? this.cityId,
      displayName: displayName ?? this.displayName,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tzId.present) {
      map['tz_id'] = Variable<String>(tzId.value);
    }
    if (cityId.present) {
      map['city_id'] = Variable<int>(cityId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorldClocksCompanion(')
          ..write('id: $id, ')
          ..write('tzId: $tzId, ')
          ..write('cityId: $cityId, ')
          ..write('displayName: $displayName, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $TimersTable extends Timers with TableInfo<$TimersTable, TimerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TimersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('idle'),
  );
  static const VerificationMeta _endsAtUtcMsMeta = const VerificationMeta(
    'endsAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> endsAtUtcMs = GeneratedColumn<int>(
    'ends_at_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remainingMsMeta = const VerificationMeta(
    'remainingMs',
  );
  @override
  late final GeneratedColumn<int> remainingMs = GeneratedColumn<int>(
    'remaining_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _soundIdMeta = const VerificationMeta(
    'soundId',
  );
  @override
  late final GeneratedColumn<String> soundId = GeneratedColumn<String>(
    'sound_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(CountdownTimer.defaultSoundId),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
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
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    label,
    durationMs,
    state,
    endsAtUtcMs,
    remainingMs,
    soundId,
    sortOrder,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'timers';
  @override
  VerificationContext validateIntegrity(
    Insertable<TimerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    if (data.containsKey('ends_at_utc_ms')) {
      context.handle(
        _endsAtUtcMsMeta,
        endsAtUtcMs.isAcceptableOrUnknown(
          data['ends_at_utc_ms']!,
          _endsAtUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('remaining_ms')) {
      context.handle(
        _remainingMsMeta,
        remainingMs.isAcceptableOrUnknown(
          data['remaining_ms']!,
          _remainingMsMeta,
        ),
      );
    }
    if (data.containsKey('sound_id')) {
      context.handle(
        _soundIdMeta,
        soundId.isAcceptableOrUnknown(data['sound_id']!, _soundIdMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TimerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TimerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      endsAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ends_at_utc_ms'],
      ),
      remainingMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remaining_ms'],
      ),
      soundId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sound_id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TimersTable createAlias(String alias) {
    return $TimersTable(attachedDatabase, alias);
  }
}

class TimerRow extends DataClass implements Insertable<TimerRow> {
  final int id;
  final String label;
  final int durationMs;
  final String state;
  final int? endsAtUtcMs;
  final int? remainingMs;
  final String soundId;
  final int sortOrder;
  final int createdAt;
  const TimerRow({
    required this.id,
    required this.label,
    required this.durationMs,
    required this.state,
    this.endsAtUtcMs,
    this.remainingMs,
    required this.soundId,
    required this.sortOrder,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['label'] = Variable<String>(label);
    map['duration_ms'] = Variable<int>(durationMs);
    map['state'] = Variable<String>(state);
    if (!nullToAbsent || endsAtUtcMs != null) {
      map['ends_at_utc_ms'] = Variable<int>(endsAtUtcMs);
    }
    if (!nullToAbsent || remainingMs != null) {
      map['remaining_ms'] = Variable<int>(remainingMs);
    }
    map['sound_id'] = Variable<String>(soundId);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  TimersCompanion toCompanion(bool nullToAbsent) {
    return TimersCompanion(
      id: Value(id),
      label: Value(label),
      durationMs: Value(durationMs),
      state: Value(state),
      endsAtUtcMs: endsAtUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(endsAtUtcMs),
      remainingMs: remainingMs == null && nullToAbsent
          ? const Value.absent()
          : Value(remainingMs),
      soundId: Value(soundId),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
    );
  }

  factory TimerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TimerRow(
      id: serializer.fromJson<int>(json['id']),
      label: serializer.fromJson<String>(json['label']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      state: serializer.fromJson<String>(json['state']),
      endsAtUtcMs: serializer.fromJson<int?>(json['endsAtUtcMs']),
      remainingMs: serializer.fromJson<int?>(json['remainingMs']),
      soundId: serializer.fromJson<String>(json['soundId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'label': serializer.toJson<String>(label),
      'durationMs': serializer.toJson<int>(durationMs),
      'state': serializer.toJson<String>(state),
      'endsAtUtcMs': serializer.toJson<int?>(endsAtUtcMs),
      'remainingMs': serializer.toJson<int?>(remainingMs),
      'soundId': serializer.toJson<String>(soundId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  TimerRow copyWith({
    int? id,
    String? label,
    int? durationMs,
    String? state,
    Value<int?> endsAtUtcMs = const Value.absent(),
    Value<int?> remainingMs = const Value.absent(),
    String? soundId,
    int? sortOrder,
    int? createdAt,
  }) => TimerRow(
    id: id ?? this.id,
    label: label ?? this.label,
    durationMs: durationMs ?? this.durationMs,
    state: state ?? this.state,
    endsAtUtcMs: endsAtUtcMs.present ? endsAtUtcMs.value : this.endsAtUtcMs,
    remainingMs: remainingMs.present ? remainingMs.value : this.remainingMs,
    soundId: soundId ?? this.soundId,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
  );
  TimerRow copyWithCompanion(TimersCompanion data) {
    return TimerRow(
      id: data.id.present ? data.id.value : this.id,
      label: data.label.present ? data.label.value : this.label,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      state: data.state.present ? data.state.value : this.state,
      endsAtUtcMs: data.endsAtUtcMs.present
          ? data.endsAtUtcMs.value
          : this.endsAtUtcMs,
      remainingMs: data.remainingMs.present
          ? data.remainingMs.value
          : this.remainingMs,
      soundId: data.soundId.present ? data.soundId.value : this.soundId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TimerRow(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('durationMs: $durationMs, ')
          ..write('state: $state, ')
          ..write('endsAtUtcMs: $endsAtUtcMs, ')
          ..write('remainingMs: $remainingMs, ')
          ..write('soundId: $soundId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    label,
    durationMs,
    state,
    endsAtUtcMs,
    remainingMs,
    soundId,
    sortOrder,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TimerRow &&
          other.id == this.id &&
          other.label == this.label &&
          other.durationMs == this.durationMs &&
          other.state == this.state &&
          other.endsAtUtcMs == this.endsAtUtcMs &&
          other.remainingMs == this.remainingMs &&
          other.soundId == this.soundId &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt);
}

class TimersCompanion extends UpdateCompanion<TimerRow> {
  final Value<int> id;
  final Value<String> label;
  final Value<int> durationMs;
  final Value<String> state;
  final Value<int?> endsAtUtcMs;
  final Value<int?> remainingMs;
  final Value<String> soundId;
  final Value<int> sortOrder;
  final Value<int> createdAt;
  const TimersCompanion({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.state = const Value.absent(),
    this.endsAtUtcMs = const Value.absent(),
    this.remainingMs = const Value.absent(),
    this.soundId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TimersCompanion.insert({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    required int durationMs,
    this.state = const Value.absent(),
    this.endsAtUtcMs = const Value.absent(),
    this.remainingMs = const Value.absent(),
    this.soundId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required int createdAt,
  }) : durationMs = Value(durationMs),
       createdAt = Value(createdAt);
  static Insertable<TimerRow> custom({
    Expression<int>? id,
    Expression<String>? label,
    Expression<int>? durationMs,
    Expression<String>? state,
    Expression<int>? endsAtUtcMs,
    Expression<int>? remainingMs,
    Expression<String>? soundId,
    Expression<int>? sortOrder,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (label != null) 'label': label,
      if (durationMs != null) 'duration_ms': durationMs,
      if (state != null) 'state': state,
      if (endsAtUtcMs != null) 'ends_at_utc_ms': endsAtUtcMs,
      if (remainingMs != null) 'remaining_ms': remainingMs,
      if (soundId != null) 'sound_id': soundId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TimersCompanion copyWith({
    Value<int>? id,
    Value<String>? label,
    Value<int>? durationMs,
    Value<String>? state,
    Value<int?>? endsAtUtcMs,
    Value<int?>? remainingMs,
    Value<String>? soundId,
    Value<int>? sortOrder,
    Value<int>? createdAt,
  }) {
    return TimersCompanion(
      id: id ?? this.id,
      label: label ?? this.label,
      durationMs: durationMs ?? this.durationMs,
      state: state ?? this.state,
      endsAtUtcMs: endsAtUtcMs ?? this.endsAtUtcMs,
      remainingMs: remainingMs ?? this.remainingMs,
      soundId: soundId ?? this.soundId,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (endsAtUtcMs.present) {
      map['ends_at_utc_ms'] = Variable<int>(endsAtUtcMs.value);
    }
    if (remainingMs.present) {
      map['remaining_ms'] = Variable<int>(remainingMs.value);
    }
    if (soundId.present) {
      map['sound_id'] = Variable<String>(soundId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TimersCompanion(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('durationMs: $durationMs, ')
          ..write('state: $state, ')
          ..write('endsAtUtcMs: $endsAtUtcMs, ')
          ..write('remainingMs: $remainingMs, ')
          ..write('soundId: $soundId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $TimerPresetsTable extends TimerPresets
    with TableInfo<$TimerPresetsTable, TimerPresetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TimerPresetsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, label, durationMs, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'timer_presets';
  @override
  VerificationContext validateIntegrity(
    Insertable<TimerPresetRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TimerPresetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TimerPresetRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $TimerPresetsTable createAlias(String alias) {
    return $TimerPresetsTable(attachedDatabase, alias);
  }
}

class TimerPresetRow extends DataClass implements Insertable<TimerPresetRow> {
  final int id;
  final String label;
  final int durationMs;
  final int sortOrder;
  const TimerPresetRow({
    required this.id,
    required this.label,
    required this.durationMs,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['label'] = Variable<String>(label);
    map['duration_ms'] = Variable<int>(durationMs);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  TimerPresetsCompanion toCompanion(bool nullToAbsent) {
    return TimerPresetsCompanion(
      id: Value(id),
      label: Value(label),
      durationMs: Value(durationMs),
      sortOrder: Value(sortOrder),
    );
  }

  factory TimerPresetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TimerPresetRow(
      id: serializer.fromJson<int>(json['id']),
      label: serializer.fromJson<String>(json['label']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'label': serializer.toJson<String>(label),
      'durationMs': serializer.toJson<int>(durationMs),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  TimerPresetRow copyWith({
    int? id,
    String? label,
    int? durationMs,
    int? sortOrder,
  }) => TimerPresetRow(
    id: id ?? this.id,
    label: label ?? this.label,
    durationMs: durationMs ?? this.durationMs,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  TimerPresetRow copyWithCompanion(TimerPresetsCompanion data) {
    return TimerPresetRow(
      id: data.id.present ? data.id.value : this.id,
      label: data.label.present ? data.label.value : this.label,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TimerPresetRow(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('durationMs: $durationMs, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, label, durationMs, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TimerPresetRow &&
          other.id == this.id &&
          other.label == this.label &&
          other.durationMs == this.durationMs &&
          other.sortOrder == this.sortOrder);
}

class TimerPresetsCompanion extends UpdateCompanion<TimerPresetRow> {
  final Value<int> id;
  final Value<String> label;
  final Value<int> durationMs;
  final Value<int> sortOrder;
  const TimerPresetsCompanion({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  TimerPresetsCompanion.insert({
    this.id = const Value.absent(),
    required String label,
    required int durationMs,
    this.sortOrder = const Value.absent(),
  }) : label = Value(label),
       durationMs = Value(durationMs);
  static Insertable<TimerPresetRow> custom({
    Expression<int>? id,
    Expression<String>? label,
    Expression<int>? durationMs,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (label != null) 'label': label,
      if (durationMs != null) 'duration_ms': durationMs,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  TimerPresetsCompanion copyWith({
    Value<int>? id,
    Value<String>? label,
    Value<int>? durationMs,
    Value<int>? sortOrder,
  }) {
    return TimerPresetsCompanion(
      id: id ?? this.id,
      label: label ?? this.label,
      durationMs: durationMs ?? this.durationMs,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TimerPresetsCompanion(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('durationMs: $durationMs, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $StopwatchTableTable extends StopwatchTable
    with TableInfo<$StopwatchTableTable, StopwatchRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StopwatchTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('idle'),
  );
  static const VerificationMeta _startedAtUtcMsMeta = const VerificationMeta(
    'startedAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> startedAtUtcMs = GeneratedColumn<int>(
    'started_at_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accumulatedMsMeta = const VerificationMeta(
    'accumulatedMs',
  );
  @override
  late final GeneratedColumn<int> accumulatedMs = GeneratedColumn<int>(
    'accumulated_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    state,
    startedAtUtcMs,
    accumulatedMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stopwatch';
  @override
  VerificationContext validateIntegrity(
    Insertable<StopwatchRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    if (data.containsKey('started_at_utc_ms')) {
      context.handle(
        _startedAtUtcMsMeta,
        startedAtUtcMs.isAcceptableOrUnknown(
          data['started_at_utc_ms']!,
          _startedAtUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('accumulated_ms')) {
      context.handle(
        _accumulatedMsMeta,
        accumulatedMs.isAcceptableOrUnknown(
          data['accumulated_ms']!,
          _accumulatedMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StopwatchRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StopwatchRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      startedAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at_utc_ms'],
      ),
      accumulatedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}accumulated_ms'],
      )!,
    );
  }

  @override
  $StopwatchTableTable createAlias(String alias) {
    return $StopwatchTableTable(attachedDatabase, alias);
  }
}

class StopwatchRow extends DataClass implements Insertable<StopwatchRow> {
  final int id;
  final String state;
  final int? startedAtUtcMs;
  final int accumulatedMs;
  const StopwatchRow({
    required this.id,
    required this.state,
    this.startedAtUtcMs,
    required this.accumulatedMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['state'] = Variable<String>(state);
    if (!nullToAbsent || startedAtUtcMs != null) {
      map['started_at_utc_ms'] = Variable<int>(startedAtUtcMs);
    }
    map['accumulated_ms'] = Variable<int>(accumulatedMs);
    return map;
  }

  StopwatchTableCompanion toCompanion(bool nullToAbsent) {
    return StopwatchTableCompanion(
      id: Value(id),
      state: Value(state),
      startedAtUtcMs: startedAtUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAtUtcMs),
      accumulatedMs: Value(accumulatedMs),
    );
  }

  factory StopwatchRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StopwatchRow(
      id: serializer.fromJson<int>(json['id']),
      state: serializer.fromJson<String>(json['state']),
      startedAtUtcMs: serializer.fromJson<int?>(json['startedAtUtcMs']),
      accumulatedMs: serializer.fromJson<int>(json['accumulatedMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'state': serializer.toJson<String>(state),
      'startedAtUtcMs': serializer.toJson<int?>(startedAtUtcMs),
      'accumulatedMs': serializer.toJson<int>(accumulatedMs),
    };
  }

  StopwatchRow copyWith({
    int? id,
    String? state,
    Value<int?> startedAtUtcMs = const Value.absent(),
    int? accumulatedMs,
  }) => StopwatchRow(
    id: id ?? this.id,
    state: state ?? this.state,
    startedAtUtcMs: startedAtUtcMs.present
        ? startedAtUtcMs.value
        : this.startedAtUtcMs,
    accumulatedMs: accumulatedMs ?? this.accumulatedMs,
  );
  StopwatchRow copyWithCompanion(StopwatchTableCompanion data) {
    return StopwatchRow(
      id: data.id.present ? data.id.value : this.id,
      state: data.state.present ? data.state.value : this.state,
      startedAtUtcMs: data.startedAtUtcMs.present
          ? data.startedAtUtcMs.value
          : this.startedAtUtcMs,
      accumulatedMs: data.accumulatedMs.present
          ? data.accumulatedMs.value
          : this.accumulatedMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StopwatchRow(')
          ..write('id: $id, ')
          ..write('state: $state, ')
          ..write('startedAtUtcMs: $startedAtUtcMs, ')
          ..write('accumulatedMs: $accumulatedMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, state, startedAtUtcMs, accumulatedMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StopwatchRow &&
          other.id == this.id &&
          other.state == this.state &&
          other.startedAtUtcMs == this.startedAtUtcMs &&
          other.accumulatedMs == this.accumulatedMs);
}

class StopwatchTableCompanion extends UpdateCompanion<StopwatchRow> {
  final Value<int> id;
  final Value<String> state;
  final Value<int?> startedAtUtcMs;
  final Value<int> accumulatedMs;
  const StopwatchTableCompanion({
    this.id = const Value.absent(),
    this.state = const Value.absent(),
    this.startedAtUtcMs = const Value.absent(),
    this.accumulatedMs = const Value.absent(),
  });
  StopwatchTableCompanion.insert({
    this.id = const Value.absent(),
    this.state = const Value.absent(),
    this.startedAtUtcMs = const Value.absent(),
    this.accumulatedMs = const Value.absent(),
  });
  static Insertable<StopwatchRow> custom({
    Expression<int>? id,
    Expression<String>? state,
    Expression<int>? startedAtUtcMs,
    Expression<int>? accumulatedMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (state != null) 'state': state,
      if (startedAtUtcMs != null) 'started_at_utc_ms': startedAtUtcMs,
      if (accumulatedMs != null) 'accumulated_ms': accumulatedMs,
    });
  }

  StopwatchTableCompanion copyWith({
    Value<int>? id,
    Value<String>? state,
    Value<int?>? startedAtUtcMs,
    Value<int>? accumulatedMs,
  }) {
    return StopwatchTableCompanion(
      id: id ?? this.id,
      state: state ?? this.state,
      startedAtUtcMs: startedAtUtcMs ?? this.startedAtUtcMs,
      accumulatedMs: accumulatedMs ?? this.accumulatedMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (startedAtUtcMs.present) {
      map['started_at_utc_ms'] = Variable<int>(startedAtUtcMs.value);
    }
    if (accumulatedMs.present) {
      map['accumulated_ms'] = Variable<int>(accumulatedMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StopwatchTableCompanion(')
          ..write('id: $id, ')
          ..write('state: $state, ')
          ..write('startedAtUtcMs: $startedAtUtcMs, ')
          ..write('accumulatedMs: $accumulatedMs')
          ..write(')'))
        .toString();
  }
}

class $LapsTable extends Laps with TableInfo<$LapsTable, LapRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LapsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _lapIndexMeta = const VerificationMeta(
    'lapIndex',
  );
  @override
  late final GeneratedColumn<int> lapIndex = GeneratedColumn<int>(
    'lap_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lapMsMeta = const VerificationMeta('lapMs');
  @override
  late final GeneratedColumn<int> lapMs = GeneratedColumn<int>(
    'lap_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalMsMeta = const VerificationMeta(
    'totalMs',
  );
  @override
  late final GeneratedColumn<int> totalMs = GeneratedColumn<int>(
    'total_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, lapIndex, lapMs, totalMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'laps';
  @override
  VerificationContext validateIntegrity(
    Insertable<LapRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('lap_index')) {
      context.handle(
        _lapIndexMeta,
        lapIndex.isAcceptableOrUnknown(data['lap_index']!, _lapIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_lapIndexMeta);
    }
    if (data.containsKey('lap_ms')) {
      context.handle(
        _lapMsMeta,
        lapMs.isAcceptableOrUnknown(data['lap_ms']!, _lapMsMeta),
      );
    } else if (isInserting) {
      context.missing(_lapMsMeta);
    }
    if (data.containsKey('total_ms')) {
      context.handle(
        _totalMsMeta,
        totalMs.isAcceptableOrUnknown(data['total_ms']!, _totalMsMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LapRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LapRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lapIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lap_index'],
      )!,
      lapMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lap_ms'],
      )!,
      totalMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_ms'],
      )!,
    );
  }

  @override
  $LapsTable createAlias(String alias) {
    return $LapsTable(attachedDatabase, alias);
  }
}

class LapRow extends DataClass implements Insertable<LapRow> {
  final int id;
  final int lapIndex;
  final int lapMs;
  final int totalMs;
  const LapRow({
    required this.id,
    required this.lapIndex,
    required this.lapMs,
    required this.totalMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['lap_index'] = Variable<int>(lapIndex);
    map['lap_ms'] = Variable<int>(lapMs);
    map['total_ms'] = Variable<int>(totalMs);
    return map;
  }

  LapsCompanion toCompanion(bool nullToAbsent) {
    return LapsCompanion(
      id: Value(id),
      lapIndex: Value(lapIndex),
      lapMs: Value(lapMs),
      totalMs: Value(totalMs),
    );
  }

  factory LapRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LapRow(
      id: serializer.fromJson<int>(json['id']),
      lapIndex: serializer.fromJson<int>(json['lapIndex']),
      lapMs: serializer.fromJson<int>(json['lapMs']),
      totalMs: serializer.fromJson<int>(json['totalMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lapIndex': serializer.toJson<int>(lapIndex),
      'lapMs': serializer.toJson<int>(lapMs),
      'totalMs': serializer.toJson<int>(totalMs),
    };
  }

  LapRow copyWith({int? id, int? lapIndex, int? lapMs, int? totalMs}) => LapRow(
    id: id ?? this.id,
    lapIndex: lapIndex ?? this.lapIndex,
    lapMs: lapMs ?? this.lapMs,
    totalMs: totalMs ?? this.totalMs,
  );
  LapRow copyWithCompanion(LapsCompanion data) {
    return LapRow(
      id: data.id.present ? data.id.value : this.id,
      lapIndex: data.lapIndex.present ? data.lapIndex.value : this.lapIndex,
      lapMs: data.lapMs.present ? data.lapMs.value : this.lapMs,
      totalMs: data.totalMs.present ? data.totalMs.value : this.totalMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LapRow(')
          ..write('id: $id, ')
          ..write('lapIndex: $lapIndex, ')
          ..write('lapMs: $lapMs, ')
          ..write('totalMs: $totalMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, lapIndex, lapMs, totalMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LapRow &&
          other.id == this.id &&
          other.lapIndex == this.lapIndex &&
          other.lapMs == this.lapMs &&
          other.totalMs == this.totalMs);
}

class LapsCompanion extends UpdateCompanion<LapRow> {
  final Value<int> id;
  final Value<int> lapIndex;
  final Value<int> lapMs;
  final Value<int> totalMs;
  const LapsCompanion({
    this.id = const Value.absent(),
    this.lapIndex = const Value.absent(),
    this.lapMs = const Value.absent(),
    this.totalMs = const Value.absent(),
  });
  LapsCompanion.insert({
    this.id = const Value.absent(),
    required int lapIndex,
    required int lapMs,
    required int totalMs,
  }) : lapIndex = Value(lapIndex),
       lapMs = Value(lapMs),
       totalMs = Value(totalMs);
  static Insertable<LapRow> custom({
    Expression<int>? id,
    Expression<int>? lapIndex,
    Expression<int>? lapMs,
    Expression<int>? totalMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lapIndex != null) 'lap_index': lapIndex,
      if (lapMs != null) 'lap_ms': lapMs,
      if (totalMs != null) 'total_ms': totalMs,
    });
  }

  LapsCompanion copyWith({
    Value<int>? id,
    Value<int>? lapIndex,
    Value<int>? lapMs,
    Value<int>? totalMs,
  }) {
    return LapsCompanion(
      id: id ?? this.id,
      lapIndex: lapIndex ?? this.lapIndex,
      lapMs: lapMs ?? this.lapMs,
      totalMs: totalMs ?? this.totalMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lapIndex.present) {
      map['lap_index'] = Variable<int>(lapIndex.value);
    }
    if (lapMs.present) {
      map['lap_ms'] = Variable<int>(lapMs.value);
    }
    if (totalMs.present) {
      map['total_ms'] = Variable<int>(totalMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LapsCompanion(')
          ..write('id: $id, ')
          ..write('lapIndex: $lapIndex, ')
          ..write('lapMs: $lapMs, ')
          ..write('totalMs: $totalMs')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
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
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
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
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AlarmsTable alarms = $AlarmsTable(this);
  late final $WorldClocksTable worldClocks = $WorldClocksTable(this);
  late final $TimersTable timers = $TimersTable(this);
  late final $TimerPresetsTable timerPresets = $TimerPresetsTable(this);
  late final $StopwatchTableTable stopwatchTable = $StopwatchTableTable(this);
  late final $LapsTable laps = $LapsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    alarms,
    worldClocks,
    timers,
    timerPresets,
    stopwatchTable,
    laps,
    settings,
  ];
}

typedef $$AlarmsTableCreateCompanionBuilder = AlarmsCompanion Function({
  Value<int> id,
  required int hour,
  required int minute,
  Value<int> weekdays,
  Value<int?> oneShotDate,
  Value<bool> enabled,
  Value<String> label,
  Value<String> soundId,
  Value<bool> vibrate,
  Value<int> gradualVolumeS,
  Value<int?> snoozeMin,
  Value<int?> skipUntil,
  Value<int?> snoozedUntil,
  Value<int> sortOrder,
  required int createdAt,
  required int updatedAt,
});
typedef $$AlarmsTableUpdateCompanionBuilder = AlarmsCompanion Function({
  Value<int> id,
  Value<int> hour,
  Value<int> minute,
  Value<int> weekdays,
  Value<int?> oneShotDate,
  Value<bool> enabled,
  Value<String> label,
  Value<String> soundId,
  Value<bool> vibrate,
  Value<int> gradualVolumeS,
  Value<int?> snoozeMin,
  Value<int?> skipUntil,
  Value<int?> snoozedUntil,
  Value<int> sortOrder,
  Value<int> createdAt,
  Value<int> updatedAt,
});

class $$AlarmsTableFilterComposer
    extends Composer<_$AppDatabase, $AlarmsTable> {
  $$AlarmsTableFilterComposer({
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

  ColumnFilters<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get oneShotDate => $composableBuilder(
    column: $table.oneShotDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get soundId => $composableBuilder(
    column: $table.soundId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get vibrate => $composableBuilder(
    column: $table.vibrate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gradualVolumeS => $composableBuilder(
    column: $table.gradualVolumeS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get snoozeMin => $composableBuilder(
    column: $table.snoozeMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get skipUntil => $composableBuilder(
    column: $table.skipUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get snoozedUntil => $composableBuilder(
    column: $table.snoozedUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AlarmsTableOrderingComposer
    extends Composer<_$AppDatabase, $AlarmsTable> {
  $$AlarmsTableOrderingComposer({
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

  ColumnOrderings<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get oneShotDate => $composableBuilder(
    column: $table.oneShotDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get soundId => $composableBuilder(
    column: $table.soundId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get vibrate => $composableBuilder(
    column: $table.vibrate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gradualVolumeS => $composableBuilder(
    column: $table.gradualVolumeS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get snoozeMin => $composableBuilder(
    column: $table.snoozeMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get skipUntil => $composableBuilder(
    column: $table.skipUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get snoozedUntil => $composableBuilder(
    column: $table.snoozedUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AlarmsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlarmsTable> {
  $$AlarmsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get hour =>
      $composableBuilder(column: $table.hour, builder: (column) => column);

  GeneratedColumn<int> get minute =>
      $composableBuilder(column: $table.minute, builder: (column) => column);

  GeneratedColumn<int> get weekdays =>
      $composableBuilder(column: $table.weekdays, builder: (column) => column);

  GeneratedColumn<int> get oneShotDate => $composableBuilder(
    column: $table.oneShotDate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get soundId =>
      $composableBuilder(column: $table.soundId, builder: (column) => column);

  GeneratedColumn<bool> get vibrate =>
      $composableBuilder(column: $table.vibrate, builder: (column) => column);

  GeneratedColumn<int> get gradualVolumeS => $composableBuilder(
    column: $table.gradualVolumeS,
    builder: (column) => column,
  );

  GeneratedColumn<int> get snoozeMin =>
      $composableBuilder(column: $table.snoozeMin, builder: (column) => column);

  GeneratedColumn<int> get skipUntil =>
      $composableBuilder(column: $table.skipUntil, builder: (column) => column);

  GeneratedColumn<int> get snoozedUntil => $composableBuilder(
    column: $table.snoozedUntil,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AlarmsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlarmsTable,
          AlarmRow,
          $$AlarmsTableFilterComposer,
          $$AlarmsTableOrderingComposer,
          $$AlarmsTableAnnotationComposer,
          $$AlarmsTableCreateCompanionBuilder,
          $$AlarmsTableUpdateCompanionBuilder,
          (AlarmRow, BaseReferences<_$AppDatabase, $AlarmsTable, AlarmRow>),
          AlarmRow,
          PrefetchHooks Function()
        > {
  $$AlarmsTableTableManager(_$AppDatabase db, $AlarmsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlarmsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlarmsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlarmsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> hour = const Value.absent(),
                Value<int> minute = const Value.absent(),
                Value<int> weekdays = const Value.absent(),
                Value<int?> oneShotDate = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> soundId = const Value.absent(),
                Value<bool> vibrate = const Value.absent(),
                Value<int> gradualVolumeS = const Value.absent(),
                Value<int?> snoozeMin = const Value.absent(),
                Value<int?> skipUntil = const Value.absent(),
                Value<int?> snoozedUntil = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => AlarmsCompanion(
                id: id,
                hour: hour,
                minute: minute,
                weekdays: weekdays,
                oneShotDate: oneShotDate,
                enabled: enabled,
                label: label,
                soundId: soundId,
                vibrate: vibrate,
                gradualVolumeS: gradualVolumeS,
                snoozeMin: snoozeMin,
                skipUntil: skipUntil,
                snoozedUntil: snoozedUntil,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int hour,
                required int minute,
                Value<int> weekdays = const Value.absent(),
                Value<int?> oneShotDate = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> soundId = const Value.absent(),
                Value<bool> vibrate = const Value.absent(),
                Value<int> gradualVolumeS = const Value.absent(),
                Value<int?> snoozeMin = const Value.absent(),
                Value<int?> skipUntil = const Value.absent(),
                Value<int?> snoozedUntil = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required int createdAt,
                required int updatedAt,
              }) => AlarmsCompanion.insert(
                id: id,
                hour: hour,
                minute: minute,
                weekdays: weekdays,
                oneShotDate: oneShotDate,
                enabled: enabled,
                label: label,
                soundId: soundId,
                vibrate: vibrate,
                gradualVolumeS: gradualVolumeS,
                snoozeMin: snoozeMin,
                skipUntil: skipUntil,
                snoozedUntil: snoozedUntil,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlarmsTable, AlarmRow>(table),
                  BaseReferences<_$AppDatabase, $AlarmsTable, AlarmRow>(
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

typedef $$AlarmsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlarmsTable,
      AlarmRow,
      $$AlarmsTableFilterComposer,
      $$AlarmsTableOrderingComposer,
      $$AlarmsTableAnnotationComposer,
      $$AlarmsTableCreateCompanionBuilder,
      $$AlarmsTableUpdateCompanionBuilder,
      (AlarmRow, BaseReferences<_$AppDatabase, $AlarmsTable, AlarmRow>),
      AlarmRow,
      PrefetchHooks Function()
    >;
typedef $$WorldClocksTableCreateCompanionBuilder =
    WorldClocksCompanion Function({
      Value<int> id,
      required String tzId,
      required int cityId,
      required String displayName,
      Value<int> sortOrder,
    });
typedef $$WorldClocksTableUpdateCompanionBuilder =
    WorldClocksCompanion Function({
      Value<int> id,
      Value<String> tzId,
      Value<int> cityId,
      Value<String> displayName,
      Value<int> sortOrder,
    });

class $$WorldClocksTableFilterComposer
    extends Composer<_$AppDatabase, $WorldClocksTable> {
  $$WorldClocksTableFilterComposer({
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

  ColumnFilters<String> get tzId => $composableBuilder(
    column: $table.tzId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cityId => $composableBuilder(
    column: $table.cityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WorldClocksTableOrderingComposer
    extends Composer<_$AppDatabase, $WorldClocksTable> {
  $$WorldClocksTableOrderingComposer({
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

  ColumnOrderings<String> get tzId => $composableBuilder(
    column: $table.tzId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cityId => $composableBuilder(
    column: $table.cityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorldClocksTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorldClocksTable> {
  $$WorldClocksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tzId =>
      $composableBuilder(column: $table.tzId, builder: (column) => column);

  GeneratedColumn<int> get cityId =>
      $composableBuilder(column: $table.cityId, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$WorldClocksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorldClocksTable,
          WorldClockRow,
          $$WorldClocksTableFilterComposer,
          $$WorldClocksTableOrderingComposer,
          $$WorldClocksTableAnnotationComposer,
          $$WorldClocksTableCreateCompanionBuilder,
          $$WorldClocksTableUpdateCompanionBuilder,
          (
            WorldClockRow,
            BaseReferences<_$AppDatabase, $WorldClocksTable, WorldClockRow>,
          ),
          WorldClockRow,
          PrefetchHooks Function()
        > {
  $$WorldClocksTableTableManager(_$AppDatabase db, $WorldClocksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorldClocksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorldClocksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorldClocksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> tzId = const Value.absent(),
                Value<int> cityId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => WorldClocksCompanion(
                id: id,
                tzId: tzId,
                cityId: cityId,
                displayName: displayName,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String tzId,
                required int cityId,
                required String displayName,
                Value<int> sortOrder = const Value.absent(),
              }) => WorldClocksCompanion.insert(
                id: id,
                tzId: tzId,
                cityId: cityId,
                displayName: displayName,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorldClocksTable, WorldClockRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WorldClocksTable,
                    WorldClockRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorldClocksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorldClocksTable,
      WorldClockRow,
      $$WorldClocksTableFilterComposer,
      $$WorldClocksTableOrderingComposer,
      $$WorldClocksTableAnnotationComposer,
      $$WorldClocksTableCreateCompanionBuilder,
      $$WorldClocksTableUpdateCompanionBuilder,
      (
        WorldClockRow,
        BaseReferences<_$AppDatabase, $WorldClocksTable, WorldClockRow>,
      ),
      WorldClockRow,
      PrefetchHooks Function()
    >;
typedef $$TimersTableCreateCompanionBuilder = TimersCompanion Function({
  Value<int> id,
  Value<String> label,
  required int durationMs,
  Value<String> state,
  Value<int?> endsAtUtcMs,
  Value<int?> remainingMs,
  Value<String> soundId,
  Value<int> sortOrder,
  required int createdAt,
});
typedef $$TimersTableUpdateCompanionBuilder = TimersCompanion Function({
  Value<int> id,
  Value<String> label,
  Value<int> durationMs,
  Value<String> state,
  Value<int?> endsAtUtcMs,
  Value<int?> remainingMs,
  Value<String> soundId,
  Value<int> sortOrder,
  Value<int> createdAt,
});

class $$TimersTableFilterComposer
    extends Composer<_$AppDatabase, $TimersTable> {
  $$TimersTableFilterComposer({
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

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endsAtUtcMs => $composableBuilder(
    column: $table.endsAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remainingMs => $composableBuilder(
    column: $table.remainingMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get soundId => $composableBuilder(
    column: $table.soundId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TimersTableOrderingComposer
    extends Composer<_$AppDatabase, $TimersTable> {
  $$TimersTableOrderingComposer({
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

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endsAtUtcMs => $composableBuilder(
    column: $table.endsAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remainingMs => $composableBuilder(
    column: $table.remainingMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get soundId => $composableBuilder(
    column: $table.soundId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TimersTableAnnotationComposer
    extends Composer<_$AppDatabase, $TimersTable> {
  $$TimersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get endsAtUtcMs => $composableBuilder(
    column: $table.endsAtUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remainingMs => $composableBuilder(
    column: $table.remainingMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get soundId =>
      $composableBuilder(column: $table.soundId, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TimersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TimersTable,
          TimerRow,
          $$TimersTableFilterComposer,
          $$TimersTableOrderingComposer,
          $$TimersTableAnnotationComposer,
          $$TimersTableCreateCompanionBuilder,
          $$TimersTableUpdateCompanionBuilder,
          (TimerRow, BaseReferences<_$AppDatabase, $TimersTable, TimerRow>),
          TimerRow,
          PrefetchHooks Function()
        > {
  $$TimersTableTableManager(_$AppDatabase db, $TimersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TimersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TimersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TimersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int?> endsAtUtcMs = const Value.absent(),
                Value<int?> remainingMs = const Value.absent(),
                Value<String> soundId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
              }) => TimersCompanion(
                id: id,
                label: label,
                durationMs: durationMs,
                state: state,
                endsAtUtcMs: endsAtUtcMs,
                remainingMs: remainingMs,
                soundId: soundId,
                sortOrder: sortOrder,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> label = const Value.absent(),
                required int durationMs,
                Value<String> state = const Value.absent(),
                Value<int?> endsAtUtcMs = const Value.absent(),
                Value<int?> remainingMs = const Value.absent(),
                Value<String> soundId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required int createdAt,
              }) => TimersCompanion.insert(
                id: id,
                label: label,
                durationMs: durationMs,
                state: state,
                endsAtUtcMs: endsAtUtcMs,
                remainingMs: remainingMs,
                soundId: soundId,
                sortOrder: sortOrder,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TimersTable, TimerRow>(table),
                  BaseReferences<_$AppDatabase, $TimersTable, TimerRow>(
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

typedef $$TimersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TimersTable,
      TimerRow,
      $$TimersTableFilterComposer,
      $$TimersTableOrderingComposer,
      $$TimersTableAnnotationComposer,
      $$TimersTableCreateCompanionBuilder,
      $$TimersTableUpdateCompanionBuilder,
      (TimerRow, BaseReferences<_$AppDatabase, $TimersTable, TimerRow>),
      TimerRow,
      PrefetchHooks Function()
    >;
typedef $$TimerPresetsTableCreateCompanionBuilder =
    TimerPresetsCompanion Function({
      Value<int> id,
      required String label,
      required int durationMs,
      Value<int> sortOrder,
    });
typedef $$TimerPresetsTableUpdateCompanionBuilder =
    TimerPresetsCompanion Function({
      Value<int> id,
      Value<String> label,
      Value<int> durationMs,
      Value<int> sortOrder,
    });

class $$TimerPresetsTableFilterComposer
    extends Composer<_$AppDatabase, $TimerPresetsTable> {
  $$TimerPresetsTableFilterComposer({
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

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TimerPresetsTableOrderingComposer
    extends Composer<_$AppDatabase, $TimerPresetsTable> {
  $$TimerPresetsTableOrderingComposer({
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

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TimerPresetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TimerPresetsTable> {
  $$TimerPresetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$TimerPresetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TimerPresetsTable,
          TimerPresetRow,
          $$TimerPresetsTableFilterComposer,
          $$TimerPresetsTableOrderingComposer,
          $$TimerPresetsTableAnnotationComposer,
          $$TimerPresetsTableCreateCompanionBuilder,
          $$TimerPresetsTableUpdateCompanionBuilder,
          (
            TimerPresetRow,
            BaseReferences<_$AppDatabase, $TimerPresetsTable, TimerPresetRow>,
          ),
          TimerPresetRow,
          PrefetchHooks Function()
        > {
  $$TimerPresetsTableTableManager(_$AppDatabase db, $TimerPresetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TimerPresetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TimerPresetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TimerPresetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => TimerPresetsCompanion(
                id: id,
                label: label,
                durationMs: durationMs,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String label,
                required int durationMs,
                Value<int> sortOrder = const Value.absent(),
              }) => TimerPresetsCompanion.insert(
                id: id,
                label: label,
                durationMs: durationMs,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TimerPresetsTable, TimerPresetRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TimerPresetsTable,
                    TimerPresetRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TimerPresetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TimerPresetsTable,
      TimerPresetRow,
      $$TimerPresetsTableFilterComposer,
      $$TimerPresetsTableOrderingComposer,
      $$TimerPresetsTableAnnotationComposer,
      $$TimerPresetsTableCreateCompanionBuilder,
      $$TimerPresetsTableUpdateCompanionBuilder,
      (
        TimerPresetRow,
        BaseReferences<_$AppDatabase, $TimerPresetsTable, TimerPresetRow>,
      ),
      TimerPresetRow,
      PrefetchHooks Function()
    >;
typedef $$StopwatchTableTableCreateCompanionBuilder =
    StopwatchTableCompanion Function({
      Value<int> id,
      Value<String> state,
      Value<int?> startedAtUtcMs,
      Value<int> accumulatedMs,
    });
typedef $$StopwatchTableTableUpdateCompanionBuilder =
    StopwatchTableCompanion Function({
      Value<int> id,
      Value<String> state,
      Value<int?> startedAtUtcMs,
      Value<int> accumulatedMs,
    });

class $$StopwatchTableTableFilterComposer
    extends Composer<_$AppDatabase, $StopwatchTableTable> {
  $$StopwatchTableTableFilterComposer({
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

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAtUtcMs => $composableBuilder(
    column: $table.startedAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get accumulatedMs => $composableBuilder(
    column: $table.accumulatedMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StopwatchTableTableOrderingComposer
    extends Composer<_$AppDatabase, $StopwatchTableTable> {
  $$StopwatchTableTableOrderingComposer({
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

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAtUtcMs => $composableBuilder(
    column: $table.startedAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get accumulatedMs => $composableBuilder(
    column: $table.accumulatedMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StopwatchTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $StopwatchTableTable> {
  $$StopwatchTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get startedAtUtcMs => $composableBuilder(
    column: $table.startedAtUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get accumulatedMs => $composableBuilder(
    column: $table.accumulatedMs,
    builder: (column) => column,
  );
}

class $$StopwatchTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StopwatchTableTable,
          StopwatchRow,
          $$StopwatchTableTableFilterComposer,
          $$StopwatchTableTableOrderingComposer,
          $$StopwatchTableTableAnnotationComposer,
          $$StopwatchTableTableCreateCompanionBuilder,
          $$StopwatchTableTableUpdateCompanionBuilder,
          (
            StopwatchRow,
            BaseReferences<_$AppDatabase, $StopwatchTableTable, StopwatchRow>,
          ),
          StopwatchRow,
          PrefetchHooks Function()
        > {
  $$StopwatchTableTableTableManager(
    _$AppDatabase db,
    $StopwatchTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StopwatchTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StopwatchTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StopwatchTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int?> startedAtUtcMs = const Value.absent(),
                Value<int> accumulatedMs = const Value.absent(),
              }) => StopwatchTableCompanion(
                id: id,
                state: state,
                startedAtUtcMs: startedAtUtcMs,
                accumulatedMs: accumulatedMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int?> startedAtUtcMs = const Value.absent(),
                Value<int> accumulatedMs = const Value.absent(),
              }) => StopwatchTableCompanion.insert(
                id: id,
                state: state,
                startedAtUtcMs: startedAtUtcMs,
                accumulatedMs: accumulatedMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StopwatchTableTable, StopwatchRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $StopwatchTableTable,
                    StopwatchRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StopwatchTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StopwatchTableTable,
      StopwatchRow,
      $$StopwatchTableTableFilterComposer,
      $$StopwatchTableTableOrderingComposer,
      $$StopwatchTableTableAnnotationComposer,
      $$StopwatchTableTableCreateCompanionBuilder,
      $$StopwatchTableTableUpdateCompanionBuilder,
      (
        StopwatchRow,
        BaseReferences<_$AppDatabase, $StopwatchTableTable, StopwatchRow>,
      ),
      StopwatchRow,
      PrefetchHooks Function()
    >;
typedef $$LapsTableCreateCompanionBuilder = LapsCompanion Function({
  Value<int> id,
  required int lapIndex,
  required int lapMs,
  required int totalMs,
});
typedef $$LapsTableUpdateCompanionBuilder = LapsCompanion Function({
  Value<int> id,
  Value<int> lapIndex,
  Value<int> lapMs,
  Value<int> totalMs,
});

class $$LapsTableFilterComposer extends Composer<_$AppDatabase, $LapsTable> {
  $$LapsTableFilterComposer({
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

  ColumnFilters<int> get lapIndex => $composableBuilder(
    column: $table.lapIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapMs => $composableBuilder(
    column: $table.lapMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalMs => $composableBuilder(
    column: $table.totalMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LapsTableOrderingComposer extends Composer<_$AppDatabase, $LapsTable> {
  $$LapsTableOrderingComposer({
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

  ColumnOrderings<int> get lapIndex => $composableBuilder(
    column: $table.lapIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapMs => $composableBuilder(
    column: $table.lapMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalMs => $composableBuilder(
    column: $table.totalMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LapsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LapsTable> {
  $$LapsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get lapIndex =>
      $composableBuilder(column: $table.lapIndex, builder: (column) => column);

  GeneratedColumn<int> get lapMs =>
      $composableBuilder(column: $table.lapMs, builder: (column) => column);

  GeneratedColumn<int> get totalMs =>
      $composableBuilder(column: $table.totalMs, builder: (column) => column);
}

class $$LapsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LapsTable,
          LapRow,
          $$LapsTableFilterComposer,
          $$LapsTableOrderingComposer,
          $$LapsTableAnnotationComposer,
          $$LapsTableCreateCompanionBuilder,
          $$LapsTableUpdateCompanionBuilder,
          (LapRow, BaseReferences<_$AppDatabase, $LapsTable, LapRow>),
          LapRow,
          PrefetchHooks Function()
        > {
  $$LapsTableTableManager(_$AppDatabase db, $LapsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LapsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LapsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LapsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> lapIndex = const Value.absent(),
                Value<int> lapMs = const Value.absent(),
                Value<int> totalMs = const Value.absent(),
              }) => LapsCompanion(
                id: id,
                lapIndex: lapIndex,
                lapMs: lapMs,
                totalMs: totalMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int lapIndex,
                required int lapMs,
                required int totalMs,
              }) => LapsCompanion.insert(
                id: id,
                lapIndex: lapIndex,
                lapMs: lapMs,
                totalMs: totalMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LapsTable, LapRow>(table),
                  BaseReferences<_$AppDatabase, $LapsTable, LapRow>(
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

typedef $$LapsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LapsTable,
      LapRow,
      $$LapsTableFilterComposer,
      $$LapsTableOrderingComposer,
      $$LapsTableAnnotationComposer,
      $$LapsTableCreateCompanionBuilder,
      $$LapsTableUpdateCompanionBuilder,
      (LapRow, BaseReferences<_$AppDatabase, $LapsTable, LapRow>),
      LapRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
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
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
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
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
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
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>(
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

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AlarmsTableTableManager get alarms =>
      $$AlarmsTableTableManager(_db, _db.alarms);
  $$WorldClocksTableTableManager get worldClocks =>
      $$WorldClocksTableTableManager(_db, _db.worldClocks);
  $$TimersTableTableManager get timers =>
      $$TimersTableTableManager(_db, _db.timers);
  $$TimerPresetsTableTableManager get timerPresets =>
      $$TimerPresetsTableTableManager(_db, _db.timerPresets);
  $$StopwatchTableTableTableManager get stopwatchTable =>
      $$StopwatchTableTableTableManager(_db, _db.stopwatchTable);
  $$LapsTableTableManager get laps => $$LapsTableTableManager(_db, _db.laps);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
