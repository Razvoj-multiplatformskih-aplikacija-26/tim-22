import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/services.dart';

import 'src/calendar_api.g.dart';

final class PlatformViewingCalendar implements ViewingCalendar {
  PlatformViewingCalendar([CalendarApi? api]) : _api = api ?? CalendarApi();
  final CalendarApi _api;

  @override
  Future<bool> addViewing(CarListing listing, DateTime start) async {
    try {
      return await _api.addEvent(CalendarEvent(
        title: 'Razgledanje: ${listing.title}',
        description: '${listing.priceEur} € · AutoMatch oglas ${listing.id.value}',
        startMillis: start.millisecondsSinceEpoch,
        endMillis: start.add(const Duration(hours: 1)).millisecondsSinceEpoch,
      ));
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
