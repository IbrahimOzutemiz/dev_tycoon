import 'package:flutter/material.dart';

class Achievement {
  final String id;
  final String titleEn;
  final String titleTr;
  final String descriptionEn;
  final String descriptionTr;
  final IconData icon;
  final int rewardMoney;
  final int rewardSkillPoints;
  final bool Function(Map<String, dynamic> stats) checkUnlocked;

  Achievement({
    required this.id,
    required this.titleEn,
    required this.titleTr,
    required this.descriptionEn,
    required this.descriptionTr,
    required this.icon,
    this.rewardMoney = 0,
    this.rewardSkillPoints = 1,
    required this.checkUnlocked,
  });

  static List<Achievement> getAllAchievements() {
    return [
      // Money Achievements
      Achievement(
        id: 'first_1000',
        titleEn: 'First \$1,000',
        titleTr: 'İlk 1.000\$',
        descriptionEn: 'Earn your first \$1,000',
        descriptionTr: 'İlk 1.000\$ kazanın',
        icon: Icons.attach_money,
        rewardMoney: 500,
        checkUnlocked: (stats) => stats['totalMoneyEarned'] >= 1000,
      ),
      Achievement(
        id: 'money_10k',
        titleEn: 'Big Earner',
        titleTr: 'Büyük Kazanç',
        descriptionEn: 'Earn \$10,000 total',
        descriptionTr: 'Toplam 10.000\$ kazanın',
        icon: Icons.monetization_on,
        rewardMoney: 2000,
        rewardSkillPoints: 2,
        checkUnlocked: (stats) => stats['totalMoneyEarned'] >= 10000,
      ),
      Achievement(
        id: 'money_100k',
        titleEn: 'Wealthy Developer',
        titleTr: 'Zengin Geliştirici',
        descriptionEn: 'Earn \$100,000 total',
        descriptionTr: 'Toplam 100.000\$ kazanın',
        icon: Icons.diamond,
        rewardMoney: 10000,
        rewardSkillPoints: 5,
        checkUnlocked: (stats) => stats['totalMoneyEarned'] >= 100000,
      ),

      // Project Achievements
      Achievement(
        id: 'first_project',
        titleEn: 'First Client',
        titleTr: 'İlk Müşteri',
        descriptionEn: 'Complete your first project',
        descriptionTr: 'İlk projenizi tamamlayın',
        icon: Icons.work,
        rewardMoney: 300,
        checkUnlocked: (stats) => stats['projectsCompleted'] >= 1,
      ),
      Achievement(
        id: 'project_10',
        titleEn: 'Experienced',
        titleTr: 'Deneyimli',
        descriptionEn: 'Complete 10 projects',
        descriptionTr: '10 proje tamamlayın',
        icon: Icons.workspace_premium,
        rewardMoney: 1000,
        rewardSkillPoints: 2,
        checkUnlocked: (stats) => stats['projectsCompleted'] >= 10,
      ),
      Achievement(
        id: 'project_50',
        titleEn: 'Project Master',
        titleTr: 'Proje Ustası',
        descriptionEn: 'Complete 50 projects',
        descriptionTr: '50 proje tamamlayın',
        icon: Icons.emoji_events,
        rewardMoney: 5000,
        rewardSkillPoints: 5,
        checkUnlocked: (stats) => stats['projectsCompleted'] >= 50,
      ),

      // Employee Achievements
      Achievement(
        id: 'first_hire',
        titleEn: 'Team Builder',
        titleTr: 'Takım Kurucu',
        descriptionEn: 'Hire your first employee',
        descriptionTr: 'İlk çalışanınızı işe alın',
        icon: Icons.person_add,
        rewardMoney: 500,
        checkUnlocked: (stats) => stats['totalEmployees'] >= 1,
      ),
      Achievement(
        id: 'hire_5',
        titleEn: 'Small Team',
        titleTr: 'Küçük Takım',
        descriptionEn: 'Hire 5 employees',
        descriptionTr: '5 çalışan işe alın',
        icon: Icons.groups,
        rewardMoney: 1500,
        rewardSkillPoints: 2,
        checkUnlocked: (stats) => stats['totalEmployees'] >= 5,
      ),
      Achievement(
        id: 'hire_20',
        titleEn: 'Big Company',
        titleTr: 'Büyük Şirket',
        descriptionEn: 'Hire 20 employees',
        descriptionTr: '20 çalışan işe alın',
        icon: Icons.business_center,
        rewardMoney: 10000,
        rewardSkillPoints: 5,
        checkUnlocked: (stats) => stats['totalEmployees'] >= 20,
      ),

      // Day Achievements
      Achievement(
        id: 'day_50',
        titleEn: 'Persistent',
        titleTr: 'Kararlı',
        descriptionEn: 'Reach day 50',
        descriptionTr: '50. güne ulaşın',
        icon: Icons.calendar_today,
        rewardMoney: 1000,
        rewardSkillPoints: 2,
        checkUnlocked: (stats) => stats['currentDay'] >= 50,
      ),
      Achievement(
        id: 'day_100',
        titleEn: 'Dedicated',
        titleTr: 'Adanmış',
        descriptionEn: 'Reach day 100',
        descriptionTr: '100. güne ulaşın',
        icon: Icons.event_available,
        rewardMoney: 5000,
        rewardSkillPoints: 5,
        checkUnlocked: (stats) => stats['currentDay'] >= 100,
      ),

      // Click Achievements
      Achievement(
        id: 'click_1000',
        titleEn: 'Clicker',
        titleTr: 'Tıklayıcı',
        descriptionEn: 'Click 1,000 times',
        descriptionTr: '1.000 kez tıklayın',
        icon: Icons.touch_app,
        rewardMoney: 500,
        checkUnlocked: (stats) => stats['totalClicks'] >= 1000,
      ),
      Achievement(
        id: 'click_10000',
        titleEn: 'Click Master',
        titleTr: 'Tıklama Ustası',
        descriptionEn: 'Click 10,000 times',
        descriptionTr: '10.000 kez tıklayın',
        icon: Icons.ads_click,
        rewardMoney: 3000,
        rewardSkillPoints: 3,
        checkUnlocked: (stats) => stats['totalClicks'] >= 10000,
      ),

      // Office Achievements
      Achievement(
        id: 'plaza_office',
        titleEn: 'Moving Up',
        titleTr: 'Yükseliş',
        descriptionEn: 'Move to Plaza Office',
        descriptionTr: 'Plaza Ofisine taşının',
        icon: Icons.business,
        rewardMoney: 2000,
        rewardSkillPoints: 2,
        checkUnlocked: (stats) => stats['officeLevel'] >= 2,
      ),
      Achievement(
        id: 'tech_campus',
        titleEn: 'Tech Giant',
        titleTr: 'Teknoloji Devi',
        descriptionEn: 'Reach Tech Campus',
        descriptionTr: 'Tech Campus\'e ulaşın',
        icon: Icons.apartment,
        rewardMoney: 50000,
        rewardSkillPoints: 10,
        checkUnlocked: (stats) => stats['officeLevel'] >= 5,
      ),

      // Skill Achievements
      Achievement(
        id: 'skill_5',
        titleEn: 'Skilled',
        titleTr: 'Yetenekli',
        descriptionEn: 'Unlock 5 skills',
        descriptionTr: '5 yetenek açın',
        icon: Icons.stars,
        rewardMoney: 2000,
        rewardSkillPoints: 3,
        checkUnlocked: (stats) => stats['unlockedSkills'] >= 5,
      ),
      Achievement(
        id: 'all_skills',
        titleEn: 'Master Developer',
        titleTr: 'Usta Geliştirici',
        descriptionEn: 'Unlock all skills',
        descriptionTr: 'Tüm yetenekleri açın',
        icon: Icons.military_tech,
        rewardMoney: 20000,
        rewardSkillPoints: 10,
        checkUnlocked: (stats) => stats['unlockedSkills'] >= 10,
      ),
    ];
  }
}
