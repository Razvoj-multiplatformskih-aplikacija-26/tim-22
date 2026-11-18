import 'dart:async';
import 'dart:convert';

import 'package:automatch_api/api.dart';
import 'package:automatch_api_mapping/api_mapping.dart';
import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:http/http.dart' as http;

import 'src/http_client.dart'
    if (dart.library.js_interop) 'src/http_client_web.dart';

class AutoMatchClient implements ListingsRepository {
  AutoMatchClient(this.baseUrl, {required this.browser});
  final Uri baseUrl;
  final bool browser;
  final _http = createClient();

  String? token;
  void Function()? onExpired;

  void close() => _http.close();

  Future<Json> _request(String method, String path, [Json? body]) async {
    final request = http.Request(method, baseUrl.resolve(path));
    final expired = onExpired;
    request.headers['x-automatch'] = '1';
    if (token != null) request.headers['authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    try {
      final response = await _http
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 10));
      final data = jsonDecode(utf8.decode(response.bodyBytes)) as Json;
      if (response.statusCode >= 200 && response.statusCode < 300) return data;
      final problem = ApiProblem.fromJson(data);
      if (problem.code == 'session_expired' ||
          problem.code == 'not_signed_in') {
        if (identical(expired, onExpired)) expired?.call();
      }
      throw problem;
    } on TimeoutException {
      throw const ApiProblem('server_unavailable');
    } on http.ClientException {
      throw const ApiProblem('server_unavailable');
    } on FormatException {
      throw const ApiProblem('server_unavailable');
    } on TypeError {
      throw const ApiProblem('server_unavailable');
    }
  }

  Future<SessionData> login(
    String email,
    String password,
    UserRole role,
  ) async => SessionData.fromJson(
    await _request(
      'POST',
      Routes.login,
      LoginRequest(email, password, role.name, browser: browser).toJson(),
    ),
  );

  Future<SessionData> restore() async =>
      SessionData.fromJson(await _request('GET', Routes.session));

  Future<void> logout() async {
    await _request('DELETE', Routes.session);
  }

  Future<T> _repositoryCall<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ApiProblem catch (error) {
      throw RepositoryException(errorFromProblem(error));
    } on FormatException {
      throw const RepositoryException();
    } on TypeError {
      throw const RepositoryException();
    }
  }

  @override
  Future<List<CarListing>> getAll() => _repositoryCall(() async {
    final cars = <CarListing>[];
    int? offset = 0;
    while (offset != null) {
      final page = ListingPage.fromJson(
        await _request('GET', '${Routes.listings}?offset=$offset'),
      );
      cars.addAll(page.items.map(listingFromData));
      if (page.nextOffset != null && page.nextOffset! <= offset) {
        throw const FormatException('Invalid page offset');
      }
      offset = page.nextOffset;
    }
    return cars;
  });

  Future<CarListing> _write(String method, String path, Json input) =>
      _repositoryCall(
        () async => listingFromData(
          ListingData.fromJson(await _request(method, path, input)),
        ),
      );

  @override
  Future<CarListing> create({
    required String title,
    required int priceEur,
    required String description,
    CarSpecs specs = const CarSpecs(),
  }) => _write(
    'POST',
    Routes.listings,
    listingInput(title, priceEur, description, specs).toJson(),
  );

  @override
  Future<CarListing> update(CarListing listing) => _write(
    'PUT',
    Routes.listing(listing.id.value),
    listingInput(
      listing.title,
      listing.priceEur,
      listing.description,
      listing.specs,
    ).toJson(),
  );

  @override
  Future<CarListing> changeStatus(CarListing listing, ListingAction action) =>
      _write(
        'POST',
        Routes.action(listing.id.value),
        ActionRequest(action.name).toJson(),
      );

  @override
  Future<Set<ListingId>> getFavorites() => _repositoryCall(() async {
    final result = FavoriteData.fromJson(
      await _request('GET', Routes.favorites),
    );
    return result.ids.map((id) => ListingId(id)).toSet();
  });

  @override
  Future<void> setFavorite(ListingId id, bool saved) =>
      _repositoryCall(() async {
        await _request(
          'PUT',
          Routes.favorite(id.value),
          FavoriteChange(saved).toJson(),
        );
      });

  Future<void> contact(ListingId id, String message) =>
      _repositoryCall(() async {
        await _request(
          'POST',
          Routes.contact(id.value),
          ContactRequest(message).toJson(),
        );
      });
}
