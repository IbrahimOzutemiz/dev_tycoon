class GameConfig {
  // Costs (Maliyetleri Artırdık)
  static const double pcUpgradeCost = 250; // Level 1 Hardware
  static const double initialFreelancerCost = 750; // Level 1 Employee

  static const double initialJuniorDevCost = 2500; // Level 2 Employee (YENİ)
  static const double workstationCost = 3000; // Level 2 Hardware

  static const double initialSeniorDevCost = 10000; // Level 3 Employee
  static const double gamingChairCost = 15000; // Level 3 Hardware (YENİ)

  static const double initialTeamLeadCost = 40000; // Level 4 Employee
  static const double serverRackCost = 60000; // Level 4 Hardware (YENİ)

  static const double initialArchitectCost = 150000; // Level 5 Employee
  static const double superComputerCost = 250000; // Level 5 Hardware (YENİ)

  static const double coffeeCost = 50;

  // Office Costs (Ofisler çok daha pahalı)
  static const double plazaOfficeCost = 15000;
  static const double coworkingSpaceCost = 50000;
  static const double startupHubCost = 200000;
  static const double techCampusCost = 1000000;
  static const double innovationCenterCost = 5000000; // Level 6
  static const double siliconValleyHQCost = 25000000; // Level 7
  static const double spaceStationCost = 100000000; // Level 8
  static const double moonBaseCost = 500000000; // Level 9
  static const double marsColonyCost = 2000000000; // Level 10

  // New Hardware Costs
  static const double quantumComputerCost = 5000000; // Level 6
  static const double neuralInterfaceCost = 25000000; // Level 7
  static const double holographicSetupCost = 100000000; // Level 8
  static const double zeroGWorkstationCost = 500000000; // Level 9
  static const double dysonSphereServerCost = 2500000000; // Level 10

  // Energy
  static const double maxEnergyBase = 100;
  static const double energyCostPerClick = 8; // Tıklama daha yorucu
  static const double coffeeEnergyBoost = 50;
  static const double energyRegenRate = 0.5; // Enerji daha yavaş doluyor
  static const double energyRegenRateFast = 1.5;

  // Passive Income (Gelirleri Düşürdük - Zorlaştırma)
  static const double freelancerIncome = 5; // Level 1
  static const double juniorDevIncome = 20; // Level 2 (YENİ)
  static const double seniorDevIncome = 80; // Level 3
  static const double teamLeadIncome = 250; // Level 4
  static const double architectIncome = 800; // Level 5
  static const double aiResearcherIncome = 2500; // Level 6
  static const double quantumEngineerIncome = 8000; // Level 7
  static const double neuralNetArchitectIncome = 25000; // Level 8
  static const double galacticCTOIncome = 80000; // Level 9
  static const double universalCoderIncome = 300000; // Level 10

  // Initial Costs for New Employees
  static const double initialAiResearcherCost = 1000000; // Level 6
  static const double initialQuantumEngineerCost = 5000000; // Level 7
  static const double initialNeuralNetArchitectCost = 25000000; // Level 8
  static const double initialGalacticCTOCost = 100000000; // Level 9
  static const double initialUniversalCoderCost = 500000000; // Level 10

  // Skill Costs (Yetenek puanı kasmak zorlaştı)
  static const int agileCost = 10;
  static const int coffeeLoverCost = 15;
  static const int managerCost = 25;
  static const int fastCoderCost = 15;
  static const int debugMasterCost = 20;
  static const int aiAssistantCost = 40;
  static const int cloudExpertCost = 35;
  static const int securityProCost = 50;
  static const int devOpsCost = 45;
  static const int fullStackCost = 100;

  // Prestige / Investor System
  static const double prestigeThreshold = 5000000; // Prestige için 5M$ lazım
  static const double revenuePerInvestorPoint =
      0.05; // Her yatırımcı sadece %5 bonus verir

  // Random Event Chance (Olayları Nadirleştirdik)
  // 0.2 demek: Saniyede %0.2 ihtimal. Ortalama 8-9 dakikada bir.
  static const double randomEventChance = 0.2;

  // Save Interval
  static const int saveIntervalDays = 5;
}
