import 'package:flutter/material.dart';

class ParticleEffect {
  double x, y, vx, vy;
  Color color;
  int life;

  ParticleEffect({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.color,
    required this.life,
  });
}
