import 'package:automatch_client/session.dart';
import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

ThemeData appTheme() => ThemeData(
  useMaterial3: true,
  fontFamily: 'AutoMatch',
  colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff123c36)),
);

String statusLabel(ListingStatus status) => switch (status) {
  Draft() => 'Nacrt',
  Active() => 'Aktivan',
  Reserved() => 'Rezervisano',
  Sold() => 'Prodato',
  Withdrawn() => 'Povučen',
};
String actionLabel(ListingAction action) => switch (action) {
  ListingAction.publish => 'Objavi',
  ListingAction.reserve => 'Rezerviši',
  ListingAction.cancelReservation => 'Otkaži rezervaciju',
  ListingAction.sell => 'Označi kao prodato',
  ListingAction.withdraw => 'Povuci',
};
String errorLabel(DomainError error) => switch (error) {
  InvalidPrice(:final minimum) =>
    minimum == 1
        ? 'Unesite pozitivan ceo iznos u evrima.'
        : 'Minimalni iznos je $minimum ?.',
  InvalidNumber() => 'Unesite pozitivan ceo broj.',
  EmptyTitle() => 'Unesite naziv vozila.',
  ListingNotFound() => 'Oglas nije dostupan.',
  ListingUnavailable() => 'Vozilo više nije dostupno za rezervaciju.',
  ForbiddenAction() => 'Nemate pravo na ovu akciju.',
  InvalidTransition() => 'Promena statusa nije dozvoljena.',
};
String? priceError(String? text) =>
    switch (validatePrice(int.tryParse(text?.trim() ?? ''))) {
      Failure<int>(:final error) => errorLabel(error),
      Success<int>() => null,
    };
String? numberError(String? text) => text == null || text.trim().isEmpty
    ? null
    : switch (validatePositiveNumber(int.tryParse(text.trim()))) {
        Failure<int>(:final error) => errorLabel(error),
        Success<int>() => null,
      };

void showOperationError(BuildContext context, ListingsState state) {
  final message = state.domainError != null
      ? errorLabel(state.domainError!)
      : state.repositoryError
      ? 'Nema veze sa serverom. Pokušajte ponovo.'
      : null;
  if (message != null && state.status != LoadStatus.failure) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class LoadView extends StatelessWidget {
  const LoadView({super.key, required this.state, required this.child});
  final ListingsState state;
  final Widget child;
  @override
  Widget build(BuildContext context) => switch (state.status) {
    LoadStatus.loading => const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Učitavanje oglasa…'),
        ],
      ),
    ),
    LoadStatus.failure => Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Učitavanje nije uspelo. Nema veze sa serverom.'),
          FilledButton(
            onPressed: () =>
                context.read<ListingsBloc>().add(const LoadRequested()),
            child: const Text('Pokušaj ponovo'),
          ),
        ],
      ),
    ),
    LoadStatus.ready => child,
  };
}

List<Widget> demoActions(BuildContext context, VoidCallback? failNext) => [
  IconButton(
    tooltip: 'Osveži',
    icon: const Icon(Icons.refresh),
    onPressed: () => context.read<ListingsBloc>().add(const LoadRequested()),
  ),
  const SignOutButton(),
  if (failNext != null)
    PopupMenuButton<String>(
      tooltip: 'Demo kontrole',
      onSelected: (_) {
        failNext();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Sledeći zahtev će biti neuspešan. Pritisnite Osveži.',
            ),
          ),
        );
      },
      itemBuilder: (_) => [
        const PopupMenuItem(
          value: 'fail',
          child: Text('Izazovi grešku sledećeg zahteva'),
        ),
      ],
    ),
];

String specSummary(CarSpecs specs) => [
  [specs.brand, specs.model].where((value) => value.isNotEmpty).join(' '),
  if (specs.year > 0) '${specs.year}. godište',
  if (specs.mileageKm > 0) '${specs.mileageKm} km',
  specs.bodyType,
  specs.drive,
  if (specs.doors.isNotEmpty) '${specs.doors} vrata',
  specs.color,
  specs.transmission,
  if (specs.gears.isNotEmpty)
    specs.gears == 'CVT' ? 'CVT' : '${specs.gears} brzina',
  specs.fuel,
].where((value) => value.isNotEmpty).join(' · ');

class CarPhoto extends StatelessWidget {
  const CarPhoto({super.key, required this.listing});
  final CarListing listing;
  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset(
        listing.imageAsset,
        fit: BoxFit.contain,
        semanticLabel: 'Fotografija: ${listing.title}',
        errorBuilder: (_, _, _) =>
            const Center(child: Text('Fotografija nije dostupna')),
      ),
      const Positioned(
        right: 8,
        bottom: 8,
        child: DecoratedBox(
          decoration: BoxDecoration(color: Colors.black54),
          child: Padding(
            padding: EdgeInsets.all(4),
            child: Text(
              'Demo fotografija',
              style: TextStyle(color: Colors.white, fontSize: 11),
            ),
          ),
        ),
      ),
    ],
  );
}

Future<bool> confirmRemoval(
  BuildContext context,
  String title,
  String message,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Odustani'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Potvrdi'),
          ),
        ],
      ),
    ) ??
    false;

String _time(DateTime time) {
  final t = time.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${t.day}. ${t.month}. u ${two(t.hour)}:${two(t.minute)}';
}

String rejectionLabel(RejectedChange change, String title) {
  final what = switch (change.kind) {
    ChangeKind.save => 'čuvanje favorita',
    ChangeKind.remove => 'uklanjanje favorita',
    ChangeKind.cancel => 'otkazivanje rezervacije',
  };
  final why = switch ((change.kind, change.reason)) {
    (ChangeKind.cancel, InvalidTransition()) =>
      'osoblje je u međuvremenu evidentiralo prodaju.',
    (ChangeKind.cancel, ForbiddenAction()) =>
      'rezervacija više nije vaša.',
    (_, final DomainError reason) => errorLabel(reason),
    (_, null) => 'zahtev nije prihvaćen.',
  };
  return 'Server je odbio $what za $title: $why';
}

class SyncBar extends StatelessWidget {
  const SyncBar({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ListingsBloc>();
    if (bloc.feed == null) return const SizedBox.shrink();
    return BlocBuilder<ListingsBloc, ListingsState>(
      builder: (context, state) {
        final colors = Theme.of(context).colorScheme;
        final refreshed = state.refreshedAt == null
            ? 'podaci još nisu osveženi'
            : 'osveženo ${_time(state.refreshedAt!)}';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: state.online == false
                  ? colors.errorContainer
                  : colors.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  children: [
                    Icon(state.online == false ? Icons.cloud_off : Icons.cloud_done, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(switch (state.online) {
                        false => 'Nema veze sa serverom · prikazani su poslednji podaci, $refreshed',
                        true => 'Na vezi · $refreshed',
                        null => 'Provera veze… · $refreshed',
                      }),
                    ),
                    if (state.pending.isNotEmpty)
                      Text('Čeka slanje: ${state.pending.length}'),
                  ],
                ),
              ),
            ),
            for (final change in state.rejected)
              MaterialBanner(
                content: Text(rejectionLabel(
                  change,
                  findListing(state.listings, change.listingId)?.title ?? 'oglas',
                )),
                actions: [
                  TextButton(
                    onPressed: () => bloc.add(RejectionDismissed(change.key)),
                    child: const Text('Razumem'),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}

const pendingChip = Chip(
  avatar: Icon(Icons.schedule, size: 18),
  label: Text('Čeka slanje'),
);
