import 'package:flutter/material.dart';

import '../logic/daily_challenge.dart';
import '../logic/progress.dart';
import '../logic/settings.dart';
import '../screens/settings_screen.dart' show GoalPicker, ReminderSettings;
import 'anim.dart';

// Cards shared by the tabs of the home screen.

/// The daily goal and reminder settings, in a sheet from the bottom.
void showGoalSheet(BuildContext context, Progress progress) => showModalBottomSheet<void>(
      context: context,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Daily goal', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            GoalPicker(progress: progress),
            ReminderSettings(progress: progress),
          ]),
        ),
      ),
    );

/// Today's XP towards the daily goal, as a ring, plus the last 7 days as bars.
class GoalCard extends StatelessWidget {
  final Progress progress;
  const GoalCard({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final goal = progress.dailyGoal, today = progress.xpToday;
    final met = today >= goal;
    final week = progress.lastWeekXp;
    final most = [goal, ...week].reduce((a, b) => a > b ? a : b);
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final now = DateTime.now();
    final color = met ? const Color(0xFF2E9E5B) : Colors.amber.shade700;
    return Card(
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => showGoalSheet(context, progress),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            AnimatedRing(
              value: goal == 0 ? 1 : today / goal,
              color: color,
              size: 72,
              stroke: 8,
              child: met
                  ? const PopIn(child: Icon(Icons.check_rounded, size: 34, color: Color(0xFF2E9E5B)))
                  : Column(mainAxisSize: MainAxisSize.min, children: [
                      AnimatedCount(value: today, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      Text('/ $goal', style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
                    ]),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(met ? 'Daily goal reached! 🎉' : 'Daily goal: $goal XP',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(
                  met
                      ? 'Come back tomorrow to keep your streak.'
                      : '${goal - today} XP to go today${Settings.instance.reminderOn ? '' : ' · tap to set a reminder'}',
                  style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                ),
              ]),
            ),
            const SizedBox(width: 8),
            // The last 7 days, today on the right.
            SizedBox(
              height: 56,
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                for (var i = 0; i < 7; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: most == 0 ? 0 : week[i] / most),
                        duration: Duration(milliseconds: 500 + 60 * i),
                        curve: Curves.easeOutCubic,
                        builder: (context, v, _) => Container(
                          width: 10,
                          height: 4 + 34 * v,
                          decoration: BoxDecoration(
                            color: week[i] >= goal ? const Color(0xFF2E9E5B) : (week[i] > 0 ? Colors.amber.shade600 : scheme.surfaceContainerHighest),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(days[now.subtract(Duration(days: 6 - i)).weekday - 1],
                          style: TextStyle(
                              fontSize: 10,
                              color: i == 6 ? scheme.primary : scheme.onSurfaceVariant,
                              fontWeight: i == 6 ? FontWeight.bold : null)),
                    ]),
                  ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Today's small task, with a bonus for finishing it.
class ChallengeCard extends StatelessWidget {
  final Progress progress;
  final ValueChanged<ChallengeGo> onGo;

  /// Without the card around it, to sit inside another card.
  final bool bare;
  const ChallengeCard({super.key, required this.progress, required this.onGo, this.bare = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final st = challengeToday(progress);
    final c = st.challenge;
    final s = progress.challengeState;
    if (s['day'] != Progress.todayKey || s['id'] != c.id) {
      // Today's challenge counts from the moment it is first shown.
      WidgetsBinding.instance.addPostFrameCallback((_) => startChallenge(progress));
    }
    final Widget action;
    if (st.claimed) {
      action = const Chip(avatar: Icon(Icons.check, size: 18, color: Color(0xFF2E9E5B)), label: Text('Done'));
    } else if (st.complete) {
      action = PopIn(
        child: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2E9E5B)),
          onPressed: () async {
            if (await claimChallenge(progress) && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Challenge done! +$challengeBonus XP 🎉')));
            }
          },
          child: const Text('CLAIM +$challengeBonus XP'),
        ),
      );
    } else if (c.go != ChallengeGo.none) {
      action = OutlinedButton(onPressed: () => onGo(c.go), child: const Text('GO'));
    } else {
      action = const SizedBox.shrink();
    }
    final content = Padding(
        padding: bare ? EdgeInsets.zero : const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(children: [
          Text(c.emoji, style: const TextStyle(fontSize: 30)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('DAILY CHALLENGE', style: TextStyle(fontSize: 11, letterSpacing: 1, fontWeight: FontWeight.bold, color: scheme.primary)),
              Text(c.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Row(children: [
                Expanded(child: AnimatedBar(value: st.done / c.goal)),
                const SizedBox(width: 8),
                Text('${st.done} / ${c.goal}', style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
              ]),
              if (!st.claimed && !st.complete)
                Text('Bonus: +$challengeBonus XP', style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
              if (st.claimed) Text('Come back tomorrow for a new one.', style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
            ]),
          ),
          const SizedBox(width: 8),
          action,
        ]),
      );
    return bare ? content : Card(margin: const EdgeInsets.only(top: 8), child: content);
  }
}

/// A card that opens a practice activity: icon, name and a one- or two-line note.
class ActivityTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const ActivityTile({super.key, required this.icon, required this.color, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) => PressBounce(
        child: Card(
          margin: EdgeInsets.zero,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                CircleAvatar(radius: 18, backgroundColor: color, child: Icon(icon, color: Colors.white, size: 20)),
                const SizedBox(height: 8),
                // Up to two lines, so long names like "Geography of China" are never cut off.
                Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, height: 1.2)),
                // Two lines tall, so tiles in a row line up.
                SizedBox(
                  height: 34,
                  child: Text(subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                ),
              ]),
            ),
          ),
        ),
      );
}

/// Activity cards in rows: as many columns as fit, each at least [minTileWidth] wide.
class ActivityGrid extends StatelessWidget {
  final List<Widget> tiles;
  final double minTileWidth;
  const ActivityGrid({super.key, required this.tiles, this.minTileWidth = 170});

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        // Small tiles always stand in twos on a phone, however narrow it is.
        final fewest = minTileWidth <= 170 && c.maxWidth >= 300 ? 2 : 1;
        final perRow = (c.maxWidth / minTileWidth).floor().clamp(fewest, 6);
        final w = (c.maxWidth - 8 * (perRow - 1)) / perRow;
        return Wrap(spacing: 8, runSpacing: 8, children: [for (final t in tiles) SizedBox(width: w, child: t)]);
      });
}

/// A small heading over a group of cards, with an optional line under it.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? hanzi;
  final String? note;
  const SectionHeader(this.title, {super.key, this.hanzi, this.note});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text.rich(TextSpan(children: [
          TextSpan(text: title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          if (hanzi != null)
            TextSpan(text: '  $hanzi', style: TextStyle(fontSize: 15, color: scheme.onSurfaceVariant)),
        ])),
        if (note != null) Text(note!, style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
      ]),
    );
  }
}
