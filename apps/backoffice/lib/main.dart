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
    role: UserRole.staff,
    theme: appTheme(),
    store: const PlatformSessionStore('automatch-backoffice-session'),
    builder: (client, userId) =>
        BackofficeApp(repository: client, userId: userId),
  ),
);

class BackofficeApp extends StatefulWidget {
  const BackofficeApp({
    super.key,
    required this.repository,
    this.failNext,
    this.userId = const UserId('staff-1'),
  });
  final ListingsRepository repository;
  final VoidCallback? failNext;
  final UserId userId;
  @override
  State<BackofficeApp> createState() => _BackofficeAppState();
}

class _BackofficeAppState extends State<BackofficeApp> {
  late final ListingsBloc bloc = ListingsBloc(
    repository: widget.repository,
    role: UserRole.staff,
    userId: widget.userId,
  )..add(const LoadRequested());
  late final GoRouter router = backofficeRouter(widget.failNext);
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
      title: 'AutoMatch · Osoblje',
      theme: appTheme(),
      routerConfig: router,
    ),
  );
}
