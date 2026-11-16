import 'package:domain/domain.dart';

abstract interface class SellerContact {
  Future<void> deliver(CarListing listing, UserId sender, String message);
}

final class DemoSellerContact implements SellerContact {
  @override
  Future<void> deliver(
    CarListing listing,
    UserId sender,
    String message,
  ) async {}
}
