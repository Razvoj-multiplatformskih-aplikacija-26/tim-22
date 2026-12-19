typedef Json = Map<String, dynamic>;

const idempotencyHeader = 'idempotency-key';

abstract final class Routes {
  static const login = '/login';
  static const session = '/session';
  static const listings = '/listings';
  static const favorites = '/favorites';

  static String listing(String id) => '$listings/${Uri.encodeComponent(id)}';
  static String action(String id) => '${listing(id)}/action';
  static String contact(String id) => '${listing(id)}/contact';
  static String favorite(String id) => '$favorites/${Uri.encodeComponent(id)}';
}

String string(Json json, String key) {
  final value = json[key];
  if (value is! String) throw FormatException('Expected a string: $key');
  return value;
}

int integer(Json json, String key) {
  final value = json[key];
  if (value is! int) throw FormatException('Expected an integer: $key');
  return value;
}

class ApiProblem implements Exception {
  const ApiProblem(this.code, [this.data = const {}]);

  factory ApiProblem.fromJson(Json json) =>
      ApiProblem(string(json, 'code'), json['data'] as Json? ?? const {});

  final String code;
  final Json data;

  Json toJson() => {'code': code, 'data': data};
}

class LoginRequest {
  const LoginRequest(
    this.email,
    this.password,
    this.role, {
    required this.browser,
  });

  factory LoginRequest.fromJson(Json json) => LoginRequest(
    string(json, 'email'),
    string(json, 'password'),
    string(json, 'role'),
    browser: json['browser'] as bool? ?? false,
  );

  final String email, password, role;
  final bool browser;
  Json toJson() => {
    'email': email,
    'password': password,
    'role': role,
    'browser': browser,
  };
}

class SessionData {
  const SessionData(this.userId, this.role, this.expiresAt, {this.token});

  factory SessionData.fromJson(Json json) => SessionData(
    string(json, 'userId'),
    string(json, 'role'),
    DateTime.parse(string(json, 'expiresAt')),
    token: json['token'] as String?,
  );

  final String userId, role;
  final DateTime expiresAt;
  final String? token;
  Json toJson() => {
    'userId': userId,
    'role': role,
    'expiresAt': expiresAt.toUtc().toIso8601String(),
    if (token != null) 'token': token,
  };
}

class ListingInput {
  const ListingInput(this.title, this.priceEur, this.description, this.specs);

  factory ListingInput.fromJson(Json json) => ListingInput(
    string(json, 'title'),
    integer(json, 'priceEur'),
    string(json, 'description'),
    json['specs'] as Json,
  );

  final String title, description;
  final int priceEur;
  final Json specs;
  Json toJson() => {
    'title': title,
    'priceEur': priceEur,
    'description': description,
    'specs': specs,
  };
}

class ListingData {
  const ListingData(
    this.id,
    this.input,
    this.status,
    this.imageAsset, {
    this.reservedBy,
  });

  factory ListingData.fromJson(Json json) => ListingData(
    string(json, 'id'),
    ListingInput.fromJson(json),
    string(json, 'status'),
    string(json, 'imageAsset'),
    reservedBy: json['reservedBy'] as String?,
  );

  final String id, status, imageAsset;
  final String? reservedBy;
  final ListingInput input;
  Json toJson() => {
    'id': id,
    ...input.toJson(),
    'status': status,
    'imageAsset': imageAsset,
    if (reservedBy != null) 'reservedBy': reservedBy,
  };
}

class ListingPage {
  const ListingPage(this.items, this.nextOffset);

  factory ListingPage.fromJson(Json json) => ListingPage(
    (json['items'] as List)
        .map((item) => ListingData.fromJson(item as Json))
        .toList(),
    json['nextOffset'] as int?,
  );

  final List<ListingData> items;
  final int? nextOffset;
  Json toJson() => {
    'items': items.map((item) => item.toJson()).toList(),
    'nextOffset': nextOffset,
  };
}

class ActionRequest {
  const ActionRequest(this.action);
  factory ActionRequest.fromJson(Json json) =>
      ActionRequest(string(json, 'action'));
  final String action;
  Json toJson() => {'action': action};
}

class FavoriteChange {
  const FavoriteChange(this.saved);
  factory FavoriteChange.fromJson(Json json) =>
      FavoriteChange(json['saved'] as bool);
  final bool saved;
  Json toJson() => {'saved': saved};
}

class FavoriteData {
  const FavoriteData(this.ids);
  factory FavoriteData.fromJson(Json json) =>
      FavoriteData((json['ids'] as List).cast<String>());
  final List<String> ids;
  Json toJson() => {'ids': ids};
}

class ContactRequest {
  const ContactRequest(this.message);
  factory ContactRequest.fromJson(Json json) =>
      ContactRequest(string(json, 'message'));
  final String message;
  Json toJson() => {'message': message};
}
