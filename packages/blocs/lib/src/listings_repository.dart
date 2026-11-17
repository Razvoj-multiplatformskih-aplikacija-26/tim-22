import 'package:domain/domain.dart';

abstract interface class ListingsRepository {
  Future<List<CarListing>> getAll();
  Future<CarListing> create({
    required String title,
    required int priceEur,
    required String description,
    CarSpecs specs = const CarSpecs(),
  });
  Future<CarListing> update(CarListing listing);
  Future<CarListing> changeStatus(CarListing listing, ListingAction action);
  Future<Set<ListingId>> getFavorites();
  Future<void> setFavorite(ListingId id, bool saved);
}

final class RepositoryException implements Exception {
  const RepositoryException([this.domainError]);
  final DomainError? domainError;
}
