import 'dart:convert';
import 'dart:io';

import 'package:automatch_api/api.dart';
import 'package:automatch_api_mapping/api_mapping.dart';
import 'package:automatch_server/contact.dart';
import 'package:automatch_server/database.dart';
import 'package:crypto/crypto.dart' as crypto;
import 'package:postgres/postgres.dart';
import 'package:relic/relic.dart';

Future<void> main() async {
  final env = Platform.environment;
  final pool = Pool<void>.withEndpoints(
    [
      Endpoint(
        host: env['DB_HOST'] ?? 'db',
        database: 'automatch',
        username: 'automatch',
        password: env['DB_PASSWORD']!,
      ),
    ],
    settings: const PoolSettings(
      sslMode: SslMode.disable,
      maxConnectionCount: 8,
    ),
  );
  final sessionSeconds = int.parse(env['SESSION_SECONDS'] ?? '28800');
  if (sessionSeconds < 1) {
    throw ArgumentError('SESSION_SECONDS must be positive');
  }
  final database = Database(pool, Duration(seconds: sessionSeconds));
  await database.migrate();
  await database.seed(env['DEMO_PASSWORD']!);
  final server = ApiServer(
    database,
    DemoSellerContact(),
    webOrigin: env['WEB_ORIGIN'] ?? 'http://localhost:8081',
    secureCookie: env['SECURE_COOKIE'] == 'true',
  );
  await server.app.serve(address: InternetAddress.anyIPv4);
  stdout.writeln('AutoMatch API listening on port 8080');
}

class ApiServer {
  ApiServer(
    this.database,
    this.contact, {
    required this.webOrigin,
    required this.secureCookie,
  }) {
    app
      ..use('/', _middleware)
      ..get('/health', (_) => _json(200, {'status': 'ok'}))
      ..post(Routes.login, _login)
      ..get(Routes.session, _session)
      ..delete(Routes.session, _logout)
      ..get(Routes.listings, _listings)
      ..post(Routes.listings, _save)
      ..put('${Routes.listings}/:id', _save)
      ..post('${Routes.listings}/:id/action', _once(_act))
      ..post('${Routes.listings}/:id/contact', _contact)
      ..get(Routes.favorites, _favorites)
      ..put('${Routes.favorites}/:id', _once(_setFavorite))
      ..fallback = respondWith((_) => _problem(const ApiProblem('not_found')));
    for (final path in [
      Routes.login,
      Routes.session,
      Routes.listings,
      '${Routes.listings}/:id',
      '${Routes.listings}/:id/action',
      '${Routes.listings}/:id/contact',
      Routes.favorites,
      '${Routes.favorites}/:id',
    ]) {
      app.options(path, (_) => Response(204));
    }
  }

  final app = RelicApp();
  final Database database;
  final SellerContact contact;
  final String webOrigin;
  final bool secureCookie;

  Handler _middleware(Handler next) => (request) async {
    final origin = request.headers['origin']?.firstOrNull;
    if (origin != null && origin != webOrigin) {
      return _problem(const ApiProblem('forbidden_action'));
    }
    Response response;
    try {
      final result = await next(request);
      if (result is! Response) return result;
      response = result;
    } on ApiProblem catch (error) {
      response = _problem(error);
    } on FormatException {
      response = _problem(const ApiProblem('bad_request'));
    } on TypeError {
      response = _problem(const ApiProblem('bad_request'));
    } on ArgumentError {
      response = _problem(const ApiProblem('bad_request'));
    } catch (error, trace) {
      stderr.writeln('${error.runtimeType}\n$trace');
      response = _problem(const ApiProblem('server_unavailable'));
    }
    if (origin == null) return response;
    return response.copyWith(
      headers: response.headers.transform((headers) {
        headers['access-control-allow-origin'] = [origin];
        headers['access-control-allow-credentials'] = ['true'];
        headers['access-control-allow-methods'] = [
          'GET, POST, PUT, DELETE, OPTIONS',
        ];
        headers['access-control-allow-headers'] = [
          'Content-Type, Authorization, X-AutoMatch, Idempotency-Key',
        ];
        headers['vary'] = ['Origin'];
      }),
    );
  };

  static const _cookieName = 'automatch_session=';
  String? _token(Request request) {
    final bearer = request.headers['authorization']?.firstOrNull;
    if (bearer != null && bearer.startsWith('Bearer ')) {
      return bearer.substring(7);
    }
    if (request.headers['x-automatch']?.firstOrNull != '1') return null;
    for (final header in request.headers['cookie'] ?? const <String>[]) {
      for (final pair in header.split(';')) {
        final cookie = pair.trim();
        if (cookie.startsWith(_cookieName)) {
          return cookie.substring(_cookieName.length);
        }
      }
    }
    return null;
  }

  String _cookie(String token, int seconds) =>
      '$_cookieName$token; Path=/; HttpOnly; SameSite=Lax; Max-Age=$seconds'
      '${secureCookie ? '; Secure' : ''}';

  Future<Json> _body(Request request) async =>
      jsonDecode(await request.readAsString(maxLength: 16 * 1024)) as Json;

  String _id(Request request) => request.pathParameters.raw[#id]!;

  Future<Response> Function(Request) _once(
    Future<Response> Function(Request) handler,
  ) => (request) async {
    final key = request.headers[idempotencyHeader]?.firstOrNull;
    if (key == null) return handler(request);
    if (key.isEmpty || key.length > 255) throw const ApiProblem('bad_request');
    final account = await database.account(_token(request));
    final body = await request.readAsString(maxLength: 16 * 1024);
    final fingerprint = crypto.sha256
        .convert(utf8.encode('${request.method.name} ${request.url.path}\n$body'))
        .toString();
    final saved = await database.claimKey(account.id, key, fingerprint);
    if (saved != null) {
      if (saved.fingerprint != fingerprint) {
        throw const ApiProblem('idempotency_key_reused');
      }
      final (:status, body: savedBody, fingerprint: _) = saved;
      if (status == null || savedBody == null) {
        throw const ApiProblem('idempotency_key_in_use');
      }
      return _raw(status, savedBody);
    }
    Response response;
    try {
      response = await handler(
        request.copyWith(body: Body.fromString(body, mimeType: MimeType.json)),
      );
    } on ApiProblem catch (problem) {
      response = _problem(problem);
    } catch (_) {
      await database.forgetKey(account.id, key);
      rethrow;
    }
    final text = await response.readAsString();
    if (response.statusCode >= 500) {
      await database.forgetKey(account.id, key);
    } else {
      await database.saveKey(account.id, key, response.statusCode, text);
    }
    return _raw(response.statusCode, text);
  };

  Future<Response> _login(Request request) async {
    final login = LoginRequest.fromJson(await _body(request));
    if (login.email.length > 254 ||
        login.password.length > 256 ||
        (login.browser && request.headers['x-automatch']?.firstOrNull != '1')) {
      throw const ApiProblem('bad_request');
    }
    final session = await database.login(login);
    if (!login.browser) return _json(200, session.toJson());
    final browserSession = SessionData(
      session.userId,
      session.role,
      session.expiresAt,
    );
    final cookie = _cookie(
      session.token!,
      database.sessionLifetime.inSeconds + 86400,
    );
    return _json(200, browserSession.toJson(), cookie: cookie);
  }

  Future<Response> _session(Request request) async {
    final account = await database.account(_token(request));
    return _json(
      200,
      SessionData(
        account.id.value,
        account.role.name,
        account.expiresAt,
      ).toJson(),
    );
  }

  Future<Response> _logout(Request request) async {
    await database.logout(_token(request));
    return _json(200, {}, cookie: _cookie('', 0));
  }

  Future<Response> _listings(Request request) async {
    final account = await database.account(_token(request));
    final query = request.url.queryParameters;
    final offset = int.parse(query['offset'] ?? '0');
    final limit = int.parse(query['limit'] ?? '50');
    if (offset < 0 || offset > 2147483647 || limit < 1 || limit > 100) {
      throw const ApiProblem('bad_request');
    }
    return _json(
      200,
      (await database.listings(account, offset, limit)).toJson(),
    );
  }

  Future<Response> _save(Request request) async {
    final account = await database.account(_token(request));
    final input = ListingInput.fromJson(await _body(request));
    final create = request.method == Method.post;
    final car = await database.save(
      account,
      input,
      id: create ? null : _id(request),
    );
    return _json(
      create ? 201 : 200,
      database.visibleData(car, account).toJson(),
    );
  }

  Future<Response> _act(Request request) async {
    final account = await database.account(_token(request));
    final input = ActionRequest.fromJson(await _body(request));
    final car = await database.act(
      account,
      _id(request),
      actionFromCode(input.action),
    );
    return _json(200, database.visibleData(car, account).toJson());
  }

  Future<Response> _favorites(Request request) async {
    final account = await database.account(_token(request));
    return _json(200, (await database.favorites(account)).toJson());
  }

  Future<Response> _setFavorite(Request request) async {
    final account = await database.account(_token(request));
    final input = FavoriteChange.fromJson(await _body(request));
    return _json(
      200,
      (await database.setFavorite(account, _id(request), input.saved)).toJson(),
    );
  }

  Future<Response> _contact(Request request) async {
    final account = await database.account(_token(request));
    final text = ContactRequest.fromJson(await _body(request)).message.trim();
    if (text.isEmpty || text.length > 500) {
      throw const ApiProblem('bad_request');
    }
    final car = await database.contactListing(account, _id(request));
    await contact.deliver(car, account.id, text);
    return _json(200, {});
  }
}

Response _json(int status, Json json, {String? cookie}) =>
    _raw(status, jsonEncode(json), cookie: cookie);

Response _raw(int status, String json, {String? cookie}) => Response(
  status,
  body: Body.fromString(json, mimeType: MimeType.json),
  headers: Headers.fromMap({
    'cache-control': ['no-store'],
    if (cookie != null) 'set-cookie': [cookie],
  }),
);

Response _problem(ApiProblem problem) => _json(switch (problem.code) {
  'invalid_credentials' || 'not_signed_in' || 'session_expired' => 401,
  'wrong_role' || 'forbidden_action' => 403,
  'listing_not_found' || 'not_found' => 404,
  'listing_unavailable' ||
  'invalid_transition' ||
  'idempotency_key_in_use' => 409,
  'idempotency_key_reused' => 422,
  'server_unavailable' => 503,
  _ => 400,
}, problem.toJson());
