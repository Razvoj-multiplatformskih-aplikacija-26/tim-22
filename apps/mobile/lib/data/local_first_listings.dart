import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:automatch_api/api.dart';
import 'package:automatch_api_mapping/api_mapping.dart';
import 'package:automatch_client/client.dart';
import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';

import 'local_database.dart';

final class LocalFirstListings implements ListingsRepository, ListingsFeed {
  LocalFirstListings(this.client, this.db, this.user);

  final AutoMatchClient client;
  final LocalDatabase db;
  final UserId user;
  Timer? _timer;
  Future<void>? _running;
  bool _again = false, _closed = false;
  int _failures = 0;

  void close() {
    _closed = true;
    _timer?.cancel();
  }

  @override
  Stream<LocalSnapshot> watch() => db
      .customSelect('SELECT 1', readsFrom: {
        db.storedListings,
        db.storedFavorites,
        db.outbox,
        db.meta,
      })
      .watch()
      .asyncMap((_) => _snapshot());

  Future<LocalSnapshot> _snapshot() async {
    final meta = {for (final m in await db.select(db.meta).get()) m.name: m.value};
    final own = meta['user'] == user.value;
    final rows = own
        ? await (db.select(db.storedListings)
                ..orderBy([(l) => OrderingTerm(expression: l.position)]))
              .get()
        : <StoredListing>[];
    final favorites = {
      if (own)
        for (final f in await db.select(db.storedFavorites).get()) ListingId(f.listingId),
    };
    final cancelled = <ListingId>{}, pending = <ListingId>{};
    final rejected = <RejectedChange>[];
    for (final op in await _ops().get()) {
      final id = ListingId(op.listingId);
      if (op.rejection case final code?) {
        rejected.add(RejectedChange(op.opKey, id, op.kind, errorFromProblem(ApiProblem(code))));
        continue;
      }
      pending.add(id);
      switch (op.kind) {
        case ChangeKind.save:
          favorites.add(id);
        case ChangeKind.remove:
          favorites.remove(id);
        case ChangeKind.cancel:
          cancelled.add(id);
      }
    }
    return LocalSnapshot(
      [
        for (final row in rows)
          switch (_decode(row.data)) {
            final car when car.status is Reserved && cancelled.contains(car.id) =>
              car.copyWith(status: const Active()),
            final car => car,
          },
      ],
      favorites,
      pending: pending,
      rejected: rejected,
      refreshedAt: own ? DateTime.tryParse(meta['refreshedAt'] ?? '') : null,
      online: switch (meta['online']) { 'true' => true, 'false' => false, _ => null },
    );
  }

  SimpleSelectStatement<$OutboxTable, OutboxData> _ops({bool waiting = false}) =>
      db.select(db.outbox)
        ..where((o) => o.userId.equals(user.value) &
            (waiting ? o.rejection.isNull() : const Constant(true)))
        ..orderBy([(o) => OrderingTerm(expression: o.id)]);

  CarListing _decode(String data) =>
      listingFromData(ListingData.fromJson(jsonDecode(data) as Json));

  String _encode(ListingData data) => jsonEncode(data.toJson());

  @override
  Future<void> sync() {
    if (_running case final running?) {
      _again = true;
      return running;
    }
    return _running = _sync().whenComplete(() => _running = null);
  }

  Future<void> _sync() async {
    _timer?.cancel();
    var ok = false;
    do {
      _again = false;
      ok = await _flush() && await _refresh();
    } while (ok && _again && !_closed);
    if (_closed) return;
    _failures = ok ? 0 : _failures + 1;
    _timer = Timer(
      Duration(seconds: ok ? 30 : min(60, 1 << _failures)),
      () => unawaited(sync()),
    );
  }

  Future<bool> _flush() async {
    while (!_closed) {
      final op = await (_ops(waiting: true)..limit(1)).getSingleOrNull();
      if (op == null) return true;
      final cancel = op.kind == ChangeKind.cancel;
      try {
        final json = await client.request(
          cancel ? 'POST' : 'PUT',
          cancel ? Routes.action(op.listingId) : Routes.favorite(op.listingId),
          cancel
              ? ActionRequest(ListingAction.cancelReservation.name).toJson()
              : FavoriteChange(op.kind == ChangeKind.save).toJson(),
          op.opKey,
        );
        await db.transaction(() async {
          if (_closed) return;
          await (db.delete(db.outbox)..where((o) => o.id.equals(op.id))).go();
          if (cancel) {
            await _storeListing(ListingData.fromJson(json));
          } else {
            await _storeFavorites(FavoriteData.fromJson(json).ids);
          }
          await db.setMeta('online', 'true');
        });
      } on ApiProblem catch (problem) {
        switch (problem.code) {
          case 'server_unavailable' || 'idempotency_key_in_use':
            await db.setMeta('online', 'false');
            return false;
          case 'session_expired' || 'not_signed_in':
            return false;
          default:
            await (db.update(db.outbox)..where((o) => o.id.equals(op.id)))
                .write(OutboxCompanion(rejection: Value(problem.code)));
        }
      }
    }
    return false;
  }

  Future<bool> _refresh() async {
    try {
      final cars = await client.getAll();
      final favorites = await client.getFavorites();
      await db.transaction(() async {
        if (_closed) return;
        await db.delete(db.storedListings).go();
        await db.batch((batch) => batch.insertAll(db.storedListings, [
          for (final (i, car) in cars.indexed)
            StoredListingsCompanion.insert(
              id: car.id.value,
              position: i,
              data: _encode(listingToData(car)),
            ),
        ]));
        await _storeFavorites([for (final id in favorites) id.value]);
        await db.setMeta('user', user.value);
        await db.setMeta('refreshedAt', DateTime.now().toUtc().toIso8601String());
        await db.setMeta('online', 'true');
      });
      return true;
    } on RepositoryException {
      if (!_closed) await db.setMeta('online', 'false');
      return false;
    }
  }

  Future<void> _storeListing(ListingData data) =>
      (db.update(db.storedListings)..where((l) => l.id.equals(data.id)))
          .write(StoredListingsCompanion(data: Value(_encode(data))));

  Future<void> _storeFavorites(List<String> ids) async {
    await db.delete(db.storedFavorites).go();
    await db.batch((batch) => batch.insertAll(db.storedFavorites,
        [for (final id in ids) StoredFavoritesCompanion.insert(listingId: id)]));
  }

  Future<void> _enqueue(ListingId id, ChangeKind kind) async {
    final random = Random.secure();
    await db.into(db.outbox).insert(OutboxCompanion.insert(
      userId: user.value,
      opKey: base64UrlEncode(List.generate(16, (_) => random.nextInt(256))),
      listingId: id.value,
      kind: kind,
      createdAt: DateTime.now(),
    ));
    unawaited(sync());
  }

  @override
  Future<void> dismiss(String key) =>
      (db.delete(db.outbox)..where((o) => o.opKey.equals(key))).go();

  @override
  Future<void> setFavorite(ListingId id, bool saved) =>
      _enqueue(id, saved ? ChangeKind.save : ChangeKind.remove);

  @override
  Future<CarListing> changeStatus(CarListing listing, ListingAction action) async {
    if (action == ListingAction.cancelReservation) {
      await _enqueue(listing.id, ChangeKind.cancel);
      return listing.copyWith(status: const Active());
    }
    final saved = await client.changeStatus(listing, action);
    await _storeListing(listingToData(saved));
    return saved;
  }

  @override
  Future<List<CarListing>> getAll() async => (await _snapshot()).listings;

  @override
  Future<Set<ListingId>> getFavorites() async => (await _snapshot()).favorites;

  @override
  Future<CarListing> create({
    required String title,
    required int priceEur,
    required String description,
    CarSpecs specs = const CarSpecs(),
  }) => client.create(
    title: title,
    priceEur: priceEur,
    description: description,
    specs: specs,
  );

  @override
  Future<CarListing> update(CarListing listing) => client.update(listing);
}
