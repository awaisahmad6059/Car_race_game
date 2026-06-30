import 'package:flutter/material.dart';
import '../widgets/effects.dart';

class HowToPlayScreen extends StatefulWidget {
  const HowToPlayScreen({super.key});

  @override
  State<HowToPlayScreen> createState() => _HowToPlayScreenState();
}

class _HowToPlayScreenState extends State<HowToPlayScreen>
    with TickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ParticleSystem(
        particleCount: 20,
        child: Stack(
          children: [
            Positioned(
              top: 60,
              right: 20,
              child: FloatingOrb(
                size: 70,
                color: const Color(0xFFFF5722).withValues(alpha: 0.2),
              ),
            ),
            Positioned(
              bottom: 200,
              left: 50,
              child: FloatingOrb(
                size: 90,
                color: const Color(0xFFFF5722).withValues(alpha: 0.15),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF0F0F23),
                    Color(0xFF1A1A2E),
                    Color(0xFF16213E),
                  ],
                ),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    GlowingAppBar(context: context, title: 'How to Play'),
                    Expanded(
                      child: FadeTransition(
                        opacity: _fadeAnim,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      const Color(
                                        0xFFFF5722,
                                      ).withValues(alpha: 0.3),
                                      const Color(
                                        0xFFFF5722,
                                      ).withValues(alpha: 0.1),
                                    ],
                                  ),
                                ),
                                child: const Icon(
                                  Icons.help_outline_rounded,
                                  size: 50,
                                  color: Color(0xFFFF5722),
                                ),
                              ),
                              const SizedBox(height: 25),
                              StaggeredListItem(
                                index: 0,
                                child: GlassCard(
                                  borderColor: const Color(0xFF69F0AE),
                                  child: _buildStep(
                                    1,
                                    Icons.play_arrow_rounded,
                                    'Start Game',
                                    'Tap to begin your racing adventure!',
                                    const Color(0xFF69F0AE),
                                  ),
                                ),
                              ),
                              StaggeredListItem(
                                index: 1,
                                child: GlassCard(
                                  borderColor: const Color(0xFF4ECDC4),
                                  child: _buildStep(
                                    2,
                                    Icons.arrow_back_rounded,
                                    'Move Left',
                                    'Tap the left side of the screen or press the left button to move left.',
                                    const Color(0xFF4ECDC4),
                                  ),
                                ),
                              ),
                              StaggeredListItem(
                                index: 2,
                                child: GlassCard(
                                  borderColor: const Color(0xFF4ECDC4),
                                  child: _buildStep(
                                    3,
                                    Icons.arrow_forward_rounded,
                                    'Move Right',
                                    'Tap the right side of the screen or press the right button to move right.',
                                    const Color(0xFF4ECDC4),
                                  ),
                                ),
                              ),
                              StaggeredListItem(
                                index: 3,
                                child: GlassCard(
                                  borderColor: const Color(0xFFFFD700),
                                  child: _buildStep(
                                    4,
                                    Icons.speed_rounded,
                                    'Accelerate',
                                    'Hold the gas button to speed up! Faster speed = more points.',
                                    const Color(0xFFFFD700),
                                  ),
                                ),
                              ),
                              StaggeredListItem(
                                index: 4,
                                child: GlassCard(
                                  borderColor: const Color(0xFFFF6B6B),
                                  child: _buildStep(
                                    5,
                                    Icons.warning_rounded,
                                    'Avoid Cars',
                                    'Don\'t crash into other cars! One collision ends the game.',
                                    const Color(0xFFFF6B6B),
                                  ),
                                ),
                              ),
                              StaggeredListItem(
                                index: 5,
                                child: GlassCard(
                                  borderColor: const Color(0xFFFFD700),
                                  child: _buildStep(
                                    6,
                                    Icons.emoji_events_rounded,
                                    'High Score',
                                    'Dodge cars and score points! Try to beat your high score!',
                                    const Color(0xFFFFD700),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 25),
                              StaggeredListItem(
                                index: 6,
                                child: GlassCard(
                                  borderColor: const Color(0xFFFFD700),
                                  padding: const EdgeInsets.all(20),
                                  child: const Column(
                                    children: [
                                      Icon(
                                        Icons.lightbulb_rounded,
                                        color: Color(0xFFFFD700),
                                        size: 36,
                                      ),
                                      SizedBox(height: 12),
                                      Text(
                                        'PRO TIP',
                                        style: TextStyle(
                                          color: Color(0xFFFFD700),
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 2,
                                        ),
                                      ),
                                      SizedBox(height: 10),
                                      Text(
                                        'Switch lanes quickly to avoid oncoming traffic. Use acceleration strategically to pass more cars!',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          height: 1.5,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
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

  Widget _buildStep(
    int number,
    IconData icon,
    String title,
    String description,
    Color color,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withValues(alpha: 0.7)],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 10),
            ],
          ),
          child: Center(
            child: Text(
              '$number',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: TextStyle(
                      color: color,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                description,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
