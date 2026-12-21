// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// ignore_for_file: type=lint
class $StoredListingsTable extends StoredListings
    with TableInfo<$StoredListingsTable, StoredListing> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredListingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, position, data];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_listings';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredListing> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredListing map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredListing(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data'],
      )!,
    );
  }

  @override
  $StoredListingsTable createAlias(String alias) {
    return $StoredListingsTable(attachedDatabase, alias);
  }
}

class StoredListing extends DataClass implements Insertable<StoredListing> {
  final String id;
  final int position;
  final String data;
  const StoredListing({
    required this.id,
    required this.position,
    required this.data,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['position'] = Variable<int>(position);
    map['data'] = Variable<String>(data);
    return map;
  }

  StoredListingsCompanion toCompanion(bool nullToAbsent) {
    return StoredListingsCompanion(
      id: Value(id),
      position: Value(position),
      data: Value(data),
    );
  }

  factory StoredListing.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredListing(
      id: serializer.fromJson<String>(json['id']),
      position: serializer.fromJson<int>(json['position']),
      data: serializer.fromJson<String>(json['data']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'position': serializer.toJson<int>(position),
      'data': serializer.toJson<String>(data),
    };
  }

  StoredListing copyWith({String? id, int? position, String? data}) =>
      StoredListing(
        id: id ?? this.id,
        position: position ?? this.position,
        data: data ?? this.data,
      );
  StoredListing copyWithCompanion(StoredListingsCompanion data) {
    return StoredListing(
      id: data.id.present ? data.id.value : this.id,
      position: data.position.present ? data.position.value : this.position,
      data: data.data.present ? data.data.value : this.data,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredListing(')
          ..write('id: $id, ')
          ..write('position: $position, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, position, data);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredListing &&
          other.id == this.id &&
          other.position == this.position &&
          other.data == this.data);
}

class StoredListingsCompanion extends UpdateCompanion<StoredListing> {
  final Value<String> id;
  final Value<int> position;
  final Value<String> data;
  final Value<int> rowid;
  const StoredListingsCompanion({
    this.id = const Value.absent(),
    this.position = const Value.absent(),
    this.data = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredListingsCompanion.insert({
    required String id,
    required int position,
    required String data,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       position = Value(position),
       data = Value(data);
  static Insertable<StoredListing> custom({
    Expression<String>? id,
    Expression<int>? position,
    Expression<String>? data,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (position != null) 'position': position,
      if (data != null) 'data': data,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredListingsCompanion copyWith({
    Value<String>? id,
    Value<int>? position,
    Value<String>? data,
    Value<int>? rowid,
  }) {
    return StoredListingsCompanion(
      id: id ?? this.id,
      position: position ?? this.position,
      data: data ?? this.data,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredListingsCompanion(')
          ..write('id: $id, ')
          ..write('position: $position, ')
          ..write('data: $data, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoredFavoritesTable extends StoredFavorites
    with TableInfo<$StoredFavoritesTable, StoredFavorite> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredFavoritesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _listingIdMeta = const VerificationMeta(
    'listingId',
  );
  @override
  late final GeneratedColumn<String> listingId = GeneratedColumn<String>(
    'listing_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [listingId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_favorites';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredFavorite> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('listing_id')) {
      context.handle(
        _listingIdMeta,
        listingId.isAcceptableOrUnknown(data['listing_id']!, _listingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_listingIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {listingId};
  @override
  StoredFavorite map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredFavorite(
      listingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}listing_id'],
      )!,
    );
  }

  @override
  $StoredFavoritesTable createAlias(String alias) {
    return $StoredFavoritesTable(attachedDatabase, alias);
  }
}

class StoredFavorite extends DataClass implements Insertable<StoredFavorite> {
  final String listingId;
  const StoredFavorite({required this.listingId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['listing_id'] = Variable<String>(listingId);
    return map;
  }

  StoredFavoritesCompanion toCompanion(bool nullToAbsent) {
    return StoredFavoritesCompanion(listingId: Value(listingId));
  }

  factory StoredFavorite.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredFavorite(
      listingId: serializer.fromJson<String>(json['listingId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'listingId': serializer.toJson<String>(listingId)};
  }

  StoredFavorite copyWith({String? listingId}) =>
      StoredFavorite(listingId: listingId ?? this.listingId);
  StoredFavorite copyWithCompanion(StoredFavoritesCompanion data) {
    return StoredFavorite(
      listingId: data.listingId.present ? data.listingId.value : this.listingId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredFavorite(')
          ..write('listingId: $listingId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => listingId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredFavorite && other.listingId == this.listingId);
}

class StoredFavoritesCompanion extends UpdateCompanion<StoredFavorite> {
  final Value<String> listingId;
  final Value<int> rowid;
  const StoredFavoritesCompanion({
    this.listingId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredFavoritesCompanion.insert({
    required String listingId,
    this.rowid = const Value.absent(),
  }) : listingId = Value(listingId);
  static Insertable<StoredFavorite> custom({
    Expression<String>? listingId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (listingId != null) 'listing_id': listingId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredFavoritesCompanion copyWith({
    Value<String>? listingId,
    Value<int>? rowid,
  }) {
    return StoredFavoritesCompanion(
      listingId: listingId ?? this.listingId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (listingId.present) {
      map['listing_id'] = Variable<String>(listingId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredFavoritesCompanion(')
          ..write('listingId: $listingId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opKeyMeta = const VerificationMeta('opKey');
  @override
  late final GeneratedColumn<String> opKey = GeneratedColumn<String>(
    'op_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _listingIdMeta = const VerificationMeta(
    'listingId',
  );
  @override
  late final GeneratedColumn<String> listingId = GeneratedColumn<String>(
    'listing_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ChangeKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ChangeKind>($OutboxTable.$converterkind);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rejectionMeta = const VerificationMeta(
    'rejection',
  );
  @override
  late final GeneratedColumn<String> rejection = GeneratedColumn<String>(
    'rejection',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    opKey,
    listingId,
    kind,
    createdAt,
    rejection,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('op_key')) {
      context.handle(
        _opKeyMeta,
        opKey.isAcceptableOrUnknown(data['op_key']!, _opKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_opKeyMeta);
    }
    if (data.containsKey('listing_id')) {
      context.handle(
        _listingIdMeta,
        listingId.isAcceptableOrUnknown(data['listing_id']!, _listingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_listingIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('rejection')) {
      context.handle(
        _rejectionMeta,
        rejection.isAcceptableOrUnknown(data['rejection']!, _rejectionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      opKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_key'],
      )!,
      listingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}listing_id'],
      )!,
      kind: $OutboxTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      rejection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rejection'],
      ),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ChangeKind, String, String> $converterkind =
      const EnumNameConverter<ChangeKind>(ChangeKind.values);
}

class OutboxData extends DataClass implements Insertable<OutboxData> {
  final int id;
  final String userId;
  final String opKey;
  final String listingId;
  final ChangeKind kind;
  final DateTime createdAt;

  /// Kôd greške kada server odbije operaciju; tada se više ne šalje.
  final String? rejection;
  const OutboxData({
    required this.id,
    required this.userId,
    required this.opKey,
    required this.listingId,
    required this.kind,
    required this.createdAt,
    this.rejection,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<String>(userId);
    map['op_key'] = Variable<String>(opKey);
    map['listing_id'] = Variable<String>(listingId);
    {
      map['kind'] = Variable<String>($OutboxTable.$converterkind.toSql(kind));
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || rejection != null) {
      map['rejection'] = Variable<String>(rejection);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      id: Value(id),
      userId: Value(userId),
      opKey: Value(opKey),
      listingId: Value(listingId),
      kind: Value(kind),
      createdAt: Value(createdAt),
      rejection: rejection == null && nullToAbsent
          ? const Value.absent()
          : Value(rejection),
    );
  }

  factory OutboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxData(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      opKey: serializer.fromJson<String>(json['opKey']),
      listingId: serializer.fromJson<String>(json['listingId']),
      kind: $OutboxTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      rejection: serializer.fromJson<String?>(json['rejection']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<String>(userId),
      'opKey': serializer.toJson<String>(opKey),
      'listingId': serializer.toJson<String>(listingId),
      'kind': serializer.toJson<String>(
        $OutboxTable.$converterkind.toJson(kind),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'rejection': serializer.toJson<String?>(rejection),
    };
  }

  OutboxData copyWith({
    int? id,
    String? userId,
    String? opKey,
    String? listingId,
    ChangeKind? kind,
    DateTime? createdAt,
    Value<String?> rejection = const Value.absent(),
  }) => OutboxData(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    opKey: opKey ?? this.opKey,
    listingId: listingId ?? this.listingId,
    kind: kind ?? this.kind,
    createdAt: createdAt ?? this.createdAt,
    rejection: rejection.present ? rejection.value : this.rejection,
  );
  OutboxData copyWithCompanion(OutboxCompanion data) {
    return OutboxData(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      opKey: data.opKey.present ? data.opKey.value : this.opKey,
      listingId: data.listingId.present ? data.listingId.value : this.listingId,
      kind: data.kind.present ? data.kind.value : this.kind,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      rejection: data.rejection.present ? data.rejection.value : this.rejection,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxData(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('opKey: $opKey, ')
          ..write('listingId: $listingId, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt, ')
          ..write('rejection: $rejection')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, userId, opKey, listingId, kind, createdAt, rejection);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxData &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.opKey == this.opKey &&
          other.listingId == this.listingId &&
          other.kind == this.kind &&
          other.createdAt == this.createdAt &&
          other.rejection == this.rejection);
}

class OutboxCompanion extends UpdateCompanion<OutboxData> {
  final Value<int> id;
  final Value<String> userId;
  final Value<String> opKey;
  final Value<String> listingId;
  final Value<ChangeKind> kind;
  final Value<DateTime> createdAt;
  final Value<String?> rejection;
  const OutboxCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.opKey = const Value.absent(),
    this.listingId = const Value.absent(),
    this.kind = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rejection = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.id = const Value.absent(),
    required String userId,
    required String opKey,
    required String listingId,
    required ChangeKind kind,
    required DateTime createdAt,
    this.rejection = const Value.absent(),
  }) : userId = Value(userId),
       opKey = Value(opKey),
       listingId = Value(listingId),
       kind = Value(kind),
       createdAt = Value(createdAt);
  static Insertable<OutboxData> custom({
    Expression<int>? id,
    Expression<String>? userId,
    Expression<String>? opKey,
    Expression<String>? listingId,
    Expression<String>? kind,
    Expression<DateTime>? createdAt,
    Expression<String>? rejection,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (opKey != null) 'op_key': opKey,
      if (listingId != null) 'listing_id': listingId,
      if (kind != null) 'kind': kind,
      if (createdAt != null) 'created_at': createdAt,
      if (rejection != null) 'rejection': rejection,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? id,
    Value<String>? userId,
    Value<String>? opKey,
    Value<String>? listingId,
    Value<ChangeKind>? kind,
    Value<DateTime>? createdAt,
    Value<String?>? rejection,
  }) {
    return OutboxCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      opKey: opKey ?? this.opKey,
      listingId: listingId ?? this.listingId,
      kind: kind ?? this.kind,
      createdAt: createdAt ?? this.createdAt,
      rejection: rejection ?? this.rejection,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (opKey.present) {
      map['op_key'] = Variable<String>(opKey.value);
    }
    if (listingId.present) {
      map['listing_id'] = Variable<String>(listingId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $OutboxTable.$converterkind.toSql(kind.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rejection.present) {
      map['rejection'] = Variable<String>(rejection.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('opKey: $opKey, ')
          ..write('listingId: $listingId, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt, ')
          ..write('rejection: $rejection')
          ..write(')'))
        .toString();
  }
}

class $MetaTable extends Meta with TableInfo<$MetaTable, MetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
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
  List<GeneratedColumn> get $columns => [name, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<MetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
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
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  MetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MetaData(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $MetaTable createAlias(String alias) {
    return $MetaTable(attachedDatabase, alias);
  }
}

class MetaData extends DataClass implements Insertable<MetaData> {
  final String name;
  final String value;
  const MetaData({required this.name, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['value'] = Variable<String>(value);
    return map;
  }

  MetaCompanion toCompanion(bool nullToAbsent) {
    return MetaCompanion(name: Value(name), value: Value(value));
  }

  factory MetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MetaData(
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<String>(value),
    };
  }

  MetaData copyWith({String? name, String? value}) =>
      MetaData(name: name ?? this.name, value: value ?? this.value);
  MetaData copyWithCompanion(MetaCompanion data) {
    return MetaData(
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MetaData(')
          ..write('name: $name, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MetaData &&
          other.name == this.name &&
          other.value == this.value);
}

class MetaCompanion extends UpdateCompanion<MetaData> {
  final Value<String> name;
  final Value<String> value;
  final Value<int> rowid;
  const MetaCompanion({
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MetaCompanion.insert({
    required String name,
    required String value,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       value = Value(value);
  static Insertable<MetaData> custom({
    Expression<String>? name,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MetaCompanion copyWith({
    Value<String>? name,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return MetaCompanion(
      name: name ?? this.name,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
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
    return (StringBuffer('MetaCompanion(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $StoredListingsTable storedListings = $StoredListingsTable(this);
  late final $StoredFavoritesTable storedFavorites = $StoredFavoritesTable(
    this,
  );
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $MetaTable meta = $MetaTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    storedListings,
    storedFavorites,
    outbox,
    meta,
  ];
}

typedef $$StoredListingsTableCreateCompanionBuilder =
    StoredListingsCompanion Function({
      required String id,
      required int position,
      required String data,
      Value<int> rowid,
    });
typedef $$StoredListingsTableUpdateCompanionBuilder =
    StoredListingsCompanion Function({
      Value<String> id,
      Value<int> position,
      Value<String> data,
      Value<int> rowid,
    });

class $$StoredListingsTableFilterComposer
    extends Composer<_$LocalDatabase, $StoredListingsTable> {
  $$StoredListingsTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoredListingsTableOrderingComposer
    extends Composer<_$LocalDatabase, $StoredListingsTable> {
  $$StoredListingsTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoredListingsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $StoredListingsTable> {
  $$StoredListingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);
}

class $$StoredListingsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $StoredListingsTable,
          StoredListing,
          $$StoredListingsTableFilterComposer,
          $$StoredListingsTableOrderingComposer,
          $$StoredListingsTableAnnotationComposer,
          $$StoredListingsTableCreateCompanionBuilder,
          $$StoredListingsTableUpdateCompanionBuilder,
          (
            StoredListing,
            BaseReferences<
              _$LocalDatabase,
              $StoredListingsTable,
              StoredListing
            >,
          ),
          StoredListing,
          PrefetchHooks Function()
        > {
  $$StoredListingsTableTableManager(
    _$LocalDatabase db,
    $StoredListingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoredListingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoredListingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoredListingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> data = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoredListingsCompanion(
                id: id,
                position: position,
                data: data,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int position,
                required String data,
                Value<int> rowid = const Value.absent(),
              }) => StoredListingsCompanion.insert(
                id: id,
                position: position,
                data: data,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StoredListingsTable, StoredListing>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $StoredListingsTable,
                    StoredListing
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredListingsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $StoredListingsTable,
      StoredListing,
      $$StoredListingsTableFilterComposer,
      $$StoredListingsTableOrderingComposer,
      $$StoredListingsTableAnnotationComposer,
      $$StoredListingsTableCreateCompanionBuilder,
      $$StoredListingsTableUpdateCompanionBuilder,
      (
        StoredListing,
        BaseReferences<_$LocalDatabase, $StoredListingsTable, StoredListing>,
      ),
      StoredListing,
      PrefetchHooks Function()
    >;
typedef $$StoredFavoritesTableCreateCompanionBuilder =
    StoredFavoritesCompanion Function({
      required String listingId,
      Value<int> rowid,
    });
typedef $$StoredFavoritesTableUpdateCompanionBuilder =
    StoredFavoritesCompanion Function({
      Value<String> listingId,
      Value<int> rowid,
    });

class $$StoredFavoritesTableFilterComposer
    extends Composer<_$LocalDatabase, $StoredFavoritesTable> {
  $$StoredFavoritesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get listingId => $composableBuilder(
    column: $table.listingId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoredFavoritesTableOrderingComposer
    extends Composer<_$LocalDatabase, $StoredFavoritesTable> {
  $$StoredFavoritesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get listingId => $composableBuilder(
    column: $table.listingId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoredFavoritesTableAnnotationComposer
    extends Composer<_$LocalDatabase, $StoredFavoritesTable> {
  $$StoredFavoritesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get listingId =>
      $composableBuilder(column: $table.listingId, builder: (column) => column);
}

class $$StoredFavoritesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $StoredFavoritesTable,
          StoredFavorite,
          $$StoredFavoritesTableFilterComposer,
          $$StoredFavoritesTableOrderingComposer,
          $$StoredFavoritesTableAnnotationComposer,
          $$StoredFavoritesTableCreateCompanionBuilder,
          $$StoredFavoritesTableUpdateCompanionBuilder,
          (
            StoredFavorite,
            BaseReferences<
              _$LocalDatabase,
              $StoredFavoritesTable,
              StoredFavorite
            >,
          ),
          StoredFavorite,
          PrefetchHooks Function()
        > {
  $$StoredFavoritesTableTableManager(
    _$LocalDatabase db,
    $StoredFavoritesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoredFavoritesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoredFavoritesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoredFavoritesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> listingId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) =>
                  StoredFavoritesCompanion(listingId: listingId, rowid: rowid),
          createCompanionCallback:
              ({
                required String listingId,
                Value<int> rowid = const Value.absent(),
              }) => StoredFavoritesCompanion.insert(
                listingId: listingId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StoredFavoritesTable, StoredFavorite>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $StoredFavoritesTable,
                    StoredFavorite
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredFavoritesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $StoredFavoritesTable,
      StoredFavorite,
      $$StoredFavoritesTableFilterComposer,
      $$StoredFavoritesTableOrderingComposer,
      $$StoredFavoritesTableAnnotationComposer,
      $$StoredFavoritesTableCreateCompanionBuilder,
      $$StoredFavoritesTableUpdateCompanionBuilder,
      (
        StoredFavorite,
        BaseReferences<_$LocalDatabase, $StoredFavoritesTable, StoredFavorite>,
      ),
      StoredFavorite,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder =
    OutboxCompanion Function({
      Value<int> id,
      required String userId,
      required String opKey,
      required String listingId,
      required ChangeKind kind,
      required DateTime createdAt,
      Value<String?> rejection,
    });
typedef $$OutboxTableUpdateCompanionBuilder =
    OutboxCompanion Function({
      Value<int> id,
      Value<String> userId,
      Value<String> opKey,
      Value<String> listingId,
      Value<ChangeKind> kind,
      Value<DateTime> createdAt,
      Value<String?> rejection,
    });

class $$OutboxTableFilterComposer
    extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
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

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opKey => $composableBuilder(
    column: $table.opKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get listingId => $composableBuilder(
    column: $table.listingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ChangeKind, ChangeKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rejection => $composableBuilder(
    column: $table.rejection,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxTableOrderingComposer
    extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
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

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opKey => $composableBuilder(
    column: $table.opKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get listingId => $composableBuilder(
    column: $table.listingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rejection => $composableBuilder(
    column: $table.rejection,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get opKey =>
      $composableBuilder(column: $table.opKey, builder: (column) => column);

  GeneratedColumn<String> get listingId =>
      $composableBuilder(column: $table.listingId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ChangeKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get rejection =>
      $composableBuilder(column: $table.rejection, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $OutboxTable,
          OutboxData,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (
            OutboxData,
            BaseReferences<_$LocalDatabase, $OutboxTable, OutboxData>,
          ),
          OutboxData,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$LocalDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> opKey = const Value.absent(),
                Value<String> listingId = const Value.absent(),
                Value<ChangeKind> kind = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> rejection = const Value.absent(),
              }) => OutboxCompanion(
                id: id,
                userId: userId,
                opKey: opKey,
                listingId: listingId,
                kind: kind,
                createdAt: createdAt,
                rejection: rejection,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String userId,
                required String opKey,
                required String listingId,
                required ChangeKind kind,
                required DateTime createdAt,
                Value<String?> rejection = const Value.absent(),
              }) => OutboxCompanion.insert(
                id: id,
                userId: userId,
                opKey: opKey,
                listingId: listingId,
                kind: kind,
                createdAt: createdAt,
                rejection: rejection,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxTable, OutboxData>(table),
                  BaseReferences<_$LocalDatabase, $OutboxTable, OutboxData>(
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

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $OutboxTable,
      OutboxData,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxData, BaseReferences<_$LocalDatabase, $OutboxTable, OutboxData>),
      OutboxData,
      PrefetchHooks Function()
    >;
typedef $$MetaTableCreateCompanionBuilder =
    MetaCompanion Function({
      required String name,
      required String value,
      Value<int> rowid,
    });
typedef $$MetaTableUpdateCompanionBuilder =
    MetaCompanion Function({
      Value<String> name,
      Value<String> value,
      Value<int> rowid,
    });

class $$MetaTableFilterComposer extends Composer<_$LocalDatabase, $MetaTable> {
  $$MetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MetaTableOrderingComposer
    extends Composer<_$LocalDatabase, $MetaTable> {
  $$MetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MetaTableAnnotationComposer
    extends Composer<_$LocalDatabase, $MetaTable> {
  $$MetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$MetaTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $MetaTable,
          MetaData,
          $$MetaTableFilterComposer,
          $$MetaTableOrderingComposer,
          $$MetaTableAnnotationComposer,
          $$MetaTableCreateCompanionBuilder,
          $$MetaTableUpdateCompanionBuilder,
          (MetaData, BaseReferences<_$LocalDatabase, $MetaTable, MetaData>),
          MetaData,
          PrefetchHooks Function()
        > {
  $$MetaTableTableManager(_$LocalDatabase db, $MetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> name = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MetaCompanion(name: name, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String name,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) =>
                  MetaCompanion.insert(name: name, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MetaTable, MetaData>(table),
                  BaseReferences<_$LocalDatabase, $MetaTable, MetaData>(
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

typedef $$MetaTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $MetaTable,
      MetaData,
      $$MetaTableFilterComposer,
      $$MetaTableOrderingComposer,
      $$MetaTableAnnotationComposer,
      $$MetaTableCreateCompanionBuilder,
      $$MetaTableUpdateCompanionBuilder,
      (MetaData, BaseReferences<_$LocalDatabase, $MetaTable, MetaData>),
      MetaData,
      PrefetchHooks Function()
    >;

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$StoredListingsTableTableManager get storedListings =>
      $$StoredListingsTableTableManager(_db, _db.storedListings);
  $$StoredFavoritesTableTableManager get storedFavorites =>
      $$StoredFavoritesTableTableManager(_db, _db.storedFavorites);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$MetaTableTableManager get meta => $$MetaTableTableManager(_db, _db.meta);
}
