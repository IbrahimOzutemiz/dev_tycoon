import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import '../logic/game_provider.dart';
import '../models/project.dart';
import '../l10n/app_localizations.dart';
import '../constants/game_config.dart';
import 'achievements_screen.dart';
import 'statistics_screen.dart';
import 'settings_screen.dart';
import 'shop_screen.dart'; // YENİ: Mağaza ekranı import edildi

class FloatingTextModel {
  final String text;
  final double x;
  double y;
  double opacity;
  FloatingTextModel(this.text, this.x, this.y) : opacity = 1.0;
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  List<FloatingTextModel> floatingTexts = [];
  late Ticker _ticker;
  late AnimationController _clickAnimController;
  late Animation<double> _clickScaleAnim;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      if (floatingTexts.isNotEmpty) {
        setState(() {
          for (var item in floatingTexts) {
            item.y -= 2;
            item.opacity -= 0.02;
          }
          floatingTexts.removeWhere((item) => item.opacity <= 0);
        });
      }
    });
    _ticker.start();

    _clickAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.0,
      upperBound: 0.1,
    );
    _clickScaleAnim = CurvedAnimation(
      parent: _clickAnimController,
      curve: Curves.easeInOut,
    );

    // Çevrimdışı kazanç kontrolü
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkOfflineEarnings();
    });
  }

  // GÜNCELLENDİ: 2X Reklamlı Çevrimdışı Kazanç Diyaloğu
  void _checkOfflineEarnings() {
    final game = context.read<GameProvider>();
    if (game.offlineEarnings > 0) {
      final loc = AppLocalizations.of(context);
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF2D2D44),
          title: Text(
            loc.translate('welcome_back'),
            style: const TextStyle(color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                loc.translate('offline_earnings'),
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 10),
              Text(
                "\$${game.offlineEarnings.toStringAsFixed(0)}",
                style: const TextStyle(
                  color: Colors.greenAccent,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          actions: [
            // Normal Topla Butonu
            TextButton(
              onPressed: () {
                game.collectOfflineEarnings();
                Navigator.pop(ctx);
              },
              child: Text(
                loc.translate('collect'),
                style: const TextStyle(color: Colors.white60),
              ),
            ),
            // 2X Reklamlı Buton
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              icon: const Icon(Icons.video_library, size: 18),
              label: const Text(
                "2x KAZAN!",
                style: TextStyle(color: Colors.white),
              ),
              onPressed: () {
                game.adHelper.showRewardedAd(
                  onRewardEarned: () {
                    game.collectOfflineEarnings(doubleEarnings: true);
                  },
                  onError: () {
                    // Hata olursa normal ver
                    game.collectOfflineEarnings();
                  },
                );
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      );
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _clickAnimController.dispose();
    super.dispose();
  }

  void _handleTap(BuildContext context, TapDownDetails details) {
    var game = context.read<GameProvider>();
    final loc = AppLocalizations.of(context);
    bool success = game.writeCode();

    if (success) {
      _clickAnimController.forward().then(
        (_) => _clickAnimController.reverse(),
      );

      // Performans için ekrandaki yazı sayısını sınırla
      if (floatingTexts.length < 20) {
        setState(() {
          double randomX = Random().nextDouble() * 60 - 30;
          String text = game.activeProject != null
              ? loc.translate('speed_up')
              : "+\$${(game.codingSkill * game.prestigeMultiplier).toInt()}";
          floatingTexts.add(FloatingTextModel(text, randomX, 0));
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(loc.translate('energy_depleted')),
          duration: const Duration(milliseconds: 500),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _checkAndShowEvent(BuildContext context) {
    var game = context.read<GameProvider>();
    final loc = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    if (game.currentEvent != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        final title = locale == 'tr'
            ? game.currentEvent!.titleTr
            : game.currentEvent!.titleEn;
        final message = locale == 'tr'
            ? game.currentEvent!.messageTr
            : game.currentEvent!.messageEn;
        final isGood = game.currentEvent!.cost > 0;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF2D2D44),
            duration: const Duration(seconds: 4),
            content: Row(
              children: [
                Icon(
                  isGood ? Icons.thumb_up : Icons.warning,
                  color: isGood ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isGood ? Colors.green : Colors.redAccent,
                        ),
                      ),
                      Text(
                        message,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );

        game.closeEvent();
      });
    }
  }

  void _checkAndShowProjectResult(BuildContext context) {
    var game = context.read<GameProvider>();
    final loc = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    // Check for bugs first
    if (game.hasBug) {
      _showBugDialog(context);
      return;
    }

    if (game.completedProject != null) {
      final finishedProject = game.completedProject!;
      final rewardAmount = (finishedProject.reward * game.prestigeMultiplier)
          .toInt();
      final projectName = locale == 'tr'
          ? finishedProject.nameTr
          : finishedProject.nameEn;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        game.closeProjectReport();

        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF2D2D44),
            title: Text(
              loc.translate('project_completed'),
              style: const TextStyle(color: Colors.greenAccent),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  size: 60,
                  color: Colors.greenAccent,
                ),
                const SizedBox(height: 10),
                Text(
                  projectName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "${loc.translate('reward')}: \$$rewardAmount",
                  style: const TextStyle(
                    color: Colors.yellowAccent,
                    fontSize: 20,
                  ),
                ),
                Text(
                  "+1 ${loc.translate('skill_point')}",
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            actions: [
              // 2x Reward Button
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                icon: const Icon(Icons.video_library, size: 18),
                label: const Text(
                  "2x KAZAN!",
                  style: TextStyle(color: Colors.white),
                ),
                onPressed: () {
                  game.adHelper.showRewardedAd(
                    onRewardEarned: () {
                      game.doubleProjectReward(rewardAmount.toDouble());
                      Navigator.pop(ctx);
                    },
                    onError: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Reklam yüklenemedi.")),
                      );
                    },
                  );
                },
              ),
              // Collect Button
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                },
                child: Text(
                  loc.translate('collect_reward'),
                  style: const TextStyle(color: Colors.white60),
                ),
              ),
            ],
          ),
        );
      });
    }
  }

  void _showBugDialog(BuildContext context) {
    final game = context.read<GameProvider>();
    final locale = Localizations.localeOf(context).languageCode;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2D2D44),
        title: Row(
          children: [
            const Icon(Icons.bug_report, color: Colors.red, size: 30),
            const SizedBox(width: 10),
            Text(
              locale == 'tr' ? 'BUG BULUNDU!' : 'BUG FOUND!',
              style: const TextStyle(color: Colors.redAccent),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              locale == 'tr'
                  ? 'Projede hata tespit edildi! Düzeltmek için ${game.totalBugsToFix - game.bugsFixed} kez tıkla.'
                  : 'Bug detected! Tap ${game.totalBugsToFix - game.bugsFixed} times to fix.',
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            LinearProgressIndicator(
              value: game.bugsFixed / game.totalBugsToFix,
              backgroundColor: Colors.white10,
              color: Colors.green,
            ),
            const SizedBox(height: 10),
            Text(
              '${game.bugsFixed} / ${game.totalBugsToFix}',
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
        actions: [
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            icon: const Icon(Icons.build, size: 18),
            label: Text(
              locale == 'tr' ? 'DÜZELT!' : 'FIX IT!',
              style: const TextStyle(color: Colors.white),
            ),
            onPressed: () {
              game.fixBug();
              if (!game.hasBug) {
                Navigator.pop(ctx);
              }
            },
          ),
        ],
      ),
    );
  }

  // YENİ: Kahve Diyaloğu
  void _showCoffeeDialog(BuildContext context) {
    final game = context.read<GameProvider>();
    final loc = AppLocalizations.of(context);

    if (game.isInfiniteEnergy) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Enerji zaten SINIRSIZ! Kod yazmaya devam et!",
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
      return;
    }

    if (game.money >= GameConfig.coffeeCost) {
      game.drinkCoffee();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "${loc.translate('not_enough_money')} (\$${GameConfig.coffeeCost})",
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _showSkillTree(BuildContext context) {
    final loc = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (ctx) => Consumer<GameProvider>(
        builder: (context, game, child) => AlertDialog(
          backgroundColor: const Color(0xFF2D2D44),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                loc.translate('skill_tree'),
                style: const TextStyle(color: Colors.white),
              ),
              Text(
                "${loc.translate('points')}: ${game.skillPoints}",
                style: const TextStyle(
                  color: Colors.yellowAccent,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildSkillItem(
                    context,
                    game,
                    'agile',
                    loc.translate('agile_coding'),
                    loc.translate('agile_desc'),
                    GameConfig.agileCost,
                    Icons.flash_on,
                  ),
                  const SizedBox(height: 10),
                  _buildSkillItem(
                    context,
                    game,
                    'coffee_lover',
                    loc.translate('coffee_lover'),
                    loc.translate('coffee_desc'),
                    GameConfig.coffeeLoverCost,
                    Icons.coffee,
                  ),
                  const SizedBox(height: 10),
                  _buildSkillItem(
                    context,
                    game,
                    'manager',
                    loc.translate('project_manager'),
                    loc.translate('manager_desc'),
                    GameConfig.managerCost,
                    Icons.supervised_user_circle,
                  ),
                  const SizedBox(height: 10),
                  _buildSkillItem(
                    context,
                    game,
                    'fast_coder',
                    loc.translate('fast_fingers'),
                    loc.translate('fast_desc'),
                    GameConfig.fastCoderCost,
                    Icons.timer,
                  ),
                  const SizedBox(height: 10),
                  _buildSkillItem(
                    context,
                    game,
                    'debug_master',
                    loc.translate('debug_master'),
                    loc.translate('debug_desc'),
                    GameConfig.debugMasterCost,
                    Icons.bug_report,
                  ),
                  const SizedBox(height: 10),
                  _buildSkillItem(
                    context,
                    game,
                    'ai_assistant',
                    loc.translate('ai_assistant'),
                    loc.translate('ai_desc'),
                    GameConfig.aiAssistantCost,
                    Icons.smart_toy,
                  ),
                  const SizedBox(height: 10),
                  _buildSkillItem(
                    context,
                    game,
                    'cloud_expert',
                    loc.translate('cloud_expert'),
                    loc.translate('cloud_desc'),
                    GameConfig.cloudExpertCost,
                    Icons.cloud,
                  ),
                  const SizedBox(height: 10),
                  _buildSkillItem(
                    context,
                    game,
                    'security_pro',
                    loc.translate('security_pro'),
                    loc.translate('security_desc'),
                    GameConfig.securityProCost,
                    Icons.security,
                  ),
                  const SizedBox(height: 10),
                  _buildSkillItem(
                    context,
                    game,
                    'devops_ninja',
                    loc.translate('devops_ninja'),
                    loc.translate('devops_desc'),
                    GameConfig.devOpsCost,
                    Icons.settings,
                  ),
                  const SizedBox(height: 10),
                  _buildSkillItem(
                    context,
                    game,
                    'full_stack',
                    loc.translate('full_stack'),
                    loc.translate('fullstack_desc'),
                    GameConfig.fullStackCost,
                    Icons.layers,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(loc.translate('close')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillItem(
    BuildContext context,
    GameProvider game,
    String id,
    String name,
    String desc,
    int cost,
    IconData icon,
  ) {
    bool isUnlocked = game.unlockedSkills.contains(id);
    bool canUnlock = game.skillPoints >= cost && !isUnlocked;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isUnlocked ? Colors.green.withOpacity(0.2) : Colors.black26,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isUnlocked ? Colors.green : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: isUnlocked ? Colors.green : Colors.grey),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: isUnlocked ? Colors.green : Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  desc,
                  style: const TextStyle(color: Colors.grey, fontSize: 10),
                ),
              ],
            ),
          ),
          if (!isUnlocked)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: canUnlock ? Colors.blue : Colors.grey,
                padding: EdgeInsets.zero,
                minimumSize: const Size(60, 30),
              ),
              onPressed: canUnlock ? () => game.unlockSkill(id, cost) : null,
              child: Text("$cost P", style: const TextStyle(fontSize: 12)),
            )
          else
            const Icon(Icons.check, color: Colors.green),
        ],
      ),
    );
  }

  void _showProjectDialog(BuildContext context) {
    final game = context.read<GameProvider>();
    final loc = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final availableProjects = Project.getAvailableProjects(game.officeLevel);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2D2D44),
        title: Text(
          loc.translate('client_projects'),
          style: const TextStyle(color: Colors.white),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: availableProjects.map((project) {
                final name = locale == 'tr' ? project.nameTr : project.nameEn;
                final desc = locale == 'tr'
                    ? project.descriptionTr
                    : project.descriptionEn;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _buildProjectItem(
                    ctx,
                    name,
                    project.duration,
                    project.reward,
                    desc,
                    project,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(loc.translate('close')),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectItem(
    BuildContext context,
    String name,
    int duration,
    double reward,
    String desc,
    Project project,
  ) {
    final loc = AppLocalizations.of(context);
    final game = context.read<GameProvider>();

    return ListTile(
      tileColor: Colors.black26,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      title: Text(
        name,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        "$desc\n${loc.translate('duration')}: ${duration}s | ${loc.translate('reward')}: \$${(reward * game.prestigeMultiplier).toInt()}",
        style: const TextStyle(color: Colors.grey, fontSize: 12),
      ),
      trailing: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
        onPressed: () {
          context.read<GameProvider>().startProject(project);
          Navigator.pop(context);
        },
        child: Text(
          loc.translate('start'),
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var game = context.watch<GameProvider>();
    final loc = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    _checkAndShowEvent(context);
    _checkAndShowProjectResult(context);

    List<Color> backgroundColors = _getOfficeColors(game.officeLevel);

    double projectProgress = game.activeProject != null
        ? 1 - (game.projectTimeLeft / game.projectTotalTime)
        : 0.0;

    double screenWidth = MediaQuery.of(context).size.width;
    double buttonSize = (screenWidth * 0.7).clamp(250.0, 350.0);

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      body: SafeArea(
        child: Column(
          children: [
            // --- VISUAL AREA ---
            Expanded(
              flex: 6,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  GestureDetector(
                    onTapDown: (details) => _handleTap(context, details),
                    child: AnimatedContainer(
                      duration: const Duration(seconds: 1),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: backgroundColors,
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),

                  // Top Menu Bar
                  Positioned(
                    top: 10,
                    left: 10,
                    right: 10,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.stars,
                            color: Colors.yellowAccent,
                            size: 30,
                          ),
                          onPressed: () => _showSkillTree(context),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.emoji_events,
                            color: Colors.amber,
                            size: 30,
                          ),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AchievementsScreen(),
                            ),
                          ),
                        ),
                        // YENİ: Mağaza Butonu
                        IconButton(
                          icon: const Icon(
                            Icons.shopping_cart,
                            color: Colors.greenAccent,
                            size: 30,
                          ),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ShopScreen(),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.bar_chart,
                            color: Colors.cyanAccent,
                            size: 30,
                          ),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const StatisticsScreen(),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.settings,
                            color: Colors.white70,
                            size: 30,
                          ),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SettingsScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Stats Cards
                  Positioned(
                    top: 60,
                    left: 20,
                    right: 20,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildStatCard(
                              loc.translate('cash'),
                              game.formattedMoney,
                              Colors.greenAccent,
                            ),
                            _buildStatCard(
                              loc.translate('day'),
                              "${game.day}",
                              Colors.white,
                            ),
                            _buildStatCard(
                              loc.translate('income'),
                              game.formattedPassive,
                              Colors.orangeAccent,
                            ),
                          ],
                        ),
                        if (game.totalEmployees > 0) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: game.salaryOverdue
                                  ? Colors.red.withOpacity(0.3)
                                  : Colors.black26,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: game.salaryOverdue
                                    ? Colors.red
                                    : Colors.white24,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.attach_money,
                                      color: game.salaryOverdue
                                          ? Colors.red
                                          : Colors.amber,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      locale == 'tr' ? 'Maaş Günü:' : 'Payday:',
                                      style: TextStyle(
                                        color: game.salaryOverdue
                                            ? Colors.red
                                            : Colors.white70,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  game.salaryOverdue
                                      ? (locale == 'tr'
                                            ? 'ÖDENMEDİ!'
                                            : 'OVERDUE!')
                                      : '${game.daysUntilSalary} ${locale == 'tr' ? 'gün' : 'days'} (\$${game.monthlyExpenses.toStringAsFixed(0)})',
                                  style: TextStyle(
                                    color: game.salaryOverdue
                                        ? Colors.red
                                        : Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // CENTER AREA - Click Button
                  GestureDetector(
                    onTapDown: (details) => _handleTap(context, details),
                    child: AnimatedBuilder(
                      animation: _clickScaleAnim,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: 1.0 - _clickScaleAnim.value,
                          child: Container(
                            color: Colors.transparent,
                            width: buttonSize,
                            height: buttonSize,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                if (game.activeProject != null)
                                  SizedBox(
                                    width: buttonSize * 0.8,
                                    height: buttonSize * 0.8,
                                    child: CircularProgressIndicator(
                                      value: projectProgress,
                                      strokeWidth: 10,
                                      color: Colors.greenAccent,
                                      backgroundColor: Colors.white10,
                                    ),
                                  ),

                                Container(
                                  width: buttonSize * 0.73,
                                  height: buttonSize * 0.73,
                                  decoration: BoxDecoration(
                                    color: Colors.black26,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: game.activeProject != null
                                          ? Colors.greenAccent
                                          : _getOfficeAccentColor(
                                              game.officeLevel,
                                            ),
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _getOfficeAccentColor(
                                          game.officeLevel,
                                        ).withOpacity(0.3),
                                        blurRadius: 30,
                                        spreadRadius: 10,
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        _getOfficeIcon(game.officeLevel),
                                        size: buttonSize * 0.26,
                                        color: game.activeProject != null
                                            ? Colors.greenAccent
                                            : _getOfficeAccentColor(
                                                game.officeLevel,
                                              ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        game.activeProject != null
                                            ? loc.translate('speed_up')
                                            : loc.translate('write_code'),
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: game.activeProject != null
                                              ? 20
                                              : 14,
                                        ),
                                      ),
                                      if (game.activeProject != null)
                                        Text(
                                          "${game.projectTimeLeft}s",
                                          style: const TextStyle(
                                            color: Colors.white70,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                ...floatingTexts.map((item) {
                                  return Positioned(
                                    left: (buttonSize / 2) - 20 + item.x,
                                    top: (buttonSize / 2) - 20 + item.y,
                                    child: Opacity(
                                      opacity: item.opacity,
                                      child: Text(
                                        item.text,
                                        style: TextStyle(
                                          color: game.activeProject != null
                                              ? Colors.yellow
                                              : Colors.greenAccent,
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          shadows: const [
                                            Shadow(
                                              color: Colors.black,
                                              blurRadius: 5,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Energy Bar (Güncellenmiş: Kahve butonu için onTap değiştirildi)
                  Positioned(
                    bottom: 20,
                    left: 40,
                    right: 40,
                    child: Row(
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            GestureDetector(
                              onTap: () => _showCoffeeDialog(context),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: const BoxDecoration(
                                  color: Colors.brown,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.coffee,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            if (!game.isInfiniteEnergy)
                              Positioned(
                                top: -12,
                                right: -12,
                                child: GestureDetector(
                                  onTap: () {
                                    game.adHelper.showRewardedAd(
                                      onRewardEarned: () {
                                        game.activateInfiniteEnergy();
                                      },
                                      onError: () {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "Reklam yüklenemedi.",
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.orange,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black45,
                                          blurRadius: 2,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.play_arrow,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                game.isInfiniteEnergy
                                    ? "${loc.translate('energy')} (∞)"
                                    : "${loc.translate('energy')} %${game.energy.toInt()}",
                                style: TextStyle(
                                  color: game.isInfiniteEnergy
                                      ? Colors.amber
                                      : Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              LinearProgressIndicator(
                                value: game.energy / game.maxEnergy,
                                backgroundColor: Colors.white10,
                                color: game.isInfiniteEnergy
                                    ? Colors.amber
                                    : (game.energy < 20
                                          ? Colors.red
                                          : Colors.green),
                                minHeight: 8,
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // --- MANAGEMENT PANEL ---
            Expanded(
              flex: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 20,
                ),
                decoration: const BoxDecoration(
                  color: Color(0xFF232336),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black54,
                      blurRadius: 10,
                      offset: Offset(0, -5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          loc.translate('management_panel'),
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                          ),
                          onPressed: game.isGameRunning
                              ? () => _showProjectDialog(context)
                              : null,
                          icon: const Icon(
                            Icons.list_alt,
                            size: 16,
                            color: Colors.white,
                          ),
                          label: Text(
                            loc.translate('projects'),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView(
                        children: _buildUpgradesList(context, game, loc),
                      ),
                    ),
                    if (!game.isGameRunning)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                          onPressed: () =>
                              context.read<GameProvider>().startGame(),
                          icon: const Icon(
                            Icons.play_arrow,
                            color: Colors.white,
                          ),
                          label: Text(
                            loc.translate('start_simulation'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // EKSİK OLAN METOTLAR EKLENDİ (Tam Liste)
  List<Widget> _buildUpgradesList(
    BuildContext context,
    GameProvider game,
    AppLocalizations loc,
  ) {
    List<Widget> widgets = [];

    // PC Upgrade
    widgets.add(
      _buildUpgradeCard(
        title: loc.translate('upgrade_hardware'),
        subtitle: "${loc.translate('click_power')} +5",
        icon: Icons.memory,
        color: Colors.blue,
        cost: GameConfig.pcUpgradeCost,
        currentMoney: game.money,
        onBuy: () => game.upgradePC(),
      ),
    );
    widgets.add(const SizedBox(height: 10));

    // Junior Dev
    widgets.add(
      _buildUpgradeCard(
        title: loc.translate('hire_junior'),
        subtitle:
            "+${(GameConfig.freelancerIncome * game.prestigeMultiplier).toInt()}\$/s ${loc.translate('passive_income')}",
        icon: Icons.person,
        color: Colors.orange,
        cost: game.freelancerCost,
        currentMoney: game.money,
        onBuy: () => game.hireFreelancer(),
      ),
    );
    widgets.add(const SizedBox(height: 10));

    // Office Upgrades
    if (game.officeLevel == 1) {
      widgets.add(
        _buildUpgradeCard(
          title: loc.translate('move_to_plaza'),
          subtitle: loc.translate('unlock_new_staff'),
          icon: Icons.business,
          color: Colors.purpleAccent,
          cost: GameConfig.plazaOfficeCost,
          currentMoney: game.money,
          onBuy: () => game.buyOfficeUpgrade(2, GameConfig.plazaOfficeCost),
        ),
      );
      widgets.add(const SizedBox(height: 10));
    }

    // Senior Dev (Level 2+)
    if (game.officeLevel >= 2) {
      widgets.add(
        _buildUpgradeCard(
          title: loc.translate('hire_senior'),
          subtitle:
              "+${(GameConfig.seniorDevIncome * game.prestigeMultiplier).toInt()}\$/s ${loc.translate('passive_income')}",
          icon: Icons.person_4,
          color: Colors.redAccent,
          cost: game.seniorDevCost,
          currentMoney: game.money,
          onBuy: () => game.hireSeniorDev(),
        ),
      );
      widgets.add(const SizedBox(height: 10));

      widgets.add(
        _buildUpgradeCard(
          title: loc.translate('workstation'),
          subtitle: "${loc.translate('click_power')} +100",
          icon: Icons.desktop_windows,
          color: Colors.tealAccent,
          cost: GameConfig.workstationCost,
          currentMoney: game.money,
          onBuy: () => game.buyWorkstation(),
        ),
      );
      widgets.add(const SizedBox(height: 10));
    }

    if (game.officeLevel == 2) {
      widgets.add(
        _buildUpgradeCard(
          title: loc.translate('move_to_coworking'),
          subtitle: loc.translate('unlock_advanced'),
          icon: Icons.apartment,
          color: Colors.cyanAccent,
          cost: GameConfig.coworkingSpaceCost,
          currentMoney: game.money,
          onBuy: () => game.buyOfficeUpgrade(3, GameConfig.coworkingSpaceCost),
        ),
      );
      widgets.add(const SizedBox(height: 10));
    }

    // Team Lead (Level 3+)
    if (game.officeLevel >= 3) {
      widgets.add(
        _buildUpgradeCard(
          title: loc.translate('hire_lead'),
          subtitle:
              "+${(GameConfig.teamLeadIncome * game.prestigeMultiplier).toInt()}\$/s ${loc.translate('passive_income')}",
          icon: Icons.supervisor_account,
          color: Colors.deepPurple,
          cost: game.teamLeadCost,
          currentMoney: game.money,
          onBuy: () => game.hireTeamLead(),
        ),
      );
      widgets.add(const SizedBox(height: 10));
    }

    if (game.officeLevel == 3) {
      widgets.add(
        _buildUpgradeCard(
          title: loc.translate('move_to_startup'),
          subtitle: loc.translate('unlock_advanced'),
          icon: Icons.rocket_launch,
          color: Colors.pinkAccent,
          cost: GameConfig.startupHubCost,
          currentMoney: game.money,
          onBuy: () => game.buyOfficeUpgrade(4, GameConfig.startupHubCost),
        ),
      );
      widgets.add(const SizedBox(height: 10));
    }

    // Architect (Level 4+)
    if (game.officeLevel >= 4) {
      widgets.add(
        _buildUpgradeCard(
          title: loc.translate('hire_architect'),
          subtitle:
              "+${(GameConfig.architectIncome * game.prestigeMultiplier).toInt()}\$/s ${loc.translate('passive_income')}",
          icon: Icons.engineering,
          color: Colors.amber,
          cost: game.architectCost,
          currentMoney: game.money,
          onBuy: () => game.hireArchitect(),
        ),
      );
      widgets.add(const SizedBox(height: 10));
    }

    if (game.officeLevel == 4) {
      widgets.add(
        _buildUpgradeCard(
          title: loc.translate('move_to_campus'),
          subtitle: loc.translate('unlock_advanced'),
          icon: Icons.domain,
          color: Colors.greenAccent,
          cost: GameConfig.techCampusCost,
          currentMoney: game.money,
          onBuy: () => game.buyOfficeUpgrade(5, GameConfig.techCampusCost),
        ),
      );
      widgets.add(const SizedBox(height: 10));
    }

    // Level 5+ Content
    if (game.officeLevel >= 5) {
      if (game.officeLevel == 5) {
        widgets.add(
          _buildUpgradeCard(
            title: loc.translate('move_to_innovation'),
            subtitle: loc.translate('unlock_advanced'),
            icon: Icons.lightbulb,
            color: Colors.orangeAccent,
            cost: GameConfig.innovationCenterCost,
            currentMoney: game.money,
            onBuy: () =>
                game.buyOfficeUpgrade(6, GameConfig.innovationCenterCost),
          ),
        );
        widgets.add(const SizedBox(height: 10));
      }
    }

    // Level 6+ Content (AI Researcher & Quantum PC)
    if (game.officeLevel >= 6) {
      widgets.add(
        _buildUpgradeCard(
          title: loc.translate('hire_ai_researcher'),
          subtitle:
              "+${(GameConfig.aiResearcherIncome * game.prestigeMultiplier).toInt()}\$/s ${loc.translate('passive_income')}",
          icon: Icons.psychology,
          color: Colors.deepOrange,
          cost: game.aiResearcherCost,
          currentMoney: game.money,
          onBuy: () => game.hireAiResearcher(),
        ),
      );
      widgets.add(const SizedBox(height: 10));

      widgets.add(
        _buildUpgradeCard(
          title: loc.translate('build_quantum'),
          subtitle: "${loc.translate('click_power')} +1000",
          icon: Icons.developer_board,
          color: Colors.indigoAccent,
          cost: GameConfig.quantumComputerCost,
          currentMoney: game.money,
          onBuy: () =>
              game.buyHardwareUpgrade(GameConfig.quantumComputerCost, 1000),
        ),
      );
      widgets.add(const SizedBox(height: 10));

      if (game.officeLevel == 6) {
        widgets.add(
          _buildUpgradeCard(
            title: loc.translate('move_to_silicon'),
            subtitle: loc.translate('unlock_advanced'),
            icon: Icons.location_city,
            color: Colors.blueGrey,
            cost: GameConfig.siliconValleyHQCost,
            currentMoney: game.money,
            onBuy: () =>
                game.buyOfficeUpgrade(7, GameConfig.siliconValleyHQCost),
          ),
        );
        widgets.add(const SizedBox(height: 10));
      }
    }

    // Level 7+ Content (Quantum Engineer & Neural Interface)
    if (game.officeLevel >= 7) {
      widgets.add(
        _buildUpgradeCard(
          title: loc.translate('hire_quantum_engineer'),
          subtitle:
              "+${(GameConfig.quantumEngineerIncome * game.prestigeMultiplier).toInt()}\$/s ${loc.translate('passive_income')}",
          icon: Icons.science,
          color: Colors.teal,
          cost: game.quantumEngineerCost,
          currentMoney: game.money,
          onBuy: () => game.hireQuantumEngineer(),
        ),
      );
      widgets.add(const SizedBox(height: 10));

      widgets.add(
        _buildUpgradeCard(
          title: loc.translate('build_neural'),
          subtitle: "${loc.translate('click_power')} +2500",
          icon: Icons.cable,
          color: Colors.pink,
          cost: GameConfig.neuralInterfaceCost,
          currentMoney: game.money,
          onBuy: () =>
              game.buyHardwareUpgrade(GameConfig.neuralInterfaceCost, 2500),
        ),
      );
      widgets.add(const SizedBox(height: 10));

      if (game.officeLevel == 7) {
        widgets.add(
          _buildUpgradeCard(
            title: loc.translate('move_to_space'),
            subtitle: loc.translate('unlock_advanced'),
            icon: Icons.satellite_alt,
            color: Colors.white,
            cost: GameConfig.spaceStationCost,
            currentMoney: game.money,
            onBuy: () => game.buyOfficeUpgrade(8, GameConfig.spaceStationCost),
          ),
        );
        widgets.add(const SizedBox(height: 10));
      }
    }

    // Level 8+ Content (Neural Architect & Holographic Setup)
    if (game.officeLevel >= 8) {
      widgets.add(
        _buildUpgradeCard(
          title: loc.translate('hire_neural_architect'),
          subtitle:
              "+${(GameConfig.neuralNetArchitectIncome * game.prestigeMultiplier).toInt()}\$/s ${loc.translate('passive_income')}",
          icon: Icons.hub,
          color: Colors.purple,
          cost: game.neuralNetArchitectCost,
          currentMoney: game.money,
          onBuy: () => game.hireNeuralNetArchitect(),
        ),
      );
      widgets.add(const SizedBox(height: 10));

      widgets.add(
        _buildUpgradeCard(
          title: loc.translate('build_holographic'),
          subtitle: "${loc.translate('click_power')} +5000",
          icon: Icons.view_in_ar,
          color: Colors.cyan,
          cost: GameConfig.holographicSetupCost,
          currentMoney: game.money,
          onBuy: () =>
              game.buyHardwareUpgrade(GameConfig.holographicSetupCost, 5000),
        ),
      );
      widgets.add(const SizedBox(height: 10));

      if (game.officeLevel == 8) {
        widgets.add(
          _buildUpgradeCard(
            title: loc.translate('move_to_moon'),
            subtitle: loc.translate('unlock_advanced'),
            icon: Icons.nightlight_round,
            color: Colors.grey,
            cost: GameConfig.moonBaseCost,
            currentMoney: game.money,
            onBuy: () => game.buyOfficeUpgrade(9, GameConfig.moonBaseCost),
          ),
        );
        widgets.add(const SizedBox(height: 10));
      }
    }

    // Level 9+ Content (Galactic CTO & Zero-G Workstation)
    if (game.officeLevel >= 9) {
      widgets.add(
        _buildUpgradeCard(
          title: loc.translate('hire_galactic_cto'),
          subtitle:
              "+${(GameConfig.galacticCTOIncome * game.prestigeMultiplier).toInt()}\$/s ${loc.translate('passive_income')}",
          icon: Icons.stars,
          color: Colors.amber,
          cost: game.galacticCTOCost,
          currentMoney: game.money,
          onBuy: () => game.hireGalacticCTO(),
        ),
      );
      widgets.add(const SizedBox(height: 10));

      widgets.add(
        _buildUpgradeCard(
          title: loc.translate('build_zerog'),
          subtitle: "${loc.translate('click_power')} +10000",
          icon: Icons.accessibility_new,
          color: Colors.lightBlueAccent,
          cost: GameConfig.zeroGWorkstationCost,
          currentMoney: game.money,
          onBuy: () =>
              game.buyHardwareUpgrade(GameConfig.zeroGWorkstationCost, 10000),
        ),
      );
      widgets.add(const SizedBox(height: 10));

      if (game.officeLevel == 9) {
        widgets.add(
          _buildUpgradeCard(
            title: loc.translate('move_to_mars'),
            subtitle: loc.translate('unlock_advanced'),
            icon: Icons.public,
            color: Colors.red,
            cost: GameConfig.marsColonyCost,
            currentMoney: game.money,
            onBuy: () => game.buyOfficeUpgrade(10, GameConfig.marsColonyCost),
          ),
        );
        widgets.add(const SizedBox(height: 10));
      }
    }

    // Level 10+ Content (Universal Coder & Dyson Sphere)
    if (game.officeLevel >= 10) {
      widgets.add(
        _buildUpgradeCard(
          title: loc.translate('hire_universal_coder'),
          subtitle:
              "+${(GameConfig.universalCoderIncome * game.prestigeMultiplier).toInt()}\$/s ${loc.translate('passive_income')}",
          icon: Icons.all_inclusive,
          color: Colors.white,
          cost: game.universalCoderCost,
          currentMoney: game.money,
          onBuy: () => game.hireUniversalCoder(),
        ),
      );
      widgets.add(const SizedBox(height: 10));

      widgets.add(
        _buildUpgradeCard(
          title: loc.translate('build_dyson'),
          subtitle: "${loc.translate('click_power')} +50000",
          icon: Icons.sunny,
          color: Colors.orange,
          cost: GameConfig.dysonSphereServerCost,
          currentMoney: game.money,
          onBuy: () =>
              game.buyHardwareUpgrade(GameConfig.dysonSphereServerCost, 50000),
        ),
      );
      widgets.add(const SizedBox(height: 10));
    }

    return widgets;
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildUpgradeCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required double cost,
    required double currentMoney,
    required VoidCallback onBuy,
  }) {
    bool canAfford = currentMoney >= cost;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D44),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: canAfford ? color.withOpacity(0.5) : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white60, fontSize: 11),
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: canAfford ? color : Colors.grey,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            onPressed: canAfford ? onBuy : null,
            child: Text(
              "\$${cost.toInt()}",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Color> _getOfficeColors(int level) {
    switch (level) {
      case 1:
        return [const Color(0xFF2B2D42), const Color(0xFF1E1E2E)];
      case 2:
        return [const Color(0xFF2C5364), const Color(0xFF203A43)];
      case 3:
        return [const Color(0xFF134E5E), const Color(0xFF71B280)];
      case 4:
        return [const Color(0xFF5C258D), const Color(0xFF4389A2)];
      case 5:
        return [const Color(0xFF0F2027), const Color(0xFF2C5364)];
      case 6:
        return [const Color(0xFFFF512F), const Color(0xFFDD2476)];
      case 7:
        return [const Color(0xFF1A2980), const Color(0xFF26D0CE)];
      case 8:
        return [const Color(0xFF000000), const Color(0xFF434343)];
      case 9:
        return [const Color(0xFF232526), const Color(0xFF414345)];
      case 10:
        return [const Color(0xFF8E0E00), const Color(0xFF1F1C18)];
      default:
        return [const Color(0xFF2B2D42), const Color(0xFF1E1E2E)];
    }
  }

  Color _getOfficeAccentColor(int level) {
    switch (level) {
      case 1:
        return Colors.blueAccent;
      case 2:
        return Colors.cyanAccent;
      case 3:
        return Colors.greenAccent;
      case 4:
        return Colors.purpleAccent;
      case 5:
        return Colors.amberAccent;
      case 6:
        return Colors.deepOrangeAccent;
      case 7:
        return Colors.cyanAccent;
      case 8:
        return Colors.white;
      case 9:
        return Colors.grey;
      case 10:
        return Colors.redAccent;
      default:
        return Colors.blueAccent;
    }
  }

  IconData _getOfficeIcon(int level) {
    switch (level) {
      case 1:
        return Icons.computer;
      case 2:
        return Icons.dns;
      case 3:
        return Icons.devices;
      case 4:
        return Icons.hub;
      case 5:
        return Icons.cloud_queue;
      case 6:
        return Icons.lightbulb;
      case 7:
        return Icons.location_city;
      case 8:
        return Icons.satellite_alt;
      case 9:
        return Icons.nightlight_round;
      case 10:
        return Icons.public;
      default:
        return Icons.computer;
    }
  }
}
