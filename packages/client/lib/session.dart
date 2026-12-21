import 'dart:async';
import 'dart:convert';

import 'package:automatch_api/api.dart';
import 'package:domain/domain.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'client.dart';

abstract interface class SessionStore {
  Future<String?> read();
  Future<void> write(String? token);
}

class PlatformSessionStore implements SessionStore {
  const PlatformSessionStore(this.key);

  final String key;
  final _storage = const FlutterSecureStorage();

  @override
  Future<String?> read() =>
      kIsWeb ? Future<String?>.value() : _storage.read(key: key);

  @override
  Future<void> write(String? token) async {
    if (kIsWeb) return;
    if (token == null) {
      await _storage.delete(key: key);
    } else {
      await _storage.write(key: key, value: token);
    }
  }
}

Uri serverAddress() {
  const configured = String.fromEnvironment('API_URL');
  if (configured.isNotEmpty) return Uri.parse(configured);
  final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? '10.0.2.2'
      : 'localhost';
  return Uri(scheme: 'http', host: host, port: 8080);
}

class SessionGate extends StatefulWidget {
  const SessionGate({
    super.key,
    required this.role,
    required this.theme,
    required this.builder,
    required this.store,
    this.onSignOut,
  });

  final UserRole role;
  final ThemeData theme;
  final SessionStore store;
  final Widget Function(AutoMatchClient client, UserId user) builder;

  final Future<String?> Function(UserId user)? onSignOut;

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  final client = AutoMatchClient(serverAddress(), browser: kIsWeb);
  final email = TextEditingController();
  final password = TextEditingController();
  SessionData? session;
  Timer? expiration;
  String? error;
  String? notice;
  bool loading = true;
  bool submitting = false;
  bool loggingOut = false;

  @override
  void initState() {
    super.initState();
    unawaited(restore());
  }

  @override
  void dispose() {
    expiration?.cancel();
    client.close();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> restore() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final saved = await widget.store.read();
      if (saved != null) {
        final stored = SessionData.fromJson(jsonDecode(saved) as Json);
        client.token = stored.token;
        if (stored.role != widget.role.name ||
            !stored.expiresAt.isAfter(DateTime.now())) {
          await clearSession(expired: true, userId: stored.userId);
          return;
        }
        startSession(stored);
        unawaited(client.restore().then((_) {}, onError: (Object _) {}));
      } else if (kIsWeb) {
        final restored = await client.restore();
        if (restored.role == widget.role.name) startSession(restored);
      }
    } on ApiProblem catch (problem) {
      if (problem.code == 'session_expired' ||
          problem.code == 'not_signed_in') {
        await clearSession(expired: problem.code == 'session_expired');
      } else if (mounted) {
        setState(() => error = loginMessage(problem));
        return;
      }
    } catch (_) {
      if (mounted) {
        setState(() => error = 'Nije moguće učitati sačuvanu prijavu.');
      }
      return;
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void startSession(SessionData value) {
    if (!mounted) return;
    setState(() {
      session = value;
      error = null;
    });
    expiration?.cancel();
    client.onExpired = () => unawaited(clearSession(expired: true));
    expiration = Timer(value.expiresAt.difference(DateTime.now()), () {
      unawaited(clearSession(expired: true));
    });
  }

  Future<void> clearSession({required bool expired, String? userId}) async {
    final user = userId ?? session?.userId;
    client.onExpired = null;
    client.token = null;
    expiration?.cancel();
    if (mounted) {
      setState(() {
        session = null;
        error = expired ? 'Prijava je istekla. Prijavite se ponovo.' : null;
      });
    }
    try {
      await widget.store.write(null);
      final note = user == null ? null : await widget.onSignOut?.call(UserId(user));
      if (mounted) setState(() => notice = note);
    } catch (_) {
      if (mounted) {
        setState(() => error = 'Nije moguće obrisati lokalnu prijavu.');
      }
    }
  }

  String loginMessage(ApiProblem problem) => switch (problem.code) {
    'invalid_credentials' => 'Pogrešna email adresa ili lozinka.',
    'wrong_role' =>
      widget.role == UserRole.staff
          ? 'Backoffice je samo za osoblje.'
          : 'Mobilna aplikacija je za kupce.',
    'server_unavailable' => 'Server nije dostupan. Pokušajte ponovo.',
    _ => 'Prijava nije uspela. Pokušajte ponovo.',
  };

  Future<void> signIn() async {
    if (submitting) return;
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      setState(() => error = 'Unesite email adresu i lozinku.');
      return;
    }
    setState(() {
      submitting = true;
      error = null;
      notice = null;
    });
    try {
      final login = await client.login(
        email.text.trim(),
        password.text,
        widget.role,
      );
      await widget.store.write(jsonEncode(login.toJson()));
      if (!mounted) return;
      client.token = login.token;
      password.clear();
      startSession(login);
    } on ApiProblem catch (problem) {
      if (mounted) setState(() => error = loginMessage(problem));
    } catch (_) {
      if (mounted) setState(() => error = 'Nije moguće sačuvati prijavu.');
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  Future<bool> signOut() async {
    if (loggingOut) return true;
    loggingOut = true;
    try {
      await client.logout();
      await clearSession(expired: false);
      return true;
    } catch (_) {
      if (!kIsWeb) {
        await clearSession(expired: false);
        return true;
      }
      return false;
    } finally {
      loggingOut = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = session;
    if (signedIn != null) {
      return _LogoutScope(
        logout: signOut,
        child: widget.builder(client, UserId(signedIn.userId)),
      );
    }
    return MaterialApp(
      theme: widget.theme,
      home: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.role == UserRole.staff ? 'AutoMatch · Osoblje' : 'AutoMatch',
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: loading
                ? const CircularProgressIndicator()
                : ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(24),
                    children: [
                      TextField(
                        controller: email,
                        decoration: const InputDecoration(labelText: 'Email'),
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.username],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: password,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'Lozinka'),
                        autofillHints: const [AutofillHints.password],
                        onSubmitted: (_) => signIn(),
                      ),
                      const SizedBox(height: 16),
                      if (notice != null) Text(notice!),
                      if (error != null)
                        Text(
                          error!,
                          style: TextStyle(
                            color: widget.theme.colorScheme.error,
                          ),
                        ),
                      FilledButton(
                        onPressed: submitting ? null : signIn,
                        child: Text(
                          submitting ? 'Prijavljivanje…' : 'Prijavi se',
                        ),
                      ),
                      TextButton(
                        onPressed: submitting ? null : restore,
                        child: const Text('Proveri sačuvanu prijavu'),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _LogoutScope extends InheritedWidget {
  const _LogoutScope({required this.logout, required super.child});
  final Future<bool> Function() logout;

  @override
  bool updateShouldNotify(_LogoutScope oldWidget) => logout != oldWidget.logout;
}

class SignOutButton extends StatelessWidget {
  const SignOutButton({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_LogoutScope>();
    if (scope == null) return const SizedBox.shrink();
    return IconButton(
      tooltip: 'Odjavi se',
      icon: const Icon(Icons.logout),
      onPressed: () async {
        final signedOut = await scope.logout();
        if (!signedOut && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Server nije dostupan. Pokušajte ponovo da se odjavite.',
              ),
            ),
          );
        }
      },
    );
  }
}
