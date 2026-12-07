import 'package:flutter/services.dart';

import '../domain/world_clock.dart';

/// Offline-Städtedatenbank (GeoNames, CC BY 4.0), erzeugt mit
/// `tool/build_cities.py`. Wird beim ersten Zugriff vollständig geladen.
class CityRepository {
  CityRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  List<City>? _cities;
  Map<int, City>? _byId;

  Future<List<City>> all() async => _cities ??= await _load();

  Future<City?> byId(int id) async {
    await all();
    return _byId![id];
  }

  Future<List<City>> _load() async {
    final countriesTsv = await _bundle.loadString('assets/cities/countries.tsv');
    final countries = <String, (String, String)>{
      for (final line in countriesTsv.split('\n'))
        if (line.isNotEmpty) line.split('\t')[0]: (line.split('\t')[1], line.split('\t')[2]),
    };
    final tsv = await _bundle.loadString('assets/cities/cities.tsv');
    final cities = parse(tsv, countries);
    _byId = {for (final c in cities) c.id: c};
    return cities;
  }

  static List<City> parse(String tsv, Map<String, (String, String)> countries) {
    final result = <City>[];
    for (final line in tsv.split('\n')) {
      if (line.isEmpty) continue;
      final f = line.split('\t');
      final country = countries[f[3]] ?? (f[3], f[3]);
      result.add(
        City(
          id: int.parse(f[0]),
          nameDe: f[1],
          nameEn: f[2],
          countryCode: f[3],
          countryDe: country.$1,
          countryEn: country.$2,
          timeZone: f[4],
          population: int.parse(f[5]),
          searchKey: f[6],
        ),
      );
    }
    return result;
  }

  /// Sucht Städte; Treffer am Wortanfang vor Treffern im Wort, jeweils nach
  /// Einwohnerzahl (die Datei ist bereits danach sortiert).
  Future<List<City>> search(String query, {int limit = 50}) async {
    final cities = await all();
    return searchIn(cities, query, limit: limit);
  }

  static List<City> searchIn(List<City> cities, String query, {int limit = 50}) {
    final q = foldForSearch(query);
    if (q.isEmpty) return cities.take(limit).toList();
    final prefix = <City>[];
    final inner = <City>[];
    for (final c in cities) {
      final key = c.searchKey;
      final idx = key.indexOf(q);
      if (idx < 0) continue;
      final atWordStart = idx == 0 || key[idx - 1] == '|' || key[idx - 1] == ' ';
      if (atWordStart) {
        prefix.add(c);
        if (prefix.length >= limit) break;
      } else if (inner.length < limit) {
        inner.add(c);
      }
    }
    return [...prefix, ...inner].take(limit).toList();
  }
}

const Map<String, String> _fold = {
  'ß': 'ss', 'æ': 'ae', 'ø': 'o', 'œ': 'oe', 'ł': 'l', 'đ': 'd', 'ð': 'd', 'þ': 'th', 'ı': 'i', //
  'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', 'ā': 'a', 'ă': 'a', 'ą': 'a',
  'ç': 'c', 'ć': 'c', 'č': 'c', 'ĉ': 'c', 'ċ': 'c', 'ď': 'd',
  'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', 'ē': 'e', 'ė': 'e', 'ę': 'e', 'ě': 'e',
  'ğ': 'g', 'ģ': 'g', 'ĥ': 'h', 'ħ': 'h',
  'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', 'ī': 'i', 'į': 'i', 'ĳ': 'ij',
  'ķ': 'k', 'ĺ': 'l', 'ļ': 'l', 'ľ': 'l',
  'ñ': 'n', 'ń': 'n', 'ņ': 'n', 'ň': 'n',
  'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', 'ō': 'o', 'ő': 'o',
  'ŕ': 'r', 'ř': 'r', 'ś': 's', 'ş': 's', 'š': 's', 'ș': 's', 'ţ': 't', 'ť': 't', 'ț': 't',
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', 'ū': 'u', 'ů': 'u', 'ű': 'u', 'ų': 'u',
  'ý': 'y', 'ÿ': 'y', 'ź': 'z', 'ż': 'z', 'ž': 'z',
};

/// Normalisiert Suchtext wie `tool/build_cities.py#fold`: klein, ohne
/// Diakritika, Satzzeichen als Leerzeichen.
String foldForSearch(String input) {
  final b = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    final ch = String.fromCharCode(rune);
    final mapped = _fold[ch] ?? ch;
    for (final r in mapped.runes) {
      final isAlnum = (r >= 0x30 && r <= 0x39) || (r >= 0x61 && r <= 0x7A) || r > 0x7F;
      b.write(isAlnum ? String.fromCharCode(r) : ' ');
    }
  }
  return b.toString().replaceAll(RegExp(' +'), ' ').trim();
}
