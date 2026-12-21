import 'package:blocs/blocs.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'local_database.g.dart';

class StoredListings extends Table {
  TextColumn get id => text()();
  IntColumn get position => integer()();
  TextColumn get data => text()();
  @override
  Set<Column> get primaryKey => {id};
}

class StoredFavorites extends Table {
  TextColumn get listingId => text()();
  @override
  Set<Column> get primaryKey => {listingId};
}

class Outbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get userId => text()();
  TextColumn get opKey => text().unique()();
  TextColumn get listingId => text()();
  TextColumn get kind => textEnum<ChangeKind>()();
  DateTimeColumn get createdAt => dateTime()();

  TextColumn get rejection => text().nullable()();
}

class Meta extends Table {
  TextColumn get name => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {name};
}

@DriftDatabase(tables: [StoredListings, StoredFavorites, Outbox, Meta])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'automatch'));

  @override
  int get schemaVersion => 1;

  Future<void> wipe() => transaction(() async {
    await delete(storedListings).go();
    await delete(storedFavorites).go();
    await delete(meta).go();
  });

  Future<int> pendingCount(String user) async => (await (select(outbox)
        ..where((o) => o.userId.equals(user) & o.rejection.isNull()))
      .get()).length;

  Future<void> setMeta(String name, String value) =>
      into(meta).insertOnConflictUpdate(MetaCompanion.insert(name: name, value: value));
}
