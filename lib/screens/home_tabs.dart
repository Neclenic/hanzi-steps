import 'package:flutter/material.dart';

import '../data/culture.dart';
import '../data/dialogues.dart';
import '../data/grammar.dart';
import '../data/idioms.dart';
import '../data/listening.dart';
import '../data/look_alikes.dart';
import '../data/radicals.dart';
import '../data/reading.dart';
import '../data/stories.dart';
import '../data/synonyms.dart';
import '../data/topics.dart';
import '../logic/badges.dart';
import '../logic/progress.dart';
import '../widgets/home_cards.dart';
import '../widgets/panda.dart';
import 'culture_screen.dart';
import 'dialogue_screen.dart';
import 'dictation_screen.dart';
import 'games_screen.dart';
import 'grammar_screen.dart';
import 'idioms_screen.dart';
import 'listening_screen.dart';
import 'look_alikes_screen.dart';
import 'measure_words_screen.dart';
import 'memory_writing_screen.dart';
import 'my_texts_screen.dart';
import 'my_words_screen.dart';
import 'numbers_screen.dart';
import 'pinyin_chart_screen.dart';
import 'radicals_screen.dart';
import 'reading_screen.dart';
import 'settings_screen.dart';
import 'shadowing_screen.dart';
import 'speaking_screen.dart';
import 'stats_screen.dart';
import 'stories_screen.dart';
import 'survival_screen.dart';
import 'synonyms_screen.dart';
import 'tone_pairs_screen.dart';
import 'topics_screen.dart';
import 'typing_screen.dart';
import 'weekly_report_screen.dart';
import 'word_search_screen.dart';
import 'writing_screen.dart';

void _push(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

/// A tab's content: scrolls, centred, never wider than [maxWidth].
class TabPage extends StatelessWidget {
  final List<Widget> children;
  final double maxWidth;
  const TabPage({super.key, required this.children, this.maxWidth = 960});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 96), children: children),
    ),
  );
}

/// Practice 练: drills grouped by skill.
class PracticeTab extends StatelessWidget {
  final Progress progress;
  const PracticeTab({super.key, required this.progress});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: progress,
    builder: (context, _) => TabPage(
      children: [
        SectionHeader('Tones & pinyin', hanzi: '声调·拼音', note: 'Hear and say the tones; type what you hear.'),
        ActivityGrid(
          tiles: [
            ActivityTile(
              icon: Icons.graphic_eq,
              color: const Color(0xFFE4572E),
              title: 'Tone pairs',
              subtitle: 'The 20 tone combinations',
              onTap: () => _push(context, TonePairsScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.grid_on,
              color: const Color(0xFF5E35B1),
              title: 'Pinyin chart',
              subtitle: 'Every syllable, all four tones',
              onTap: () => _push(context, PinyinChartScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.keyboard_alt_outlined,
              color: const Color(0xFF00897B),
              title: 'Type pinyin',
              subtitle: 'Hear a word, type it',
              onTap: () => _push(context, TypingScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.hearing,
              color: const Color(0xFF1565C0),
              title: 'Dictation',
              subtitle: 'Hear a sentence, build it',
              onTap: () => _push(context, DictationScreen(progress: progress)),
            ),
          ],
        ),
        SectionHeader('Listening & speaking', hanzi: '听说', note: 'Real-speed listening and speaking with tone checks.'),
        ActivityGrid(
          tiles: [
            ActivityTile(
              icon: Icons.headphones,
              color: const Color(0xFF0D47A1),
              title: 'Listening',
              subtitle: '${progress.listenDone.length} of ${listenClips.length} · real speed',
              onTap: () => _push(context, ListeningScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.mic,
              color: const Color(0xFF3BB273),
              title: 'Speaking',
              subtitle: 'Say it, check your tones',
              onTap: () => _push(context, SpeakingScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.record_voice_over,
              color: const Color(0xFF00695C),
              title: 'Shadowing',
              subtitle: 'Repeat right after Xiaoxiao',
              onTap: () => _push(context, ShadowingScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.campaign_outlined,
              color: const Color(0xFF8E24AA),
              title: 'Speak on a topic',
              subtitle:
                  '${speakTopics.where((t) => progress.count('topic_${t.id}') > 0).length} of ${speakTopics.length} · talk for a minute',
              onTap: () => _push(context, TopicsScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.luggage_outlined,
              color: const Color(0xFF00838F),
              title: 'Survival phrases',
              subtitle: 'Taxi, restaurant, hotel, help',
              onTap: () => _push(context, SurvivalScreen(progress: progress)),
            ),
          ],
        ),
        SectionHeader(
          'Characters & words',
          hanzi: '汉字·词语',
          note: 'Write, take apart and tell apart characters and words.',
        ),
        ActivityGrid(
          tiles: [
            ActivityTile(
              icon: Icons.draw,
              color: const Color(0xFF5D4037),
              title: 'Writing practice',
              subtitle: 'Trace any character from your lessons',
              onTap: () => _push(context, WritingScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.edit_note,
              color: const Color(0xFF37474F),
              title: 'From memory',
              subtitle: 'Write with no outline (默写)',
              onTap: () => _push(context, MemoryWritingScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.extension_outlined,
              color: const Color(0xFF0277BD),
              title: 'Radicals',
              subtitle: '${radicals.length} parts like 氵 口 女',
              onTap: () => _push(context, RadicalsScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.compare_arrows,
              color: const Color(0xFFAD1457),
              title: 'Look-alikes',
              subtitle: '${lookAlikeGroups.length} groups like 人 · 入',
              onTap: () => _push(context, LookAlikesScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.join_inner,
              color: const Color(0xFFEF6C00),
              title: 'Similar words',
              subtitle: '${synonymPairs.length} pairs like 以为 · 认为',
              onTap: () => _push(context, SynonymsScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.format_list_numbered,
              color: const Color(0xFF6A1B9A),
              title: 'Counting words',
              subtitle: '个 本 张 件 只 杯 and more',
              onTap: () => _push(context, MeasureWordsScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.payments_outlined,
              color: const Color(0xFF2E7D32),
              title: 'Numbers',
              subtitle: 'Prices, phones, dates, times',
              onTap: () => _push(context, NumbersScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.lightbulb_outline,
              color: const Color(0xFF8D6E63),
              title: 'Grammar',
              subtitle: '${grammarTips.length} short tips',
              onTap: () => _push(context, GrammarScreen(progress: progress)),
            ),
          ],
        ),
        SectionHeader('Play', hanzi: '游戏'),
        ActivityGrid(
          tiles: [
            ActivityTile(
              icon: Icons.sports_esports_outlined,
              color: const Color(0xFFF4A259),
              title: 'Games',
              subtitle: 'Speed match, falling characters',
              onTap: () => _push(context, GamesScreen(progress: progress)),
            ),
          ],
        ),
      ],
    ),
  );
}

/// Read 读: stories, dialogues, articles, idioms and culture.
class ReadTab extends StatelessWidget {
  final Progress progress;
  const ReadTab({super.key, required this.progress});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: progress,
    builder: (context, _) => TabPage(
      children: [
        SectionHeader('Your own texts', hanzi: '我的文章', note: 'Paste anything in Chinese and read it with help.'),
        ActivityGrid(
          tiles: [
            ActivityTile(
              icon: Icons.content_paste_go,
              color: const Color(0xFF00796B),
              title: 'My texts',
              subtitle: progress.texts.isEmpty
                  ? 'Messages, articles, class notes'
                  : '${progress.texts.length} ${progress.texts.length == 1 ? 'text' : 'texts'}',
              onTap: () => _push(context, MyTextsScreen(progress: progress)),
            ),
          ],
        ),
        SectionHeader('Stories & dialogues', hanzi: '故事·对话', note: 'Graded stories and everyday conversations.'),
        ActivityGrid(
          tiles: [
            ActivityTile(
              icon: Icons.menu_book,
              color: const Color(0xFF2E86AB),
              title: 'Stories',
              subtitle: '${progress.storiesRead.length} of ${stories.length} read',
              onTap: () => _push(context, StoriesScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.forum_outlined,
              color: const Color(0xFF7B61FF),
              title: 'Dialogues',
              subtitle: '${progress.dialoguesDone.length} of ${dialogues.length} done',
              onTap: () => _push(context, DialoguesScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.auto_stories_outlined,
              color: const Color(0xFFBF360C),
              title: 'Idiom stories',
              subtitle: '${progress.idiomsRead.length} of ${idioms.length} read · 画蛇添足',
              onTap: () => _push(context, IdiomsScreen(progress: progress)),
            ),
          ],
        ),
        SectionHeader('Articles & culture', hanzi: '文章·文化', note: 'Longer HSK 4–5 reading and notes on life in China.'),
        ActivityGrid(
          tiles: [
            ActivityTile(
              icon: Icons.newspaper,
              color: const Color(0xFF455A64),
              title: 'Reading practice',
              subtitle: '${progress.readingDone.length} of ${readingArticles.length} · HSK 4–5 articles',
              onTap: () => _push(context, ReadingScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.temple_buddhist_outlined,
              color: const Color(0xFFC62828),
              title: 'Culture',
              subtitle: '${cultureNotes.length} notes on life in China',
              onTap: () => _push(context, CultureScreen(progress: progress)),
            ),
          ],
        ),
      ],
    ),
  );
}

/// Me 我: your goal and week, your panda, stats, saved words and settings.
class MeTab extends StatelessWidget {
  final Progress progress;
  const MeTab({super.key, required this.progress});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: progress,
    builder: (context, _) => TabPage(
      maxWidth: 760,
      children: [
        GoalCard(progress: progress),
        PandaCard(progress: progress),
        SectionHeader('Your progress', hanzi: '我的进步'),
        ActivityGrid(
          tiles: [
            ActivityTile(
              icon: Icons.insights,
              color: const Color(0xFF546E7A),
              title: 'Stats & badges',
              subtitle: '${earnedBadges(progress).length} of ${badges.length} badges',
              onTap: () => _push(context, StatsScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.star_outline,
              color: const Color(0xFFF9A825),
              title: 'My words',
              subtitle: progress.myWords.isEmpty ? 'Save words with ☆' : '${progress.myWords.length} saved',
              onTap: () => _push(context, MyWordsScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.search,
              color: const Color(0xFF455A64),
              title: 'Word search',
              subtitle: 'Look up any course word',
              onTap: () => _push(context, WordSearchScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.summarize_outlined,
              color: const Color(0xFF6A1B9A),
              title: 'Weekly report',
              subtitle: 'Words, time and your weakest tone',
              onTap: () => _push(context, WeeklyReportScreen(progress: progress)),
            ),
            ActivityTile(
              icon: Icons.settings,
              color: const Color(0xFF616161),
              title: 'Settings',
              subtitle: 'Voice, colours, goal, reminders',
              onTap: () => _push(context, SettingsScreen(progress: progress)),
            ),
          ],
        ),
      ],
    ),
  );
}
