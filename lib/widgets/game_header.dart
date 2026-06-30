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
