import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'device.dart';
import 'settings.dart';
import 'speech.dart';

/// Where the packs are. If the repository becomes private, or the packs move, this is the only line
/// to change.
const voicePacksUrl = 'https://github.com/Neclenic/hanzi-steps/releases/download/voices';

/// One file with recordings (see tool/make_voice_packs.py).
class VoicePack {
  final String file;
  final int bytes;
  final String sha;
  const VoicePack(this.file, this.bytes, this.sha);

  static List<VoicePack> fromManifest(String json) => [
        for (final p in (jsonDecode(json) as Map<String, dynamic>)['packs'] as List)
          VoicePack(p['file'] as String, p['bytes'] as int, p['sha256'] as String),
      ];
}

enum VoiceDownload {
  /// Some recordings are missing, and nothing is going on.
  waiting,
  running,

  /// Stopped by a problem ([VoicePacks.problem]). It goes on where it stopped.
  failed,

  /// Every recording is on the phone.
  done,
}

/// Downloads the natural-voice recordings on phones. They would make the app four times as big, so
/// it comes without them. Until they are here, the phone's own Chinese voice reads.
///
/// The packs come one after another, in the order a beginner needs them, and each is used as soon as
/// it is here. A download that is cut off goes on where it stopped.
class VoicePacks extends ChangeNotifier {
  VoicePacks({
    http.Client Function()? client,
    Future<Directory> Function()? folder,
    Future<String> Function()? manifest,
    this.url = voicePacksUrl,
    Speech? speech,
  })  : _newClient = client ?? http.Client.new,
        _findFolder = folder ?? _voiceFolder,
        _readManifest = manifest ?? (() => rootBundle.loadString('assets/voice_packs.json')),
        _speech = speech ?? Speech.instance;

  static final VoicePacks instance = VoicePacks();

  final http.Client Function() _newClient;
  final Future<Directory> Function() _findFolder;
  final Future<String> Function() _readManifest;
  final String url;
  final Speech _speech;

  late Directory _dir;
  List<VoicePack> _packs = const [];
  final _installed = <String>{};
  VoiceDownload _state = VoiceDownload.done;
  http.Client? _client;
  int _part = 0; // bytes of the pack that is on its way
  AppLifecycleListener? _lifecycle;

  VoiceDownload get state => _state;

  /// What went wrong, when [state] is failed.
  String problem = '';

  List<VoicePack> get missing => [for (final p in _packs) if (!_installed.contains(p.file)) p];
  int get totalBytes => _packs.fold(0, (n, p) => n + p.bytes);
  int get missingBytes => missing.fold(0, (n, p) => n + p.bytes);
  int get doneBytes => totalBytes - missingBytes + _part;

  /// Whether some recordings are already here.
  bool get any => _installed.isNotEmpty;

  /// Names the packs that are missing now, to remember that they were turned down.
  String get missingKey => missing.map((p) => p.file).join(' ');

  /// Android leaves this folder out of its backup (res/xml/backup_rules.xml). On an iPhone, files
  /// that can be downloaded again belong into the cache, which isn't backed up either.
  static Future<Directory> _voiceFolder() async {
    final base = defaultTargetPlatform == TargetPlatform.iOS
        ? await getApplicationCacheDirectory()
        : await getApplicationSupportDirectory();
    return Directory('${base.path}/voice');
  }

  File get _list => File('${_dir.path}/installed.txt');

  /// Finds out what is on the phone, and goes on with a download that was cut off.
  Future<void> load() async {
    try {
      _packs = VoicePack.fromManifest(await _readManifest());
      _dir = await _findFolder();
      await _dir.create(recursive: true);
      if (await _list.exists()) {
        final names = (await _list.readAsString()).split('\n').toSet();
        _installed.addAll(_packs.map((p) => p.file).where(names.contains));
      }
      await _useRecordings();
    } catch (e) {
      debugPrint('No voice packs: $e');
      _packs = const [];
    }
    _state = missing.isEmpty ? VoiceDownload.done : VoiceDownload.waiting;
    notifyListeners();
    if (_packs.isEmpty) return;
    // A phone stops downloads of an app in the background. Coming back starts them again.
    _lifecycle ??= AppLifecycleListener(onResume: () {
      if (_state == VoiceDownload.failed && Settings.instance.voiceDownload) start();
    });
    if (Settings.instance.voiceDownload) unawaited(start());
  }

  /// Tells [Speech] which recordings are in the folder.
  Future<void> _useRecordings() async {
    final names = <String>{};
    if (_installed.isNotEmpty) {
      await for (final f in _dir.list()) {
        final name = f.uri.pathSegments.last;
        if (name.endsWith('.mp3')) names.add(name.substring(0, name.length - 4));
      }
    }
    _speech.useFolder(_dir.path, names);
  }

  Future<void> start() async {
    if (_state == VoiceDownload.running || missing.isEmpty) return;
    Settings.instance.voiceDownload = true; // so it goes on after the app was closed
    _state = VoiceDownload.running;
    problem = '';
    notifyListeners();
    final client = _client = _newClient();
    try {
      for (final p in missing) {
        await _download(client, p);
        if (_client != client) return; // stopped
        await compute(unpackVoices, (part: _partFile(p).path, folder: _dir.path, sha: p.sha));
        _installed.add(p.file);
        _part = 0;
        await _list.writeAsString(_installed.join('\n'), flush: true);
        await _useRecordings();
        if (_client != client) return;
        notifyListeners();
      }
      _state = VoiceDownload.done;
      Settings.instance.voiceDownload = false;
    } catch (e) {
      if (_client != client) return;
      debugPrint('Voice download stopped: $e');
      problem = switch (e) {
        FileSystemException _ => "There isn't enough free space on your phone.",
        _VoiceServerProblem _ => "The recordings can't be reached right now.",
        BrokenVoicePack _ => 'A part arrived damaged.',
        _ => 'No internet connection.',
      };
      _state = VoiceDownload.failed;
    } finally {
      if (_client == client) _client = null;
      client.close();
      notifyListeners();
    }
  }

  File _partFile(VoicePack p) => File('${_dir.path}/${p.file}.part');

  Future<void> _download(http.Client client, VoicePack p) async {
    final file = _partFile(p);
    var have = await file.exists() ? await file.length() : 0;
    if (have > p.bytes) have = 0;
    _part = have;
    if (have == p.bytes) return;
    final request = http.Request('GET', Uri.parse('$url/${p.file}'));
    if (have > 0) request.headers['Range'] = 'bytes=$have-';
    final response = await client.send(request).timeout(const Duration(seconds: 30));
    if (response.statusCode != 200 && response.statusCode != 206) throw _VoiceServerProblem(response.statusCode);
    if (response.statusCode == 200) have = 0; // it starts from the beginning
    final out = await file.open(mode: have == 0 ? FileMode.write : FileMode.append);
    var shown = DateTime.now();
    try {
      await for (final chunk in response.stream.timeout(const Duration(seconds: 30))) {
        if (_client != client) return;
        await out.writeFrom(chunk);
        _part = have += chunk.length;
        final now = DateTime.now();
        if (now.difference(shown).inMilliseconds > 200) {
          shown = now;
          notifyListeners();
        }
      }
    } finally {
      await out.close();
    }
    if (have < p.bytes) throw const SocketException('The download was cut off');
  }

  /// Stops the download. What is already here stays, and is used.
  void stop() {
    Settings.instance.voiceDownload = false;
    _client?.close();
    _client = null;
    _state = missing.isEmpty ? VoiceDownload.done : VoiceDownload.waiting;
    notifyListeners();
  }

  /// Deletes the recordings, to free the space.
  Future<void> remove() async {
    stop();
    _installed.clear();
    _part = 0;
    try {
      await _dir.delete(recursive: true);
      await _dir.create(recursive: true);
    } catch (e) {
      debugPrint('Could not delete the recordings: $e');
    }
    await _useRecordings();
    _state = VoiceDownload.waiting;
    notifyListeners();
  }

  @override
  void dispose() {
    _client?.close();
    _client = null;
    _lifecycle?.dispose();
    super.dispose();
  }
}

/// Whether this app downloads its recordings. On computers and the web they come with the app.
bool get voicesAreDownloaded => onPhone;

class _VoiceServerProblem implements Exception {
  final int status;
  const _VoiceServerProblem(this.status);
  @override
  String toString() => 'The server answered $status';
}

/// The pack is not what it should be. It has been deleted, so the next try downloads it again.
class BrokenVoicePack implements Exception {
  const BrokenVoicePack();
}

/// Checks a downloaded pack and writes its recordings into [folder]; runs beside the app, so that
/// nothing stutters. The pack is deleted afterwards.
void unpackVoices(({String part, String folder, String sha}) job) {
  final file = File(job.part);
  final data = file.readAsBytesSync();
  if (sha256.convert(data).toString() != job.sha) {
    file.deleteSync();
    throw const BrokenVoicePack();
  }
  var at = 4 + ByteData.sublistView(data).getUint32(0);
  for (final line in utf8.decode(Uint8List.sublistView(data, 4, at)).split('\n')) {
    final [name, size] = line.split(' ');
    final end = at + int.parse(size);
    File('${job.folder}/$name.mp3').writeAsBytesSync(Uint8List.sublistView(data, at, end));
    at = end;
  }
  file.deleteSync();
}
