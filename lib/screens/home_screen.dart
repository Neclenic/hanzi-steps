import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/course.dart';
import '../data/exam.dart';
import '../data/geography/modules.dart';
import '../logic/daily_challenge.dart';
import '../logic/daily_review.dart';
import '../logic/device.dart';
import '../logic/exam.dart';
import '../logic/exercises.dart';
import '../logic/geography.dart';
import '../logic/progress.dart';
import '../logic/settings.dart';
import '../logic/speech.dart';
import '../logic/version.dart';
import '../logic/voice_packs.dart';
import '../logic/weekly_report.dart';
import '../widgets/anim.dart';
import '../widgets/home_cards.dart';
import '../widgets/shortcuts.dart';
import '../widgets/voice_download.dart';
import 'course_tracks.dart';
import 'daily_review_screen.dart';
import 'dialogue_screen.dart';
import 'dictation_screen.dart';
import 'exam_screen.dart';
import 'games_screen.dart';
import 'geography_screen.dart';
import 'home_tabs.dart';
import 'idioms_screen.dart';
import 'lesson_screen.dart';
import 'look_alikes_screen.dart';
import 'measure_words_screen.dart';
import 'memory_writing_screen.dart';
import 'numbers_screen.dart';
import 'placement_screen.dart';
import 'settings_screen.dart';
import 'stories_screen.dart';
import 'textbook_screen.dart';
import 'tone_pairs_screen.dart';
import 'typing_screen.dart';
import 'weekly_report_screen.dart';
import 'word_search_screen.dart';

/// The tabs of the main screen.
enum HomeTab {
  learn('Learn', '学', Icons.school_outlined, Icons.school),
  practice('Practice', '练', Icons.fitness_center_outlined, Icons.fitness_center),
  read('Read', '读', Icons.menu_book_outlined, Icons.menu_book),
  me('Me', '我', Icons.person_outline, Icons.person);

  final String english;
  final String hanzi;
  final IconData icon;
  final IconData selectedIcon;
  const HomeTab(this.english, this.hanzi, this.icon, this.selectedIcon);

  String get label => '$english $hanzi';
}

/// The main screen: four tabs (Learn, Practice, Read, Me), switched with a bar at the bottom on
/// phones and a rail on the left on wider screens.
class HomeScreen extends StatefulWidget {
  final Progress progress;
  const HomeScreen({super.key, required this.progress});

  /// Wider than this, the tabs are a rail on the left instead of a bar at the bottom.
  static const railWidth = 840.0;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  HomeTab _tab = HomeTab.learn;

  Progress get progress => widget.progress;

  void _push(Widget screen) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

  /// Opens the activity that today's challenge is about.
  void _openChallenge(ChallengeGo go) {
    final p = progress;
    final screen = switch (go) {
      ChallengeGo.lesson => const HskTrack().next(p)?.screen(),
      ChallengeGo.dialogue => DialoguesScreen(progress: p),
      ChallengeGo.story => StoriesScreen(progress: p),
      ChallengeGo.textbook => TextbookScreen(progress: p),
      ChallengeGo.tonePairs => TonePairsScreen(progress: p),
      ChallengeGo.numbers => NumbersScreen(progress: p),
      ChallengeGo.lookAlikes => LookAlikesScreen(progress: p),
      ChallengeGo.dictation => DictationScreen(progress: p),
      ChallengeGo.typing => TypingScreen(progress: p),
      ChallengeGo.measures => MeasureWordsScreen(progress: p),
      ChallengeGo.memory => MemoryWritingScreen(progress: p),
      ChallengeGo.idioms => IdiomsScreen(progress: p),
      ChallengeGo.games => GamesScreen(progress: p),
      ChallengeGo.none => null,
    };
    if (screen != null) _push(screen);
  }

  Widget _body(HomeTab tab) => switch (tab) {
        HomeTab.learn => _LearnTab(progress: progress, onChallenge: _openChallenge),
        HomeTab.practice => PracticeTab(progress: progress),
        HomeTab.read => ReadTab(progress: progress),
        HomeTab.me => MeTab(progress: progress),
      };

  /// The keyboard shortcuts of the home screen (listed in lib/widgets/shortcuts.dart).
  Widget _keys(Widget child) => CallbackShortcuts(
        bindings: {
          for (final (i, key) in const [
            LogicalKeyboardKey.digit1, LogicalKeyboardKey.digit2, LogicalKeyboardKey.digit3, LogicalKeyboardKey.digit4, //
          ].indexed)
            ctrl(key): () => setState(() => _tab = HomeTab.values[i]),
          ctrl(LogicalKeyboardKey.keyD): () => _push(DailyReviewScreen(progress: progress)),
          ctrl(LogicalKeyboardKey.comma): () => _push(SettingsScreen(progress: progress)),
          const SingleActivator(LogicalKeyboardKey.f1): () => showShortcuts(context),
        },
        child: Focus(autofocus: true, skipTraversal: true, child: child),
      );

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= HomeScreen.railWidth;
    // Every tab stays built, so each keeps its scroll position when you come back to it.
    final pages = IndexedStack(
      index: _tab.index,
      children: [for (final t in HomeTab.values) _body(t)],
    );
    return PopScope(
      // Back on Android goes to Learn first, then leaves the app.
      canPop: _tab == HomeTab.learn,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _tab = HomeTab.learn);
      },
      child: _keys(ListenableBuilder(
        listenable: progress,
        builder: (context, _) => Scaffold(
          appBar: AppBar(
            title: Text(wide ? 'Hanzi Steps 汉字' : (_tab == HomeTab.learn ? 'Hanzi Steps' : _tab.label),
                style: const TextStyle(fontWeight: FontWeight.bold)),
            titleSpacing: wide ? null : 12,
            actions: [
              _Stat(icon: Icons.local_fire_department, color: Colors.orange, value: progress.streak, tip: 'Day streak'),
              _Stat(icon: Icons.bolt, color: Colors.amber.shade700, value: progress.xp, tip: 'Total XP'),
              IconButton(
                icon: const Icon(Icons.search),
                tooltip: 'Word search',
                onPressed: () => _push(WordSearchScreen(progress: progress)),
              ),
              IconButton(
                icon: const Icon(Icons.settings),
                tooltip: 'Settings',
                onPressed: () => _push(SettingsScreen(progress: progress)),
              ),
              if (wide) const SizedBox(width: 8),
            ],
          ),
          floatingActionButton: _tab == HomeTab.learn || _tab == HomeTab.practice
              ? _ReviewButton(
                  progress: progress,
                  onReview: () => _push(DailyReviewScreen(progress: progress)),
                  onPractice: (l) => _push(LessonScreen(lesson: l, progress: progress)),
                )
              : null,
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: _tab.index,
                  onDestinationSelected: (i) => setState(() => _tab = HomeTab.values[i]),
                  destinations: [
                    for (final t in HomeTab.values)
                      NavigationDestination(
                        key: ValueKey('tab-${t.name}'),
                        icon: Icon(t.icon),
                        selectedIcon: Icon(t.selectedIcon),
                        label: t.label,
                      ),
                  ],
                ),
          body: wide
              ? Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  NavigationRail(
                    selectedIndex: _tab.index,
                    onDestinationSelected: (i) => setState(() => _tab = HomeTab.values[i]),
                    labelType: NavigationRailLabelType.all,
                    groupAlignment: -0.85,
                    destinations: [
                      for (final t in HomeTab.values)
                        NavigationRailDestination(
                          icon: Icon(t.icon),
                          selectedIcon: Icon(t.selectedIcon),
                          label: Text(t.label, key: ValueKey('tab-${t.name}')),
                        ),
                    ],
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: pages),
                ])
              : pages,
        ),
      )),
    );
  }
}

/// Learn 学: today's goal and challenge, Continue in the active course, all your courses, level tests.
class _LearnTab extends StatelessWidget {
  final Progress progress;
  final ValueChanged<ChallengeGo> onChallenge;
  const _LearnTab({required this.progress, required this.onChallenge});

  void _push(BuildContext context, Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([progress, Settings.instance]),
        builder: (context, _) {
          final level = Settings.instance.level;
          final geoPlacesLearned = geoPlaces.where((p) => progress.geoLearned(geoPlaceItem(p.id))).length;
          return TabPage(maxWidth: 760, children: [
            if (voicesAreDownloaded) const VoiceBanner(),
            const _NoVoiceBanner(),
            const _UpdateBanner(),
            if (!progress.placementSeen && progress.completed.isEmpty)
              FadeSlideIn(
                  child: _PlacementCard(progress: progress, onOpen: () => _push(context, PlacementScreen(progress: progress)))),
            if (reportDue(progress))
              FadeSlideIn(child: _ReportCard(onOpen: () => _push(context, WeeklyReportScreen(progress: progress)))),
            FadeSlideIn(child: _TodayStrip(progress: progress, onChallenge: onChallenge)),
            FadeSlideIn(delay: const Duration(milliseconds: 40), child: _ContinueCard(progress: progress)),
            const SectionHeader('My courses', hanzi: '我的课程'),
            FadeSlideIn(
              delay: const Duration(milliseconds: 80),
              child: ActivityGrid(minTileWidth: 300, tiles: [
                for (final t in courseTracks)
                  _CourseTile(
                    badge: t.badge,
                    color: t.color,
                    title: t.title,
                    hanzi: t.hanzi,
                    about: t.about,
                    status: t.hasLessons ? '${t.done(progress)} of ${t.total(progress)} lessons' : 'Coming soon',
                    value: t.total(progress) == 0 ? 0 : t.done(progress) / t.total(progress),
                    active: t.id == activeTrack().id,
                    onTap: () => _push(context, t.page(progress)),
                  ),
                _CourseTile(
                  badge: '地理',
                  color: const Color(0xFF0F766E),
                  title: 'Geography of China',
                  hanzi: '中国地理',
                  about: 'Map, provinces, rivers · answer in Chinese',
                  status: '$geoPlacesLearned of ${geoPlaces.length} places learned',
                  value: geoPlacesLearned / geoPlaces.length,
                  onTap: () => _push(context, GeographyScreen(progress: progress)),
                ),
              ]),
            ),
            const SectionHeader('Check your level', hanzi: '测试'),
            ActivityGrid(tiles: [
              if (examSets.containsKey(level))
                ActivityTile(
                  icon: Icons.timer_outlined,
                  color: const Color(0xFFD7263D),
                  title: 'Mini exam',
                  subtitle: progress.bestExamFor(level) == null
                      ? 'HSK $level style test'
                      : 'HSK $level best: ${progress.bestExamFor(level)} / ${examMaxFor(level)}',
                  onTap: () => _push(context, ExamIntroScreen(progress: progress, level: level)),
                ),
              ActivityTile(
                icon: Icons.explore_outlined,
                color: const Color(0xFF6D4C41),
                title: 'Placement test',
                subtitle: 'Skip what you already know',
                onTap: () => _push(context, PlacementScreen(progress: progress)),
              ),
            ]),
          ]);
        },
      );
}

/// Today in one card: the daily goal (tap to change it) and the daily challenge.
class _TodayStrip extends StatelessWidget {
  final Progress progress;
  final ValueChanged<ChallengeGo> onChallenge;
  const _TodayStrip({required this.progress, required this.onChallenge});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final goal = progress.dailyGoal, today = progress.xpToday;
    final met = today >= goal;
    final color = met ? const Color(0xFF2E9E5B) : Colors.amber.shade700;
    final goalPart = InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => showGoalSheet(context, progress),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          AnimatedRing(
            value: goal == 0 ? 1 : today / goal,
            color: color,
            size: 52,
            stroke: 6,
            child: met
                ? const Icon(Icons.check_rounded, size: 26, color: Color(0xFF2E9E5B))
                : Text('$today', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(met ? 'Daily goal reached! 🎉' : 'Daily goal: $goal XP',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            Text(met ? 'Streak safe for today' : '${goal - today} XP to go',
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
          ]),
        ]),
      ),
    );
    final challenge = ChallengeCard(progress: progress, onGo: onChallenge, bare: true);
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
        child: LayoutBuilder(
          builder: (context, c) => c.maxWidth >= 560
              ? IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Center(child: goalPart),
                    const VerticalDivider(width: 24),
                    Expanded(child: Center(child: challenge)),
                  ]),
                )
              : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Align(alignment: Alignment.centerLeft, child: goalPart),
                  const Divider(height: 16),
                  challenge,
                ]),
        ),
      ),
    );
  }
}

/// The big card: the next lesson in the active course, with a switch between courses.
class _ContinueCard extends StatelessWidget {
  final Progress progress;
  const _ContinueCard({required this.progress});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final track = activeTrack();
    final step = track.next(progress);
    final total = track.total(progress), done = track.done(progress);
    final withLessons = courseTracks.where((t) => t.hasLessons).toList();
    void open(Widget w) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));
    return Card(
      margin: const EdgeInsets.only(top: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [track.color, Color.lerp(track.color, Colors.black, 0.25)!]),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('CONTINUE · ${track.title.toUpperCase()}',
                style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 4),
            Text(step?.title ?? 'Every lesson done! 太棒了!',
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            if (step != null && step.detail.isNotEmpty)
              Text(step.detail, style: const TextStyle(color: Colors.white70, fontSize: 15)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : done / total,
                    minHeight: 8,
                    color: Colors.white,
                    backgroundColor: Colors.white24,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text('$done / $total', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: track.color,
                  minimumSize: const Size(160, 48),
                ),
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(step == null ? 'OPEN' : 'CONTINUE',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                onPressed: () => open(step == null ? track.page(progress) : step.screen()),
              ),
              const SizedBox(width: 8),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                onPressed: () => open(track.page(progress)),
                child: const Text('All lessons'),
              ),
            ]),
          ]),
        ),
        if (withLessons.length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
            child: Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text('Studying:', style: TextStyle(color: scheme.onSurfaceVariant)),
              for (final t in withLessons)
                ChoiceChip(
                  label: Text(t.title),
                  selected: t.id == track.id,
                  onSelected: (_) => Settings.instance.activeTrack = t.id,
                ),
            ]),
          ),
      ]),
    );
  }
}

/// A course under My courses: badge, name, progress, and whether it is the one you are studying.
class _CourseTile extends StatelessWidget {
  final String badge;
  final Color color;
  final String title;
  final String hanzi;
  final String about;
  final String status;
  final double value;
  final bool active;
  final VoidCallback onTap;
  const _CourseTile({
    required this.badge,
    required this.color,
    required this.title,
    required this.hanzi,
    required this.about,
    required this.status,
    required this.value,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PressBounce(
      child: Card(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: active ? BorderSide(color: color, width: 2) : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
                child: Text(badge,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Flexible(
                      child: Text(title,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    ),
                    if (active) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
                        child: const Text('STUDYING',
                            style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ]),
                  Text(hanzi, style: TextStyle(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  Text(about, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant), maxLines: 2),
                  const SizedBox(height: 8),
                  AnimatedBar(value: value),
                  const SizedBox(height: 4),
                  Text(status, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Once a week: your weekly report is ready.
class _ReportCard extends StatelessWidget {
  final VoidCallback onOpen;
  const _ReportCard({required this.onOpen});

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(top: 8),
        color: Theme.of(context).colorScheme.tertiaryContainer,
        child: ListTile(
          leading: const Text('📊', style: TextStyle(fontSize: 28)),
          title: const Text('Your weekly report is ready'),
          subtitle: const Text('Words learned, time spent and your weakest tone'),
          trailing: TextButton(onPressed: onOpen, child: const Text('OPEN')),
          onTap: onOpen,
        ),
      );
}

/// Shown when a newer version is on GitHub.
class _UpdateBanner extends StatelessWidget {
  const _UpdateBanner();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: UpdateChecker.instance,
        builder: (context, _) {
          final u = UpdateChecker.instance.available;
          if (u == null) return const SizedBox.shrink();
          return Card(
            margin: const EdgeInsets.only(top: 8),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
              child: Row(children: [
                const Text('🎁', style: TextStyle(fontSize: 26)),
                const SizedBox(width: 12),
                Expanded(child: Text('Hanzi Steps ${u.version} is out! You have $appVersion.')),
                FilledButton(onPressed: () => launchUrl(Uri.parse(u.url)), child: const Text('GET IT')),
                IconButton(tooltip: 'Not now', icon: const Icon(Icons.close), onPressed: UpdateChecker.instance.dismiss),
              ]),
            ),
          );
        },
      );
}

class _PlacementCard extends StatelessWidget {
  final Progress progress;
  final VoidCallback onOpen;
  const _PlacementCard({required this.progress, required this.onOpen});

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(top: 8),
        color: Theme.of(context).colorScheme.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
          child: Row(children: [
            const Text('🧭', style: TextStyle(fontSize: 28)),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('Already know some Chinese? Take a short placement test and skip the lessons you know.'),
            ),
            TextButton(onPressed: onOpen, child: const Text('TAKE IT')),
            IconButton(
              tooltip: 'No thanks',
              icon: const Icon(Icons.close),
              onPressed: progress.setPlacementSeen,
            ),
          ]),
        ),
      );
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final int value;
  final String tip;
  const _Stat({required this.icon, required this.color, required this.value, required this.tip});

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tip,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: MediaQuery.sizeOf(context).width < 400 ? 4 : 8),
          child: Row(children: [
            Icon(icon, color: color),
            const SizedBox(width: 4),
            AnimatedCount(value: value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ]),
        ),
      );
}

/// Shown only when no Chinese voice was found, with how to add one.
class _NoVoiceBanner extends StatelessWidget {
  const _NoVoiceBanner();

  static const _phoneHelp =
      'Android: Settings → System → Languages → Text-to-speech output → Speech Services by Google → '
      'Install voice data → Chinese (China). The names differ a little from phone to phone.\n\n'
      'iPhone: Settings → Accessibility → Spoken Content → Voices → Chinese → Chinese (China mainland). '
      'Then restart the app.';
  static const _computerHelp =
      'Windows: Settings → Time & language → Speech → Manage voices → Add voices → '
      'choose "Chinese (Simplified, China)". Then restart the app.\n\n'
      'Mac: System Settings → Accessibility → Spoken Content → System voice → Manage Voices → '
      'Chinese (China mainland), download a voice such as Tingting. Then restart the app.';

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: Speech.instance.available,
        builder: (context, ok, _) => ok
            ? const SizedBox.shrink()
            : Card(
                margin: const EdgeInsets.only(top: 8),
                child: ListTile(
                  leading: const Icon(Icons.volume_off),
                  title: const Text('Sound is off: no Chinese voice found'),
                  subtitle: const Text('Lessons still work, but you won\'t hear the words. Tap to see how to add a voice.'),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('Add a Chinese voice'),
                      content: Text(onPhone ? _phoneHelp : _computerHelp),
                      actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
                    ),
                  ),
                ),
              ),
      );
}

/// One button for everything that is due today: words, textbook characters and geography. When
/// nothing is due, it practises words from finished lessons, trickiest first.
class _ReviewButton extends StatelessWidget {
  final Progress progress;
  final VoidCallback onReview;
  final ValueChanged<Lesson> onPractice;
  const _ReviewButton({required this.progress, required this.onReview, required this.onPractice});

  @override
  Widget build(BuildContext context) {
    final due = dueCount(progress);
    if (due == 0 && progress.wordsToPractice().length < 2) {
      return const SizedBox.shrink(); // finish a word lesson first
    }
    return FloatingActionButton.extended(
      onPressed: due > 0 ? onReview : () => onPractice(practiceLesson(progress.wordsToPractice())),
      icon: Icon(due > 0 ? Icons.replay : Icons.fitness_center),
      label: Text(due > 0 ? 'Daily review ($due)' : 'Practice'),
      tooltip: due > 0
          ? 'Words, textbook characters and geography that you would soon forget'
          : 'Nothing is due. Practise the words you find hardest',
    );
  }
}

