#!/usr/bin/env python3
"""Erzeugt die Offline-Städtedatenbank assets/cities/cities.tsv.

Quelle: GeoNames (https://www.geonames.org/), Lizenz CC BY 4.0.
Benötigte Dateien (https://download.geonames.org/export/dump/):
  cities15000.zip, alternateNamesV2.zip, countryInfo.txt

Aufruf: python3 tool/build_cities.py <verzeichnis-mit-downloads>

Ausgabeformat (UTF-8, Tab-getrennt, eine Stadt pro Zeile, nach Einwohnern
absteigend sortiert):
  geonameId, Name (de), Name (en), Ländercode, Zeitzone, Einwohner, Suchschlüssel
sowie assets/cities/countries.tsv: Ländercode, Name (de), Name (en).
"""
import io
import os
import sys
import unicodedata
import zipfile

LANGS = ('de', 'en')
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'cities')

FOLD = {'ß': 'ss', 'æ': 'ae', 'ø': 'o', 'œ': 'oe', 'ł': 'l', 'đ': 'd', 'ð': 'd', 'þ': 'th', 'ı': 'i'}


def fold(s):
    """Muss lib/features/clock/data/city_repository.dart#foldForSearch entsprechen."""
    s = s.lower()
    s = ''.join(FOLD.get(c, c) for c in s)
    s = unicodedata.normalize('NFKD', s)
    s = ''.join(c for c in s if not unicodedata.combining(c))
    return ''.join(c if c.isalnum() else ' ' for c in s).strip()


def umlaut(s):
    """Zusätzliche Schreibweise, damit „Muenchen“ „München“ findet."""
    for a, b in (('ä', 'ae'), ('ö', 'oe'), ('ü', 'ue'), ('Ä', 'Ae'), ('Ö', 'Oe'), ('Ü', 'Ue')):
        s = s.replace(a, b)
    return s


def main(src):
    cities = {}
    with zipfile.ZipFile(os.path.join(src, 'cities15000.zip')) as z:
        for line in io.TextIOWrapper(z.open('cities15000.txt'), encoding='utf-8'):
            f = line.rstrip('\n').split('\t')
            gid, name, ascii_name, cc, tz, pop = int(f[0]), f[1], f[2], f[8], f[17], int(f[14] or 0)
            if not tz:
                continue
            cities[gid] = {'name': name, 'ascii': ascii_name, 'cc': cc, 'tz': tz, 'pop': pop, 'de': None, 'en': None}

    countries = {}
    country_by_gid = {}
    with open(os.path.join(src, 'countryInfo.txt'), encoding='utf-8') as f:
        for line in f:
            if line.startswith('#'):
                continue
            p = line.rstrip('\n').split('\t')
            if len(p) < 17 or not p[16]:
                continue
            countries[p[0]] = {'en': p[4], 'de': None}
            country_by_gid[int(p[16])] = p[0]

    # Bevorzugte Namen je Sprache; sonst der erste nicht-historische Name.
    best = {}
    with zipfile.ZipFile(os.path.join(src, 'alternateNamesV2.zip')) as z:
        for line in io.TextIOWrapper(z.open('alternateNamesV2.txt'), encoding='utf-8'):
            p = line.rstrip('\n').split('\t')
            lang = p[2]
            if lang not in LANGS:
                continue
            gid = int(p[1])
            if gid not in cities and gid not in country_by_gid:
                continue
            preferred, short, colloquial, historic = (p[i] == '1' for i in range(4, 8))
            if colloquial or historic:
                continue
            # Städte: offizieller Name vor Kurzform; Länder: Kurzform
            # („Deutschland“ statt „Bundesrepublik Deutschland“).
            is_country = gid in country_by_gid
            score = (2 if preferred else 0) + ((1 if short else 0) if is_country else (0 if short else 1))
            key = (gid, lang)
            if key not in best or score > best[key][0]:
                best[key] = (score, p[3])

    for (gid, lang), (_, name) in best.items():
        if gid in cities:
            cities[gid][lang] = name
        elif gid in country_by_gid:
            countries[country_by_gid[gid]][lang] = name

    os.makedirs(OUT, exist_ok=True)
    rows = sorted(cities.items(), key=lambda kv: -kv[1]['pop'])
    with open(os.path.join(OUT, 'cities.tsv'), 'w', encoding='utf-8') as out:
        for gid, c in rows:
            de = c['de'] or c['name']
            en = c['en'] or c['name']
            keys = []
            for n in (de, en, c['name'], c['ascii']):
                for k in (fold(n), fold(umlaut(n))):
                    if k and k not in keys:
                        keys.append(k)
            out.write('\t'.join([str(gid), de, en, c['cc'], c['tz'], str(c['pop']), '|'.join(keys)]) + '\n')
    with open(os.path.join(OUT, 'countries.tsv'), 'w', encoding='utf-8') as out:
        for cc, c in sorted(countries.items()):
            out.write('\t'.join([cc, c['de'] or c['en'], c['en']]) + '\n')
    print(len(rows), 'Städte,', len(countries), 'Länder')


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else '.')
