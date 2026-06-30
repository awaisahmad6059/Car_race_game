import 'package:flutter/material.dart';
import '../game/game_engine.dart';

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
