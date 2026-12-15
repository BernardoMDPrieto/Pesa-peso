// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ExerciseRecordsTable extends ExerciseRecords
    with TableInfo<$ExerciseRecordsTable, ExerciseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseRecordsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _activationMeta = const VerificationMeta(
    'activation',
  );
  @override
  late final GeneratedColumn<String> activation = GeneratedColumn<String>(
    'activation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _musclesMeta = const VerificationMeta(
    'muscles',
  );
  @override
  late final GeneratedColumn<String> muscles = GeneratedColumn<String>(
    'muscles',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _mediaTypeMeta = const VerificationMeta(
    'mediaType',
  );
  @override
  late final GeneratedColumn<String> mediaType = GeneratedColumn<String>(
    'media_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mediaPathMeta = const VerificationMeta(
    'mediaPath',
  );
  @override
  late final GeneratedColumn<String> mediaPath = GeneratedColumn<String>(
    'media_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mediaLocationMeta = const VerificationMeta(
    'mediaLocation',
  );
  @override
  late final GeneratedColumn<String> mediaLocation = GeneratedColumn<String>(
    'media_location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbnailAssetMeta = const VerificationMeta(
    'thumbnailAsset',
  );
  @override
  late final GeneratedColumn<String> thumbnailAsset = GeneratedColumn<String>(
    'thumbnail_asset',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isBuiltInMeta = const VerificationMeta(
    'isBuiltIn',
  );
  @override
  late final GeneratedColumn<bool> isBuiltIn = GeneratedColumn<bool>(
    'is_built_in',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_built_in" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _removedMeta = const VerificationMeta(
    'removed',
  );
  @override
  late final GeneratedColumn<bool> removed = GeneratedColumn<bool>(
    'removed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("removed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    activation,
    description,
    muscles,
    mediaType,
    mediaPath,
    mediaLocation,
    thumbnailAsset,
    isBuiltIn,
    removed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseRow> instance, {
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
    if (data.containsKey('activation')) {
      context.handle(
        _activationMeta,
        activation.isAcceptableOrUnknown(data['activation']!, _activationMeta),
      );
    } else if (isInserting) {
      context.missing(_activationMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('muscles')) {
      context.handle(
        _musclesMeta,
        muscles.isAcceptableOrUnknown(data['muscles']!, _musclesMeta),
      );
    }
    if (data.containsKey('media_type')) {
      context.handle(
        _mediaTypeMeta,
        mediaType.isAcceptableOrUnknown(data['media_type']!, _mediaTypeMeta),
      );
    }
    if (data.containsKey('media_path')) {
      context.handle(
        _mediaPathMeta,
        mediaPath.isAcceptableOrUnknown(data['media_path']!, _mediaPathMeta),
      );
    }
    if (data.containsKey('media_location')) {
      context.handle(
        _mediaLocationMeta,
        mediaLocation.isAcceptableOrUnknown(
          data['media_location']!,
          _mediaLocationMeta,
        ),
      );
    }
    if (data.containsKey('thumbnail_asset')) {
      context.handle(
        _thumbnailAssetMeta,
        thumbnailAsset.isAcceptableOrUnknown(
          data['thumbnail_asset']!,
          _thumbnailAssetMeta,
        ),
      );
    }
    if (data.containsKey('is_built_in')) {
      context.handle(
        _isBuiltInMeta,
        isBuiltIn.isAcceptableOrUnknown(data['is_built_in']!, _isBuiltInMeta),
      );
    }
    if (data.containsKey('removed')) {
      context.handle(
        _removedMeta,
        removed.isAcceptableOrUnknown(data['removed']!, _removedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExerciseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      activation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activation'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      muscles: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}muscles'],
      )!,
      mediaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_type'],
      ),
      mediaPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_path'],
      ),
      mediaLocation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_location'],
      ),
      thumbnailAsset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_asset'],
      ),
      isBuiltIn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_built_in'],
      )!,
      removed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}removed'],
      )!,
    );
  }

  @override
  $ExerciseRecordsTable createAlias(String alias) {
    return $ExerciseRecordsTable(attachedDatabase, alias);
  }
}

class ExerciseRow extends DataClass implements Insertable<ExerciseRow> {
  final String id;
  final String name;
  final String activation;
  final String description;

  /// Nomes de [MuscleGroup] separados por vírgula.
  final String muscles;

  /// Nome de [MediaType]; nulo quando não há mídia.
  final String? mediaType;

  /// Caminho da mídia: relativo à pasta de mídia do app quando
  /// [mediaLocation] é `app` (o caminho absoluto dessa pasta pode mudar,
  /// por exemplo numa atualização do app no iOS).
  final String? mediaPath;

  /// `asset`, `app` ou `absolute`.
  final String? mediaLocation;
  final String? thumbnailAsset;
  final bool isBuiltIn;

  /// Exercício do catálogo excluído pelo usuário.
  final bool removed;
  const ExerciseRow({
    required this.id,
    required this.name,
    required this.activation,
    required this.description,
    required this.muscles,
    this.mediaType,
    this.mediaPath,
    this.mediaLocation,
    this.thumbnailAsset,
    required this.isBuiltIn,
    required this.removed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['activation'] = Variable<String>(activation);
    map['description'] = Variable<String>(description);
    map['muscles'] = Variable<String>(muscles);
    if (!nullToAbsent || mediaType != null) {
      map['media_type'] = Variable<String>(mediaType);
    }
    if (!nullToAbsent || mediaPath != null) {
      map['media_path'] = Variable<String>(mediaPath);
    }
    if (!nullToAbsent || mediaLocation != null) {
      map['media_location'] = Variable<String>(mediaLocation);
    }
    if (!nullToAbsent || thumbnailAsset != null) {
      map['thumbnail_asset'] = Variable<String>(thumbnailAsset);
    }
    map['is_built_in'] = Variable<bool>(isBuiltIn);
    map['removed'] = Variable<bool>(removed);
    return map;
  }

  ExerciseRecordsCompanion toCompanion(bool nullToAbsent) {
    return ExerciseRecordsCompanion(
      id: Value(id),
      name: Value(name),
      activation: Value(activation),
      description: Value(description),
      muscles: Value(muscles),
      mediaType: mediaType == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaType),
      mediaPath: mediaPath == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaPath),
      mediaLocation: mediaLocation == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaLocation),
      thumbnailAsset: thumbnailAsset == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailAsset),
      isBuiltIn: Value(isBuiltIn),
      removed: Value(removed),
    );
  }

  factory ExerciseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      activation: serializer.fromJson<String>(json['activation']),
      description: serializer.fromJson<String>(json['description']),
      muscles: serializer.fromJson<String>(json['muscles']),
      mediaType: serializer.fromJson<String?>(json['mediaType']),
      mediaPath: serializer.fromJson<String?>(json['mediaPath']),
      mediaLocation: serializer.fromJson<String?>(json['mediaLocation']),
      thumbnailAsset: serializer.fromJson<String?>(json['thumbnailAsset']),
      isBuiltIn: serializer.fromJson<bool>(json['isBuiltIn']),
      removed: serializer.fromJson<bool>(json['removed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'activation': serializer.toJson<String>(activation),
      'description': serializer.toJson<String>(description),
      'muscles': serializer.toJson<String>(muscles),
      'mediaType': serializer.toJson<String?>(mediaType),
      'mediaPath': serializer.toJson<String?>(mediaPath),
      'mediaLocation': serializer.toJson<String?>(mediaLocation),
      'thumbnailAsset': serializer.toJson<String?>(thumbnailAsset),
      'isBuiltIn': serializer.toJson<bool>(isBuiltIn),
      'removed': serializer.toJson<bool>(removed),
    };
  }

  ExerciseRow copyWith({
    String? id,
    String? name,
    String? activation,
    String? description,
    String? muscles,
    Value<String?> mediaType = const Value.absent(),
    Value<String?> mediaPath = const Value.absent(),
    Value<String?> mediaLocation = const Value.absent(),
    Value<String?> thumbnailAsset = const Value.absent(),
    bool? isBuiltIn,
    bool? removed,
  }) => ExerciseRow(
    id: id ?? this.id,
    name: name ?? this.name,
    activation: activation ?? this.activation,
    description: description ?? this.description,
    muscles: muscles ?? this.muscles,
    mediaType: mediaType.present ? mediaType.value : this.mediaType,
    mediaPath: mediaPath.present ? mediaPath.value : this.mediaPath,
    mediaLocation: mediaLocation.present
        ? mediaLocation.value
        : this.mediaLocation,
    thumbnailAsset: thumbnailAsset.present
        ? thumbnailAsset.value
        : this.thumbnailAsset,
    isBuiltIn: isBuiltIn ?? this.isBuiltIn,
    removed: removed ?? this.removed,
  );
  ExerciseRow copyWithCompanion(ExerciseRecordsCompanion data) {
    return ExerciseRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      activation: data.activation.present
          ? data.activation.value
          : this.activation,
      description: data.description.present
          ? data.description.value
          : this.description,
      muscles: data.muscles.present ? data.muscles.value : this.muscles,
      mediaType: data.mediaType.present ? data.mediaType.value : this.mediaType,
      mediaPath: data.mediaPath.present ? data.mediaPath.value : this.mediaPath,
      mediaLocation: data.mediaLocation.present
          ? data.mediaLocation.value
          : this.mediaLocation,
      thumbnailAsset: data.thumbnailAsset.present
          ? data.thumbnailAsset.value
          : this.thumbnailAsset,
      isBuiltIn: data.isBuiltIn.present ? data.isBuiltIn.value : this.isBuiltIn,
      removed: data.removed.present ? data.removed.value : this.removed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('activation: $activation, ')
          ..write('description: $description, ')
          ..write('muscles: $muscles, ')
          ..write('mediaType: $mediaType, ')
          ..write('mediaPath: $mediaPath, ')
          ..write('mediaLocation: $mediaLocation, ')
          ..write('thumbnailAsset: $thumbnailAsset, ')
          ..write('isBuiltIn: $isBuiltIn, ')
          ..write('removed: $removed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    activation,
    description,
    muscles,
    mediaType,
    mediaPath,
    mediaLocation,
    thumbnailAsset,
    isBuiltIn,
    removed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.activation == this.activation &&
          other.description == this.description &&
          other.muscles == this.muscles &&
          other.mediaType == this.mediaType &&
          other.mediaPath == this.mediaPath &&
          other.mediaLocation == this.mediaLocation &&
          other.thumbnailAsset == this.thumbnailAsset &&
          other.isBuiltIn == this.isBuiltIn &&
          other.removed == this.removed);
}

class ExerciseRecordsCompanion extends UpdateCompanion<ExerciseRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> activation;
  final Value<String> description;
  final Value<String> muscles;
  final Value<String?> mediaType;
  final Value<String?> mediaPath;
  final Value<String?> mediaLocation;
  final Value<String?> thumbnailAsset;
  final Value<bool> isBuiltIn;
  final Value<bool> removed;
  final Value<int> rowid;
  const ExerciseRecordsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.activation = const Value.absent(),
    this.description = const Value.absent(),
    this.muscles = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.mediaPath = const Value.absent(),
    this.mediaLocation = const Value.absent(),
    this.thumbnailAsset = const Value.absent(),
    this.isBuiltIn = const Value.absent(),
    this.removed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExerciseRecordsCompanion.insert({
    required String id,
    required String name,
    required String activation,
    this.description = const Value.absent(),
    this.muscles = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.mediaPath = const Value.absent(),
    this.mediaLocation = const Value.absent(),
    this.thumbnailAsset = const Value.absent(),
    this.isBuiltIn = const Value.absent(),
    this.removed = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       activation = Value(activation);
  static Insertable<ExerciseRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? activation,
    Expression<String>? description,
    Expression<String>? muscles,
    Expression<String>? mediaType,
    Expression<String>? mediaPath,
    Expression<String>? mediaLocation,
    Expression<String>? thumbnailAsset,
    Expression<bool>? isBuiltIn,
    Expression<bool>? removed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (activation != null) 'activation': activation,
      if (description != null) 'description': description,
      if (muscles != null) 'muscles': muscles,
      if (mediaType != null) 'media_type': mediaType,
      if (mediaPath != null) 'media_path': mediaPath,
      if (mediaLocation != null) 'media_location': mediaLocation,
      if (thumbnailAsset != null) 'thumbnail_asset': thumbnailAsset,
      if (isBuiltIn != null) 'is_built_in': isBuiltIn,
      if (removed != null) 'removed': removed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExerciseRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? activation,
    Value<String>? description,
    Value<String>? muscles,
    Value<String?>? mediaType,
    Value<String?>? mediaPath,
    Value<String?>? mediaLocation,
    Value<String?>? thumbnailAsset,
    Value<bool>? isBuiltIn,
    Value<bool>? removed,
    Value<int>? rowid,
  }) {
    return ExerciseRecordsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      activation: activation ?? this.activation,
      description: description ?? this.description,
      muscles: muscles ?? this.muscles,
      mediaType: mediaType ?? this.mediaType,
      mediaPath: mediaPath ?? this.mediaPath,
      mediaLocation: mediaLocation ?? this.mediaLocation,
      thumbnailAsset: thumbnailAsset ?? this.thumbnailAsset,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
      removed: removed ?? this.removed,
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
    if (activation.present) {
      map['activation'] = Variable<String>(activation.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (muscles.present) {
      map['muscles'] = Variable<String>(muscles.value);
    }
    if (mediaType.present) {
      map['media_type'] = Variable<String>(mediaType.value);
    }
    if (mediaPath.present) {
      map['media_path'] = Variable<String>(mediaPath.value);
    }
    if (mediaLocation.present) {
      map['media_location'] = Variable<String>(mediaLocation.value);
    }
    if (thumbnailAsset.present) {
      map['thumbnail_asset'] = Variable<String>(thumbnailAsset.value);
    }
    if (isBuiltIn.present) {
      map['is_built_in'] = Variable<bool>(isBuiltIn.value);
    }
    if (removed.present) {
      map['removed'] = Variable<bool>(removed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseRecordsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('activation: $activation, ')
          ..write('description: $description, ')
          ..write('muscles: $muscles, ')
          ..write('mediaType: $mediaType, ')
          ..write('mediaPath: $mediaPath, ')
          ..write('mediaLocation: $mediaLocation, ')
          ..write('thumbnailAsset: $thumbnailAsset, ')
          ..write('isBuiltIn: $isBuiltIn, ')
          ..write('removed: $removed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutRecordsTable extends WorkoutRecords
    with TableInfo<$WorkoutRecordsTable, WorkoutRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $WorkoutRecordsTable createAlias(String alias) {
    return $WorkoutRecordsTable(attachedDatabase, alias);
  }
}

class WorkoutRow extends DataClass implements Insertable<WorkoutRow> {
  final String id;
  final String title;

  /// Ordem de criação (a lista de treinos mostra nessa ordem).
  final int sortOrder;
  const WorkoutRow({
    required this.id,
    required this.title,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  WorkoutRecordsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutRecordsCompanion(
      id: Value(id),
      title: Value(title),
      sortOrder: Value(sortOrder),
    );
  }

  factory WorkoutRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  WorkoutRow copyWith({String? id, String? title, int? sortOrder}) =>
      WorkoutRow(
        id: id ?? this.id,
        title: title ?? this.title,
        sortOrder: sortOrder ?? this.sortOrder,
      );
  WorkoutRow copyWithCompanion(WorkoutRecordsCompanion data) {
    return WorkoutRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.sortOrder == this.sortOrder);
}

class WorkoutRecordsCompanion extends UpdateCompanion<WorkoutRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const WorkoutRecordsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutRecordsCompanion.insert({
    required String id,
    required String title,
    required int sortOrder,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       sortOrder = Value(sortOrder);
  static Insertable<WorkoutRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return WorkoutRecordsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutRecordsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutExerciseRecordsTable extends WorkoutExerciseRecords
    with TableInfo<$WorkoutExerciseRecordsTable, WorkoutExerciseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutExerciseRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workoutIdMeta = const VerificationMeta(
    'workoutId',
  );
  @override
  late final GeneratedColumn<String> workoutId = GeneratedColumn<String>(
    'workout_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_records (id) ON DELETE CASCADE',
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
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [workoutId, position, exerciseId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_exercise_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutExerciseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workout_id')) {
      context.handle(
        _workoutIdMeta,
        workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta),
      );
    } else if (isInserting) {
      context.missing(_workoutIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workoutId, position};
  @override
  WorkoutExerciseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutExerciseRow(
      workoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
    );
  }

  @override
  $WorkoutExerciseRecordsTable createAlias(String alias) {
    return $WorkoutExerciseRecordsTable(attachedDatabase, alias);
  }
}

class WorkoutExerciseRow extends DataClass
    implements Insertable<WorkoutExerciseRow> {
  final String workoutId;
  final int position;

  /// Sem chave estrangeira: exercícios do catálogo não estão no banco.
  final String exerciseId;
  const WorkoutExerciseRow({
    required this.workoutId,
    required this.position,
    required this.exerciseId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workout_id'] = Variable<String>(workoutId);
    map['position'] = Variable<int>(position);
    map['exercise_id'] = Variable<String>(exerciseId);
    return map;
  }

  WorkoutExerciseRecordsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutExerciseRecordsCompanion(
      workoutId: Value(workoutId),
      position: Value(position),
      exerciseId: Value(exerciseId),
    );
  }

  factory WorkoutExerciseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutExerciseRow(
      workoutId: serializer.fromJson<String>(json['workoutId']),
      position: serializer.fromJson<int>(json['position']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workoutId': serializer.toJson<String>(workoutId),
      'position': serializer.toJson<int>(position),
      'exerciseId': serializer.toJson<String>(exerciseId),
    };
  }

  WorkoutExerciseRow copyWith({
    String? workoutId,
    int? position,
    String? exerciseId,
  }) => WorkoutExerciseRow(
    workoutId: workoutId ?? this.workoutId,
    position: position ?? this.position,
    exerciseId: exerciseId ?? this.exerciseId,
  );
  WorkoutExerciseRow copyWithCompanion(WorkoutExerciseRecordsCompanion data) {
    return WorkoutExerciseRow(
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
      position: data.position.present ? data.position.value : this.position,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutExerciseRow(')
          ..write('workoutId: $workoutId, ')
          ..write('position: $position, ')
          ..write('exerciseId: $exerciseId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(workoutId, position, exerciseId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutExerciseRow &&
          other.workoutId == this.workoutId &&
          other.position == this.position &&
          other.exerciseId == this.exerciseId);
}

class WorkoutExerciseRecordsCompanion
    extends UpdateCompanion<WorkoutExerciseRow> {
  final Value<String> workoutId;
  final Value<int> position;
  final Value<String> exerciseId;
  final Value<int> rowid;
  const WorkoutExerciseRecordsCompanion({
    this.workoutId = const Value.absent(),
    this.position = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutExerciseRecordsCompanion.insert({
    required String workoutId,
    required int position,
    required String exerciseId,
    this.rowid = const Value.absent(),
  }) : workoutId = Value(workoutId),
       position = Value(position),
       exerciseId = Value(exerciseId);
  static Insertable<WorkoutExerciseRow> custom({
    Expression<String>? workoutId,
    Expression<int>? position,
    Expression<String>? exerciseId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workoutId != null) 'workout_id': workoutId,
      if (position != null) 'position': position,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutExerciseRecordsCompanion copyWith({
    Value<String>? workoutId,
    Value<int>? position,
    Value<String>? exerciseId,
    Value<int>? rowid,
  }) {
    return WorkoutExerciseRecordsCompanion(
      workoutId: workoutId ?? this.workoutId,
      position: position ?? this.position,
      exerciseId: exerciseId ?? this.exerciseId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workoutId.present) {
      map['workout_id'] = Variable<String>(workoutId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutExerciseRecordsCompanion(')
          ..write('workoutId: $workoutId, ')
          ..write('position: $position, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionRecordsTable extends SessionRecords
    with TableInfo<$SessionRecordsTable, SessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workoutIdMeta = const VerificationMeta(
    'workoutId',
  );
  @override
  late final GeneratedColumn<String> workoutId = GeneratedColumn<String>(
    'workout_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workoutTitleMeta = const VerificationMeta(
    'workoutTitle',
  );
  @override
  late final GeneratedColumn<String> workoutTitle = GeneratedColumn<String>(
    'workout_title',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workoutId,
    workoutTitle,
    startedAt,
    finishedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('workout_id')) {
      context.handle(
        _workoutIdMeta,
        workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta),
      );
    } else if (isInserting) {
      context.missing(_workoutIdMeta);
    }
    if (data.containsKey('workout_title')) {
      context.handle(
        _workoutTitleMeta,
        workoutTitle.isAcceptableOrUnknown(
          data['workout_title']!,
          _workoutTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workoutTitleMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_finishedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      workoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_id'],
      )!,
      workoutTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_title'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      )!,
    );
  }

  @override
  $SessionRecordsTable createAlias(String alias) {
    return $SessionRecordsTable(attachedDatabase, alias);
  }
}

class SessionRow extends DataClass implements Insertable<SessionRow> {
  final String id;

  /// Sem chave estrangeira: a sessão continua no histórico mesmo se o
  /// treino for excluído (o título fica copiado em [workoutTitle]).
  final String workoutId;
  final String workoutTitle;
  final DateTime startedAt;
  final DateTime finishedAt;
  const SessionRow({
    required this.id,
    required this.workoutId,
    required this.workoutTitle,
    required this.startedAt,
    required this.finishedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['workout_id'] = Variable<String>(workoutId);
    map['workout_title'] = Variable<String>(workoutTitle);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['finished_at'] = Variable<DateTime>(finishedAt);
    return map;
  }

  SessionRecordsCompanion toCompanion(bool nullToAbsent) {
    return SessionRecordsCompanion(
      id: Value(id),
      workoutId: Value(workoutId),
      workoutTitle: Value(workoutTitle),
      startedAt: Value(startedAt),
      finishedAt: Value(finishedAt),
    );
  }

  factory SessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionRow(
      id: serializer.fromJson<String>(json['id']),
      workoutId: serializer.fromJson<String>(json['workoutId']),
      workoutTitle: serializer.fromJson<String>(json['workoutTitle']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      finishedAt: serializer.fromJson<DateTime>(json['finishedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'workoutId': serializer.toJson<String>(workoutId),
      'workoutTitle': serializer.toJson<String>(workoutTitle),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'finishedAt': serializer.toJson<DateTime>(finishedAt),
    };
  }

  SessionRow copyWith({
    String? id,
    String? workoutId,
    String? workoutTitle,
    DateTime? startedAt,
    DateTime? finishedAt,
  }) => SessionRow(
    id: id ?? this.id,
    workoutId: workoutId ?? this.workoutId,
    workoutTitle: workoutTitle ?? this.workoutTitle,
    startedAt: startedAt ?? this.startedAt,
    finishedAt: finishedAt ?? this.finishedAt,
  );
  SessionRow copyWithCompanion(SessionRecordsCompanion data) {
    return SessionRow(
      id: data.id.present ? data.id.value : this.id,
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
      workoutTitle: data.workoutTitle.present
          ? data.workoutTitle.value
          : this.workoutTitle,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionRow(')
          ..write('id: $id, ')
          ..write('workoutId: $workoutId, ')
          ..write('workoutTitle: $workoutTitle, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, workoutId, workoutTitle, startedAt, finishedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionRow &&
          other.id == this.id &&
          other.workoutId == this.workoutId &&
          other.workoutTitle == this.workoutTitle &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt);
}

class SessionRecordsCompanion extends UpdateCompanion<SessionRow> {
  final Value<String> id;
  final Value<String> workoutId;
  final Value<String> workoutTitle;
  final Value<DateTime> startedAt;
  final Value<DateTime> finishedAt;
  final Value<int> rowid;
  const SessionRecordsCompanion({
    this.id = const Value.absent(),
    this.workoutId = const Value.absent(),
    this.workoutTitle = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionRecordsCompanion.insert({
    required String id,
    required String workoutId,
    required String workoutTitle,
    required DateTime startedAt,
    required DateTime finishedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       workoutId = Value(workoutId),
       workoutTitle = Value(workoutTitle),
       startedAt = Value(startedAt),
       finishedAt = Value(finishedAt);
  static Insertable<SessionRow> custom({
    Expression<String>? id,
    Expression<String>? workoutId,
    Expression<String>? workoutTitle,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? finishedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workoutId != null) 'workout_id': workoutId,
      if (workoutTitle != null) 'workout_title': workoutTitle,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? workoutId,
    Value<String>? workoutTitle,
    Value<DateTime>? startedAt,
    Value<DateTime>? finishedAt,
    Value<int>? rowid,
  }) {
    return SessionRecordsCompanion(
      id: id ?? this.id,
      workoutId: workoutId ?? this.workoutId,
      workoutTitle: workoutTitle ?? this.workoutTitle,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (workoutId.present) {
      map['workout_id'] = Variable<String>(workoutId.value);
    }
    if (workoutTitle.present) {
      map['workout_title'] = Variable<String>(workoutTitle.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionRecordsCompanion(')
          ..write('id: $id, ')
          ..write('workoutId: $workoutId, ')
          ..write('workoutTitle: $workoutTitle, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionSetRecordsTable extends SessionSetRecords
    with TableInfo<$SessionSetRecordsTable, SessionSetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionSetRecordsTable(this.attachedDatabase, [this._alias]);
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
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES session_records (id) ON DELETE CASCADE',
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
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loadMeta = const VerificationMeta('load');
  @override
  late final GeneratedColumn<double> load = GeneratedColumn<double>(
    'load',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sessionId,
    position,
    exerciseId,
    load,
    reps,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_set_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionSetRow> instance, {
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
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('load')) {
      context.handle(
        _loadMeta,
        load.isAcceptableOrUnknown(data['load']!, _loadMeta),
      );
    } else if (isInserting) {
      context.missing(_loadMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    } else if (isInserting) {
      context.missing(_repsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId, position};
  @override
  SessionSetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionSetRow(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      load: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}load'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
    );
  }

  @override
  $SessionSetRecordsTable createAlias(String alias) {
    return $SessionSetRecordsTable(attachedDatabase, alias);
  }
}

class SessionSetRow extends DataClass implements Insertable<SessionSetRow> {
  final String sessionId;
  final int position;
  final String exerciseId;
  final double load;
  final int reps;
  const SessionSetRow({
    required this.sessionId,
    required this.position,
    required this.exerciseId,
    required this.load,
    required this.reps,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    map['position'] = Variable<int>(position);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['load'] = Variable<double>(load);
    map['reps'] = Variable<int>(reps);
    return map;
  }

  SessionSetRecordsCompanion toCompanion(bool nullToAbsent) {
    return SessionSetRecordsCompanion(
      sessionId: Value(sessionId),
      position: Value(position),
      exerciseId: Value(exerciseId),
      load: Value(load),
      reps: Value(reps),
    );
  }

  factory SessionSetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionSetRow(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      position: serializer.fromJson<int>(json['position']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      load: serializer.fromJson<double>(json['load']),
      reps: serializer.fromJson<int>(json['reps']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'position': serializer.toJson<int>(position),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'load': serializer.toJson<double>(load),
      'reps': serializer.toJson<int>(reps),
    };
  }

  SessionSetRow copyWith({
    String? sessionId,
    int? position,
    String? exerciseId,
    double? load,
    int? reps,
  }) => SessionSetRow(
    sessionId: sessionId ?? this.sessionId,
    position: position ?? this.position,
    exerciseId: exerciseId ?? this.exerciseId,
    load: load ?? this.load,
    reps: reps ?? this.reps,
  );
  SessionSetRow copyWithCompanion(SessionSetRecordsCompanion data) {
    return SessionSetRow(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      position: data.position.present ? data.position.value : this.position,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      load: data.load.present ? data.load.value : this.load,
      reps: data.reps.present ? data.reps.value : this.reps,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionSetRow(')
          ..write('sessionId: $sessionId, ')
          ..write('position: $position, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('load: $load, ')
          ..write('reps: $reps')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sessionId, position, exerciseId, load, reps);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionSetRow &&
          other.sessionId == this.sessionId &&
          other.position == this.position &&
          other.exerciseId == this.exerciseId &&
          other.load == this.load &&
          other.reps == this.reps);
}

class SessionSetRecordsCompanion extends UpdateCompanion<SessionSetRow> {
  final Value<String> sessionId;
  final Value<int> position;
  final Value<String> exerciseId;
  final Value<double> load;
  final Value<int> reps;
  final Value<int> rowid;
  const SessionSetRecordsCompanion({
    this.sessionId = const Value.absent(),
    this.position = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.load = const Value.absent(),
    this.reps = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionSetRecordsCompanion.insert({
    required String sessionId,
    required int position,
    required String exerciseId,
    required double load,
    required int reps,
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       position = Value(position),
       exerciseId = Value(exerciseId),
       load = Value(load),
       reps = Value(reps);
  static Insertable<SessionSetRow> custom({
    Expression<String>? sessionId,
    Expression<int>? position,
    Expression<String>? exerciseId,
    Expression<double>? load,
    Expression<int>? reps,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (position != null) 'position': position,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (load != null) 'load': load,
      if (reps != null) 'reps': reps,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionSetRecordsCompanion copyWith({
    Value<String>? sessionId,
    Value<int>? position,
    Value<String>? exerciseId,
    Value<double>? load,
    Value<int>? reps,
    Value<int>? rowid,
  }) {
    return SessionSetRecordsCompanion(
      sessionId: sessionId ?? this.sessionId,
      position: position ?? this.position,
      exerciseId: exerciseId ?? this.exerciseId,
      load: load ?? this.load,
      reps: reps ?? this.reps,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (load.present) {
      map['load'] = Variable<double>(load.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionSetRecordsCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('position: $position, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('load: $load, ')
          ..write('reps: $reps, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ExerciseRecordsTable exerciseRecords = $ExerciseRecordsTable(
    this,
  );
  late final $WorkoutRecordsTable workoutRecords = $WorkoutRecordsTable(this);
  late final $WorkoutExerciseRecordsTable workoutExerciseRecords =
      $WorkoutExerciseRecordsTable(this);
  late final $SessionRecordsTable sessionRecords = $SessionRecordsTable(this);
  late final $SessionSetRecordsTable sessionSetRecords =
      $SessionSetRecordsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    exerciseRecords,
    workoutRecords,
    workoutExerciseRecords,
    sessionRecords,
    sessionSetRecords,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_records',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('workout_exercise_records', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'session_records',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('session_set_records', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ExerciseRecordsTableCreateCompanionBuilder =
    ExerciseRecordsCompanion Function({
      required String id,
      required String name,
      required String activation,
      Value<String> description,
      Value<String> muscles,
      Value<String?> mediaType,
      Value<String?> mediaPath,
      Value<String?> mediaLocation,
      Value<String?> thumbnailAsset,
      Value<bool> isBuiltIn,
      Value<bool> removed,
      Value<int> rowid,
    });
typedef $$ExerciseRecordsTableUpdateCompanionBuilder =
    ExerciseRecordsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> activation,
      Value<String> description,
      Value<String> muscles,
      Value<String?> mediaType,
      Value<String?> mediaPath,
      Value<String?> mediaLocation,
      Value<String?> thumbnailAsset,
      Value<bool> isBuiltIn,
      Value<bool> removed,
      Value<int> rowid,
    });

class $$ExerciseRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ExerciseRecordsTable> {
  $$ExerciseRecordsTableFilterComposer({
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

  ColumnFilters<String> get activation => $composableBuilder(
    column: $table.activation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get muscles => $composableBuilder(
    column: $table.muscles,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaPath => $composableBuilder(
    column: $table.mediaPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaLocation => $composableBuilder(
    column: $table.mediaLocation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailAsset => $composableBuilder(
    column: $table.thumbnailAsset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBuiltIn => $composableBuilder(
    column: $table.isBuiltIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get removed => $composableBuilder(
    column: $table.removed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExerciseRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExerciseRecordsTable> {
  $$ExerciseRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get activation => $composableBuilder(
    column: $table.activation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get muscles => $composableBuilder(
    column: $table.muscles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaPath => $composableBuilder(
    column: $table.mediaPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaLocation => $composableBuilder(
    column: $table.mediaLocation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailAsset => $composableBuilder(
    column: $table.thumbnailAsset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBuiltIn => $composableBuilder(
    column: $table.isBuiltIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get removed => $composableBuilder(
    column: $table.removed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExerciseRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExerciseRecordsTable> {
  $$ExerciseRecordsTableAnnotationComposer({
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

  GeneratedColumn<String> get activation => $composableBuilder(
    column: $table.activation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get muscles =>
      $composableBuilder(column: $table.muscles, builder: (column) => column);

  GeneratedColumn<String> get mediaType =>
      $composableBuilder(column: $table.mediaType, builder: (column) => column);

  GeneratedColumn<String> get mediaPath =>
      $composableBuilder(column: $table.mediaPath, builder: (column) => column);

  GeneratedColumn<String> get mediaLocation => $composableBuilder(
    column: $table.mediaLocation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailAsset => $composableBuilder(
    column: $table.thumbnailAsset,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isBuiltIn =>
      $composableBuilder(column: $table.isBuiltIn, builder: (column) => column);

  GeneratedColumn<bool> get removed =>
      $composableBuilder(column: $table.removed, builder: (column) => column);
}

class $$ExerciseRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExerciseRecordsTable,
          ExerciseRow,
          $$ExerciseRecordsTableFilterComposer,
          $$ExerciseRecordsTableOrderingComposer,
          $$ExerciseRecordsTableAnnotationComposer,
          $$ExerciseRecordsTableCreateCompanionBuilder,
          $$ExerciseRecordsTableUpdateCompanionBuilder,
          (
            ExerciseRow,
            BaseReferences<_$AppDatabase, $ExerciseRecordsTable, ExerciseRow>,
          ),
          ExerciseRow,
          PrefetchHooks Function()
        > {
  $$ExerciseRecordsTableTableManager(
    _$AppDatabase db,
    $ExerciseRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExerciseRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExerciseRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExerciseRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> activation = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> muscles = const Value.absent(),
                Value<String?> mediaType = const Value.absent(),
                Value<String?> mediaPath = const Value.absent(),
                Value<String?> mediaLocation = const Value.absent(),
                Value<String?> thumbnailAsset = const Value.absent(),
                Value<bool> isBuiltIn = const Value.absent(),
                Value<bool> removed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseRecordsCompanion(
                id: id,
                name: name,
                activation: activation,
                description: description,
                muscles: muscles,
                mediaType: mediaType,
                mediaPath: mediaPath,
                mediaLocation: mediaLocation,
                thumbnailAsset: thumbnailAsset,
                isBuiltIn: isBuiltIn,
                removed: removed,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String activation,
                Value<String> description = const Value.absent(),
                Value<String> muscles = const Value.absent(),
                Value<String?> mediaType = const Value.absent(),
                Value<String?> mediaPath = const Value.absent(),
                Value<String?> mediaLocation = const Value.absent(),
                Value<String?> thumbnailAsset = const Value.absent(),
                Value<bool> isBuiltIn = const Value.absent(),
                Value<bool> removed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseRecordsCompanion.insert(
                id: id,
                name: name,
                activation: activation,
                description: description,
                muscles: muscles,
                mediaType: mediaType,
                mediaPath: mediaPath,
                mediaLocation: mediaLocation,
                thumbnailAsset: thumbnailAsset,
                isBuiltIn: isBuiltIn,
                removed: removed,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExerciseRecordsTable, ExerciseRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExerciseRecordsTable,
                    ExerciseRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExerciseRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExerciseRecordsTable,
      ExerciseRow,
      $$ExerciseRecordsTableFilterComposer,
      $$ExerciseRecordsTableOrderingComposer,
      $$ExerciseRecordsTableAnnotationComposer,
      $$ExerciseRecordsTableCreateCompanionBuilder,
      $$ExerciseRecordsTableUpdateCompanionBuilder,
      (
        ExerciseRow,
        BaseReferences<_$AppDatabase, $ExerciseRecordsTable, ExerciseRow>,
      ),
      ExerciseRow,
      PrefetchHooks Function()
    >;
typedef $$WorkoutRecordsTableCreateCompanionBuilder =
    WorkoutRecordsCompanion Function({
      required String id,
      required String title,
      required int sortOrder,
      Value<int> rowid,
    });
typedef $$WorkoutRecordsTableUpdateCompanionBuilder =
    WorkoutRecordsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$WorkoutRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $WorkoutRecordsTable, WorkoutRow> {
  $$WorkoutRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $WorkoutExerciseRecordsTable,
    List<WorkoutExerciseRow>
  >
  _workoutExerciseRecordsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.workoutExerciseRecords,
        aliasName: 'workout_records__id__workout_exercise_records__workout_id',
      );

  $$WorkoutExerciseRecordsTableProcessedTableManager
  get workoutExerciseRecordsRefs {
    final manager = $$WorkoutExerciseRecordsTableTableManager(
      $_db,
      $_db.workoutExerciseRecords,
    ).filter((f) => f.workoutId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _workoutExerciseRecordsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutRecordsTable> {
  $$WorkoutRecordsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> workoutExerciseRecordsRefs(
    Expression<bool> Function($$WorkoutExerciseRecordsTableFilterComposer f) f,
  ) {
    final $$WorkoutExerciseRecordsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.workoutExerciseRecords,
          getReferencedColumn: (t) => t.workoutId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutExerciseRecordsTableFilterComposer(
                $db: $db,
                $table: $db.workoutExerciseRecords,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$WorkoutRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutRecordsTable> {
  $$WorkoutRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutRecordsTable> {
  $$WorkoutRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> workoutExerciseRecordsRefs<T extends Object>(
    Expression<T> Function($$WorkoutExerciseRecordsTableAnnotationComposer a) f,
  ) {
    final $$WorkoutExerciseRecordsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.workoutExerciseRecords,
          getReferencedColumn: (t) => t.workoutId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutExerciseRecordsTableAnnotationComposer(
                $db: $db,
                $table: $db.workoutExerciseRecords,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$WorkoutRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutRecordsTable,
          WorkoutRow,
          $$WorkoutRecordsTableFilterComposer,
          $$WorkoutRecordsTableOrderingComposer,
          $$WorkoutRecordsTableAnnotationComposer,
          $$WorkoutRecordsTableCreateCompanionBuilder,
          $$WorkoutRecordsTableUpdateCompanionBuilder,
          (WorkoutRow, $$WorkoutRecordsTableReferences),
          WorkoutRow,
          PrefetchHooks Function({bool workoutExerciseRecordsRefs})
        > {
  $$WorkoutRecordsTableTableManager(
    _$AppDatabase db,
    $WorkoutRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutRecordsCompanion(
                id: id,
                title: title,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required int sortOrder,
                Value<int> rowid = const Value.absent(),
              }) => WorkoutRecordsCompanion.insert(
                id: id,
                title: title,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutRecordsTable, WorkoutRow>(table),
                  $$WorkoutRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workoutExerciseRecordsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (workoutExerciseRecordsRefs) db.workoutExerciseRecords,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (workoutExerciseRecordsRefs)
                    await $_getPrefetchedDataByColumns<
                      WorkoutRow,
                      $WorkoutRecordsTable,
                      WorkoutExerciseRow,
                      $WorkoutExerciseRecordsTable
                    >(
                      currentTable: table,
                      referencedTable: $$WorkoutRecordsTableReferences
                          ._workoutExerciseRecordsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$WorkoutRecordsTableReferences(
                            db,
                            table,
                            p0,
                          ).workoutExerciseRecordsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'workout_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$WorkoutRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutRecordsTable,
      WorkoutRow,
      $$WorkoutRecordsTableFilterComposer,
      $$WorkoutRecordsTableOrderingComposer,
      $$WorkoutRecordsTableAnnotationComposer,
      $$WorkoutRecordsTableCreateCompanionBuilder,
      $$WorkoutRecordsTableUpdateCompanionBuilder,
      (WorkoutRow, $$WorkoutRecordsTableReferences),
      WorkoutRow,
      PrefetchHooks Function({bool workoutExerciseRecordsRefs})
    >;
typedef $$WorkoutExerciseRecordsTableCreateCompanionBuilder =
    WorkoutExerciseRecordsCompanion Function({
      required String workoutId,
      required int position,
      required String exerciseId,
      Value<int> rowid,
    });
typedef $$WorkoutExerciseRecordsTableUpdateCompanionBuilder =
    WorkoutExerciseRecordsCompanion Function({
      Value<String> workoutId,
      Value<int> position,
      Value<String> exerciseId,
      Value<int> rowid,
    });

final class $$WorkoutExerciseRecordsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $WorkoutExerciseRecordsTable,
          WorkoutExerciseRow
        > {
  $$WorkoutExerciseRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutRecordsTable _workoutIdTable(_$AppDatabase db) => db
      .workoutRecords
      .createAlias('workout_exercise_records__workout_id__workout_records__id');

  $$WorkoutRecordsTableProcessedTableManager get workoutId {
    final $_column = $_itemColumn<String>('workout_id')!;

    final manager = $$WorkoutRecordsTableTableManager(
      $_db,
      $_db.workoutRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workoutIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WorkoutExerciseRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutExerciseRecordsTable> {
  $$WorkoutExerciseRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutRecordsTableFilterComposer get workoutId {
    final $$WorkoutRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workoutRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutRecordsTableFilterComposer(
            $db: $db,
            $table: $db.workoutRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutExerciseRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutExerciseRecordsTable> {
  $$WorkoutExerciseRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutRecordsTableOrderingComposer get workoutId {
    final $$WorkoutRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workoutRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.workoutRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutExerciseRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutExerciseRecordsTable> {
  $$WorkoutExerciseRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  $$WorkoutRecordsTableAnnotationComposer get workoutId {
    final $$WorkoutRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workoutRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutExerciseRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutExerciseRecordsTable,
          WorkoutExerciseRow,
          $$WorkoutExerciseRecordsTableFilterComposer,
          $$WorkoutExerciseRecordsTableOrderingComposer,
          $$WorkoutExerciseRecordsTableAnnotationComposer,
          $$WorkoutExerciseRecordsTableCreateCompanionBuilder,
          $$WorkoutExerciseRecordsTableUpdateCompanionBuilder,
          (WorkoutExerciseRow, $$WorkoutExerciseRecordsTableReferences),
          WorkoutExerciseRow,
          PrefetchHooks Function({bool workoutId})
        > {
  $$WorkoutExerciseRecordsTableTableManager(
    _$AppDatabase db,
    $WorkoutExerciseRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutExerciseRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$WorkoutExerciseRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WorkoutExerciseRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> workoutId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutExerciseRecordsCompanion(
                workoutId: workoutId,
                position: position,
                exerciseId: exerciseId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String workoutId,
                required int position,
                required String exerciseId,
                Value<int> rowid = const Value.absent(),
              }) => WorkoutExerciseRecordsCompanion.insert(
                workoutId: workoutId,
                position: position,
                exerciseId: exerciseId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutExerciseRecordsTable, WorkoutExerciseRow>(
                    table,
                  ),
                  $$WorkoutExerciseRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workoutId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workoutId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workoutId,
                        referencedTable: $$WorkoutExerciseRecordsTableReferences
                            ._workoutIdTable(db),
                        referencedColumn:
                            $$WorkoutExerciseRecordsTableReferences
                                ._workoutIdTable(db)
                                .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$WorkoutExerciseRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutExerciseRecordsTable,
      WorkoutExerciseRow,
      $$WorkoutExerciseRecordsTableFilterComposer,
      $$WorkoutExerciseRecordsTableOrderingComposer,
      $$WorkoutExerciseRecordsTableAnnotationComposer,
      $$WorkoutExerciseRecordsTableCreateCompanionBuilder,
      $$WorkoutExerciseRecordsTableUpdateCompanionBuilder,
      (WorkoutExerciseRow, $$WorkoutExerciseRecordsTableReferences),
      WorkoutExerciseRow,
      PrefetchHooks Function({bool workoutId})
    >;
typedef $$SessionRecordsTableCreateCompanionBuilder =
    SessionRecordsCompanion Function({
      required String id,
      required String workoutId,
      required String workoutTitle,
      required DateTime startedAt,
      required DateTime finishedAt,
      Value<int> rowid,
    });
typedef $$SessionRecordsTableUpdateCompanionBuilder =
    SessionRecordsCompanion Function({
      Value<String> id,
      Value<String> workoutId,
      Value<String> workoutTitle,
      Value<DateTime> startedAt,
      Value<DateTime> finishedAt,
      Value<int> rowid,
    });

final class $$SessionRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $SessionRecordsTable, SessionRow> {
  $$SessionRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$SessionSetRecordsTable, List<SessionSetRow>>
  _sessionSetRecordsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sessionSetRecords,
        aliasName: 'session_records__id__session_set_records__session_id',
      );

  $$SessionSetRecordsTableProcessedTableManager get sessionSetRecordsRefs {
    final manager = $$SessionSetRecordsTableTableManager(
      $_db,
      $_db.sessionSetRecords,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sessionSetRecordsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SessionRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionRecordsTable> {
  $$SessionRecordsTableFilterComposer({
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

  ColumnFilters<String> get workoutId => $composableBuilder(
    column: $table.workoutId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workoutTitle => $composableBuilder(
    column: $table.workoutTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sessionSetRecordsRefs(
    Expression<bool> Function($$SessionSetRecordsTableFilterComposer f) f,
  ) {
    final $$SessionSetRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionSetRecords,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionSetRecordsTableFilterComposer(
            $db: $db,
            $table: $db.sessionSetRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionRecordsTable> {
  $$SessionRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get workoutId => $composableBuilder(
    column: $table.workoutId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workoutTitle => $composableBuilder(
    column: $table.workoutTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SessionRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionRecordsTable> {
  $$SessionRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get workoutId =>
      $composableBuilder(column: $table.workoutId, builder: (column) => column);

  GeneratedColumn<String> get workoutTitle => $composableBuilder(
    column: $table.workoutTitle,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  Expression<T> sessionSetRecordsRefs<T extends Object>(
    Expression<T> Function($$SessionSetRecordsTableAnnotationComposer a) f,
  ) {
    final $$SessionSetRecordsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.sessionSetRecords,
          getReferencedColumn: (t) => t.sessionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SessionSetRecordsTableAnnotationComposer(
                $db: $db,
                $table: $db.sessionSetRecords,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$SessionRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionRecordsTable,
          SessionRow,
          $$SessionRecordsTableFilterComposer,
          $$SessionRecordsTableOrderingComposer,
          $$SessionRecordsTableAnnotationComposer,
          $$SessionRecordsTableCreateCompanionBuilder,
          $$SessionRecordsTableUpdateCompanionBuilder,
          (SessionRow, $$SessionRecordsTableReferences),
          SessionRow,
          PrefetchHooks Function({bool sessionSetRecordsRefs})
        > {
  $$SessionRecordsTableTableManager(
    _$AppDatabase db,
    $SessionRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> workoutId = const Value.absent(),
                Value<String> workoutTitle = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime> finishedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionRecordsCompanion(
                id: id,
                workoutId: workoutId,
                workoutTitle: workoutTitle,
                startedAt: startedAt,
                finishedAt: finishedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String workoutId,
                required String workoutTitle,
                required DateTime startedAt,
                required DateTime finishedAt,
                Value<int> rowid = const Value.absent(),
              }) => SessionRecordsCompanion.insert(
                id: id,
                workoutId: workoutId,
                workoutTitle: workoutTitle,
                startedAt: startedAt,
                finishedAt: finishedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionRecordsTable, SessionRow>(table),
                  $$SessionRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionSetRecordsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (sessionSetRecordsRefs) db.sessionSetRecords,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (sessionSetRecordsRefs)
                    await $_getPrefetchedDataByColumns<
                      SessionRow,
                      $SessionRecordsTable,
                      SessionSetRow,
                      $SessionSetRecordsTable
                    >(
                      currentTable: table,
                      referencedTable: $$SessionRecordsTableReferences
                          ._sessionSetRecordsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$SessionRecordsTableReferences(
                            db,
                            table,
                            p0,
                          ).sessionSetRecordsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'session_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SessionRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionRecordsTable,
      SessionRow,
      $$SessionRecordsTableFilterComposer,
      $$SessionRecordsTableOrderingComposer,
      $$SessionRecordsTableAnnotationComposer,
      $$SessionRecordsTableCreateCompanionBuilder,
      $$SessionRecordsTableUpdateCompanionBuilder,
      (SessionRow, $$SessionRecordsTableReferences),
      SessionRow,
      PrefetchHooks Function({bool sessionSetRecordsRefs})
    >;
typedef $$SessionSetRecordsTableCreateCompanionBuilder =
    SessionSetRecordsCompanion Function({
      required String sessionId,
      required int position,
      required String exerciseId,
      required double load,
      required int reps,
      Value<int> rowid,
    });
typedef $$SessionSetRecordsTableUpdateCompanionBuilder =
    SessionSetRecordsCompanion Function({
      Value<String> sessionId,
      Value<int> position,
      Value<String> exerciseId,
      Value<double> load,
      Value<int> reps,
      Value<int> rowid,
    });

final class $$SessionSetRecordsTableReferences
    extends
        BaseReferences<_$AppDatabase, $SessionSetRecordsTable, SessionSetRow> {
  $$SessionSetRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SessionRecordsTable _sessionIdTable(_$AppDatabase db) => db
      .sessionRecords
      .createAlias('session_set_records__session_id__session_records__id');

  $$SessionRecordsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$SessionRecordsTableTableManager(
      $_db,
      $_db.sessionRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessionSetRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionSetRecordsTable> {
  $$SessionSetRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get load => $composableBuilder(
    column: $table.load,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionRecordsTableFilterComposer get sessionId {
    final $$SessionRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessionRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionRecordsTableFilterComposer(
            $db: $db,
            $table: $db.sessionRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionSetRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionSetRecordsTable> {
  $$SessionSetRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get load => $composableBuilder(
    column: $table.load,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionRecordsTableOrderingComposer get sessionId {
    final $$SessionRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessionRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.sessionRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionSetRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionSetRecordsTable> {
  $$SessionSetRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get load =>
      $composableBuilder(column: $table.load, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  $$SessionRecordsTableAnnotationComposer get sessionId {
    final $$SessionRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessionRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionSetRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionSetRecordsTable,
          SessionSetRow,
          $$SessionSetRecordsTableFilterComposer,
          $$SessionSetRecordsTableOrderingComposer,
          $$SessionSetRecordsTableAnnotationComposer,
          $$SessionSetRecordsTableCreateCompanionBuilder,
          $$SessionSetRecordsTableUpdateCompanionBuilder,
          (SessionSetRow, $$SessionSetRecordsTableReferences),
          SessionSetRow,
          PrefetchHooks Function({bool sessionId})
        > {
  $$SessionSetRecordsTableTableManager(
    _$AppDatabase db,
    $SessionSetRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionSetRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionSetRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionSetRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<double> load = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionSetRecordsCompanion(
                sessionId: sessionId,
                position: position,
                exerciseId: exerciseId,
                load: load,
                reps: reps,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                required int position,
                required String exerciseId,
                required double load,
                required int reps,
                Value<int> rowid = const Value.absent(),
              }) => SessionSetRecordsCompanion.insert(
                sessionId: sessionId,
                position: position,
                exerciseId: exerciseId,
                load: load,
                reps: reps,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionSetRecordsTable, SessionSetRow>(table),
                  $$SessionSetRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$SessionSetRecordsTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$SessionSetRecordsTableReferences
                            ._sessionIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SessionSetRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionSetRecordsTable,
      SessionSetRow,
      $$SessionSetRecordsTableFilterComposer,
      $$SessionSetRecordsTableOrderingComposer,
      $$SessionSetRecordsTableAnnotationComposer,
      $$SessionSetRecordsTableCreateCompanionBuilder,
      $$SessionSetRecordsTableUpdateCompanionBuilder,
      (SessionSetRow, $$SessionSetRecordsTableReferences),
      SessionSetRow,
      PrefetchHooks Function({bool sessionId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ExerciseRecordsTableTableManager get exerciseRecords =>
      $$ExerciseRecordsTableTableManager(_db, _db.exerciseRecords);
  $$WorkoutRecordsTableTableManager get workoutRecords =>
      $$WorkoutRecordsTableTableManager(_db, _db.workoutRecords);
  $$WorkoutExerciseRecordsTableTableManager get workoutExerciseRecords =>
      $$WorkoutExerciseRecordsTableTableManager(
        _db,
        _db.workoutExerciseRecords,
      );
  $$SessionRecordsTableTableManager get sessionRecords =>
      $$SessionRecordsTableTableManager(_db, _db.sessionRecords);
  $$SessionSetRecordsTableTableManager get sessionSetRecords =>
      $$SessionSetRecordsTableTableManager(_db, _db.sessionSetRecords);
}
