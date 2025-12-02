import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class CodeBackground extends StatefulWidget {
  final bool isAnimating;

  const CodeBackground({super.key, required this.isAnimating});

  @override
  State<CodeBackground> createState() => _CodeBackgroundState();
}

class _CodeBackgroundState extends State<CodeBackground>
    with SingleTickerProviderStateMixin {
  final List<String> _codeSnippets = [
    "void main() {",
    "  runApp(MyApp());",
    "}",
    "if (success) {",
    "  money++;",
    "}",
    "await future;",
    "return true;",
    "class Developer {",
    "  int skills = 100;",
    "}",
    "print('Hello World');",
    "var bug = false;",
    "git commit -m 'fix';",
    "while(isAlive) {",
    "  code();",
    "}",
    "import 'package:flutter';",
    "setState(() {});",
    "// TODO: Refactor",
    "try { ... } catch (e)",
    "const pi = 3.14;",
    "final user = User();",
    "debugPrint('Test');",
  ];

  late AnimationController _controller;
  final List<_CodeLine> _lines = [];
  final Random _random = Random();
  Timer? _spawnTimer;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 10))
          ..addListener(() {
            setState(() {
              // Animasyon her karesinde satırları yukarı taşı
              for (var line in _lines) {
                line.y -= line.speed;
              }
              // Ekrandan çıkanları temizle
              _lines.removeWhere((line) => line.y < -0.2);
            });
          });

    if (widget.isAnimating) {
      _startAnimation();
    }
  }

  void _startAnimation() {
    _controller.repeat();
    _spawnTimer = Timer.periodic(const Duration(milliseconds: 300), (timer) {
      if (!mounted) return;
      setState(() {
        _lines.add(
          _CodeLine(
            text: _codeSnippets[_random.nextInt(_codeSnippets.length)],
            y: 1.2, // Aşağıdan başla
            x: _random.nextDouble() * 0.8 + 0.1, // Rastgele yatay pozisyon
            speed: 0.002 + _random.nextDouble() * 0.003, // Rastgele hız
            opacity: 0.3 + _random.nextDouble() * 0.4, // Rastgele şeffaflık
            size: 8.0 + _random.nextDouble() * 4.0, // Rastgele boyut
          ),
        );
      });
    });
  }

  void _stopAnimation() {
    _controller.stop();
    _spawnTimer?.cancel();
  }

  @override
  void didUpdateWidget(CodeBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isAnimating && !oldWidget.isAnimating) {
      _startAnimation();
    } else if (!widget.isAnimating && oldWidget.isAnimating) {
      _stopAnimation();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _spawnTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Container(
        color: Colors.black.withOpacity(0.3), // Hafif koyu arka plan
        child: Stack(
          children: _lines.map((line) {
            return Positioned(
              left: line.x * 200, // Genişliğe göre ayarla
              top:
                  line.y *
                  200, // Yüksekliğe göre ayarla (Buton boyutu yaklaşık 200-300px)
              child: Text(
                line.text,
                style: TextStyle(
                  color: Colors.greenAccent.withOpacity(line.opacity),
                  fontSize: line.size,
                  fontFamily: 'Courier', // Kod gibi görünmesi için
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _CodeLine {
  String text;
  double y;
  double x;
  double speed;
  double opacity;
  double size;

  _CodeLine({
    required this.text,
    required this.y,
    required this.x,
    required this.speed,
    required this.opacity,
    required this.size,
  });
}
