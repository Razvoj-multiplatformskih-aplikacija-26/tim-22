import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viewing_calendar/viewing_calendar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('without a native implementation the capability is unavailable', () async {
    const car = CarListing(id: ListingId('car-1'), title: 'Yaris', priceEur: 1,
      description: '');
    expect(await PlatformViewingCalendar().addViewing(car, DateTime(2027)), isFalse);
  });
}
