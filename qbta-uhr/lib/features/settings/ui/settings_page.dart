import 'dart:async';
import 'dart:convert';
import '../../../core/platform/io_access.dart';
import '../../../core/platform/platform_compat.dart';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/desktop_shell.dart';
import '../../../app/providers.dart';
import '../../../app/version.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/time/time_zones.dart';
import '../../../core/util/format.dart';
import '../../../ui/theme/app_theme.dart';
import '../../../ui/theme/tokens.dart';
import '../../alarm/ui/alarm_card.dart' show gradualLabel, pickOption;
import '../../clock/domain/world_clock.dart';
import '../../clock/ui/city_search_page.dart';
import '../data/data_transfer.dart';
import '../domain/app_settings.dart';
import 'permissions.dart';
import 'sound_picker.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider);
    final c = ref.read(settingsProvider.notifier);
    final desktop = isLinuxOrWindowsPlatform;

    Future<void> choose<T>(String key, String title, List<T> options, T current, String Function(T) label) async {
      final v = await pickOption<T>(context, title, options, current, label);
      if (v != null) await c.setValue(key, v is Enum ? v.name : v);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Tokens.maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.only(bottom: Tokens.s8),
            children: [
              _Header(l.sectionAppearance),
              ListTile(
                title: Text(l.theme),
                subtitle: Text(_themeLabel(l, s.themeMode)),
                onTap: () => choose('themeMode', l.theme, AppThemeMode.values, s.themeMode, (v) => _themeLabel(l, v)),
              ),
              ListTile(
                title: Text(l.colorScheme),
                subtitle: Text(_schemeLabel(l, s.colorScheme)),
                trailing: CircleAvatar(radius: 12, backgroundColor: schemeSeeds[s.colorScheme]),
                onTap: () => _pickScheme(context, ref, s),
              ),
              ListTile(
                title: Text(l.clockStyle),
                subtitle: Text(s.clockStyle == ClockStyle.analog ? l.analog : l.digital),
                onTap: () => choose(
                  'clockStyle',
                  l.clockStyle,
                  ClockStyle.values,
                  s.clockStyle,
                  (v) => v == ClockStyle.analog ? l.analog : l.digital,
                ),
              ),
              SwitchListTile(
                title: Text(l.showSeconds),
                value: s.showSeconds,
                onChanged: (v) => c.setValue('showSeconds', v),
              ),
              ListTile(
                title: Text(l.hourFormat),
                subtitle: Text(_hourLabel(l, s.hourFormat)),
                onTap: () =>
                    choose('hourFormat', l.hourFormat, ClockFormat.values, s.hourFormat, (v) => _hourLabel(l, v)),
              ),
              ListTile(
                title: Text(l.startScreen),
                subtitle: Text(_tabLabel(l, s.startTab)),
                onTap: () => choose('startTab', l.startScreen, const [0, 1, 2, 3], s.startTab, (v) => _tabLabel(l, v)),
              ),
              _Header(l.tabClock),
              ListTile(
                title: Text(l.homeTimeZone),
                subtitle: Text(s.homeTimeZone ?? l.systemDefault),
                onTap: () async {
                  final city = await Navigator.of(context)
                      .push<City>(MaterialPageRoute(builder: (_) => const CitySearchPage(pickOnly: true)));
                  if (city != null) await c.setValue('homeTimeZone', city.timeZone);
                },
              ),
              SwitchListTile(
                title: Text(l.autoHomeClock),
                subtitle: Text(l.autoHomeClockBody),
                value: s.autoHomeClock,
                onChanged: (v) => c.setValue('autoHomeClock', v),
              ),
              _Header(l.tabAlarm),
              ListTile(
                title: Text(l.silenceAfter),
                subtitle: Text(_silenceLabel(l, s.silenceAfterMinutes)),
                onTap: () => choose(
                  'silenceAfterMinutes',
                  l.silenceAfter,
                  AppSettings.silenceOptions,
                  s.silenceAfterMinutes,
                  (v) => _silenceLabel(l, v),
                ),
              ),
              ListTile(
                title: Text(l.snoozeLength),
                subtitle: Text(l.minutesN(s.snoozeMinutes)),
                onTap: () => choose(
                  'snoozeMinutes',
                  l.snoozeLength,
                  const [1, 2, 3, 4, 5, 10, 15, 20, 25, 30],
                  s.snoozeMinutes,
                  l.minutesN,
                ),
              ),
              ListTile(
                title: Text(l.alarmVolume),
                subtitle: Slider(
                  value: s.alarmVolume,
                  divisions: 10,
                  label: '${(s.alarmVolume * 100).round()} %',
                  onChanged: (v) => c.setValue('alarmVolume', v),
                ),
              ),
              ListTile(
                title: Text(l.gradualVolume),
                subtitle: Text(gradualLabel(l, s.defaultGradualVolumeSeconds)),
                onTap: () => choose(
                  'defaultGradualVolumeSeconds',
                  l.gradualVolume,
                  AppSettings.gradualOptions,
                  s.defaultGradualVolumeSeconds,
                  (v) => gradualLabel(l, v),
                ),
              ),
              if (isAndroidPlatform)
                ListTile(
                  title: Text(l.volumeButtons),
                  subtitle: Text(_volumeLabel(l, s.volumeButtons)),
                  onTap: () => choose(
                    'volumeButtons',
                    l.volumeButtons,
                    VolumeButtonAction.values,
                    s.volumeButtons,
                    (v) => _volumeLabel(l, v),
                  ),
                ),
              ListTile(
                title: Text(l.firstWeekday),
                subtitle: Text(s.firstWeekday == 0 ? l.languageDefault : weekdayLong(context, s.firstWeekday)),
                onTap: () => choose(
                  'firstWeekday',
                  l.firstWeekday,
                  const [0, DateTime.saturday, DateTime.sunday, DateTime.monday],
                  s.firstWeekday,
                  (v) => v == 0 ? l.languageDefault : weekdayLong(context, v),
                ),
              ),
              SwitchListTile(
                title: Text(l.upcomingNotice),
                subtitle: Text(l.upcomingNoticeBody),
                value: s.upcomingNotice,
                onChanged: (v) => c.setValue('upcomingNotice', v),
              ),
              if (isAndroidPlatform)
                ListTile(
                  title: Text(l.permissionsTitle),
                  subtitle: Text(l.permissionsCheck),
                  onTap: () => ensureAlarmPermissions(context, ref, force: true),
                ),
              _Header(l.tabTimer),
              ListTile(
                title: Text(l.timerSound),
                subtitle: Text(soundLabel(l, s.timerSoundId)),
                onTap: () async {
                  final id = await showSoundPicker(context, s.timerSoundId);
                  if (id != null) await c.setValue('timerSoundId', id);
                },
              ),
              ListTile(
                title: Text(l.gradualVolume),
                subtitle: Text(gradualLabel(l, s.timerGradualVolumeSeconds)),
                onTap: () => choose(
                  'timerGradualVolumeSeconds',
                  l.gradualVolume,
                  AppSettings.gradualOptions,
                  s.timerGradualVolumeSeconds,
                  (v) => gradualLabel(l, v),
                ),
              ),
              if (isAndroidPlatform)
                SwitchListTile(
                  title: Text(l.vibrate),
                  value: s.timerVibrate,
                  onChanged: (v) => c.setValue('timerVibrate', v),
                ),
              if (desktop) ...[
                _Header(l.sectionDesktop),
                SwitchListTile(
                  title: Text(l.launchAtStartup),
                  subtitle: Text(l.launchAtStartupBody),
                  value: s.launchAtStartup,
                  onChanged: (v) async {
                    await c.setValue('launchAtStartup', v);
                    await DesktopShell.setLaunchAtStartup(v);
                  },
                ),
                SwitchListTile(
                  title: Text(l.closeToTray),
                  subtitle: Text(l.closeToTrayBody),
                  value: s.closeToTray,
                  onChanged: (v) => c.setValue('closeToTray', v),
                ),
                ListTile(
                  title: Text(l.missedCatchUp),
                  subtitle: Text(l.minutesN(s.missedCatchUpMinutes)),
                  onTap: () => choose(
                    'missedCatchUpMinutes',
                    l.missedCatchUp,
                    const [5, 10, 15, 30, 60, 120],
                    s.missedCatchUpMinutes,
                    l.minutesN,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(l.desktopLimitTitle),
                  subtitle: Text(l.desktopLimitBody),
                ),
              ],
              _Header(l.sectionData),
              ListTile(
                leading: const Icon(Icons.upload_file_outlined),
                title: Text(l.exportData),
                subtitle: Text(l.exportDataBody),
                onTap: () => _export(context, ref),
              ),
              ListTile(
                leading: const Icon(Icons.download_outlined),
                title: Text(l.importData),
                onTap: () => _import(context, ref),
              ),
              ListTile(
                leading: Icon(Icons.delete_forever_outlined, color: Theme.of(context).colorScheme.error),
                title: Text(l.wipeData),
                subtitle: Text(l.wipeDataBody),
                onTap: () => _wipe(context, ref),
              ),
              _Header(l.sectionAbout),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(l.privacy),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PrivacyPage())),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(l.licenses),
                onTap: () =>
                    showLicensePage(context: context, applicationName: l.appName, applicationVersion: appVersion),
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(l.version),
                subtitle: const Text('$appVersion · tzdata $bundledTzdataVersion'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickScheme(BuildContext context, WidgetRef ref, AppSettings s) async {
    final l = AppLocalizations.of(context);
    final choices = [
      for (final c in ColorSchemeChoice.values)
        if (c != ColorSchemeChoice.dynamic || isAndroidPlatform) c,
    ];
    final v = await showDialog<ColorSchemeChoice>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l.colorScheme),
        children: [
          Padding(
            padding: const EdgeInsets.all(Tokens.s4),
            child: Wrap(
              spacing: Tokens.s3,
              runSpacing: Tokens.s3,
              children: [
                for (final c in choices)
                  Tooltip(
                    message: _schemeLabel(l, c),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.pop(context, c),
                      child: CircleAvatar(
                        radius: 24,
                        backgroundColor: schemeSeeds[c],
                        child: c == s.colorScheme
                            ? const Icon(Icons.check, color: Colors.white)
                            : (c == ColorSchemeChoice.dynamic
                                  ? const Icon(Icons.wallpaper, color: Colors.white)
                                  : null),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Tokens.s6),
            child: Text(l.colorSchemeHint, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
    if (v != null) await ref.read(settingsProvider.notifier).setValue('colorScheme', v.name);
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final json = await DataTransfer.export(ref.read(dbProvider));
    final now = DateTime.now();
    final name =
        'qbta-uhr-export-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}.json';
    final bytes = Uint8List.fromList(utf8.encode(json));
    final path = await FilePicker.saveFile(
      dialogTitle: l.exportData,
      fileName: name,
      type: FileType.custom,
      allowedExtensions: const ['json'],
      bytes: bytes,
    );
    if (path == null) return;
    if (path != null && !kRunningInWeb) await writeFileBytes(path, bytes);
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.exportDone)));
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final result = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: const ['json'], withData: true);
    final bytes = result?.files.single.bytes;
    if (bytes == null || !context.mounted) return;
    final replace = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.importData),
        content: Text(l.importModeQuestion),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.importMerge)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.importReplace)),
        ],
      ),
    );
    if (replace == null) return;
    try {
      await DataTransfer.import(ref.read(dbProvider), utf8.decode(bytes), replace: replace);
      await ref.read(settingsProvider.notifier).reload();
      await ref.read(coordinatorProvider).reconcile();
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.importDone)));
    } on FormatException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.importFailed(e.message))));
      }
    }
  }

  Future<void> _wipe(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.wipeData),
        content: Text(l.wipeConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(dbProvider).wipeAll();
    await ref.read(settingsProvider.notifier).reload();
    await ref.read(coordinatorProvider).reconcile();
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.wipeDone)));
  }

  static String _themeLabel(AppLocalizations l, AppThemeMode m) => switch (m) {
    AppThemeMode.system => l.themeSystem,
    AppThemeMode.light => l.themeLight,
    AppThemeMode.dark => l.themeDark,
  };

  static String _hourLabel(AppLocalizations l, ClockFormat f) => switch (f) {
    ClockFormat.auto => l.automatic,
    ClockFormat.h24 => l.hour24,
    ClockFormat.h12 => l.hour12,
  };

  static String _tabLabel(AppLocalizations l, int i) => [l.tabAlarm, l.tabClock, l.tabTimer, l.tabStopwatch][i];

  static String _silenceLabel(AppLocalizations l, int m) => m == 0 ? l.never : l.minutesN(m);

  static String _volumeLabel(AppLocalizations l, VolumeButtonAction a) => switch (a) {
    VolumeButtonAction.volume => l.volumeButtonsVolume,
    VolumeButtonAction.snooze => l.snooze,
    VolumeButtonAction.dismiss => l.dismiss,
  };

  static String _schemeLabel(AppLocalizations l, ColorSchemeChoice c) => switch (c) {
    ColorSchemeChoice.qbta => l.schemeDefault,
    ColorSchemeChoice.dynamic => l.schemeDynamic,
    ColorSchemeChoice.blue => l.schemeBlue,
    ColorSchemeChoice.teal => l.schemeTeal,
    ColorSchemeChoice.green => l.schemeGreen,
    ColorSchemeChoice.amber => l.schemeAmber,
    ColorSchemeChoice.orange => l.schemeOrange,
    ColorSchemeChoice.red => l.schemeRed,
    ColorSchemeChoice.pink => l.schemePink,
    ColorSchemeChoice.purple => l.schemePurple,
  };
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Tokens.s6, Tokens.s6, Tokens.s6, Tokens.s2),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary),
    ),
  );
}

/// Datenschutzerklärung – vollständig offline.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final sections = [
      (l.privacyNoNetworkTitle, l.privacyNoNetworkBody),
      (l.privacyNoTrackingTitle, l.privacyNoTrackingBody),
      (l.privacyStorageTitle, l.privacyStorageBody),
      (l.privacyPermissionsTitle, l.privacyPermissionsBody),
      (l.privacyControlTitle, l.privacyControlBody),
      (l.privacySourceTitle, l.privacySourceBody),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.privacy)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Tokens.maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.all(Tokens.s6),
            children: [
              Text(l.privacyIntro, style: text.titleMedium),
              for (final (title, body) in sections) ...[
                const SizedBox(height: Tokens.s6),
                Text(title, style: text.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
                const SizedBox(height: Tokens.s2),
                Text(body, style: text.bodyMedium),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
