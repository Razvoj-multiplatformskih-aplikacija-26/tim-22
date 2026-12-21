import 'dart:async';
import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import 'listings_bloc_test.dart' show TestRepository, car, dispatch, id;

class TestFeed implements ListingsFeed {
  final snapshots = StreamController<LocalSnapshot>();
  int syncs = 0;
  final dismissed = <String>[];
  @override
  Stream<LocalSnapshot> watch() => snapshots.stream;
  @override
  Future<void> sync() async => syncs++;
  @override
  Future<void> dismiss(String key) async => dismissed.add(key);
}

void main() {
  test('with a local feed the state comes only from snapshots', () async {
    final repository = TestRepository();
    final feed = TestFeed();
    final bloc = ListingsBloc(repository: repository, role: UserRole.customer,
      userId: const UserId('user-1'), feed: feed);
    bloc.add(const LoadRequested());
    feed.snapshots.add(LocalSnapshot([car], const {}, online: false));
    await bloc.stream.firstWhere((s) => s.status == LoadStatus.ready);
    expect(feed.syncs, 1);
    expect(bloc.state.online, isFalse);

    bloc.add(const FavoriteSet(id, true));
    await Future<void>.delayed(Duration.zero);
    expect(await repository.getFavorites(), {id});
    expect(bloc.state.favorites, isEmpty, reason: 'čeka tok iz lokalne baze');

    final rejected = RejectedChange('k', id, ChangeKind.save, const ListingNotFound());
    await dispatch(bloc, SnapshotArrived(LocalSnapshot([car], {id},
      pending: {id}, rejected: [rejected], refreshedAt: DateTime.utc(2026))),
      (s) => s.rejected.isNotEmpty);
    expect(bloc.state.favorites, {id});
    expect(bloc.state.pending, {id});
    bloc.add(const RejectionDismissed('k'));
    await Future<void>.delayed(Duration.zero);
    expect(feed.dismissed, ['k']);
    await bloc.close();
  });
}
