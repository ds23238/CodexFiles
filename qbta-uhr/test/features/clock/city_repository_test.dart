import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qbta_uhr/features/clock/data/city_repository.dart';
import 'package:qbta_uhr/features/clock/domain/world_clock.dart';

void main() {
  late List<City> cities;

  setUpAll(() {
    final countries = <String, (String, String)>{
      for (final line in File('assets/cities/countries.tsv').readAsLinesSync())
        line.split('\t')[0]: (line.split('\t')[1], line.split('\t')[2]),
    };
    cities = CityRepository.parse(File('assets/cities/cities.tsv').readAsStringSync(), countries);
  });

  test('Datenbank enthält > 20.000 Städte mit gültigen Zonen', () {
    expect(cities.length, greaterThan(20000));
    expect(cities.every((c) => c.timeZone.contains('/') || c.timeZone == 'UTC'), isTrue);
  });

  test('Suche: deutsch, englisch, mit und ohne Umlaut', () {
    for (final q in ['München', 'munchen', 'Muenchen', 'Munich']) {
      expect(CityRepository.searchIn(cities, q).first.nameDe, 'München', reason: q);
    }
    expect(CityRepository.searchIn(cities, 'tokio').first.timeZone, 'Asia/Tokyo');
    expect(CityRepository.searchIn(cities, 'new york').first.countryDe, 'Vereinigte Staaten');
  });

  test('AK-U3: Suche schneller als 50 ms', () {
    final sw = Stopwatch()..start();
    for (final q in ['a', 'ber', 'san', 'xyzq']) {
      CityRepository.searchIn(cities, q);
    }
    sw.stop();
    expect(sw.elapsedMilliseconds / 4, lessThan(50));
  });

  test('foldForSearch entspricht tool/build_cities.py', () {
    expect(foldForSearch('São Paulo'), 'sao paulo');
    expect(foldForSearch('Straße'), 'strasse');
    expect(foldForSearch('  Łódź!  '), 'lodz');
  });
}
