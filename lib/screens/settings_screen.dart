import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../logic/game_provider.dart';
import '../services/audio_service.dart';

import '../l10n/app_localizations.dart';
import '../constants/game_config.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final audio = AudioService();

    final loc = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D2D44),
        title: Text(loc.translate('settings')),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection(loc.translate('sound_effects')),
          _buildSwitchTile(
            loc.translate('sound_effects'),
            audio.soundEnabled,
            Icons.volume_up,
            (value) {
              audio.setSoundEnabled(value);
            },
          ),
          if (audio.soundEnabled)
            _buildSliderTile(
              loc.translate('sound_volume'),
              audio.soundVolume,
              Icons.volume_down,
              (value) {
                audio.setSoundVolume(value);
              },
            ),
          const SizedBox(height: 16),

          _buildSection(loc.translate('prestige')),
          _buildPrestigeCard(context, game, loc),

          const SizedBox(height: 16),
          _buildSection(loc.translate('language')),
          _buildLanguageTile(context, game, loc),
          const SizedBox(height: 16),
          _buildSection(loc.translate('reset_game')),
          _buildResetButton(context, game, loc),
        ],
      ),
    );
  }

  Widget _buildPrestigeCard(
    BuildContext context,
    GameProvider game,
    AppLocalizations loc,
  ) {
    int potentialInvestors = game.calculateNewInvestors();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple.shade900, Colors.deepPurple.shade700],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.3),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.rocket_launch,
                color: Colors.amberAccent,
                size: 30,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.translate('prestige'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      loc.translate('prestige_desc'),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(color: Colors.white24, height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.translate('current_investors'),
                    style: const TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                  Text(
                    "${game.investorScore}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    loc.translate('investor_bonus'),
                    style: const TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                  Text(
                    "+${((game.prestigeMultiplier - 1) * 100).toInt()}%",
                    style: const TextStyle(
                      color: Colors.greenAccent,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
          if (potentialInvestors > 0)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "+ $potentialInvestors ${loc.translate('potential_investors')}",
                    style: const TextStyle(
                      color: Colors.amberAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            )
          else
            Center(
              child: Text(
                loc.translate('not_enough_money'),
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber.shade800,
                foregroundColor: Colors.white,
              ),
              onPressed: potentialInvestors > 0
                  ? () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: const Color(0xFF2D2D44),
                          title: Text(
                            loc.translate('sell_company'),
                            style: const TextStyle(color: Colors.white),
                          ),
                          content: Text(
                            loc.translate('prestige_confirm'),
                            style: const TextStyle(color: Colors.white70),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: Text(loc.translate('cancel')),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber,
                              ),
                              onPressed: () {
                                game.prestige();
                                Navigator.pop(ctx);
                                Navigator.pop(context); // Close settings
                              },
                              child: Text(
                                loc.translate('yes'),
                                style: const TextStyle(color: Colors.black),
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                  : null,
              child: Text(loc.translate('sell_company')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: Colors.white60,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSliderTile(
    String title,
    double value,
    IconData icon,
    Function(double) onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D44),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white70),
              const SizedBox(width: 12),
              Text(title, style: const TextStyle(color: Colors.white)),
              const Spacer(),
              Text(
                '${(value * 100).toInt()}%',
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
          Slider(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.greenAccent,
            inactiveColor: Colors.white30,
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    bool value,
    IconData icon,
    Function(bool) onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D44),
        borderRadius: BorderRadius.circular(12),
      ),
      child: SwitchListTile(
        title: Text(title, style: const TextStyle(color: Colors.white)),
        secondary: Icon(icon, color: Colors.white70),
        value: value,
        onChanged: onChanged,
        activeThumbColor: Colors.greenAccent,
      ),
    );
  }

  Widget _buildLanguageTile(
    BuildContext context,
    GameProvider game,
    AppLocalizations loc,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D44),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: const Icon(Icons.language, color: Colors.white70),
        title: Text(
          loc.translate('language'),
          style: const TextStyle(color: Colors.white),
        ),
        trailing: DropdownButton<String>(
          value: game.currentLocale.languageCode,
          dropdownColor: const Color(0xFF2D2D44),
          style: const TextStyle(color: Colors.white),
          underline: Container(),
          items: const [
            DropdownMenuItem(value: 'en', child: Text('English')),
            DropdownMenuItem(value: 'tr', child: Text('Türkçe')),
          ],
          onChanged: (value) {
            if (value != null) {
              game.changeLocale(Locale(value));
            }
          },
        ),
      ),
    );
  }

  Widget _buildResetButton(
    BuildContext context,
    GameProvider game,
    AppLocalizations loc,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.redAccent,
          padding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: const Icon(Icons.delete_forever, color: Colors.white),
        label: Text(
          loc.translate('reset_game'),
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        onPressed: () {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: const Color(0xFF2D2D44),
              title: Text(
                loc.translate('reset_game'),
                style: const TextStyle(color: Colors.white),
              ),
              content: Text(
                loc.translate('reset_confirm'),
                style: const TextStyle(color: Colors.white70),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(loc.translate('no')),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                  ),
                  onPressed: () {
                    game.resetGame(hardReset: true);
                    Navigator.pop(ctx);
                    Navigator.pop(context);
                  },
                  child: Text(
                    loc.translate('yes'),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
