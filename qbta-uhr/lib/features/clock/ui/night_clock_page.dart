import 'dart:async';
import '../../../core/platform/platform_compat.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../app/desktop_shell.dart';

import '../../../app/providers.dart';
import '../../../core/platform/android/android_bridge.dart';
import '../../../core/util/format.dart';
import '../../../ui/theme/tokens.dart';
import '../../../ui/widgets/periodic_builder.dart';

/// Nachtmodus / Bildschirmschoner: gedimmte Uhr auf Schwarz.
///
/// Die Position verschiebt sich jede Minute leicht (Schutz vor Einbrennen
/// bei OLED-Displays). Tippen oder Esc beendet die Ansicht.
class NightClockPage extends ConsumerStatefulWidget {
  const NightClockPage({super.key});

  @override
  ConsumerState<NightClockPage> createState() => _NightClockPageState();
}

class _NightClockPageState extends ConsumerState<NightClockPage> {
  @override
  void initState() {
    super.initState();
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky));
    if (isAndroidPlatform) unawaited(AndroidBridge.setKeepScreenOn(true));
    if (isLinuxOrWindowsPlatform) unawaited(DesktopShell.setFullScreen(true));
  }

  @override
  void dispose() {
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    if (isAndroidPlatform) unawaited(AndroidBridge.setKeepScreenOn(false));
    if (isLinuxOrWindowsPlatform) unawaited(DesktopShell.setFullScreen(false));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    const dim = Color(0xFF8A8A8A);
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.pop(context)},
      child: Focus(
        autofocus: true,
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Scaffold(
            backgroundColor: Colors.black,
            body: PeriodicBuilder(
              period: const Duration(minutes: 1),
              builder: (context) {
                final now = DateTime.now();
                final f = formatClock(context, now.hour, now.minute, settings.hourFormat);
                final date = DateFormat.MMMEd(Localizations.localeOf(context).toLanguageTag()).format(now);
                final shift = Offset(((now.minute % 5) - 2) * 6.0, ((now.minute % 3) - 1) * 6.0);
                return Center(
                  child: Transform.translate(
                    offset: shift,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          child: Text(
                            f.period == null ? f.time : '${f.time} ${f.period}',
                            style: Tokens.clockDigits(140, weight: 200).copyWith(color: dim),
                          ),
                        ),
                        Text(date, style: const TextStyle(color: dim, fontSize: 22)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
