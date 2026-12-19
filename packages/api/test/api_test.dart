import 'package:automatch_api/api.dart';
import 'package:test/test.dart';

void main() {
  test('JSON round trip and strict field types', () {
    const input = ListingInput('Yaris', 7900, '', {'brand': 'Toyota'});
    final data = ListingData.fromJson(
      const ListingData('car-1', input, 'reserved', 'a.jpg', reservedBy: 'u').toJson());
    expect([data.id, data.status, data.reservedBy, data.input.priceEur],
      ['car-1', 'reserved', 'u', 7900]);
    expect(FavoriteData.fromJson(const FavoriteData(['a']).toJson()).ids, ['a']);
    expect(() => ActionRequest.fromJson({'action': 1}), throwsFormatException);
    expect(Routes.favorite('a b'), '/favorites/a%20b');
  });
}
