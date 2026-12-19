import 'dart:convert';
import 'dart:math';

import 'package:automatch_api/api.dart';
import 'package:automatch_api_mapping/api_mapping.dart';
import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';
import 'package:domain/domain.dart';
import 'package:postgres/postgres.dart' hide Result;

import 'demo_listings.dart';

typedef Account = ({UserId id, UserRole role, DateTime expiresAt});

final _random = Random.secure();
final _passwords = Pbkdf2(
  macAlgorithm: Hmac.sha256(),
  iterations: 600000,
  bits: 256,
);

List<int> _randomBytes(int count) =>
    List.generate(count, (_) => _random.nextInt(256));

Future<List<int>> _passwordHash(String password, List<int> salt) async =>
    (await _passwords.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    )).extractBytes();

bool _sameBytes(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var difference = 0;
  for (var i = 0; i < a.length; i++) {
    difference |= a[i] ^ b[i];
  }
  return difference == 0;
}

String _tokenHash(String token) =>
    crypto.sha256.convert(utf8.encode(token)).toString();

T requireSuccess<T>(Result<T> result) => switch (result) {
  Success<T>(:final value) => value,
  Failure<T>(:final error) => throw problemFromError(error),
};

class Database {
  Database(this.pool, this.sessionLifetime);

  final Pool<void> pool;
  final Duration sessionLifetime;

  Future<void> migrate() => pool.execute('''
    CREATE TABLE IF NOT EXISTS idempotency_keys (
      user_id text NOT NULL REFERENCES accounts(id),
      key text NOT NULL,
      fingerprint text NOT NULL,
      status int,
      body text,
      created_at timestamptz NOT NULL DEFAULT now(),
      PRIMARY KEY (user_id, key)
    )''');

  Future<({String fingerprint, int? status, String? body})?> claimKey(
    UserId user,
    String key,
    String fingerprint,
  ) async {
    final parameters = {'user': user.value, 'key': key, 'fingerprint': fingerprint};
    await pool.execute(
      "DELETE FROM idempotency_keys WHERE created_at < now() - interval '7 days'",
    );
    final claimed = await pool.execute(
      Sql.named(
        'INSERT INTO idempotency_keys AS saved (user_id, key, fingerprint) '
        'VALUES (@user, @key, @fingerprint) ON CONFLICT (user_id, key) '
        'DO UPDATE SET created_at = now() WHERE saved.status IS NULL '
        'AND saved.fingerprint = @fingerprint '
        "AND saved.created_at < now() - interval '1 minute'",
      ),
      parameters: parameters,
    );
    if (claimed.affectedRows == 1) return null;
    final row = (await pool.execute(
      Sql.named(
        'SELECT fingerprint, status, body FROM idempotency_keys '
        'WHERE user_id = @user AND key = @key',
      ),
      parameters: {'user': user.value, 'key': key},
    )).single;
    return (
      fingerprint: row[0] as String,
      status: row[1] as int?,
      body: row[2] as String?,
    );
  }

  Future<void> saveKey(UserId user, String key, int status, String body) =>
      pool.execute(
        Sql.named(
          'UPDATE idempotency_keys SET status = @status, body = @body '
          'WHERE user_id = @user AND key = @key',
        ),
        parameters: {'user': user.value, 'key': key, 'status': status, 'body': body},
      );

  Future<void> forgetKey(UserId user, String key) => pool.execute(
    Sql.named('DELETE FROM idempotency_keys WHERE user_id = @user AND key = @key'),
    parameters: {'user': user.value, 'key': key},
  );

  Future<void> seed(String password) async {
    await pool.runTx((tx) async {
      await tx.execute('LOCK TABLE accounts IN SHARE ROW EXCLUSIVE MODE');
      if ((await tx.execute('SELECT 1 FROM accounts LIMIT 1')).isNotEmpty) {
        return;
      }

      for (final (id, email, role) in [
        ('user-1', 'kupac1@automatch.test', 'customer'),
        ('user-2', 'kupac2@automatch.test', 'customer'),
        ('staff-1', 'osoblje@automatch.test', 'staff'),
      ]) {
        final salt = _randomBytes(16);
        await tx.execute(
          Sql.named(
            'INSERT INTO accounts (id, email, role, salt, password_hash) '
            'VALUES (@id, @email, @role, @salt:bytea, @hash:bytea)',
          ),
          parameters: {
            'id': id,
            'email': email,
            'role': role,
            'salt': salt,
            'hash': await _passwordHash(password, salt),
          },
        );
      }
      for (final car in demoListings()) {
        await tx.execute(
          Sql.named(
            'INSERT INTO listings (id, data) VALUES (@id, @data:jsonb)',
          ),
          parameters: {'id': car.id.value, 'data': listingToData(car).toJson()},
        );
      }
    });
  }

  Future<SessionData> login(LoginRequest request) async {
    final rows = await pool.execute(
      Sql.named(
        'SELECT id, role, salt, password_hash FROM accounts WHERE email = @email',
      ),
      parameters: {'email': request.email.trim().toLowerCase()},
    );
    final row = rows.firstOrNull;
    final supplied = await _passwordHash(
      request.password,
      row?[2] as List<int>? ?? List.filled(16, 0),
    );
    if (row == null || !_sameBytes(supplied, row[3] as List<int>)) {
      throw const ApiProblem('invalid_credentials');
    }
    final role = roleFromCode(row[1] as String);
    final requestedRole = roleFromCode(request.role);
    if (!canUseClient(role, requestedRole)) {
      throw const ApiProblem('wrong_role');
    }

    final token = base64UrlEncode(_randomBytes(32));
    final expiresAt = DateTime.now().toUtc().add(sessionLifetime);
    await pool.execute(
      Sql.named(
        'INSERT INTO sessions (token_hash, user_id, expires_at) VALUES (@hash, @id, @expires)',
      ),
      parameters: {
        'hash': _tokenHash(token),
        'id': row[0],
        'expires': expiresAt,
      },
    );
    return SessionData(row[0] as String, role.name, expiresAt, token: token);
  }

  Future<Account> account(String? token) async {
    if (token == null) throw const ApiProblem('not_signed_in');
    final rows = await pool.execute(
      Sql.named(
        'SELECT accounts.id, accounts.role, sessions.expires_at FROM sessions '
        'JOIN accounts ON accounts.id = sessions.user_id '
        'WHERE token_hash = @hash AND expires_at > now()',
      ),
      parameters: {'hash': _tokenHash(token)},
    );
    if (rows.isEmpty) throw const ApiProblem('session_expired');
    final row = rows.single;
    return (
      id: UserId(row[0] as String),
      role: roleFromCode(row[1] as String),
      expiresAt: row[2] as DateTime,
    );
  }

  Future<void> logout(String? token) async {
    if (token == null) return;
    await pool.execute(
      Sql.named('DELETE FROM sessions WHERE token_hash = @hash'),
      parameters: {'hash': _tokenHash(token)},
    );
  }

  CarListing _decode(Object? data) =>
      listingFromData(ListingData.fromJson(data as Json));

  ListingData visibleData(CarListing car, Account account) => listingToData(
    car,
    showOwner:
        account.role == UserRole.staff ||
        (switch (car.status) {
          Reserved(:final reservedBy) => reservedBy == account.id,
          _ => false,
        }),
  );

  Future<ListingPage> listings(Account account, int offset, int limit) async {
    final rows = await pool.execute(
      Sql.named(
        'SELECT data FROM listings ORDER BY position LIMIT @limit OFFSET @offset',
      ),
      parameters: {'offset': offset, 'limit': limit + 1},
    );
    final data = rows
        .take(limit)
        .map((row) => _decode(row[0]))
        .where((car) => account.role == UserRole.staff || isPublic(car))
        .map((car) => visibleData(car, account))
        .toList();
    return ListingPage(data, rows.length > limit ? offset + limit : null);
  }

  Future<CarListing> _lockedListing(Session tx, String id) async {
    final rows = await tx.execute(
      Sql.named('SELECT data FROM listings WHERE id = @id FOR UPDATE'),
      parameters: {'id': id},
    );
    if (rows.isEmpty) throw problemFromError(const ListingNotFound());
    return _decode(rows.single[0]);
  }

  Future<void> _update(Session tx, CarListing car) async {
    await tx.execute(
      Sql.named('UPDATE listings SET data = @data:jsonb WHERE id = @id'),
      parameters: {'data': listingToData(car).toJson(), 'id': car.id.value},
    );
  }

  Future<CarListing> save(
    Account account,
    ListingInput input, {
    String? id,
  }) async {
    if (!canCreateListing(account.role)) {
      throw problemFromError(const ForbiddenAction());
    }
    final specs = specsFromInput(input);
    final price = requireSuccess(
      validateListingInput(
        title: input.title,
        priceEur: input.priceEur,
        specs: specs,
      ),
    );
    final title = input.title.trim();
    final description = input.description.trim();

    return pool.runTx((tx) async {
      if (id == null) {
        final row = (await tx.execute(
          "SELECT nextval('listing_number')",
        )).single;
        final car = CarListing(
          id: ListingId('new-${row[0]}'),
          title: title,
          priceEur: price,
          description: description,
          specs: specs,
        );
        await tx.execute(
          Sql.named(
            'INSERT INTO listings (id, data) VALUES (@id, @data:jsonb)',
          ),
          parameters: {'id': car.id.value, 'data': listingToData(car).toJson()},
        );
        return car;
      }
      final car = await _lockedListing(tx, id);
      if (!canEditListing(car, account.role)) {
        throw problemFromError(const ForbiddenAction());
      }
      final updated = car.copyWith(
        title: title,
        priceEur: price,
        description: description,
        specs: specs,
      );
      await _update(tx, updated);
      return updated;
    });
  }

  Future<CarListing> act(Account account, String id, ListingAction action) =>
      pool.runTx((tx) async {
        final car = await _lockedListing(tx, id);
        if (account.role == UserRole.customer && !isPublic(car)) {
          throw problemFromError(const ListingNotFound());
        }
        final updated = requireSuccess(
          decideListingAction(car, action, account.role, account.id),
        );
        if (updated != car) await _update(tx, updated);
        return updated;
      });

  Future<FavoriteData> favorites(Account account, {Session? session}) async {
    final rows = await (session ?? pool).execute(
      Sql.named(
        'SELECT listing_id FROM favorites WHERE user_id = @user ORDER BY listing_id',
      ),
      parameters: {'user': account.id.value},
    );
    return FavoriteData(rows.map((row) => row[0] as String).toList());
  }

  Future<FavoriteData> setFavorite(
    Account account,
    String id,
    bool saved,
  ) => pool.runTx((tx) async {
    final car = await _lockedListing(tx, id);
    if (saved || account.role != UserRole.customer) {
      requireSuccess(checkFavorite(car, account.role));
    }
    await tx.execute(
      Sql.named(
        saved
            ? 'INSERT INTO favorites VALUES (@user, @id) ON CONFLICT DO NOTHING'
            : 'DELETE FROM favorites WHERE user_id = @user AND listing_id = @id',
      ),
      parameters: {'user': account.id.value, 'id': id},
    );
    return favorites(account, session: tx);
  });

  Future<CarListing> contactListing(Account account, String id) =>
      pool.runTx((tx) async {
        final car = await _lockedListing(tx, id);
        requireSuccess(checkFavorite(car, account.role));
        if (!(await favorites(account, session: tx)).ids.contains(id)) {
          throw problemFromError(const ForbiddenAction());
        }
        return car;
      });
}
