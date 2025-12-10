import 'package:animation/gif_animation.dart';
import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const GifAnimation(),
    );
  }
}

class CelebrationScreen extends StatefulWidget {
  const CelebrationScreen({super.key});

  @override
  State<CelebrationScreen> createState() => _CelebrationScreenState();
}

class _CelebrationScreenState extends State<CelebrationScreen>
    with TickerProviderStateMixin {
  late AnimationController _mushroomController;
  late AnimationController _confettiController;
  late AnimationController _trophyController;
  late AnimationController _starController;

  late Animation<double> _mushroomBounce;
  late Animation<double> _trophyFloat;
  late Animation<double> _starTwinkle;

  final List<Confetti> _confettiPieces = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();

    // Mushroom bounce animation
    _mushroomController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _mushroomBounce = Tween<double>(begin: 0, end: 15).animate(
      CurvedAnimation(parent: _mushroomController, curve: Curves.easeInOut),
    );

    // Confetti animation
    _confettiController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    // Trophy float animation
    _trophyController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _trophyFloat = Tween<double>(begin: -10, end: 10).animate(
      CurvedAnimation(parent: _trophyController, curve: Curves.easeInOut),
    );

    // Star twinkle animation
    _starController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _starTwinkle = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _starController, curve: Curves.easeInOut),
    );

    // Generate confetti
    _generateConfetti();
  }

  void _generateConfetti() {
    for (int i = 0; i < 50; i++) {
      _confettiPieces.add(
        Confetti(
          x: _random.nextDouble(),
          y: _random.nextDouble() * -0.5,
          speed: 0.2 + _random.nextDouble() * 0.3,
          color: _getRandomColor(),
          rotation: _random.nextDouble() * 2 * pi,
          rotationSpeed: (_random.nextDouble() - 0.5) * 0.1,
        ),
      );
    }
  }

  Color _getRandomColor() {
    final colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.yellow,
      Colors.pink,
      Colors.orange,
    ];
    return colors[_random.nextInt(colors.length)];
  }

  @override
  void dispose() {
    _mushroomController.dispose();
    _confettiController.dispose();
    _trophyController.dispose();
    _starController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9E3),
      body: Stack(
        children: [
          // Confetti
          AnimatedBuilder(
            animation: _confettiController,
            builder: (context, child) {
              return CustomPaint(
                painter: ConfettiPainter(
                  _confettiPieces,
                  _confettiController.value,
                ),
                size: Size.infinite,
              );
            },
          ),

          // Trophy
          Positioned(
            top: 80,
            left: 50,
            child: AnimatedBuilder(
              animation: _trophyFloat,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _trophyFloat.value),
                  child: const Icon(
                    Icons.emoji_events,
                    color: Color(0xFFFFD700),
                    size: 40,
                  ),
                );
              },
            ),
          ),

          // Star
          Positioned(
            top: 60,
            right: 60,
            child: AnimatedBuilder(
              animation: _starTwinkle,
              builder: (context, child) {
                return Opacity(
                  opacity: _starTwinkle.value,
                  child: Transform.scale(
                    scale: _starTwinkle.value,
                    child: const Icon(
                      Icons.star,
                      color: Color(0xFFFFD700),
                      size: 50,
                    ),
                  ),
                );
              },
            ),
          ),

          // Mushroom
          Center(
            child: AnimatedBuilder(
              animation: _mushroomBounce,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _mushroomBounce.value),
                  child: child,
                );
              },
              child: CustomPaint(
                painter: MushroomPainter(),
                size: const Size(200, 200),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Confetti {
  double x;
  double y;
  double speed;
  Color color;
  double rotation;
  double rotationSpeed;

  Confetti({
    required this.x,
    required this.y,
    required this.speed,
    required this.color,
    required this.rotation,
    required this.rotationSpeed,
  });
}

class ConfettiPainter extends CustomPainter {
  final List<Confetti> confetti;
  final double progress;

  ConfettiPainter(this.confetti, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    for (var piece in confetti) {
      piece.y += piece.speed * 0.02;
      piece.rotation += piece.rotationSpeed;

      if (piece.y > 1.2) {
        piece.y = -0.1;
      }

      final paint = Paint()
        ..color = piece.color
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(piece.x * size.width, piece.y * size.height);
      canvas.rotate(piece.rotation);

      // Draw confetti as small rectangles
      canvas.drawRect(const Rect.fromLTWH(-3, -8, 6, 16), paint);

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter oldDelegate) => true;
}

class MushroomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;

    // Draw mushroom cap
    final capPaint = Paint()
      ..color = const Color(0xFFE74C3C)
      ..style = PaintingStyle.fill;

    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(centerX, centerY - 20),
        width: 140,
        height: 120,
      ),
      pi,
      pi,
      false,
      capPaint,
    );

    // Draw white spots
    final spotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final spots = [
      Offset(centerX - 35, centerY - 35),
      Offset(centerX - 10, centerY - 50),
      Offset(centerX + 20, centerY - 45),
      Offset(centerX + 40, centerY - 25),
    ];

    for (var spot in spots) {
      canvas.drawOval(
        Rect.fromCenter(center: spot, width: 20, height: 15),
        spotPaint,
      );
    }

    // Draw mushroom stem (face)
    final stemPaint = Paint()
      ..color = const Color(0xFFFFF4E0)
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(centerX, centerY + 25),
          width: 80,
          height: 70,
        ),
        const Radius.circular(40),
      ),
      stemPaint,
    );

    // Draw eyes
    final eyePaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(centerX - 15, centerY + 15), 8, eyePaint);
    canvas.drawCircle(Offset(centerX + 15, centerY + 15), 8, eyePaint);

    // Draw eye shine
    final shinePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(centerX - 12, centerY + 13), 3, shinePaint);
    canvas.drawCircle(Offset(centerX + 18, centerY + 13), 3, shinePaint);

    // Draw blush
    final blushPaint = Paint()
      ..color = const Color(0xFFFFB6C1).withOpacity(0.6)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(centerX - 30, centerY + 25), 8, blushPaint);
    canvas.drawCircle(Offset(centerX + 30, centerY + 25), 8, blushPaint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
