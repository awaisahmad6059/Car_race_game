import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../game/game_engine.dart';

class GameHeader extends StatelessWidget {
  final GameEngine engine;
  final VoidCallback onPause;

  const GameHeader({super.key, required this.engine, required this.onPause});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.white.withValues(alpha: 0.2), Colors.white.withValues(alpha: 0.1)]),
              borderRadius: BorderRadius.circular(15),
            ),
            child: IconButton(
              onPressed: onPause,
              icon: const Icon(Icons.pause_rounded, color: Colors.white, size: 26),
            ),
          ),
          Row(children: [
            _StatBox(label: 'SCORE', value: engine.score.toString(), color: const Color(0xFFFF9100)),
            const SizedBox(width: 8),
            _StatBox(label: 'LIVES', value: '❤️' * engine.lives, color: Colors.red),
            if (engine.gameMode == GameMode.timeAttack) ...[
              const SizedBox(width: 8),
              _StatBox(label: 'TIME', value: '${engine.targetTime - engine.elapsedTime}s', color: const Color(0xFF00BCD4)),
            ],
            const SizedBox(width: 8),
            _StatBox(label: 'SPEED', value: '${engine.speed.toStringAsFixed(1)}x', color: engine.isNitroActive ? Colors.cyan : const Color(0xFF00BCD4)),
          ]),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatBox({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color.withValues(alpha: 0.2), color.withValues(alpha: 0.1)]),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(children: [
        Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 7, fontWeight: FontWeight.bold, letterSpacing: 1)),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold)),
      ]),
    );
  }
}

class GameControls extends StatelessWidget {
  final GameEngine engine;
  final AnimationController pulseController;
  final VoidCallback onMoveLeft;
  final VoidCallback onMoveRight;
  final ValueChanged<bool> onAccelerate;

  const GameControls({
    super.key,
    required this.engine,
    required this.pulseController,
    required this.onMoveLeft,
    required this.onMoveRight,
    required this.onAccelerate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _DirectionButton(icon: Icons.arrow_back, onPressed: onMoveLeft),
          _PowerUpIndicator(engine: engine),
          _AccelerateButton(engine: engine, pulseController: pulseController, onAccelerate: onAccelerate),
          _DirectionButton(icon: Icons.arrow_forward, onPressed: onMoveRight),
        ],
      ),
    );
  }
}

class _DirectionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _DirectionButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          width: 65, height: 65,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Colors.white.withValues(alpha: 0.15), Colors.white.withValues(alpha: 0.05)]),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          ),
          child: Icon(icon, color: Colors.white, size: 30),
        ),
      ),
    );
  }
}

class _AccelerateButton extends StatelessWidget {
  final GameEngine engine;
  final AnimationController pulseController;
  final ValueChanged<bool> onAccelerate;

  const _AccelerateButton({required this.engine, required this.pulseController, required this.onAccelerate});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => onAccelerate(true),
      onTapUp: (_) => onAccelerate(false),
      onTapCancel: () => onAccelerate(false),
      child: AnimatedBuilder(
        animation: pulseController,
        builder: (context, child) {
          final scale = engine.isAccelerating ? 1.0 + pulseController.value * 0.15 : 1.0;
          return Transform.scale(
            scale: scale,
            child: Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: engine.isAccelerating
                      ? [const Color(0xFFFF1744), const Color(0xFFFF5252)]
                      : [const Color(0xFF424242), const Color(0xFF212121)],
                ),
                shape: BoxShape.circle,
                border: Border.all(color: engine.isAccelerating ? Colors.white : Colors.white24, width: 3),
                boxShadow: [BoxShadow(color: const Color(0xFFFF1744).withValues(alpha: engine.isAccelerating ? 0.6 : 0), blurRadius: 20, spreadRadius: 2)],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(engine.isNitroActive ? Icons.bolt : Icons.speed, color: engine.isNitroActive ? Colors.cyan : Colors.white, size: 36),
                  const SizedBox(height: 2),
                  Text(engine.isNitroActive ? 'NITRO' : 'GAS', style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PowerUpIndicator extends StatelessWidget {
  final GameEngine engine;

  const _PowerUpIndicator({required this.engine});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (engine.hasShield)
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.cyan.withValues(alpha: 0.3),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.cyan),
            ),
            child: const Icon(Icons.shield, color: Colors.cyan, size: 20),
          ),
        if (engine.isSlowTimeActive)
          Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.purple.withValues(alpha: 0.3),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.purple),
            ),
            child: const Icon(Icons.hourglass_empty, color: Colors.purple, size: 20),
          ),
      ],
    );
  }
}

class GameOverScreen extends StatelessWidget {
  final int score;
  final VoidCallback onPlayAgain;
  final VoidCallback onBackToMenu;

  const GameOverScreen({super.key, required this.score, required this.onPlayAgain, required this.onBackToMenu});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(30),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [Colors.amber.withValues(alpha: 0.3), Colors.amber.withValues(alpha: 0.1)]),
          ),
          child: const Icon(Icons.emoji_events, size: 60, color: Colors.amber),
        ),
        const SizedBox(height: 20),
        ShaderMask(
          shaderCallback: (b) => const LinearGradient(colors: [Color(0xFFFF1744), Color(0xFFFF9100)]).createShader(b),
          child: const Text('GAME OVER', style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold, letterSpacing: 2)),
        ),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [const Color(0xFFFF9100).withValues(alpha: 0.3), const Color(0xFFFF9100).withValues(alpha: 0.1)]),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFF9100).withValues(alpha: 0.5)),
          ),
          child: Column(children: [
            const Text('SCORE', style: TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 2)),
            Text('$score', style: const TextStyle(color: Color(0xFFFF9100), fontSize: 48, fontWeight: FontWeight.bold)),
          ]),
        ),
        const SizedBox(height: 25),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(colors: [Color(0xFFFF1744), Color(0xFFFF9100)]),
            boxShadow: [BoxShadow(color: const Color(0xFFFF1744).withValues(alpha: 0.5), blurRadius: 20, offset: const Offset(0, 5))],
          ),
          child: ElevatedButton(
            onPressed: onPlayAgain,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            ),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.replay_rounded, color: Colors.white, size: 26),
              SizedBox(width: 10),
              Text('PLAY AGAIN', style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
            ]),
          ),
        ),
        const SizedBox(height: 15),
        TextButton(onPressed: onBackToMenu, child: const Text('BACK TO MENU', style: TextStyle(color: Colors.white70))),
      ]),
    );
  }
}

class WinScreen extends StatelessWidget {
  final int score;
  final VoidCallback onPlayAgain;

  const WinScreen({super.key, required this.score, required this.onPlayAgain});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(30),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [const Color(0xFF69F0AE).withValues(alpha: 0.3), const Color(0xFF69F0AE).withValues(alpha: 0.1)]),
          ),
          child: const Icon(Icons.emoji_events, size: 60, color: Color(0xFF69F0AE)),
        ),
        const SizedBox(height: 20),
        ShaderMask(
          shaderCallback: (b) => const LinearGradient(colors: [Color(0xFF69F0AE), Color(0xFF00BCD4)]).createShader(b),
          child: const Text('YOU WIN!', style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold, letterSpacing: 2)),
        ),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [const Color(0xFF69F0AE).withValues(alpha: 0.3), const Color(0xFF69F0AE).withValues(alpha: 0.1)]),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF69F0AE).withValues(alpha: 0.5)),
          ),
          child: Column(children: [
            const Text('SCORE', style: TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 2)),
            Text('$score', style: const TextStyle(color: Color(0xFF69F0AE), fontSize: 48, fontWeight: FontWeight.bold)),
          ]),
        ),
        const SizedBox(height: 25),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(colors: [Color(0xFF69F0AE), Color(0xFF00BCD4)]),
            boxShadow: [BoxShadow(color: const Color(0xFF69F0AE).withValues(alpha: 0.5), blurRadius: 20, offset: const Offset(0, 5))],
          ),
          child: ElevatedButton(
            onPressed: onPlayAgain,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            ),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.replay_rounded, color: Colors.white, size: 26),
              SizedBox(width: 10),
              Text('PLAY AGAIN', style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
            ]),
          ),
        ),
      ]),
    );
  }
}

class AchievementPopup extends StatelessWidget {
  final String achievementName;

  const AchievementPopup({super.key, required this.achievementName});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 100, left: 20, right: 20,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 500),
        builder: (context, value, child) {
          return Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, -20 * (1 - value)),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFFFF9100), Color(0xFFFF1744)]),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: const Color(0xFFFF9100).withValues(alpha: 0.5), blurRadius: 15)],
                ),
                child: Row(children: [
                  const Icon(Icons.emoji_events, color: Colors.amber, size: 32),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('ACHIEVEMENT UNLOCKED!', style: TextStyle(color: Colors.white70, fontSize: 10)),
                    Text(achievementName, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ])),
                ]),
              ),
            ),
          );
        },
      ),
    );
  }
}

class IntroOverlay extends StatelessWidget {
  final String modeName;
  final String difficultyName;
  final Color difficultyColor;
  final String vehicleAsset;

  const IntroOverlay({
    super.key,
    required this.modeName,
    required this.difficultyName,
    required this.difficultyColor,
    required this.vehicleAsset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.85),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.5, end: 1.0),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.elasticOut,
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [const Color(0xFFFF1744).withValues(alpha: 0.4), const Color(0xFFFF9100).withValues(alpha: 0.2)]),
                      boxShadow: [BoxShadow(color: const Color(0xFFFF1744).withValues(alpha: 0.5), blurRadius: 50, spreadRadius: 15)],
                    ),
                    child: Image.asset(vehicleAsset, width: 80, height: 80, fit: BoxFit.contain),
                  ),
                );
              },
            ),
            const SizedBox(height: 30),
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(colors: [Color(0xFFFF1744), Color(0xFFFF9100)]).createShader(bounds),
              child: Text(modeName, style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold, letterSpacing: 4)),
            ),
            const SizedBox(height: 20),
            Text(difficultyName, style: TextStyle(color: difficultyColor, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            const Text('Tap left/right to steer', style: TextStyle(color: Colors.white70, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

class PauseMenuSheet extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onMainMenu;

  const PauseMenuSheet({super.key, required this.onResume, required this.onRestart, required this.onMainMenu});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF1A1A2E), Color(0xFF16213E)]),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(margin: const EdgeInsets.only(bottom: 20), width: 50, height: 5,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(3))),
          const Text('PAUSED', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 30),
          _PauseMenuItem(icon: Icons.play_arrow_rounded, title: 'Resume', color: const Color(0xFF69F0AE), onTap: onResume),
          const SizedBox(height: 12),
          _PauseMenuItem(icon: Icons.refresh_rounded, title: 'Restart', color: const Color(0xFFFF9100), onTap: onRestart),
          const SizedBox(height: 12),
          _PauseMenuItem(icon: Icons.home_rounded, title: 'Main Menu', color: const Color(0xFF448AFF), onTap: onMainMenu),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _PauseMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _PauseMenuItem({required this.icon, required this.title, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.3), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Text(title, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }
}
