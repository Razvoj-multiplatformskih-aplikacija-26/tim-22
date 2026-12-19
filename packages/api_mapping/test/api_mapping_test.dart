import 'package:automatch_api/api.dart';
import 'package:automatch_api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  test('listings and errors map both ways, owner can be hidden', () {
    const car = CarListing(id: ListingId('car-1'), title: 'Yaris', priceEur: 7900,
      description: '', status: Reserved(UserId('u')), specs: CarSpecs(brand: 'Toyota'));
    expect(listingFromData(listingToData(car)), car);
    expect(listingToData(car, showOwner: false).reservedBy, isNull);
    for (final error in [const InvalidTransition(), const ListingUnavailable()]) {
      expect(errorFromProblem(problemFromError(error)), error);
    }
    expect(errorFromProblem(const ApiProblem('server_unavailable')), isNull);
  });
}
