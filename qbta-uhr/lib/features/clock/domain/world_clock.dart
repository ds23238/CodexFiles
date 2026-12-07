/// Eine Stadt aus der gebündelten Offline-Städtedatenbank (GeoNames).
class City {
  const City({
    required this.id,
    required this.nameDe,
    required this.nameEn,
    required this.countryCode,
    required this.countryDe,
    required this.countryEn,
    required this.timeZone,
    required this.population,
    required this.searchKey,
  });

  /// GeoNames-ID.
  final int id;
  final String nameDe;
  final String nameEn;
  final String countryCode;
  final String countryDe;
  final String countryEn;

  /// IANA-Zeitzone.
  final String timeZone;
  final int population;

  /// Normalisierte, durchsuchbare Namen (klein, ohne Diakritika).
  final String searchKey;

  String name(String languageCode) => languageCode == 'de' ? nameDe : nameEn;

  String country(String languageCode) => languageCode == 'de' ? countryDe : countryEn;
}

/// Ein Eintrag in der Weltuhr-Liste.
class WorldClockEntry {
  const WorldClockEntry({
    required this.id,
    required this.timeZone,
    required this.cityId,
    required this.cityName,
    required this.sortOrder,
  });

  final int id;
  final String timeZone;
  final int cityId;

  /// Angezeigter Name zum Zeitpunkt des Hinzufügens.
  final String cityName;
  final int sortOrder;
}
