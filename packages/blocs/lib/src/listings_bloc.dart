import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'listings_event.dart';
import 'listings_repository.dart';
import 'listings_state.dart';
import 'ports.dart';

final class ListingsBloc extends Bloc<ListingsEvent, ListingsState> {
  ListingsBloc({
    required this.repository,
    required this.role,
    required this.userId,
    this.feed,
  }) : super(ListingsState()) {
    on<ListingsEvent>(
      _handle,
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
    _snapshots = feed?.watch().listen((s) => add(SnapshotArrived(s)));
  }
  final ListingsRepository repository;
  final UserRole role;
  final UserId userId;

  final ListingsFeed? feed;
  StreamSubscription<LocalSnapshot>? _snapshots;

  @override
  Future<void> close() async {
    await _snapshots?.cancel();
    return super.close();
  }

  Future<void> _handle(ListingsEvent event, Emitter<ListingsState> emit) async {
    switch (event) {
      case LoadRequested() when feed != null:
        unawaited(feed!.sync());
      case SnapshotArrived(:final snapshot):
        emit(state.copyWith(status: LoadStatus.ready, snapshot: snapshot));
      case RejectionDismissed(:final key):
        await feed?.dismiss(key);
      case LoadRequested():
        emit(state.copyWith(status: LoadStatus.loading));
        try {
          emit(await _read());
        } on RepositoryException {
          emit(
            state.copyWith(status: LoadStatus.failure, repositoryError: true),
          );
        }
      case ListingActionRequested(:final id, :final action):
        final result = applyListingAction(
          state.listings,
          id,
          action,
          role,
          userId,
        );
        switch (result) {
          case Failure<CarListing>(:final error):
            emit(state.copyWith(domainError: error));
          case Success<CarListing>(:final value):
            await _persist(emit, () => repository.changeStatus(value, action));
        }
      case ListingSaved(
        :final id,
        :final title,
        :final priceEur,
        :final description,
        :final specs,
      ):
        final existing = id == null ? null : findListing(state.listings, id);
        if (!canCreateListing(role) ||
            (existing != null && !canEditListing(existing, role))) {
          emit(state.copyWith(domainError: const ForbiddenAction()));
          return;
        }
        if (id != null && existing == null) {
          emit(state.copyWith(domainError: const ListingNotFound()));
          return;
        }
        final validation = validateListingInput(
          title: title,
          priceEur: priceEur,
          specs: specs,
        );
        switch (validation) {
          case Failure<int>(:final error):
            emit(state.copyWith(domainError: error));
          case Success<int>(:final value):
            await _persist(
              emit,
              () => existing == null
                  ? repository.create(
                      title: title.trim(),
                      priceEur: value,
                      description: description.trim(),
                      specs: specs,
                    )
                  : repository.update(
                      existing.copyWith(
                        title: title.trim(),
                        priceEur: value,
                        description: description.trim(),
                        specs: specs,
                      ),
                    ),
              formSave: true,
            );
        }
      case FavoriteSet(:final id, :final saved):
        final result = checkFavorite(findListing(state.listings, id), role);
        if (result case Failure<CarListing>(:final error)) {
          emit(state.copyWith(domainError: error));
          return;
        }
        try {
          await repository.setFavorite(id, saved);
          if (feed != null) return;
          final favorites = {...state.favorites};
          if (saved) {
            favorites.add(id);
          } else {
            favorites.remove(id);
          }
          emit(state.copyWith(favorites: favorites));
        } on RepositoryException catch (error) {
          await _writeFailed(error, emit);
        }
      case FiltersChanged(:final filters):
        final maxPrice = filters.maxPrice;
        if (maxPrice != null) {
          final result = validatePrice(maxPrice);
          if (result case Failure<int>(:final error)) {
            emit(state.copyWith(domainError: error));
            return;
          }
        }
        for (final number in [filters.maxMileageKm, filters.minYear]) {
          if (number != null) {
            final validation = validatePositiveNumber(number);
            if (validation case Failure<int>(:final error)) {
              emit(state.copyWith(domainError: error));
              return;
            }
          }
        }
        emit(state.copyWith(filters: filters));
    }
  }

  Future<void> _persist(
    Emitter<ListingsState> emit,
    Future<CarListing> Function() write, {
    bool formSave = false,
  }) async {
    emit(state.copyWith(saving: true));
    try {
      final saved = await write();
      if (feed != null) return emit(state.copyWith(saving: false));
      final listings = [...state.listings];
      final index = listings.indexWhere((l) => l.id == saved.id);
      if (index < 0) {
        listings.add(saved);
      } else {
        listings[index] = saved;
      }
      emit(
        state.copyWith(
          listings: listings,
          saving: false,
          savedId: formSave ? saved.id : null,
          saveRevision: state.saveRevision + (formSave ? 1 : 0),
        ),
      );
    } on RepositoryException catch (error) {
      await _writeFailed(error, emit);
    }
  }

  Future<ListingsState> _read() async => state.copyWith(
    status: LoadStatus.ready,
    listings: await repository.getAll(),
    favorites: await repository.getFavorites(),
  );

  Future<void> _writeFailed(
    RepositoryException failure,
    Emitter<ListingsState> emit,
  ) async {
    final error = failure.domainError;
    if (feed != null) unawaited(feed!.sync());
    final latest = error == null || feed != null
        ? state
        : await _read().onError<RepositoryException>((_, _) => state);
    emit(
      latest.copyWith(
        saving: false,
        domainError: error,
        repositoryError: error == null,
      ),
    );
  }
}
