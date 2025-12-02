class Project {
  final String id;
  final String nameEn;
  final String nameTr;
  final String descriptionEn;
  final String descriptionTr;
  final int duration;
  final double reward;
  final int requiredOfficeLevel;

  Project({
    required this.id,
    required this.nameEn,
    required this.nameTr,
    required this.descriptionEn,
    required this.descriptionTr,
    required this.duration,
    required this.reward,
    this.requiredOfficeLevel = 1,
  });

  static List<Project> getAllProjects() {
    return [
      // Level 1 Projects (Garage)
      Project(
        id: 'simple_website',
        nameEn: 'Simple Website',
        nameTr: 'Basit Web Sitesi',
        descriptionEn: 'Quick small job',
        descriptionTr: 'Ufak ve hızlı iş',
        duration: 30,
        reward: 300,
        requiredOfficeLevel: 1,
      ),
      Project(
        id: 'landing_page',
        nameEn: 'Landing Page',
        nameTr: 'Açılış Sayfası',
        descriptionEn: 'Marketing page',
        descriptionTr: 'Pazarlama sayfası',
        duration: 45,
        reward: 500,
        requiredOfficeLevel: 1,
      ),
      Project(
        id: 'blog_theme',
        nameEn: 'Blog Theme',
        nameTr: 'Blog Teması',
        descriptionEn: 'Wordpress theme',
        descriptionTr: 'Wordpress teması',
        duration: 60,
        reward: 750,
        requiredOfficeLevel: 1,
      ),
      Project(
        id: 'portfolio_site',
        nameEn: 'Portfolio Site',
        nameTr: 'Portfolyo Sitesi',
        descriptionEn: 'Showcase work',
        descriptionTr: 'İşlerini sergile',
        duration: 70,
        reward: 900,
        requiredOfficeLevel: 1,
      ),

      // Level 2 Projects (Plaza)
      Project(
        id: 'ecommerce',
        nameEn: 'E-Commerce App',
        nameTr: 'E-Ticaret Uygulaması',
        descriptionEn: 'Pays well',
        descriptionTr: 'İyi öder',
        duration: 90,
        reward: 2000,
        requiredOfficeLevel: 2,
      ),
      Project(
        id: 'mobile_app',
        nameEn: 'Mobile App',
        nameTr: 'Mobil Uygulama',
        descriptionEn: 'Android & iOS',
        descriptionTr: 'Android & iOS',
        duration: 120,
        reward: 3500,
        requiredOfficeLevel: 2,
      ),
      Project(
        id: 'crm_system',
        nameEn: 'CRM System',
        nameTr: 'CRM Sistemi',
        descriptionEn: 'Management tool',
        descriptionTr: 'Yönetim aracı',
        duration: 140,
        reward: 4500,
        requiredOfficeLevel: 2,
      ),

      // Level 3 Projects (Co-working)
      Project(
        id: 'ai_model',
        nameEn: 'AI Model',
        nameTr: 'Yapay Zeka Modeli',
        descriptionEn: 'Complex logic',
        descriptionTr: 'Karmaşık mantık',
        duration: 180,
        reward: 8000,
        requiredOfficeLevel: 3,
      ),
      Project(
        id: 'blockchain_app',
        nameEn: 'Blockchain App',
        nameTr: 'Blockchain Uygulaması',
        descriptionEn: 'Decentralized',
        descriptionTr: 'Merkeziyetsiz',
        duration: 200,
        reward: 9500,
        requiredOfficeLevel: 3,
      ),
      Project(
        id: 'saas_platform',
        nameEn: 'SaaS Platform',
        nameTr: 'SaaS Platformu',
        descriptionEn: 'Subscription based',
        descriptionTr: 'Abonelik tabanlı',
        duration: 240,
        reward: 12000,
        requiredOfficeLevel: 3,
      ),

      // Level 4 Projects (Startup Hub)
      Project(
        id: 'enterprise_software',
        nameEn: 'Enterprise Soft.',
        nameTr: 'Kurumsal Yazılım',
        descriptionEn: 'Big scale',
        descriptionTr: 'Büyük ölçek',
        duration: 300,
        reward: 25000,
        requiredOfficeLevel: 4,
      ),
      Project(
        id: 'cloud_infrastructure',
        nameEn: 'Cloud Infrastructure',
        nameTr: 'Bulut Altyapısı',
        descriptionEn: 'Scalable',
        descriptionTr: 'Ölçeklenebilir',
        duration: 360,
        reward: 30000,
        requiredOfficeLevel: 4,
      ),

      // Level 5 Projects (Tech Campus)
      Project(
        id: 'quantum_computing',
        nameEn: 'Quantum Comp.',
        nameTr: 'Kuantum Bilişim',
        descriptionEn: 'Future tech',
        descriptionTr: 'Geleceğin teknolojisi',
        duration: 600,
        reward: 150000,
        requiredOfficeLevel: 5,
      ),
      Project(
        id: 'metaverse_platform',
        nameEn: 'Metaverse Platform',
        nameTr: 'Metaverse Platformu',
        descriptionEn: 'Virtual world',
        descriptionTr: 'Sanal dünya',
        duration: 720,
        reward: 200000,
        requiredOfficeLevel: 5,
      ),
    ];
  }

  static List<Project> getAvailableProjects(int officeLevel) {
    return getAllProjects()
        .where((p) => p.requiredOfficeLevel <= officeLevel)
        .toList();
  }
}
