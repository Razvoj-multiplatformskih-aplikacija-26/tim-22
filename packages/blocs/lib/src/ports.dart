import 'package:domain/domain.dart';

enum ChangeKind { save, remove, cancel }

final class RejectedChange {
  const RejectedChange(this.key, this.listingId, this.kind, this.reason);
  final String key;
  final ListingId listingId;
  final ChangeKind kind;
  final DomainError? reason;

  @override
  bool operator ==(Object other) =>
      other is RejectedChange && other.key == key && other.reason == reason;
  @override
  int get hashCode => Object.hash(key, reason);
}

final class LocalSnapshot {
  const LocalSnapshot(
    this.listings,
    this.favorites, {
    this.pending = const {},
    this.rejected = const [],
    this.refreshedAt,
    this.online,
  });
  final List<CarListing> listings;
  final Set<ListingId> favorites;
  final Set<ListingId> pending;
  final List<RejectedChange> rejected;
  final DateTime? refreshedAt;
  final bool? online;
}

abstract interface class ListingsFeed {
  Stream<LocalSnapshot> watch();

  Future<void> sync();

  Future<void> dismiss(String key);
}

abstract interface class ViewingCalendar {
  Future<bool> addViewing(CarListing listing, DateTime start);
}
