import 'package:automatch_api/api.dart';
import 'package:domain/domain.dart';

ListingInput listingInput(
  String title,
  int priceEur,
  String description,
  CarSpecs specs,
) => ListingInput(title, priceEur, description, {
  'brand': specs.brand,
  'model': specs.model,
  'year': specs.year,
  'mileageKm': specs.mileageKm,
  'bodyType': specs.bodyType,
  'drive': specs.drive,
  'doors': specs.doors,
  'color': specs.color,
  'transmission': specs.transmission,
  'gears': specs.gears,
  'fuel': specs.fuel,
});

CarSpecs specsFromInput(ListingInput input) {
  final json = input.specs;
  return CarSpecs(
    brand: string(json, 'brand'),
    model: string(json, 'model'),
    year: integer(json, 'year'),
    mileageKm: integer(json, 'mileageKm'),
    bodyType: string(json, 'bodyType'),
    drive: string(json, 'drive'),
    doors: string(json, 'doors'),
    color: string(json, 'color'),
    transmission: string(json, 'transmission'),
    gears: string(json, 'gears'),
    fuel: string(json, 'fuel'),
  );
}

ListingData listingToData(CarListing listing, {bool showOwner = true}) {
  final status = listing.status;
  final code = switch (status) {
    Draft() => 'draft',
    Active() => 'active',
    Reserved() => 'reserved',
    Sold() => 'sold',
    Withdrawn() => 'withdrawn',
  };
  return ListingData(
    listing.id.value,
    listingInput(
      listing.title,
      listing.priceEur,
      listing.description,
      listing.specs,
    ),
    code,
    listing.imageAsset,
    reservedBy: showOwner && status is Reserved
        ? status.reservedBy?.value
        : null,
  );
}

CarListing listingFromData(ListingData listing) {
  final input = listing.input;
  final owner = listing.reservedBy;
  return CarListing(
    id: ListingId(listing.id),
    title: input.title,
    priceEur: input.priceEur,
    description: input.description,
    specs: specsFromInput(input),
    imageAsset: listing.imageAsset,
    status: switch (listing.status) {
      'draft' => const Draft(),
      'active' => const Active(),
      'reserved' => Reserved(owner == null ? null : UserId(owner)),
      'sold' => const Sold(),
      'withdrawn' => const Withdrawn(),
      _ => throw const FormatException('Unknown listing status'),
    },
  );
}

UserRole roleFromCode(String code) => UserRole.values.byName(code);
ListingAction actionFromCode(String code) => ListingAction.values.byName(code);

ApiProblem problemFromError(DomainError error) => switch (error) {
  InvalidPrice(:final minimum) => ApiProblem('invalid_price', {
    'minimum': minimum,
  }),
  InvalidNumber() => const ApiProblem('invalid_number'),
  EmptyTitle() => const ApiProblem('empty_title'),
  ListingNotFound() => const ApiProblem('listing_not_found'),
  ListingUnavailable() => const ApiProblem('listing_unavailable'),
  ForbiddenAction() => const ApiProblem('forbidden_action'),
  InvalidTransition() => const ApiProblem('invalid_transition'),
};

DomainError? errorFromProblem(ApiProblem problem) => switch (problem.code) {
  'invalid_price' => InvalidPrice(
    minimum: problem.data['minimum'] is int
        ? problem.data['minimum'] as int
        : 1,
  ),
  'invalid_number' => const InvalidNumber(),
  'empty_title' => const EmptyTitle(),
  'listing_not_found' => const ListingNotFound(),
  'listing_unavailable' => const ListingUnavailable(),
  'forbidden_action' => const ForbiddenAction(),
  'invalid_transition' => const InvalidTransition(),
  _ => null,
};
