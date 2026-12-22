import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'logic/components.dart';
import 'logic/dictionary.dart';
import 'logic/progress.dart';
import 'logic/reminders.dart';
import 'logic/settings.dart';
import 'logic/speech.dart';
import 'logic/version.dart';
import 'logic/voice_packs.dart';
import 'logic/weekly_report.dart';
import 'screens/home_screen.dart';
import 'widgets/badge_watcher.dart';
import 'widgets/word_sheet.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final Progress progress;
  try {
    progress = await Progress.load();
  } catch (e) {
    runApp(ProgressProblem(error: e));
    return;
  }
  await Settings.instance.load();
  // Look for a Chinese voice, but never let that hold up the app for long.
  await Speech.instance.init().timeout(const Duration(seconds: 3), onTimeout: () {});
  // Phones download the recordings of the natural voice.
  if (voicesAreDownloaded) VoicePacks.instance.load().ignore();
  // Set this week's reminders, and skip today's once the goal is reached.
  progress.onGoalChanged = () => refreshReminders(progress);
  refreshReminders(progress);
  // Shows a note when a badge is earned.
  final navigator = GlobalKey<NavigatorState>();
  BadgeWatcher(progress, navigator).start();
  // Counts minutes in the app for the weekly report.
  TimeTracker(progress).start();
  // The dictionary and the parts of characters for the word popup, in the background.
  Dictionary.instance.load().ignore();
  Components.instance.load().ignore();
  LicenseRegistry.addLicense(dataLicences);
  // Looks for a newer version on GitHub (once a day, in the background).
  UpdateChecker.instance.check(progress);
  runApp(HanziStepsApp(progress: progress, navigatorKey: navigator));
}

/// The licences of the data the app comes with, for Settings → Licences.
Stream<LicenseEntry> dataLicences() async* {
  Future<String> file(String name) => rootBundle.loadString('assets/licences/$name', cache: false);
  yield const LicenseEntryWithLineBreaks(['CC-CEDICT (dictionary)'],
      'CC-CEDICT, https://cc-cedict.org, is licensed under Creative Commons Attribution-ShareAlike 4.0 '
      '(https://creativecommons.org/licenses/by-sa/4.0/). Changed for this app: pinyin with tone marks, entries sorted.');
  yield LicenseEntryWithLineBreaks(
      const ['Make Me a Hanzi (parts of characters)'],
      'Made from dictionary.txt of https://github.com/skishore/makemeahanzi, which is derived from Unihan and CJKlib. '
      'You can get the file used here and the script that makes it from the source code of this app.\n\n'
      '${await file('LGPL-3.txt')}\n\n${await file('GPL-3.txt')}');
  yield LicenseEntryWithLineBreaks(const ['Make Me a Hanzi (stroke order)'],
      'Made from graphics.txt of https://github.com/skishore/makemeahanzi.\n\n${await file('ARPHICPL.TXT')}');
}

/// Fonts for Chinese characters, in order of preference. Without these, a computer set to another
/// language may borrow a Japanese font, which draws some characters (喝, 啡, 说…) differently from
/// the Simplified Chinese forms learners need. One of these is on every Windows PC and Mac.
const chineseFonts = [
  'Microsoft YaHei', // Windows
  'Microsoft YaHei UI',
  'PingFang SC', // Mac
  'Hiragino Sans GB',
  'Noto Sans CJK SC', // Linux and others
  'Noto Sans SC',
  'Source Han Sans SC',
  'WenQuanYi Micro Hei',
];

/// Shown instead of the app when the saved progress can't be opened, so nothing is overwritten.
class ProgressProblem extends StatelessWidget {
  final Object error;
  const ProgressProblem({super.key, required this.error});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Hanzi Steps',
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text("Your saved progress couldn't be opened",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  const Text('Nothing has been deleted. Close every Hanzi Steps window and open the app again. '
                      'If this message comes back, restart the computer, then report the text below on GitHub.'),
                  const SizedBox(height: 16),
                  SelectableText('$error', style: const TextStyle(fontSize: 13)),
                ]),
              ),
            ),
          ),
        ),
      );
}

class HanziStepsApp extends StatelessWidget {
  final Progress progress;
  final GlobalKey<NavigatorState>? navigatorKey;
  const HanziStepsApp({super.key, required this.progress, this.navigatorKey});

  @override
  Widget build(BuildContext context) {
    ThemeData theme(Brightness b) => ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD7263D), brightness: b),
          useMaterial3: true,
          // Latin text keeps the system font; Chinese characters use a Simplified Chinese font.
          fontFamilyFallback: chineseFonts,
          // Screens slide and fade into each other.
          pageTransitionsTheme: const PageTransitionsTheme(builders: {
            TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
            TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
            TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
            TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          }),
        );
    // Rebuilds when the light/dark choice changes in Settings.
    return ListenableBuilder(
      listenable: Settings.instance,
      builder: (context, _) => MaterialApp(
        title: 'Hanzi Steps',
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        theme: theme(Brightness.light),
        darkTheme: theme(Brightness.dark),
        themeMode: const [ThemeMode.system, ThemeMode.light, ThemeMode.dark][Settings.instance.themeChoice.clamp(0, 2)],
        // Any Chinese text in the app can open the word popup.
        builder: (context, child) => ProgressScope(progress: progress, child: child!),
        home: HomeScreen(progress: progress),
      ),
    );
  }
}
