import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanzi_steps/logic/settings.dart';
import 'package:hanzi_steps/logic/speech.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Several recordings one after another: "All four" tones in the pinyin chart, and numbers, prices
/// and times, which are put together from short pieces. The real player plugin runs here; only the
/// part that belongs to the phone or computer is pretended.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const codec = StandardMethodCodec();
  final played = <String>[];

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Settings.instance.load();
    played.clear();
    var source = '';
    messenger.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global'), (_) async => null);
    messenger.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (call) async {
      final id = (call.arguments as Map)['playerId'] as String;
      final events = 'xyz.luan/audioplayers/events/$id';
      void send(Map<String, Object> event) =>
          messenger.handlePlatformMessage(events, codec.encodeSuccessEnvelope(event), (_) {});
      switch (call.method) {
        case 'create':
          messenger.setMockMethodCallHandler(MethodChannel(events), (_) async => null);
        case 'setSourceUrl':
          source = ((call.arguments as Map)['url'] as String).split('/').last;
          Future(() => send({'event': 'audio.onPrepared', 'value': true}));
        case 'resume':
          played.add(source);
          Future.delayed(const Duration(milliseconds: 20), () => send({'event': 'audio.onComplete'}));
      }
      return null;
    });
  });

  test('all four tones are played from the recordings, one after another', () async {
    final hanzi = ['八', '拔', '把', '爸'];
    Speech.instance.useFolder('/voice', {for (final h in hanzi) clipName(h)});
    await Speech.instance.sayTones([for (final (i, h) in hanzi.indexed) toneAudio(h, 'ba', i + 1)]);
    expect(played, [for (final h in hanzi) '${clipName(h)}.mp3']);
  });

  test('a price is played from its recorded pieces', () async {
    Speech.instance.useFolder('/voice', {pieceName('三十'), pieceName('五块')});
    await Speech.instance.say('三十五块');
    expect(played, ['${pieceName('三十')}.mp3', '${pieceName('五块')}.mp3']);
  });
}
