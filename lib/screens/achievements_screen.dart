import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../logic/game_provider.dart';
import '../models/achievement.dart';
import '../l10n/app_localizations.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final loc = AppLocalizations.of(context);
    final achievements = Achievement.getAllAchievements();

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D2D44),
        title: Text(loc.translate('achievements')),
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: achievements.length,
        itemBuilder: (context, index) {
          final achievement = achievements[index];
          final isUnlocked = game.unlockedAchievements.contains(achievement.id);
          final stats = game.getStats();
          final progress = _getProgress(achievement, stats);

          return _buildAchievementCard(
            context,
            achievement,
            isUnlocked,
            progress,
            loc,
          );
        },
      ),
    );
  }

  double _getProgress(Achievement achievement, Map<String, dynamic> stats) {
    // Calculate progress based on achievement type
    if (achievement.id.startsWith('first_1000') ||
        achievement.id.startsWith('money_')) {
      final target = achievement.id == 'first_1000'
          ? 1000
          : achievement.id == 'money_10k'
          ? 10000
          : 100000;
      return (stats['totalMoneyEarned'] / target).clamp(0.0, 1.0);
    }
    if (achievement.id.startsWith('project_') ||
        achievement.id == 'first_project') {
      final target = achievement.id == 'first_project'
          ? 1
          : achievement.id == 'project_10'
          ? 10
          : 50;
      return (stats['projectsCompleted'] / target).clamp(0.0, 1.0);
    }
    if (achievement.id.startsWith('hire_') || achievement.id == 'first_hire') {
      final target = achievement.id == 'first_hire'
          ? 1
          : achievement.id == 'hire_5'
          ? 5
          : 20;
      return (stats['totalEmployees'] / target).clamp(0.0, 1.0);
    }
    if (achievement.id.startsWith('day_')) {
      final target = achievement.id == 'day_50' ? 50 : 100;
      return (stats['currentDay'] / target).clamp(0.0, 1.0);
    }
    if (achievement.id.startsWith('click_')) {
      final target = achievement.id == 'click_1000' ? 1000 : 10000;
      return (stats['totalClicks'] / target).clamp(0.0, 1.0);
    }
    return achievement.checkUnlocked(stats) ? 1.0 : 0.0;
  }

  Widget _buildAchievementCard(
    BuildContext context,
    Achievement achievement,
    bool isUnlocked,
    double progress,
    AppLocalizations loc,
  ) {
    final locale = Localizations.localeOf(context).languageCode;
    final title = locale == 'tr' ? achievement.titleTr : achievement.titleEn;
    final description = locale == 'tr'
        ? achievement.descriptionTr
        : achievement.descriptionEn;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnlocked ? const Color(0xFF2D2D44) : const Color(0xFF232336),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isUnlocked ? Colors.amber : Colors.transparent,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isUnlocked
                  ? Colors.amber.withOpacity(0.2)
                  : Colors.white10,
              shape: BoxShape.circle,
            ),
            child: Icon(
              achievement.icon,
              color: isUnlocked ? Colors.amber : Colors.white30,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: isUnlocked ? Colors.white : Colors.white60,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: isUnlocked ? Colors.white70 : Colors.white30,
                    fontSize: 12,
                  ),
                ),
                if (!isUnlocked && progress > 0) ...[
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.white10,
                    color: Colors.amber,
                    minHeight: 4,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: const TextStyle(color: Colors.white30, fontSize: 10),
                  ),
                ],
                if (achievement.rewardMoney > 0 ||
                    achievement.rewardSkillPoints > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${loc.translate('reward')}: ${achievement.rewardMoney > 0 ? '\$${achievement.rewardMoney}' : ''} ${achievement.rewardSkillPoints > 0 ? '+${achievement.rewardSkillPoints} ${loc.translate('skill_point')}' : ''}',
                      style: const TextStyle(
                        color: Colors.greenAccent,
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (isUnlocked)
            const Icon(Icons.check_circle, color: Colors.amber, size: 28),
        ],
      ),
    );
  }
}
