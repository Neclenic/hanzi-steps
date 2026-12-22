import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The learner's choices from the Settings screen, saved between runs.
class Settings extends ChangeNotifier {
  Settings._();
  static final Settings instance = Settings._();

  SharedPreferences? _prefs;

  Future<void> load() async => _prefs = await SharedPreferences.getInstance();

  /// Show pinyin under characters in questions. Turning it off is good reading practice.
  /// (New-word cards always show pinyin.)
  bool get showPinyin => _prefs?.getBool('showPinyin') ?? true;
  set showPinyin(bool v) {
    _prefs?.setBool('showPinyin', v);
    notifyListeners();
  }

  /// Speech speed: 0 = slow, 1 = normal.
  int get speechSpeed => _prefs?.getInt('speechSpeed') ?? 0;
  set speechSpeed(int v) {
    _prefs?.setInt('speechSpeed', v);
    notifyListeners();
  }

  /// The id of the course track the Continue card follows (see lib/screens/course_tracks.dart).
  String get activeTrack => _prefs?.getString('activeTrack') ?? 'hsk';
  set activeTrack(String v) {
    _prefs?.setString('activeTrack', v);
    notifyListeners();
  }

  /// Geography: show the pinyin of the answer as a hint before answering.
  bool get geoPinyinHint => _prefs?.getBool('geoPinyinHint') ?? false;
  set geoPinyinHint(bool v) {
    _prefs?.setBool('geoPinyinHint', v);
    notifyListeners();
  }

  /// Geography: show the English name of the place on the map as a hint.
  bool get geoEnglishHint => _prefs?.getBool('geoEnglishHint') ?? false;
  set geoEnglishHint(bool v) {
    _prefs?.setBool('geoEnglishHint', v);
    notifyListeners();
  }

  /// Geography: answer by handwriting (true) or with the keyboard (false). Remembered between questions.
  bool get geoHandwriting => _prefs?.getBool('geoHandwriting') ?? false;
  set geoHandwriting(bool v) {
    _prefs?.setBool('geoHandwriting', v);
    notifyListeners();
  }

  /// Daily review: flip cards you rate yourself (true) or questions with answers to pick from (false).
  bool get reviewFlip => _prefs?.getBool('reviewFlip') ?? false;
  set reviewFlip(bool v) {
    _prefs?.setBool('reviewFlip', v);
    notifyListeners();
  }

  /// Use the natural recorded voice where there is a recording (otherwise the computer's voice).
  bool get naturalVoice => _prefs?.getBool('naturalVoice') ?? true;
  set naturalVoice(bool v) {
    _prefs?.setBool('naturalVoice', v);
    notifyListeners();
  }

  /// Which course the home screen shows: HSK 1, 2 or 3.
  int get level => _prefs?.getInt('level') ?? 1;
  set level(int v) {
    _prefs?.setInt('level', v);
    notifyListeners();
  }

  /// The HSK level the reader compares your own texts with. Follows the course until it is changed.
  int get readerLevel => _prefs?.getInt('readerLevel') ?? level;
  set readerLevel(int v) {
    _prefs?.setInt('readerLevel', v);
    notifyListeners();
  }

  /// Pinyin in the reader: 0 = none, 1 = over words you don't know yet, 2 = over every word.
  int get readerPinyin => _prefs?.getInt('readerPinyin') ?? 1;
  set readerPinyin(int v) {
    _prefs?.setInt('readerPinyin', v);
    notifyListeners();
  }

  /// Daily reminder on or off, and its time.
  bool get reminderOn => _prefs?.getBool('reminderOn') ?? false;
  set reminderOn(bool v) {
    _prefs?.setBool('reminderOn', v);
    notifyListeners();
  }

  int get reminderHour => _prefs?.getInt('reminderHour') ?? 19;
  int get reminderMinute => _prefs?.getInt('reminderMinute') ?? 0;
  void setReminderTime(int hour, int minute) {
    _prefs?.setInt('reminderHour', hour);
    _prefs?.setInt('reminderMinute', minute);
    notifyListeners();
  }

  /// Light or dark colours: 0 = follow the computer, 1 = always light, 2 = always dark.
  int get themeChoice => _prefs?.getInt('themeChoice') ?? 0;
  set themeChoice(int v) {
    _prefs?.setInt('themeChoice', v);
    notifyListeners();
  }

  /// Phones: the voices are being downloaded, also after the app was closed in between.
  bool get voiceDownload => _prefs?.getBool('voiceDownload') ?? false;
  set voiceDownload(bool v) => _prefs?.setBool('voiceDownload', v);

  /// Phones: the voices that were offered and turned down (Settings still offers them).
  String get voicesTurnedDown => _prefs?.getString('voicesTurnedDown') ?? '';
  set voicesTurnedDown(String v) {
    _prefs?.setString('voicesTurnedDown', v);
    notifyListeners();
  }

  /// Look on GitHub once a day for a newer version of the app.
  bool get updateCheck => _prefs?.getBool('updateCheck') ?? true;
  set updateCheck(bool v) {
    _prefs?.setBool('updateCheck', v);
    notifyListeners();
  }
}
