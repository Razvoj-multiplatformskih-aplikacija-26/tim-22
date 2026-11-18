import 'package:automatch_client/session.dart';
import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'presentation.dart';
import 'router.dart';

void main() => runApp(
  SessionGate(
    role: UserRole.customer,
    theme: appTheme(),
    store: const PlatformSessionStore('automatch-mobile-session'),
    builder: (client, userId) =>
        MobileApp(repository: client, userId: userId, contact: client.contact),
  ),
);

class MobileApp extends StatefulWidget {
  const MobileApp({
    super.key,
    required this.repository,
    this.failNext,
    this.userId = const UserId('user-1'),
    this.contact,
  });
  final ListingsRepository repository;
  final VoidCallback? failNext;
  final UserId userId;
  final Future<void> Function(ListingId, String)? contact;
  @override
  State<MobileApp> createState() => _MobileAppState();
}

class _MobileAppState extends State<MobileApp> {
  late final ListingsBloc bloc = ListingsBloc(
    repository: widget.repository,
    role: UserRole.customer,
    userId: widget.userId,
  )..add(const LoadRequested());
  late final GoRouter router = mobileRouter(widget.failNext, widget.contact);
  @override
  void dispose() {
    router.dispose();
    bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: bloc,
    child: MaterialApp.router(
      title: 'AutoMatch',
      theme: appTheme(),
      routerConfig: router,
    ),
  );
}
