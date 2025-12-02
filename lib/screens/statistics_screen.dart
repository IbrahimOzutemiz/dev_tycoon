import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../logic/game_provider.dart';
import '../l10n/app_localizations.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final loc = AppLocalizations.of(context);
    final stats = game.getStats();

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D2D44),
        title: Text(loc.translate('statistics')),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildStatCard(
            loc.translate('total_money_earned'),
            '\$${stats['totalMoneyEarned'].toStringAsFixed(0)}',
            Icons.attach_money,
            Colors.greenAccent,
          ),
          _buildStatCard(
            loc.translate('projects_completed'),
            '${stats['projectsCompleted']}',
            Icons.work_outline,
            Colors.blueAccent,
          ),
          _buildStatCard(
            loc.translate('total_clicks'),
            '${stats['totalClicks']}',
            Icons.touch_app,
            Colors.orangeAccent,
          ),
          _buildStatCard(
            loc.translate('total_employees'),
            '${stats['totalEmployees']}',
            Icons.people,
            Colors.purpleAccent,
          ),
          _buildStatCard(
            loc.translate('play_time'),
            _formatPlayTime(stats['playTimeSeconds']),
            Icons.timer,
            Colors.cyanAccent,
          ),
          _buildStatCard(
            loc.translate('highest_income'),
            '\$${stats['highestDailyIncome'].toStringAsFixed(0)}/s',
            Icons.trending_up,
            Colors.yellowAccent,
          ),
          _buildStatCard(
            loc.translate('day'),
            '${stats['currentDay']}',
            Icons.calendar_today,
            Colors.pinkAccent,
          ),
          _buildStatCard(
            '${loc.translate('unlocked')} ${loc.translate('achievements')}',
            '${game.unlockedAchievements.length} / 17',
            Icons.emoji_events,
            Colors.amber,
          ),
        ],
      ),
    );
  }

  String _formatPlayTime(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else if (minutes > 0) {
      return '${minutes}m ${secs}s';
    } else {
      return '${secs}s';
    }
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D44),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
