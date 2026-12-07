import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/platform/io_access.dart';
import '../../../core/platform/platform_compat.dart';
import '../domain/sounds.dart';

String soundLabel(AppLocalizations l, String soundId) {
  if (soundId == Sounds.silent) return l.soundSilent;
  final path = Sounds.filePath(soundId);
  if (path != null) {
    final name = path.split(RegExp(r'[\\/]')).last;
    final i = name.indexOf('_');
    return i >= 0 ? name.substring(i + 1) : name;
  }
  return switch (Sounds.builtinName(soundId)) {
    'morgenrot' => l.soundMorgenrot,
    'lichtung' => l.soundLichtung,
    'glockenspiel' => l.soundGlockenspiel,
    'puls' => l.soundPuls,
    'kuechenuhr' => l.soundKuechenuhr,
    'tiefsee' => l.soundTiefsee,
    _ => l.soundMorgenrot,
  };
}

/// Auswahldialog für Klänge mit Vorschau. Liefert die gewählte Sound-ID.
Future<String?> showSoundPicker(BuildContext context, String current) => showDialog<String>(
  context: context,
  builder: (_) => _SoundPickerDialog(current: current),
);

class _SoundPickerDialog extends ConsumerStatefulWidget {
  const _SoundPickerDialog({required this.current});

  final String current;

  @override
  ConsumerState<_SoundPickerDialog> createState() => _SoundPickerDialogState();
}

class _SoundPickerDialogState extends ConsumerState<_SoundPickerDialog> {
  late String _selected = widget.current;

  @override
  void dispose() {
    unawaited(ref.read(bridgeProvider).preview(null));
    super.dispose();
  }

  void _select(String id) {
    setState(() => _selected = id);
    unawaited(ref.read(bridgeProvider).preview(id == Sounds.silent ? null : id));
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(type: FileType.audio);
    final path = result?.files.single.path;
    if (path == null) return;
    // In das private App-Verzeichnis kopieren: Der Wecker funktioniert dann
    // auch, wenn die Originaldatei verschoben wird – ohne Dauerberechtigung.
    final id = await copyImportedSound(path);
    if (id != null) _select(id);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ids = [
      for (final name in Sounds.builtin.keys) Sounds.id(name),
      if (Sounds.filePath(_selected) != null) _selected,
      if (Sounds.filePath(widget.current) != null && widget.current != _selected) widget.current,
      Sounds.silent,
    ];
    return AlertDialog(
      title: Text(l.sound),
      contentPadding: const EdgeInsets.symmetric(vertical: 16),
      content: SizedBox(
        width: 360,
        child: RadioGroup<String>(
          groupValue: _selected,
          onChanged: (v) => _select(v!),
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final id in ids) RadioListTile<String>(value: id, title: Text(soundLabel(l, id))),
              if (!kRunningInWeb)
                ListTile(leading: const Icon(Icons.library_music_outlined), title: Text(l.soundCustom), onTap: _pickFile),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, _selected), child: Text(l.ok)),
      ],
    );
  }
}
