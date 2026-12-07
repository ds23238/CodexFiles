import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../app/providers.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/util/format.dart';
import '../../../ui/theme/tokens.dart';
import '../domain/world_clock.dart';

/// Offline-Städtesuche für die Weltuhr. Kein Netzwerk, keine Ortung.
///
/// Mit [pickOnly] wird die gewählte Stadt nur zurückgegeben (z. B. für die
/// Heimatzeitzone) statt zur Weltuhr hinzugefügt.
class CitySearchPage extends ConsumerStatefulWidget {
  const CitySearchPage({super.key, this.pickOnly = false});

  final bool pickOnly;

  @override
  ConsumerState<CitySearchPage> createState() => _CitySearchPageState();
}

class _CitySearchPageState extends ConsumerState<CitySearchPage> {
  final _controller = TextEditingController();
  List<City> _results = const [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search(String q) async {
    _query = q;
    final results = await ref.read(cityRepositoryProvider).search(q);
    if (mounted && q == _query) setState(() => _results = results);
  }

  Future<void> _add(City city) async {
    if (widget.pickOnly) {
      Navigator.pop(context, city);
      return;
    }
    final lang = Localizations.localeOf(context).languageCode;
    await ref.read(dbProvider).addWorldClock(tzId: city.timeZone, cityId: city.id, name: city.name(lang));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final settings = ref.watch(settingsProvider);
    final now = ref.read(wallClockProvider).nowUtc();
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: InputDecoration(hintText: l.searchCity, border: InputBorder.none),
          onChanged: _search,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) {
            if (_results.isNotEmpty) _add(_results.first);
          },
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(
              tooltip: l.clear,
              icon: const Icon(Icons.close),
              onPressed: () {
                _controller.clear();
                _search('');
              },
            ),
        ],
      ),
      body: _results.isEmpty && _query.isNotEmpty
          ? Center(child: Text(l.noCitiesFound))
          : ListView.builder(
              itemCount: _results.length,
              itemBuilder: (context, i) {
                final c = _results[i];
                tz.TZDateTime? t;
                try {
                  t = tz.TZDateTime.from(now, tz.getLocation(c.timeZone));
                } catch (_) {}
                return ListTile(
                  title: Text(c.name(lang)),
                  subtitle: Text(c.country(lang)),
                  trailing: t == null
                      ? null
                      : Text(
                          formatClockString(context, t.hour, t.minute, settings.hourFormat),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontFeatures: Tokens.tabular, color: scheme.onSurfaceVariant),
                        ),
                  onTap: () => _add(c),
                );
              },
            ),
    );
  }
}
