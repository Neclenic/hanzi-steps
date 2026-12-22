import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanzi_steps/logic/settings.dart';
import 'package:hanzi_steps/logic/speech.dart';
import 'package:hanzi_steps/logic/voice_packs.dart';
import 'package:hanzi_steps/widgets/voice_download.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A pack as tool/make_voice_packs.py makes it.
Uint8List _pack(Map<String, List<int>> clips) {
  final index = utf8.encode(clips.entries.map((e) => '${e.key} ${e.value.length}').join('\n'));
  return Uint8List.fromList([
    ...(ByteData(4)..setUint32(0, index.length)).buffer.asUint8List(),
    ...index,
    for (final d in clips.values) ...d,
  ]);
}

/// A web server with packs that can be cut off, damaged or missing, and counts what it sent.
class _Server {
  final files = <String, Uint8List>{};
  int? cutAfter; // stop the next answer after this many bytes
  int status = 0; // answer with this status instead
  bool ranges = true;
  final asked = <String>[]; // "file from-byte"

  http.Client client() => MockClient.streaming((request, _) async {
        if (status != 0) return http.StreamedResponse(const Stream.empty(), status);
        final name = request.url.pathSegments.last;
        final data = files[name];
        if (data == null) return http.StreamedResponse(const Stream.empty(), 404);
        final range = request.headers['Range'];
        final from = range != null && ranges ? int.parse(RegExp(r'^bytes=(\d+)-$').firstMatch(range)!.group(1)!) : 0;
        asked.add('$name $from');
        final cut = cutAfter;
        cutAfter = null;
        Stream<List<int>> body() async* {
          for (var i = from; i < data.length; i += 10) {
            if (cut != null && i - from >= cut) throw const SocketException('gone');
            yield data.sublist(i, i + 10 > data.length ? data.length : i + 10);
          }
        }

        return http.StreamedResponse(body(), from > 0 ? 206 : 200);
      });
}

void main() {
  late Directory dir;
  late _Server server;
  late Map<String, Uint8List> packs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Settings.instance.load();
    dir = Directory.systemTemp.createTempSync('voices');
    server = _Server();
    packs = {
      'voice-01-a.bin': _pack({'py-ma1': List.filled(30, 1), 'n-aa': List.filled(45, 2)}),
      'voice-02-b.bin': _pack({'0015c7e729ab': List.filled(80, 3)}),
    };
    server.files.addAll(packs);
  });
  tearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    Speech.instance.useFolder('', {});
  });

  VoicePacks make() => VoicePacks(
        client: server.client,
        folder: () async => Directory('${dir.path}/voice'),
        manifest: () async => jsonEncode({
          'packs': [
            for (final MapEntry(key: name, value: data) in packs.entries)
              {'file': name, 'bytes': data.length, 'sha256': '${sha256.convert(data)}', 'clips': 1},
          ],
        }),
      );

  test('downloads and unpacks every pack, and the app finds the recordings', () async {
    final v = make();
    await v.load();
    expect(v.state, VoiceDownload.waiting);
    expect(Speech.instance.clips, isEmpty);
    expect(v.missingBytes, v.totalBytes);
    await v.start();
    expect(v.state, VoiceDownload.done);
    expect(v.doneBytes, v.totalBytes);
    expect(Speech.instance.clips, {'py-ma1', 'n-aa', '0015c7e729ab'});
    expect(File('${dir.path}/voice/n-aa.mp3').readAsBytesSync(), List.filled(45, 2));
    expect(Directory('${dir.path}/voice').listSync().where((f) => f.path.endsWith('.part')), isEmpty);
    expect(Settings.instance.voiceDownload, isFalse);

    // The next start finds them, without the internet.
    Speech.instance.useFolder('', {});
    server.status = 500;
    final again = make();
    await again.load();
    expect(again.state, VoiceDownload.done);
    expect(Speech.instance.clips, hasLength(3));
  });

  test('a download that is cut off goes on where it stopped', () async {
    final v = make();
    await v.load();
    server.cutAfter = 50;
    await v.start();
    expect(v.state, VoiceDownload.failed);
    expect(v.problem, contains('internet'));
    expect(v.doneBytes, 50);
    expect(Settings.instance.voiceDownload, isTrue, reason: 'it was not turned off');
    // Also after the app was closed: it starts by itself.
    final later = make();
    await later.load();
    await pumpEventQueue(times: 200);
    while (later.state == VoiceDownload.running) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(later.state, VoiceDownload.done);
    expect(server.asked, ['voice-01-a.bin 0', 'voice-01-a.bin 50', 'voice-02-b.bin 0']);
    expect(Speech.instance.clips, hasLength(3));
  });

  test('a server that cannot continue a download sends it from the start', () async {
    final v = make();
    await v.load();
    server.cutAfter = 50;
    await v.start();
    server.ranges = false;
    await v.start();
    expect(v.state, VoiceDownload.done);
    expect(File('${dir.path}/voice/py-ma1.mp3').readAsBytesSync(), List.filled(30, 1));
  });

  test('a damaged pack is thrown away and downloaded again', () async {
    final v = make();
    await v.load();
    server.files['voice-01-a.bin'] = Uint8List.fromList([...packs['voice-01-a.bin']!]..last ^= 1);
    await v.start();
    expect(v.state, VoiceDownload.failed);
    expect(v.problem, contains('damaged'));
    expect(Speech.instance.clips, isEmpty);
    server.files.addAll(packs);
    await v.start();
    expect(v.state, VoiceDownload.done);
  });

  test('the first packs are used while later ones are missing', () async {
    final v = make();
    await v.load();
    server.files.remove('voice-02-b.bin');
    await v.start();
    expect(v.state, VoiceDownload.failed);
    expect(v.problem, contains("can't be reached"));
    expect(Speech.instance.clips, {'py-ma1', 'n-aa'});
    expect(v.any, isTrue);
  });

  test('stopping keeps what is here, and deleting frees the space', () async {
    final v = make();
    await v.load();
    v.addListener(() {
      if (Speech.instance.clips.isNotEmpty && v.state == VoiceDownload.running) v.stop();
    });
    await v.start();
    expect(v.state, VoiceDownload.waiting);
    expect(Settings.instance.voiceDownload, isFalse);
    expect(Speech.instance.clips, {'py-ma1', 'n-aa'});
    await v.remove();
    expect(Speech.instance.clips, isEmpty);
    expect(Directory('${dir.path}/voice').listSync(), isEmpty);
    expect(v.state, VoiceDownload.waiting);
  });

  test('an update of the app offers only the new recordings', () async {
    final v = make();
    await v.load();
    await v.start();
    packs['voice-03-c.bin'] = _pack({'ffffffffffff': List.filled(12, 4)});
    server.files.addAll(packs);
    final updated = make();
    await updated.load();
    expect(updated.state, VoiceDownload.waiting, reason: 'it asks first');
    expect(updated.missingBytes, packs['voice-03-c.bin']!.length);
    server.asked.clear();
    await updated.start();
    expect(server.asked, ['voice-03-c.bin 0']);
    expect(Speech.instance.clips, hasLength(4));
  });

  test('the packs of the app hold every recording that is used', () {
    final listed = <String>[
      for (final f in Directory('tool/voice_packs').listSync().whereType<File>())
        ...f.readAsLinesSync().where((l) => l.isNotEmpty),
    ];
    final index = File('assets/voice/index.txt').readAsLinesSync().where((l) => l.isNotEmpty).toSet();
    expect(listed.toSet(), hasLength(listed.length), reason: 'a recording is in two packs');
    expect(listed.toSet(), index, reason: 'run python3 tool/make_voice_packs.py');
    final manifest = VoicePack.fromManifest(File('assets/voice_packs.json').readAsStringSync());
    expect(manifest, isNotEmpty);
    expect(manifest.map((p) => p.file).toSet(), hasLength(manifest.length));
  });

  testWidgets('the banner offers the download and can be put off', (tester) async {
    late VoicePacks v;
    await tester.runAsync(() async {
      v = make();
      await v.load();
    });
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: VoiceBanner(packs: v))));
    expect(find.text('Get the natural voice'), findsOneWidget);
    await tester.runAsync(v.start);
    await tester.pump();
    expect(find.byType(Card), findsNothing, reason: 'nothing left to offer');
    await tester.runAsync(v.remove);
    await tester.pump();
    await tester.tap(find.text('NOT NOW'));
    await tester.pump();
    expect(find.byType(Card), findsNothing);
    // Settings still offers it.
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: VoiceDownloadPanel(packs: v))));
    expect(find.text('DOWNLOAD'), findsOneWidget);
  });
}
