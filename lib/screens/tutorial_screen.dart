import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../logic/game_provider.dart';
import '../l10n/app_localizations.dart';

class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  int _currentPage = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 5) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finishTutorial();
    }
  }

  void _finishTutorial() {
    context.read<GameProvider>().completeTutorial();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    final List<TutorialPage> pages = [
      TutorialPage(
        icon: Icons.waving_hand,
        title: loc.translate('tutorial_welcome'),
        description: loc.translate('tutorial_1'),
        color: Colors.blue,
      ),
      TutorialPage(
        icon: Icons.battery_charging_full,
        title: loc.translate('energy'),
        description: loc.translate('tutorial_2'),
        color: Colors.green,
      ),
      TutorialPage(
        icon: Icons.work,
        title: loc.translate('projects'),
        description: loc.translate('tutorial_3'),
        color: Colors.orange,
      ),
      TutorialPage(
        icon: Icons.people,
        title: loc.translate('hire_junior'),
        description: loc.translate('tutorial_4'),
        color: Colors.purple,
      ),
      TutorialPage(
        icon: Icons.stars,
        title: loc.translate('skill_tree'),
        description: loc.translate('tutorial_5'),
        color: Colors.yellow,
      ),
      TutorialPage(
        icon: Icons.business,
        title: loc.translate('upgrade_hardware'),
        description: loc.translate('tutorial_6'),
        color: Colors.cyan,
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: pages.length,
                itemBuilder: (context, index) {
                  return _buildPage(pages[index]);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _finishTutorial,
                    child: Text(
                      loc.translate('skip'),
                      style: const TextStyle(color: Colors.white60),
                    ),
                  ),
                  Row(
                    children: List.generate(
                      pages.length,
                      (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _currentPage == index
                              ? Colors.white
                              : Colors.white30,
                        ),
                      ),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 12,
                      ),
                    ),
                    onPressed: _nextPage,
                    child: Text(
                      _currentPage == pages.length - 1
                          ? loc.translate('got_it')
                          : loc.translate('next'),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(TutorialPage page) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(page.icon, size: 120, color: page.color),
          const SizedBox(height: 40),
          Text(
            page.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Text(
            page.description,
            style: const TextStyle(color: Colors.white70, fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class TutorialPage {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  TutorialPage({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });
}
