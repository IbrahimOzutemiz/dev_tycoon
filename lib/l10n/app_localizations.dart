import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // Main UI
      'app_title': 'Dev Tycoon',
      'cash': 'CASH',
      'day': 'DAY',
      'income': 'INCOME',
      'write_code': 'WRITE CODE',
      'speed_up': 'SPEED UP!',
      'energy': 'ENERGY',
      'management_panel': 'MANAGEMENT PANEL',
      'projects': 'Projects',
      'start_simulation': 'START SIMULATION',

      // Offline Earnings
      'welcome_back': 'Welcome Back!',
      'offline_earnings': 'While you were away, your team earned:',
      'collect': 'Collect',

      // PRESTIGE & SETTINGS
      'prestige': 'Exit Strategy',
      'prestige_desc': 'Sell company & restart with investors.',
      'current_investors': 'Investors',
      'potential_investors': 'Potential',
      'investor_bonus': 'Bonus',
      'sell_company': 'SELL COMPANY',
      'prestige_confirm': 'Are you sure? You will lose money and upgrades.',
      'not_enough_money': 'Need \$5M to sell company',

      // Energy
      'energy_depleted': 'Energy Depleted! Drink Coffee ☕',

      // Upgrades
      'upgrade_hardware': 'Upgrade Hardware',
      'click_power': 'Click Power',
      'hire_junior': 'Hire Junior Dev',
      'hire_senior': 'Hire Senior Dev',
      'hire_lead': 'Hire Team Lead',
      'hire_architect': 'Hire Architect',
      'passive_income': 'Passive Income',
      'move_to_plaza': 'MOVE TO PLAZA OFFICE',
      'move_to_coworking': 'MOVE TO CO-WORKING',
      'move_to_startup': 'MOVE TO STARTUP HUB',
      'move_to_campus': 'MOVE TO TECH CAMPUS',
      'unlock_new_staff': 'Unlock new staff!',
      'unlock_advanced': 'Unlock advanced features!',
      'workstation': 'Setup Workstation',

      // Skills
      'skill_tree': 'Skill Tree',
      'points': 'Points',
      'agile_coding': 'Agile Coding',
      'coffee_lover': 'Coffee Lover',
      'project_manager': 'Project Manager',
      'fast_fingers': 'Fast Fingers',
      'debug_master': 'Debug Master',
      'ai_assistant': 'AI Assistant',
      'cloud_expert': 'Cloud Expert',
      'security_pro': 'Security Pro',
      'devops_ninja': 'DevOps Ninja',
      'full_stack': 'Full Stack Master',

      'agile_desc': 'Click power +20',
      'coffee_desc': 'Energy regens 3x faster',
      'manager_desc': 'Passive income +20%',
      'fast_desc': 'Projects finish 20% faster',
      'debug_desc': 'Click power +30',
      'ai_desc': 'Auto-complete 10% of projects',
      'cloud_desc': 'Passive income +30%',
      'security_desc': 'Random events are positive',
      'devops_desc': 'Projects finish 30% faster',
      'fullstack_desc': 'All bonuses +50%',

      // Projects
      'client_projects': 'Client Projects',
      'duration': 'Duration',
      'reward': 'Reward',
      'start': 'Start',
      'project_completed': 'PROJECT COMPLETED! 🎉',
      'skill_point': 'Skill Point',
      'collect_reward': 'Collect Reward',

      // Achievements
      'achievements': 'Achievements',
      'unlocked': 'Unlocked',
      'locked': 'Locked',
      'progress': 'Progress',
      'new_achievement': 'NEW ACHIEVEMENT!',

      // Stats
      'statistics': 'Statistics',
      'total_money_earned': 'Total Money Earned',
      'projects_completed': 'Projects Completed',
      'total_clicks': 'Total Clicks',
      'total_employees': 'Total Employees',
      'play_time': 'Play Time',
      'highest_income': 'Highest Daily Income',

      // Settings
      'settings': 'Settings',
      'sound_effects': 'Sound Effects',
      'background_music': 'Background Music',
      'sound_volume': 'Sound Volume',
      'music_volume': 'Music Volume',
      'language': 'Language',
      'reset_game': 'Hard Reset',
      'reset_confirm':
          'Are you sure you want to reset all progress completely?',
      'yes': 'Yes',
      'no': 'No',
      'cancel': 'Cancel',
      'close': 'Close',
      'ok': 'OK',
      'next': 'Next',
      'skip': 'Skip',
      'got_it': 'Got It!',

      'tutorial_welcome': 'Welcome to Dev Tycoon!',
      'tutorial_1': 'Tap to write code and earn money',
      'tutorial_2': 'Watch your energy! Drink coffee',
      'tutorial_3': 'Complete projects for rewards',
      'tutorial_4': 'Hire staff for passive income',
      'tutorial_5': 'Unlock skills',
      'tutorial_6': 'Upgrade office',

      // New Offices
      'move_to_innovation': 'MOVE TO INNOVATION CENTER',
      'move_to_silicon': 'MOVE TO SILICON VALLEY',
      'move_to_space': 'MOVE TO SPACE STATION',
      'move_to_moon': 'MOVE TO MOON BASE',
      'move_to_mars': 'MOVE TO MARS COLONY',

      // New Employees
      'hire_ai_researcher': 'Hire AI Researcher',
      'hire_quantum_engineer': 'Hire Quantum Eng.',
      'hire_neural_architect': 'Hire Neural Architect',
      'hire_galactic_cto': 'Hire Galactic CTO',
      'hire_universal_coder': 'Hire Universal Coder',

      // New Hardware
      'build_gaming_chair': 'Buy Gaming Chair',
      'build_server_rack': 'Install Server Rack',
      'build_super_computer': 'Build Super Computer',
      'build_quantum': 'Build Quantum PC',
      'build_neural': 'Install Neural Interface',
      'build_holographic': 'Holographic Setup',
      'build_zerog': 'Zero-G Workstation',
      'build_dyson': 'Dyson Sphere Server',
    },
    'tr': {
      // Main UI
      'app_title': 'Dev Tycoon',
      'cash': 'KASA',
      'day': 'GÜN',
      'income': 'GELİR',
      'write_code': 'KOD YAZ',
      'speed_up': 'HIZLANDIR!',
      'energy': 'ENERJİ',
      'management_panel': 'YÖNETİM PANELİ',
      'projects': 'Projeler',
      'start_simulation': 'SİMÜLASYONU BAŞLAT',

      // Offline Earnings
      'welcome_back': 'Tekrar Hoşgeldin!',
      'offline_earnings': 'Sen yokken ekibin çalıştı:',
      'collect': 'Topla',

      // PRESTIGE & SETTINGS
      'prestige': 'Çıkış Stratejisi',
      'prestige_desc': 'Şirketi sat ve yatırımcılarla sıfırdan başla.',
      'current_investors': 'Yatırımcılar',
      'potential_investors': 'Potansiyel',
      'investor_bonus': 'Bonus',
      'sell_company': 'ŞİRKETİ SAT',
      'prestige_confirm': 'Emin misin? Para ve ofis gidecek.',
      'not_enough_money': 'Satış için 5M\$ gerekli',

      // Energy
      'energy_depleted': 'Enerjin Bitti! Kahve İç ☕',

      // Upgrades
      'upgrade_hardware': 'Donanım Yükselt',
      'click_power': 'Tıklama gücü',
      'hire_junior': 'Junior Dev Al',
      'hire_senior': 'Senior Dev Al',
      'hire_lead': 'Team Lead Al',
      'hire_architect': 'Architect Al',
      'passive_income': 'Pasif Gelir',
      'move_to_plaza': 'PLAZA OFİSİNE GEÇ',
      'move_to_coworking': 'CO-WORKING\'E GEÇ',
      'move_to_startup': 'STARTUP HUB\'A GEÇ',
      'move_to_campus': 'TECH CAMPUS\'E GEÇ',
      'unlock_new_staff': 'Yeni personeller!',
      'unlock_advanced': 'Gelişmiş özellikler!',
      'workstation': 'İş İstasyonu Kur',

      // Skills
      'skill_tree': 'Yetenek Ağacı',
      'points': 'Puan',
      'agile_coding': 'Agile Kodlama',
      'coffee_lover': 'Kahve Sever',
      'project_manager': 'Proje Yöneticisi',
      'fast_fingers': 'Hızlı Parmaklar',
      'debug_master': 'Debug Ustası',
      'ai_assistant': 'AI Asistan',
      'cloud_expert': 'Bulut Uzmanı',
      'security_pro': 'Güvenlik Uzmanı',
      'devops_ninja': 'DevOps Ninjası',
      'full_stack': 'Full Stack Usta',

      'agile_desc': 'Tıklama gücü +20',
      'coffee_desc': 'Enerji 3x hızlı dolar',
      'manager_desc': 'Pasif gelir %20 artar',
      'fast_desc': 'Projeler %20 hızlı biter',
      'debug_desc': 'Tıklama gücü +30',
      'ai_desc': 'Projelerin %10\'u oto biter',
      'cloud_desc': 'Pasif gelir %30 artar',
      'security_desc': 'Rastgele olaylar pozitif',
      'devops_desc': 'Projeler %30 hızlı biter',
      'fullstack_desc': 'Tüm bonuslar %50 artar',

      // Projects
      'client_projects': 'Müşteri Projeleri',
      'duration': 'Süre',
      'reward': 'Ödül',
      'start': 'Başla',
      'project_completed': 'PROJE TAMAMLANDI! 🎉',
      'skill_point': 'Yetenek Puanı',
      'collect_reward': 'Ödülü Al',

      // Achievements
      'achievements': 'Başarımlar',
      'unlocked': 'Açıldı',
      'locked': 'Kilitli',
      'progress': 'İlerleme',
      'new_achievement': 'YENİ BAŞARIM!',

      // Stats
      'statistics': 'İstatistikler',
      'total_money_earned': 'Toplam Kazanılan',
      'projects_completed': 'Biten Projeler',
      'total_clicks': 'Toplam Tıklama',
      'total_employees': 'Toplam Çalışan',
      'play_time': 'Oyun Süresi',
      'highest_income': 'Maks Günlük Gelir',

      // Settings
      'settings': 'Ayarlar',
      'sound_effects': 'Ses Efektleri',
      'background_music': 'Müzik',
      'sound_volume': 'Ses Seviyesi',
      'music_volume': 'Müzik Seviyesi',
      'language': 'Dil',
      'reset_game': 'Oyunu Sıfırla (Hard Reset)',
      'reset_confirm': 'Her şey silinecek. Emin misin?',
      'yes': 'Evet',
      'no': 'Hayır',
      'cancel': 'İptal',
      'close': 'Kapat',
      'ok': 'Tamam',
      'next': 'İleri',
      'skip': 'Geç',
      'got_it': 'Anladım!',

      'tutorial_welcome': 'Dev Tycoon\'a Hoş Geldin!',
      'tutorial_1': 'Tıklayarak kod yaz ve para kazan',
      'tutorial_2': 'Enerjine dikkat et! Kahve iç',
      'tutorial_3': 'Proje tamamlayarak ödül kazan',
      'tutorial_4': 'Pasif gelir için eleman al',
      'tutorial_5': 'Yeteneklerini geliştir',
      'tutorial_6': 'Ofisini büyüt',

      // New Offices
      'move_to_innovation': 'İNOVASYON MERKEZİNE GEÇ',
      'move_to_silicon': 'SİLİKON VADİSİ\'NE GEÇ',
      'move_to_space': 'UZAY İSTASYONUNA GEÇ',
      'move_to_moon': 'AY ÜSSÜNE GEÇ',
      'move_to_mars': 'MARS KOLONİSİNE GEÇ',

      // New Employees
      'hire_ai_researcher': 'AI Araştırmacı Al',
      'hire_quantum_engineer': 'Kuantum Müh. Al',
      'hire_neural_architect': 'Sinir Ağı Mimarı Al',
      'hire_galactic_cto': 'Galaktik CTO Al',
      'hire_universal_coder': 'Evrensel Kodlayıcı Al',

      // New Hardware
      'build_gaming_chair': 'Oyuncu Koltuğu Al',
      'build_server_rack': 'Sunucu Kabini Kur',
      'build_super_computer': 'Süper Bilgisayar Kur',
      'build_quantum': 'Kuantum Bilgisayar Kur',
      'build_neural': 'Nöral Arayüz Tak',
      'build_holographic': 'Holografik Kurulum',
      'build_zerog': 'Sıfır-G İstasyonu',
      'build_dyson': 'Dyson Küresi Sunucu',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'tr'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
