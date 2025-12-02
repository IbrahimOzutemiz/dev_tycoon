import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart'; // Eklendi
import 'logic/game_provider.dart';
import 'screens/dashboard.dart';
import 'screens/tutorial_screen.dart';
import 'l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Ads
  await MobileAds.instance.initialize();

  // Initialize Database
  await Hive.initFlutter();
  await Hive.openBox('gameBox');

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => GameProvider())],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dev Tycoon',
      theme: ThemeData.dark().copyWith(
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
        primaryColor: const Color(0xFF2D2D44),
        scaffoldBackgroundColor: const Color(0xFF1E1E2E),
      ),
      locale: game.currentLocale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('tr')],
      home: const GameHome(),
    );
  }
}

class GameHome extends StatefulWidget {
  const GameHome({super.key});

  @override
  State<GameHome> createState() => _GameHomeState();
}

class _GameHomeState extends State<GameHome> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final game = context.read<GameProvider>();
      if (!game.tutorialCompleted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TutorialScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const DashboardScreen();
  }
}
