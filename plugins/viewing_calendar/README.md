# viewing_calendar

Sopstveni plugin za mogućnost uređaja: otvara kalendar uređaja sa unetim
razgledanjem vozila. Veza Darta i Kotlina definisana je jednom, u
`pigeons/calendar_api.dart`; iz nje Pigeon generiše `lib/src/calendar_api.g.dart`
i `CalendarApi.g.kt`. Posle izmene definicije pokrenuti iz ovog foldera:

```powershell
dart run pigeon --input pigeons/calendar_api.dart
```

Aplikacija koristi port `ViewingCalendar` iz paketa `blocs`, a
`PlatformViewingCalendar` je adapter. Na platformi bez implementacije i kada na
uređaju nema kalendara adapter vraća `false`, pa aplikacija to kaže korisniku.
