import 'package:automatch_api/api.dart';
import 'package:automatch_api_mapping/api_mapping.dart';
import 'package:automatch_client/client.dart';
import 'package:automatch_mobile/data/local_database.dart';
import 'package:automatch_mobile/data/local_first_listings.dart';
import 'package:domain/domain.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const buyer = UserId('user-1'), reserved = ListingId('car-7'), free = ListingId('car-1');

class FakeServer extends AutoMatchClient {
  FakeServer() : super(Uri.parse('http://test'), browser: false);
  bool online = false, loseResponse = false;
  String? reject;
  final keys = <String>[];
  final favorites = <String>{};
  var cars = [
    const CarListing(id: reserved, title: 'Kia', priceEur: 1, description: '',
      status: Reserved(buyer)),
    const CarListing(id: free, title: 'Yaris', priceEur: 1, description: '',
      status: Active()),
  ];

  @override
  Future<Json> request(String method, String path, [Json? body, String? key]) async {
    if (!online) throw const ApiProblem('server_unavailable');
    if (method == 'GET') {
      return path.startsWith(Routes.listings)
          ? ListingPage(cars.map(listingToData).toList(), null).toJson()
          : FavoriteData(favorites.toList()).toJson();
    }
    keys.add(key!);
    if (reject case final code?) throw ApiProblem(code);
    late Json result;
    if (path.startsWith(Routes.favorites)) {
      final id = path.split('/').last;
      body!['saved'] == true ? favorites.add(id) : favorites.remove(id);
      result = FavoriteData(favorites.toList()).toJson();
    } else {
      cars = [for (final c in cars) c.id == reserved ? c.copyWith(status: const Active()) : c];
      result = listingToData(cars.first).toJson();
    }
    if (loseResponse) {
      loseResponse = false;
      throw const ApiProblem('server_unavailable');
    }
    return result;
  }
}

void main() {
  late LocalDatabase db;
  late FakeServer server;
  final opened = <LocalFirstListings>[];
  LocalFirstListings open([UserId user = buyer]) {
    final local = LocalFirstListings(server, db, user);
    opened.add(local);
    return local;
  }

  setUp(() {
    db = LocalDatabase(NativeDatabase.memory());
    server = FakeServer();
  });
  tearDown(() async {
    for (final local in opened) {
      local.close();
    }
    opened.clear();
    await db.close();
  });

  test('offline changes show at once, survive restart and apply exactly once', () async {
    server.online = true;
    await open().sync();
    server.online = false;
    final first = open();
    await first.setFavorite(free, true);
    await first.changeStatus(server.cars.first, ListingAction.cancelReservation);
    await first.sync();
    var snapshot = await first.watch().first;
    expect(snapshot.favorites, {free});
    expect(snapshot.pending, {free, reserved});
    expect(findListing(snapshot.listings, reserved)!.status, const Active());
    expect(snapshot.online, isFalse);
    first.close();

    final restarted = open();
    expect((await restarted.watch().first).pending, {free, reserved});
    server
      ..online = true
      ..loseResponse = true;
    await restarted.sync();
    await restarted.sync();
    snapshot = await restarted.watch().first;
    expect(snapshot.pending, isEmpty);
    expect(snapshot.refreshedAt, isNotNull);
    expect(server.keys[0], server.keys[1], reason: 'isti ključ pri ponovnom slanju');
    expect(server.keys.toSet(), hasLength(2));
    expect(server.favorites, {free.value});
  });

  test('rejected change leaves the queue, local state returns to the server state', () async {
    server.online = true;
    final local = open();
    await local.sync();
    server.reject = 'invalid_transition';
    await local.changeStatus(server.cars.first, ListingAction.cancelReservation);
    await local.sync();
    final snapshot = await local.watch().first;
    expect(snapshot.pending, isEmpty);
    expect(snapshot.rejected.single.reason, const InvalidTransition());
    expect(findListing(snapshot.listings, reserved)!.status, const Reserved(buyer));
    await local.sync();
    expect(server.keys, hasLength(1), reason: 'odbijena operacija se ne šalje ponovo');
    await local.dismiss(snapshot.rejected.single.key);
    expect((await local.watch().first).rejected, isEmpty);
  });

  test('after sign-out another user sees no data and no foreign queue', () async {
    final local = open();
    server.online = true;
    await local.sync();
    server.online = false;
    await local.setFavorite(free, true);
    local.close();
    await db.wipe();
    expect(await db.pendingCount(buyer.value), 1);

    final other = open(const UserId('user-2'));
    server.online = true;
    final snapshot = await other.watch().first;
    expect([snapshot.listings, snapshot.favorites, snapshot.pending], [isEmpty, isEmpty, isEmpty]);
    await other.sync();
    expect(server.keys, isEmpty, reason: 'tuđa operacija se ne šalje');
  });
}
