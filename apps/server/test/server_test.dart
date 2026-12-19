@Timeout(Duration(minutes: 3))
library;

import 'dart:convert';
import 'dart:io';

import 'package:automatch_api/api.dart';
import 'package:automatch_server/contact.dart';
import 'package:automatch_server/database.dart';
import 'package:postgres/postgres.dart';
import 'package:relic/relic.dart';
import 'package:test/test.dart';

import '../bin/server.dart' show ApiServer;

const password = 'test-password';
late Pool<void> pool;
late RelicServer server;
final http = HttpClient();
late String buyer1, buyer2, staff;

Future<(int, Json)> call(String method, String path,
    {required String token, Json? body, String? key}) async {
  final request = await http.openUrl(method,
      Uri.parse('http://127.0.0.1:${server.port}$path'));
  request.headers.set('authorization', 'Bearer $token');
  if (key != null) request.headers.set(idempotencyHeader, key);
  if (body != null) {
    request.headers.contentType = ContentType.json;
    request.write(jsonEncode(body));
  }
  final response = await request.close();
  return (response.statusCode, jsonDecode(await utf8.decodeStream(response)) as Json);
}

Future<(int, Json)> act(String token, String id, String action, {String? key}) =>
    call('POST', Routes.action(id), token: token, body: {'action': action}, key: key);

Future<String> login(String email, String role) async {
  final request = await http.post('127.0.0.1', server.port, Routes.login);
  request.headers.contentType = ContentType.json;
  request.write(jsonEncode({'email': email, 'password': password, 'role': role}));
  final response = await request.close();
  return (jsonDecode(await utf8.decodeStream(response)) as Json)['token'] as String;
}

void main() {
  setUpAll(() async {
    pool = Pool<void>.withEndpoints([
      Endpoint(
        host: Platform.environment['DB_HOST'] ?? 'localhost',
        database: 'automatch',
        username: 'automatch',
        password: Platform.environment['DB_PASSWORD']!,
      ),
    ], settings: const PoolSettings(sslMode: SslMode.disable));
    final database = Database(pool, const Duration(hours: 1));
    await database.migrate();
    await database.seed(password);
    server = await ApiServer(database, DemoSellerContact(),
            webOrigin: 'http://localhost:8081', secureCookie: false)
        .app
        .serve(port: 0);
    buyer1 = await login('kupac1@automatch.test', 'customer');
    buyer2 = await login('kupac2@automatch.test', 'customer');
    staff = await login('osoblje@automatch.test', 'staff');
  });
  tearDownAll(() async {
    http.close();
    await server.close();
    await pool.close();
  });

  test('same key and body: saved response and no new effect; other body is rejected', () async {
    Future<(int, Json)> save(bool saved, {String? key}) => call('PUT',
        Routes.favorite('car-1'), token: buyer1, body: {'saved': saved}, key: key);
    final first = await save(true, key: 'k-fav');
    expect(first.$1, 200);
    expect(first.$2['ids'], contains('car-1'));
    await save(false);
    final replay = await save(true, key: 'k-fav');
    expect([replay.$1, replay.$2], [first.$1, first.$2]);
    final rows = await pool.execute(
        "SELECT count(*) FROM favorites WHERE user_id = 'user-1' AND listing_id = 'car-1'");
    expect(rows.single[0], 0, reason: 'ponovljen zahtev ne pravi novi efekat');
    final reused = await save(false, key: 'k-fav');
    expect(reused.$1, 422);
    expect(reused.$2['code'], 'idempotency_key_reused');
  });

  test('conflict: cancel after sale or after another reservation is rejected, every time', () async {
    expect((await act(buyer1, 'car-4', 'reserve')).$1, 200);
    expect((await act(staff, 'car-4', 'sell')).$1, 200);
    final rejected = await act(buyer1, 'car-4', 'cancelReservation', key: 'k-sold');
    expect(rejected.$1, 409);
    expect(rejected.$2['code'], 'invalid_transition');
    final again = await act(buyer1, 'car-4', 'cancelReservation', key: 'k-sold');
    expect([again.$1, again.$2], [rejected.$1, rejected.$2]);

    expect((await act(buyer1, 'car-5', 'reserve')).$1, 200);
    expect((await act(staff, 'car-5', 'cancelReservation')).$1, 200);
    expect((await act(buyer2, 'car-5', 'reserve')).$1, 200);
    final taken = await act(buyer1, 'car-5', 'cancelReservation', key: 'k-taken');
    expect(taken.$1, 403);
    expect(taken.$2['code'], 'forbidden_action');
    final (_, page) = await call('GET', '${Routes.listings}?limit=100', token: staff);
    final car = (page['items'] as List).cast<Json>().singleWhere((c) => c['id'] == 'car-5');
    expect([car['status'], car['reservedBy']], ['reserved', 'user-2']);
  });

  test('same intent: cancel already done by staff succeeds without a new change', () async {
    expect((await act(buyer1, 'car-6', 'reserve')).$1, 200);
    expect((await act(staff, 'car-6', 'cancelReservation')).$1, 200);
    final (status, car) = await act(buyer1, 'car-6', 'cancelReservation', key: 'k-same');
    expect(status, 200);
    expect(car['status'], 'active');
  });
}
