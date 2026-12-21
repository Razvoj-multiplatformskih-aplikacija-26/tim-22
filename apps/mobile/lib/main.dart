import 'package:automatch_client/session.dart';
import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:viewing_calendar/viewing_calendar.dart';
import 'data/local_database.dart';
import 'data/local_first_listings.dart';
import 'presentation.dart';
import 'router.dart';

final database = LocalDatabase();
LocalFirstListings? local;

void main() => runApp(
  SessionGate(
    role: UserRole.customer,
    theme: appTheme(),
    store: const PlatformSessionStore('automatch-mobile-session'),
    onSignOut: (user) async {
      local?.close();
      local = null;
      await database.wipe();
      final waiting = await database.pendingCount(user.value);
      return waiting == 0
          ? null
          : 'Neposlatih izmena: $waiting. Ostaju na uređaju i šalju se '
                'kada se isti korisnik ponovo prijavi.';
    },
    builder: (client, userId) {
      if (local?.user != userId) {
        local?.close();
        local = LocalFirstListings(client, database, userId);
      }
      return MobileApp(
        key: ValueKey(userId.value),
        repository: local!,
        feed: local,
        calendar: PlatformViewingCalendar(),
        userId: userId,
        contact: client.contact,
      );
    },
  ),
);

class MobileApp extends StatefulWidget {
  const MobileApp({
    super.key,
    required this.repository,
    this.failNext,
    this.userId = const UserId('user-1'),
    this.contact,
    this.feed,
    this.calendar,
  });
  final ListingsRepository repository;
  final ListingsFeed? feed;
  final ViewingCalendar? calendar;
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
    feed: widget.feed,
  )..add(const LoadRequested());
  late final GoRouter router = mobileRouter(widget.failNext, widget.contact);
  @override
  void dispose() {
    router.dispose();
    bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepositoryProvider.value(
    value: widget.calendar,
    child: BlocProvider.value(
      value: bloc,
      child: MaterialApp.router(
        title: 'AutoMatch',
        theme: appTheme(),
        routerConfig: router,
      ),
    ),
  );
}
