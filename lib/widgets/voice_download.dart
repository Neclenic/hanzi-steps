import 'package:flutter/material.dart';

import '../logic/device.dart';
import '../logic/settings.dart';
import '../logic/voice_packs.dart';

String _mb(int bytes) => '${(bytes / 1e6).ceil()} MB';

/// Phones, on the home screen: offers the natural voice, and shows how far its download is.
class VoiceBanner extends StatelessWidget {
  final VoicePacks? packs; // for tests
  const VoiceBanner({super.key, this.packs});

  @override
  Widget build(BuildContext context) {
    final v = packs ?? VoicePacks.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([v, Settings.instance]),
      builder: (context, _) {
        if (v.state == VoiceDownload.done) return const SizedBox.shrink();
        if (v.state == VoiceDownload.waiting && Settings.instance.voicesTurnedDown == v.missingKey) {
          return const SizedBox.shrink();
        }
        return Card(
          margin: const EdgeInsets.only(top: 8),
          color: Theme.of(context).colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
            child: VoiceDownloadPanel(
              packs: v,
              onLater: () => Settings.instance.voicesTurnedDown = v.missingKey,
            ),
          ),
        );
      },
    );
  }
}

/// The state of the voice download with its buttons. On the home screen it can be put off
/// ([onLater]); in Settings it stays, and the recordings can be deleted there.
class VoiceDownloadPanel extends StatelessWidget {
  final VoicePacks? packs;
  final VoidCallback? onLater;
  const VoiceDownloadPanel({super.key, this.packs, this.onLater});

  Future<void> _remove(BuildContext context, VoicePacks v) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete the recordings?'),
        content: Text('This frees ${_mb(v.doneBytes)}. Your $deviceName\'s own voice reads then. '
            'You can download them again at any time.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) await v.remove();
  }

  @override
  Widget build(BuildContext context) {
    final v = packs ?? VoicePacks.instance;
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: v,
      builder: (context, _) {
        final running = v.state == VoiceDownload.running;
        final (title, about) = switch (v.state) {
          VoiceDownload.waiting => (
              v.any ? 'More recordings to download' : 'Get the natural voice',
              '${_mb(v.missingBytes)}, best on Wi-Fi. Until then, your $deviceName\'s own Chinese voice reads.',
            ),
          VoiceDownload.running => (
              'Downloading the natural voice',
              '${_mb(v.doneBytes)} of ${_mb(v.totalBytes)}. You can go on learning.',
            ),
          VoiceDownload.failed => (
              'The voice download stopped',
              '${v.problem} It goes on where it stopped.',
            ),
          VoiceDownload.done => ('The natural voice is on your $deviceName', '${_mb(v.totalBytes)}. It works offline.'),
        };
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Icon(
              switch (v.state) {
                VoiceDownload.done => Icons.check_circle,
                VoiceDownload.failed => Icons.cloud_off,
                _ => Icons.record_voice_over_outlined,
              },
              color: v.state == VoiceDownload.done ? const Color(0xFF2E9E5B) : scheme.primary,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(about, style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
              ]),
            ),
            const SizedBox(width: 8),
          ]),
          if (running || v.state == VoiceDownload.failed)
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 12, 8, 0),
              child: LinearProgressIndicator(
                value: v.totalBytes == 0 ? null : v.doneBytes / v.totalBytes,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          Wrap(alignment: WrapAlignment.end, spacing: 8, children: [
            if (v.state == VoiceDownload.waiting && onLater != null)
              TextButton(onPressed: onLater, child: const Text('NOT NOW')),
            if (onLater == null && v.any && !running)
              TextButton(onPressed: () => _remove(context, v), child: const Text('DELETE')),
            if (running) TextButton(onPressed: v.stop, child: const Text('STOP')),
            if (v.state == VoiceDownload.waiting) FilledButton(onPressed: v.start, child: const Text('DOWNLOAD')),
            if (v.state == VoiceDownload.failed) ...[
              TextButton(
                onPressed: () {
                  v.stop();
                  onLater?.call();
                },
                child: const Text('NOT NOW'),
              ),
              FilledButton(onPressed: v.start, child: const Text('TRY AGAIN')),
            ],
          ]),
        ]);
      },
    );
  }
}
