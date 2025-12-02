import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:vibration/vibration.dart';
import '../models/project.dart';
import '../models/achievement.dart';
import '../services/audio_service.dart';

import '../services/ad_helper.dart'; // Bu dosyanın var olduğundan emin ol
import '../constants/game_config.dart';

class RandomEvent {
  final String titleEn;
  final String titleTr;
  final String messageEn;
  final String messageTr;
  final double cost;
  final double energyEffect;

  RandomEvent(
    this.titleEn,
    this.titleTr,
    this.messageEn,
    this.messageTr,
    this.cost,
    this.energyEffect,
  );
}

class GameProvider extends ChangeNotifier {
  final _box = Hive.box('gameBox');
  final _audio = AudioService();
  final AdHelper adHelper =
      AdHelper(); // Hata veren kısım burasıydı, şimdi düzelecek

  // --- GAME DATA ---
  double money = 0;
  int day = 1;
  double codingSkill = 10;

  // IAP & Reklam Durumları (Hata veren değişkenler)
  bool isNoAdsPurchased = false;
  bool isInfiniteEnergy = false;
  Timer? _infiniteEnergyTimer;

  // Prestige Data
  int investorScore = 0;

  double _basePassiveIncome = 0;
  int freelancerCount = 0;
  double freelancerCost = GameConfig.initialFreelancerCost;
  int juniorDevCount = 0;
  double juniorDevCost = GameConfig.initialJuniorDevCost;
  int seniorDevCount = 0;
  double seniorDevCost = GameConfig.initialSeniorDevCost;
  int teamLeadCount = 0;
  double teamLeadCost = 10000;
  int architectCount = 0;
  double architectCost = 50000;
  int aiResearcherCount = 0;
  double aiResearcherCost = GameConfig.initialAiResearcherCost;
  int quantumEngineerCount = 0;
  double quantumEngineerCost = GameConfig.initialQuantumEngineerCost;
  int neuralNetArchitectCount = 0;
  double neuralNetArchitectCost = GameConfig.initialNeuralNetArchitectCost;
  int galacticCTOCount = 0;
  double galacticCTOCost = GameConfig.initialGalacticCTOCost;
  int universalCoderCount = 0;
  double universalCoderCost = GameConfig.initialUniversalCoderCost;

  int officeLevel = 1;
  int skillPoints = 0;
  List<String> unlockedSkills = [];
  List<String> unlockedAchievements = [];

  double energy = 100;
  double maxEnergy = 100;

  // Statistics
  double totalMoneyEarned = 0;
  int projectsCompleted = 0;
  int totalClicks = 0;
  int playTimeSeconds = 0;
  double highestDailyIncome = 0;

  // Tutorial
  bool tutorialCompleted = false;

  // Offline Earnings
  double offlineEarnings = 0;

  // Locale
  Locale currentLocale = const Locale('tr');

  // Project System
  Project? activeProject;
  int projectTotalTime = 1;
  int projectTimeLeft = 0;
  Project? completedProject;

  Timer? _projectTimer;
  Timer? _gameTimer;
  Timer? _playTimeTimer;
  bool isGameRunning = false;

  RandomEvent? currentEvent;

  // Salary System
  int daysUntilSalary = 30;
  double monthlyExpenses = 0;
  bool salaryOverdue = false;

  // Bug System
  bool hasBug = false;
  int bugsFixed = 0;
  int totalBugsToFix = 0;

  GameProvider() {
    _loadData();
    _startPlayTimeCounter();

    // Reklam sistemini hazırla
    adHelper.isNoAdsPurchased = isNoAdsPurchased;
    if (!isNoAdsPurchased) {
      adHelper.loadInterstitial();
    }
  }

  void _startPlayTimeCounter() {
    _playTimeTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      playTimeSeconds++;
      if (playTimeSeconds % 60 == 0) {
        _saveData();
      }
    });
  }

  // --- GETTERS ---
  String get formattedMoney => "\$${money.toStringAsFixed(0)}";

  double get prestigeMultiplier =>
      1.0 + (investorScore * GameConfig.revenuePerInvestorPoint);

  double get passiveIncome => _basePassiveIncome * prestigeMultiplier;

  String get formattedPassive => "\$${passiveIncome.toStringAsFixed(0)} / s";

  String get officeTitle {
    switch (officeLevel) {
      case 1:
        return currentLocale.languageCode == 'tr'
            ? "GARAJ OFİSİ"
            : "GARAGE OFFICE";
      case 2:
        return currentLocale.languageCode == 'tr'
            ? "PLAZA OFİSİ"
            : "PLAZA OFFICE";
      case 3:
        return "CO-WORKING SPACE";
      case 4:
        return "STARTUP HUB";
      case 5:
        return "TECH CAMPUS";
      case 6:
        return currentLocale.languageCode == 'tr'
            ? "İNOVASYON MERKEZİ"
            : "INNOVATION CENTER";
      case 7:
        return currentLocale.languageCode == 'tr'
            ? "SİLİKON VADİSİ"
            : "SILICON VALLEY";
      case 8:
        return currentLocale.languageCode == 'tr'
            ? "UZAY İSTASYONU"
            : "SPACE STATION";
      case 9:
        return currentLocale.languageCode == 'tr' ? "AY ÜSSÜ" : "MOON BASE";
      case 10:
        return currentLocale.languageCode == 'tr'
            ? "MARS KOLONİSİ"
            : "MARS COLONY";
      default:
        return "OFFICE";
    }
  }

  int get totalEmployees =>
      freelancerCount +
      juniorDevCount +
      seniorDevCount +
      teamLeadCount +
      architectCount +
      aiResearcherCount +
      quantumEngineerCount +
      neuralNetArchitectCount +
      galacticCTOCount +
      universalCoderCount;

  Map<String, dynamic> getStats() {
    return {
      'totalMoneyEarned': totalMoneyEarned,
      'projectsCompleted': projectsCompleted,
      'totalClicks': totalClicks,
      'totalEmployees': totalEmployees,
      'playTimeSeconds': playTimeSeconds,
      'highestDailyIncome': highestDailyIncome,
      'currentDay': day,
      'officeLevel': officeLevel,
      'unlockedSkills': unlockedSkills.length,
      'investorScore': investorScore,
    };
  }

  // --- GAME LOOP ---
  void startGame() {
    if (isGameRunning) return;
    isGameRunning = true;
    notifyListeners();

    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      day++;
      daysUntilSalary--;

      if (daysUntilSalary <= 0) {
        _paySalaries();
      }

      double currentPassive = passiveIncome;

      if (currentPassive > 0) {
        money += currentPassive;
        totalMoneyEarned += currentPassive;
        if (currentPassive > highestDailyIncome) {
          highestDailyIncome = currentPassive;
        }
      }

      double regenRate = unlockedSkills.contains('coffee_lover')
          ? GameConfig.energyRegenRateFast
          : GameConfig.energyRegenRate;

      if (energy < maxEnergy) {
        energy += regenRate;
        if (energy > maxEnergy) energy = maxEnergy;
      }

      // Rastgele olay kontrolü
      double chance = Random().nextDouble() * 100;
      if (chance < GameConfig.randomEventChance &&
          currentEvent == null &&
          activeProject == null) {
        _triggerRandomEvent();
      }

      _checkAchievements();

      if (day % GameConfig.saveIntervalDays == 0) _saveData();
      notifyListeners();
    });
  }

  void _paySalaries() {
    _calculateExpenses();
    if (money >= monthlyExpenses) {
      money -= monthlyExpenses;
      daysUntilSalary = 30;
      salaryOverdue = false;
    } else {
      salaryOverdue = true;
      daysUntilSalary = 0; // Keep trying every day
    }
    notifyListeners();
  }

  void _calculateExpenses() {
    // Simple calculation: 10% of hire cost is monthly salary
    monthlyExpenses =
        (freelancerCount * GameConfig.initialFreelancerCost * 0.1) +
        (juniorDevCount * GameConfig.initialJuniorDevCost * 0.1) +
        (seniorDevCount * GameConfig.initialSeniorDevCost * 0.1) +
        (teamLeadCount * 10000 * 0.1) +
        (architectCount * 50000 * 0.1) +
        (aiResearcherCount * GameConfig.initialAiResearcherCost * 0.1) +
        (quantumEngineerCount * GameConfig.initialQuantumEngineerCost * 0.1) +
        (neuralNetArchitectCount *
            GameConfig.initialNeuralNetArchitectCost *
            0.1) +
        (galacticCTOCount * GameConfig.initialGalacticCTOCost * 0.1) +
        (universalCoderCount * GameConfig.initialUniversalCoderCost * 0.1);
  }

  // --- SAVE SYSTEM ---
  void _saveData() {
    _box.put('money', money);
    _box.put('day', day);
    _box.put('codingSkill', codingSkill);
    _box.put('basePassiveIncome', _basePassiveIncome);
    _box.put('investorScore', investorScore);
    _box.put('isNoAdsPurchased', isNoAdsPurchased);

    _box.put('freelancerCount', freelancerCount);
    _box.put('freelancerCost', freelancerCost);
    _box.put('juniorDevCount', juniorDevCount);
    _box.put('juniorDevCost', juniorDevCost);
    _box.put('seniorDevCount', seniorDevCount);
    _box.put('seniorDevCost', seniorDevCost);
    _box.put('teamLeadCount', teamLeadCount);
    _box.put('teamLeadCost', teamLeadCost);
    _box.put('architectCount', architectCount);
    _box.put('architectCost', architectCost);
    _box.put('aiResearcherCount', aiResearcherCount);
    _box.put('aiResearcherCost', aiResearcherCost);
    _box.put('quantumEngineerCount', quantumEngineerCount);
    _box.put('quantumEngineerCost', quantumEngineerCost);
    _box.put('neuralNetArchitectCount', neuralNetArchitectCount);
    _box.put('neuralNetArchitectCost', neuralNetArchitectCost);
    _box.put('galacticCTOCount', galacticCTOCount);
    _box.put('galacticCTOCost', galacticCTOCost);
    _box.put('universalCoderCount', universalCoderCount);
    _box.put('universalCoderCost', universalCoderCost);

    _box.put('officeLevel', officeLevel);
    _box.put('skillPoints', skillPoints);
    _box.put('unlockedSkills', unlockedSkills);
    _box.put('unlockedAchievements', unlockedAchievements);

    _box.put('totalMoneyEarned', totalMoneyEarned);
    _box.put('projectsCompleted', projectsCompleted);
    _box.put('totalClicks', totalClicks);
    _box.put('playTimeSeconds', playTimeSeconds);
    _box.put('highestDailyIncome', highestDailyIncome);
    _box.put('tutorialCompleted', tutorialCompleted);
    _box.put('locale', currentLocale.languageCode);

    _box.put('lastSaveTime', DateTime.now().millisecondsSinceEpoch);
  }

  void _loadData() {
    money = _box.get('money', defaultValue: 0.0);
    day = _box.get('day', defaultValue: 1);
    codingSkill = _box.get('codingSkill', defaultValue: 10.0);
    _basePassiveIncome = _box.get('basePassiveIncome', defaultValue: 0.0);
    investorScore = _box.get('investorScore', defaultValue: 0);
    isNoAdsPurchased = _box.get('isNoAdsPurchased', defaultValue: false);

    freelancerCount = _box.get('freelancerCount', defaultValue: 0);
    freelancerCost = _box.get(
      'freelancerCost',
      defaultValue: GameConfig.initialFreelancerCost,
    );
    juniorDevCount = _box.get('juniorDevCount', defaultValue: 0);
    juniorDevCost = _box.get(
      'juniorDevCost',
      defaultValue: GameConfig.initialJuniorDevCost,
    );
    seniorDevCount = _box.get('seniorDevCount', defaultValue: 0);
    seniorDevCost = _box.get(
      'seniorDevCost',
      defaultValue: GameConfig.initialSeniorDevCost,
    );
    teamLeadCount = _box.get('teamLeadCount', defaultValue: 0);
    teamLeadCost = _box.get('teamLeadCost', defaultValue: 10000.0);
    architectCount = _box.get('architectCount', defaultValue: 0);
    architectCost = _box.get('architectCost', defaultValue: 50000.0);
    aiResearcherCount = _box.get('aiResearcherCount', defaultValue: 0);
    aiResearcherCost = _box.get(
      'aiResearcherCost',
      defaultValue: GameConfig.initialAiResearcherCost,
    );
    quantumEngineerCount = _box.get('quantumEngineerCount', defaultValue: 0);
    quantumEngineerCost = _box.get(
      'quantumEngineerCost',
      defaultValue: GameConfig.initialQuantumEngineerCost,
    );
    neuralNetArchitectCount = _box.get(
      'neuralNetArchitectCount',
      defaultValue: 0,
    );
    neuralNetArchitectCost = _box.get(
      'neuralNetArchitectCost',
      defaultValue: GameConfig.initialNeuralNetArchitectCost,
    );
    galacticCTOCount = _box.get('galacticCTOCount', defaultValue: 0);
    galacticCTOCost = _box.get(
      'galacticCTOCost',
      defaultValue: GameConfig.initialGalacticCTOCost,
    );
    universalCoderCount = _box.get('universalCoderCount', defaultValue: 0);
    universalCoderCost = _box.get(
      'universalCoderCost',
      defaultValue: GameConfig.initialUniversalCoderCost,
    );

    officeLevel = _box.get('officeLevel', defaultValue: 1);
    skillPoints = _box.get('skillPoints', defaultValue: 0);
    unlockedSkills = List<String>.from(
      _box.get('unlockedSkills', defaultValue: []),
    );
    unlockedAchievements = List<String>.from(
      _box.get('unlockedAchievements', defaultValue: []),
    );

    totalMoneyEarned = _box.get('totalMoneyEarned', defaultValue: 0.0);
    projectsCompleted = _box.get('projectsCompleted', defaultValue: 0);
    totalClicks = _box.get('totalClicks', defaultValue: 0);
    playTimeSeconds = _box.get('playTimeSeconds', defaultValue: 0);
    highestDailyIncome = _box.get('highestDailyIncome', defaultValue: 0.0);
    tutorialCompleted = _box.get('tutorialCompleted', defaultValue: false);

    String localeCode = _box.get('locale', defaultValue: 'tr');
    currentLocale = Locale(localeCode);

    // CHECK OFFLINE EARNINGS
    int? lastSaveTime = _box.get('lastSaveTime');
    if (lastSaveTime != null) {
      final now = DateTime.now().millisecondsSinceEpoch;
      final diffSeconds = (now - lastSaveTime) ~/ 1000;
      final calcSeconds = diffSeconds > 86400 ? 86400 : diffSeconds;

      if (calcSeconds > 0 && passiveIncome > 0) {
        offlineEarnings = calcSeconds * passiveIncome;
      }
    }

    notifyListeners();
  }

  // --- MONETIZATION LOGIC (YENİ METOTLAR BURADA) ---

  // 1. Çevrimdışı Kazanç Toplama (doubleEarnings parametresi eklendi)
  void collectOfflineEarnings({bool doubleEarnings = false}) {
    if (offlineEarnings > 0) {
      double amount = offlineEarnings * (doubleEarnings ? 2 : 1);
      money += amount;
      totalMoneyEarned += amount;
      offlineEarnings = 0;
      _saveData();
      notifyListeners();
    }
  }

  void doubleProjectReward(double amount) {
    money += amount;
    totalMoneyEarned += amount;

    _saveData();
    notifyListeners();
  }

  // 2. Sınırsız Enerji (Hata veren metot)
  void activateInfiniteEnergy() {
    isInfiniteEnergy = true;
    energy = maxEnergy;
    notifyListeners();

    _infiniteEnergyTimer?.cancel();
    _infiniteEnergyTimer = Timer(const Duration(minutes: 2), () {
      isInfiniteEnergy = false;
      notifyListeners();
    });
  }

  // 3. IAP Metotları (Hata veren metotlar)
  void purchaseNoAds() {
    isNoAdsPurchased = true;
    adHelper.isNoAdsPurchased = true;
    _saveData();
    notifyListeners();
  }

  void purchaseStarterPack() {
    money += 50000;
    skillPoints += 10;
    _basePassiveIncome += 50;

    _saveData();
    notifyListeners();
  }

  void purchaseSkillPoints() {
    skillPoints += 10;

    _saveData();
    notifyListeners();
  }

  void resetGame({bool hardReset = false}) {
    int preservedInvestors = hardReset
        ? 0
        : (investorScore + calculateNewInvestors());
    List<String> preservedAchievements = hardReset
        ? []
        : List.from(unlockedAchievements);
    List<String> preservedSkills = hardReset ? [] : List.from(unlockedSkills);
    double preservedTotalEarned = hardReset ? 0 : totalMoneyEarned;
    int preservedPlayTime = hardReset ? 0 : playTimeSeconds;
    int preservedClicks = hardReset ? 0 : totalClicks;
    int preservedProjects = hardReset ? 0 : projectsCompleted;

    bool preservedNoAds = hardReset ? false : isNoAdsPurchased;

    _box.clear();

    money = 0;
    day = 1;
    codingSkill = 10;
    _basePassiveIncome = 0;
    investorScore = preservedInvestors;
    isNoAdsPurchased = preservedNoAds;
    adHelper.isNoAdsPurchased = isNoAdsPurchased;

    freelancerCount = 0;
    freelancerCost = GameConfig.initialFreelancerCost;
    juniorDevCount = 0;
    juniorDevCost = GameConfig.initialJuniorDevCost;
    seniorDevCount = 0;
    seniorDevCost = GameConfig.initialSeniorDevCost;
    teamLeadCount = 0;
    teamLeadCost = 10000;
    architectCount = 0;
    architectCost = 50000;
    aiResearcherCount = 0;
    aiResearcherCost = GameConfig.initialAiResearcherCost;
    quantumEngineerCount = 0;
    quantumEngineerCost = GameConfig.initialQuantumEngineerCost;
    neuralNetArchitectCount = 0;
    neuralNetArchitectCost = GameConfig.initialNeuralNetArchitectCost;
    galacticCTOCount = 0;
    galacticCTOCost = GameConfig.initialGalacticCTOCost;
    universalCoderCount = 0;
    universalCoderCost = GameConfig.initialUniversalCoderCost;

    officeLevel = 1;
    skillPoints = 0;
    unlockedSkills = hardReset ? [] : preservedSkills;
    unlockedAchievements = hardReset ? [] : preservedAchievements;

    energy = 100;
    maxEnergy = 100;

    totalMoneyEarned = preservedTotalEarned;
    projectsCompleted = preservedProjects;
    totalClicks = preservedClicks;
    playTimeSeconds = preservedPlayTime;
    highestDailyIncome = 0;

    tutorialCompleted = !hardReset;

    isInfiniteEnergy = false;
    _infiniteEnergyTimer?.cancel();

    activeProject = null;
    completedProject = null;
    currentEvent = null;
    isGameRunning = false;

    _gameTimer?.cancel();
    _projectTimer?.cancel();

    _saveData();
    notifyListeners();
  }

  int calculateNewInvestors() {
    if (totalMoneyEarned < GameConfig.prestigeThreshold) return 0;
    return (money / 100000).floor();
  }

  void prestige() {
    resetGame(hardReset: false);
  }

  void _triggerRandomEvent() {
    bool securityPro = unlockedSkills.contains('security_pro');

    List<RandomEvent> events = [
      if (!securityPro) ...[
        RandomEvent(
          "Server Crashed!",
          "Sunucu Çöktü!",
          "Emergency intervention.",
          "Acil müdahale.",
          -250,
          -20,
        ),
        RandomEvent(
          "Bug Found",
          "Bug Bulundu",
          "Fixing bugs.",
          "Bug temizliği.",
          0,
          -50,
        ),
      ],
      RandomEvent(
        "Small Investment",
        "Ufak Yatırım",
        "Friends investment.",
        "Arkadaş yatırımı.",
        500,
        0,
      ),
      RandomEvent(
        "Tech Blog Feature",
        "Blogda Çıktın",
        "Traffic incoming.",
        "Trafik geldi.",
        250,
        10,
      ),
    ];

    currentEvent = events[Random().nextInt(events.length)];
    money += currentEvent!.cost;
    totalMoneyEarned += max(0, currentEvent!.cost);
    energy += currentEvent!.energyEffect;
    if (energy < 0) energy = 0;

    if (currentEvent!.cost > 0) {
    } else {}
    _saveData();
    notifyListeners();
  }

  void closeEvent() {
    currentEvent = null;
    notifyListeners();
  }

  void _checkAchievements() {
    final achievements = Achievement.getAllAchievements();
    final stats = getStats();

    for (var achievement in achievements) {
      if (!unlockedAchievements.contains(achievement.id)) {
        if (achievement.checkUnlocked(stats)) {
          _unlockAchievement(achievement);
        }
      }
    }
  }

  void _unlockAchievement(Achievement achievement) {
    unlockedAchievements.add(achievement.id);
    money += achievement.rewardMoney;
    totalMoneyEarned += achievement.rewardMoney;
    skillPoints += achievement.rewardSkillPoints;
    _audio.playAchievement();
    _vibrate();
    _saveData();
    notifyListeners();
  }

  void unlockSkill(String skillId, int cost) {
    if (skillPoints >= cost && !unlockedSkills.contains(skillId)) {
      skillPoints -= cost;
      unlockedSkills.add(skillId);

      if (skillId == 'agile') codingSkill += 20;
      if (skillId == 'debug_master') codingSkill += 30;
      if (skillId == 'manager') _basePassiveIncome *= 1.2;
      if (skillId == 'cloud_expert') _basePassiveIncome *= 1.3;
      if (skillId == 'full_stack') {
        codingSkill *= 1.5;
        _basePassiveIncome *= 1.5;
      }
      _audio.playUpgrade();
      _vibrate();
      _saveData();
      notifyListeners();
    }
  }

  bool writeCode() {
    // Sınırsız Enerji kontrolü
    if (isInfiniteEnergy || energy >= GameConfig.energyCostPerClick) {
      double clickGain = codingSkill * prestigeMultiplier;
      money += clickGain;
      totalMoneyEarned += clickGain;

      if (!isInfiniteEnergy) {
        energy -= GameConfig.energyCostPerClick;
      }

      totalClicks++;

      // Proje ilerlemesi KALDIRILDI - sadece timer ile ilerleyecek
      // Bu kasma sorununu çözüyor

      if (Random().nextInt(100) < 1) skillPoints++;

      _vibrate();
      notifyListeners();
      return true;
    }

    return false;
  }

  void drinkCoffee() {
    if (money >= GameConfig.coffeeCost && energy < maxEnergy) {
      money -= GameConfig.coffeeCost;
      energy += GameConfig.coffeeEnergyBoost;
      if (energy > maxEnergy) energy = maxEnergy;
      _audio.playClick();
      notifyListeners();
    }
  }

  void startProject(Project project) {
    if (activeProject != null) return;

    activeProject = project;
    projectTotalTime = project.duration;
    projectTimeLeft = project.duration;

    double speedMultiplier = 1.0;
    if (unlockedSkills.contains('fast_coder')) speedMultiplier *= 0.8;
    if (unlockedSkills.contains('devops_ninja')) speedMultiplier *= 0.7;

    projectTimeLeft = (projectTimeLeft * speedMultiplier).toInt();
    projectTotalTime = projectTimeLeft;

    notifyListeners();

    _projectTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      projectTimeLeft--;
      if (projectTimeLeft <= 0) {
        _finishProject();
      }
      notifyListeners();
    });
  }

  void _finishProject() {
    _projectTimer?.cancel();
    if (activeProject == null) return;

    // Bug Check
    double bugChance = 0.3; // 30% base chance
    if (unlockedSkills.contains('debug_master')) bugChance = 0.15;
    if (unlockedSkills.contains('security_pro')) bugChance = 0.05;

    if (Random().nextDouble() < bugChance) {
      // Bug bulundu - proje askıda kalacak
      hasBug = true;
      totalBugsToFix = 10;
      bugsFixed = 0;
      _audio.playError();
      notifyListeners();
      return; // Ödül verilmeyecek, bug düzeltilene kadar bekleyecek
    }

    // Bug yoksa ödülü ver
    _giveProjectReward();
  }

  void fixBug() {
    if (!hasBug) return;

    bugsFixed++;
    _audio.playClick();

    if (bugsFixed >= totalBugsToFix) {
      // Tüm buglar düzeltildi
      hasBug = false;
      bugsFixed = 0;
      totalBugsToFix = 0;
      _giveProjectReward();
    }

    notifyListeners();
  }

  void _giveProjectReward() {
    if (activeProject == null) return;

    // Ödülü hesapla ve ver
    double reward = activeProject!.reward * prestigeMultiplier;
    money += reward;
    totalMoneyEarned += reward;
    skillPoints += 1;
    projectsCompleted++;

    // Tamamlanan projeyi sakla ve aktif projeyi temizle
    completedProject = activeProject;
    activeProject = null;
    projectTimeLeft = 0;
    projectTotalTime = 1;

    // Bug değişkenlerini sıfırla (eğer bug varsa)
    hasBug = false;
    bugsFixed = 0;
    totalBugsToFix = 0;

    // Her 2 projede bir reklam göster
    if (projectsCompleted % 2 == 0) {
      adHelper.showInterstitial();
    }

    _audio.playSuccess();
    _vibrate();
    _saveData();
    notifyListeners();
  }

  void closeProjectReport() {
    completedProject = null;
    notifyListeners();
  }

  void upgradePC() {
    if (money >= GameConfig.pcUpgradeCost) {
      money -= GameConfig.pcUpgradeCost;
      codingSkill += 5;
      _audio.playUpgrade();
      _vibrate();
      _saveData();
      notifyListeners();
    }
  }

  void hireFreelancer() {
    if (money >= freelancerCost) {
      money -= freelancerCost;
      freelancerCount++;
      _basePassiveIncome += GameConfig.freelancerIncome;
      freelancerCost *= 1.3;
      _audio.playUpgrade();
      _vibrate();
      _saveData();
      notifyListeners();
    }
  }

  void hireJuniorDev() {
    if (officeLevel >= 2 && money >= juniorDevCost) {
      money -= juniorDevCost;
      juniorDevCount++;
      _basePassiveIncome += GameConfig.juniorDevIncome;
      juniorDevCost *= 1.35;
      _audio.playUpgrade();
      _vibrate();
      _saveData();
      notifyListeners();
    }
  }

  void hireSeniorDev() {
    if (officeLevel >= 3 && money >= seniorDevCost) {
      money -= seniorDevCost;
      seniorDevCount++;
      _basePassiveIncome += GameConfig.seniorDevIncome;
      seniorDevCost *= 1.4;
      _audio.playUpgrade();
      _vibrate();
      _saveData();
      notifyListeners();
    }
  }

  void hireTeamLead() {
    if (officeLevel >= 4 && money >= teamLeadCost) {
      money -= teamLeadCost;
      teamLeadCount++;
      _basePassiveIncome += GameConfig.teamLeadIncome;
      teamLeadCost *= 1.5;
      _audio.playUpgrade();
      _vibrate();
      _saveData();
      notifyListeners();
    }
  }

  void hireArchitect() {
    if (officeLevel >= 5 && money >= architectCost) {
      money -= architectCost;
      architectCount++;
      _basePassiveIncome += GameConfig.architectIncome;
      architectCost *= 1.6;
      _audio.playUpgrade();
      _vibrate();
      _saveData();
      notifyListeners();
    }
  }

  void buyOfficeUpgrade(int level, double cost) {
    if (officeLevel == level - 1 && money >= cost) {
      money -= cost;
      officeLevel = level;

      if (level == 2) {
        maxEnergy = 150;
        energy = 150;
      } else if (level == 3) {
        maxEnergy = 200;
        energy = 200;
      } else if (level == 4) {
        maxEnergy = 250;
        energy = 250;
      } else if (level == 5) {
        maxEnergy = 300;
        energy = 300;
      } else if (level == 6) {
        maxEnergy = 400;
        energy = 400;
      } else if (level == 7) {
        maxEnergy = 500;
        energy = 500;
      } else if (level == 8) {
        maxEnergy = 750;
        energy = 750;
      } else if (level == 9) {
        maxEnergy = 1000;
        energy = 1000;
      } else if (level == 10) {
        maxEnergy = 2000;
        energy = 2000;
      }

      _audio.playUpgrade();
      _vibrate();
      _saveData();
      notifyListeners();

      // Show ad on office upgrade
      adHelper.showInterstitial();
    }
  }

  void buyWorkstation() {
    if (officeLevel >= 2 && money >= GameConfig.workstationCost) {
      money -= GameConfig.workstationCost;
      codingSkill += 100;
      _audio.playUpgrade();
      _vibrate();
      _saveData();
      notifyListeners();
    }
  }

  void buyGamingChair() {
    if (officeLevel >= 3 && money >= GameConfig.gamingChairCost) {
      money -= GameConfig.gamingChairCost;
      codingSkill += 250;
      _audio.playUpgrade();
      _vibrate();
      _saveData();
      notifyListeners();
    }
  }

  void buyServerRack() {
    if (officeLevel >= 4 && money >= GameConfig.serverRackCost) {
      money -= GameConfig.serverRackCost;
      codingSkill += 500;
      _audio.playUpgrade();
      _vibrate();
      _saveData();
      notifyListeners();
    }
  }

  void buySuperComputer() {
    if (officeLevel >= 5 && money >= GameConfig.superComputerCost) {
      money -= GameConfig.superComputerCost;
      codingSkill += 1000;
      _audio.playUpgrade();
      _vibrate();
      _saveData();
      notifyListeners();
    }
  }

  void hireAiResearcher() {
    if (officeLevel >= 6 && money >= aiResearcherCost) {
      money -= aiResearcherCost;
      aiResearcherCount++;
      _basePassiveIncome += GameConfig.aiResearcherIncome;
      aiResearcherCost *= 1.7;
      _audio.playUpgrade();
      _vibrate();
      _saveData();
      notifyListeners();
    }
  }

  void hireQuantumEngineer() {
    if (officeLevel >= 7 && money >= quantumEngineerCost) {
      money -= quantumEngineerCost;
      quantumEngineerCount++;
      _basePassiveIncome += GameConfig.quantumEngineerIncome;
      quantumEngineerCost *= 1.8;
      _audio.playUpgrade();
      _vibrate();
      _saveData();
      notifyListeners();
    }
  }

  void hireNeuralNetArchitect() {
    if (officeLevel >= 8 && money >= neuralNetArchitectCost) {
      money -= neuralNetArchitectCost;
      neuralNetArchitectCount++;
      _basePassiveIncome += GameConfig.neuralNetArchitectIncome;
      neuralNetArchitectCost *= 1.9;
      _audio.playUpgrade();
      _vibrate();
      _saveData();
      notifyListeners();
    }
  }

  void hireGalacticCTO() {
    if (officeLevel >= 9 && money >= galacticCTOCost) {
      money -= galacticCTOCost;
      galacticCTOCount++;
      _basePassiveIncome += GameConfig.galacticCTOIncome;
      galacticCTOCost *= 2.0;
      _audio.playUpgrade();
      _vibrate();
      _saveData();
      notifyListeners();
    }
  }

  void hireUniversalCoder() {
    if (officeLevel >= 10 && money >= universalCoderCost) {
      money -= universalCoderCost;
      universalCoderCount++;
      _basePassiveIncome += GameConfig.universalCoderIncome;
      universalCoderCost *= 2.5;
      _audio.playUpgrade();
      _vibrate();
      _saveData();
      notifyListeners();
    }
  }

  void buyHardwareUpgrade(double cost, double skillBoost) {
    if (money >= cost) {
      money -= cost;
      codingSkill += skillBoost;
      _audio.playUpgrade();
      _vibrate();
      _saveData();
      notifyListeners();
    }
  }

  void completeTutorial() {
    tutorialCompleted = true;
    _saveData();
    notifyListeners();
  }

  void changeLocale(Locale locale) {
    currentLocale = locale;
    _saveData();
    notifyListeners();
  }

  Future<void> _vibrate() async {
    try {
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: 50);
      }
    } catch (e) {
      // Fail silently
    }
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _projectTimer?.cancel();
    _playTimeTimer?.cancel();
    _infiniteEnergyTimer?.cancel();
    super.dispose();
  }
}
