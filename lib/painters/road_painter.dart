import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../constants/game_constants.dart';
import '../models/obstacle.dart';
import '../models/power_up.dart';
import '../models/particle_effect.dart';

class RoadPainter extends CustomPainter {
  final double roadOffset;
  final double roadWidth;
  final List<Obstacle> obstacles;
  final List<PowerUp> powerUps;
  final List<ParticleEffect> exhaustParticles;
  final double playerX;
  final bool hasShield;
  final String playerVehicleAsset;
  final double roadX;
  final Map<String, ui.Image> vehicleImages;

  RoadPainter({
    required this.roadOffset,
    required this.roadX,
    required this.roadWidth,
    required this.obstacles,
    required this.powerUps,
    required this.exhaustParticles,
    required this.playerX,
    required this.hasShield,
    required this.playerVehicleAsset,
    required this.vehicleImages,
  });

  @override
  void paint(Canvas canvas, Size size) {
    double laneWidth = roadWidth / 3;
    _drawRoadBase(canvas, size);
    _drawLaneMarkings(canvas, size, laneWidth);
    _drawPowerUps(canvas, laneWidth);
    _drawObstacles(canvas, laneWidth);
    _drawExhaustParticles(canvas, size, laneWidth);
    _drawPlayerCar(canvas, laneWidth, size);
  }

  void _drawRoadBase(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(roadX - 15, 0, roadWidth + 30, size.height),
      Paint()..color = const Color(0xFF424242),
    );
    canvas.drawRect(
      Rect.fromLTWH(roadX, 0, roadWidth, size.height),
      Paint()..color = const Color(0xFF303030),
    );
    canvas.drawLine(
      Offset(roadX - 8, 0),
      Offset(roadX - 8, size.height),
      Paint()
        ..color = const Color(0xFFFF1744)
        ..strokeWidth = 8,
    );
    canvas.drawLine(
      Offset(roadX + roadWidth + 8, 0),
      Offset(roadX + roadWidth + 8, size.height),
      Paint()
        ..color = const Color(0xFFFF1744)
        ..strokeWidth = 8,
    );
  }

  void _drawLaneMarkings(Canvas canvas, Size size, double laneWidth) {
    for (double y = -80 + roadOffset; y < size.height + 80; y += 50) {
      for (int i = 0; i < 2; i++) {
        double x = roadX + (i + 1) * laneWidth - 3;
        canvas.drawRect(
          Rect.fromLTWH(
            x,
            y,
            GameConstants.laneMarkerWidth,
            GameConstants.laneMarkerHeight,
          ),
          Paint()..color = Colors.white.withValues(alpha: 0.4),
        );
      }
    }
  }

  void _drawPowerUps(Canvas canvas, double laneWidth) {
    for (int i = 0; i < powerUps.length; i++) {
      var powerUp = powerUps[i];
      double x = roadX + powerUp.lane * laneWidth + laneWidth / 2;
      _drawPowerUpIcon(canvas, x - 15, powerUp.y, powerUp.type);
    }
  }

  void _drawPowerUpIcon(Canvas canvas, double x, double y, PowerUpType type) {
    Color color = switch (type) {
      PowerUpType.shield => Colors.cyan,
      PowerUpType.nitro => Colors.orange,
      PowerUpType.slowTime => Colors.purple,
      PowerUpType.extraLife => Colors.green,
    };
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, 30, 30),
        const Radius.circular(8),
      ),
      Paint()..color = color.withValues(alpha: 0.8),
    );
    canvas.drawCircle(
      Offset(x + 15, y + 15),
      10,
      Paint()..color = Colors.white.withValues(alpha: 0.5),
    );
  }

  void _drawObstacles(Canvas canvas, double laneWidth) {
    for (int i = 0; i < obstacles.length; i++) {
      var obs = obstacles[i];
      double x = roadX + obs.lane * laneWidth + laneWidth / 2;
      _drawCar(canvas, x, obs.y, obs.vehicleAsset);
    }
  }

  void _drawExhaustParticles(Canvas canvas, Size size, double laneWidth) {
    for (var p in exhaustParticles) {
      double opacity = (p.life / 30).clamp(0, 1);
      double particleX = roadX + p.x;
      canvas.drawCircle(
        Offset(particleX, p.y),
        5,
        Paint()
          ..color = p.color.withValues(alpha: opacity * 0.5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(
        Offset(particleX, p.y),
        3,
        Paint()..color = p.color.withValues(alpha: opacity),
      );
    }
  }

  void _drawPlayerCar(Canvas canvas, double laneWidth, Size size) {
    double playerXPos = roadX + playerX * laneWidth + laneWidth / 2;

    double carHeight;

    if (playerVehicleAsset.contains('truck')) {
      carHeight = laneWidth * 0.80 * 1.45;
    } else {
      carHeight = laneWidth * 0.72 * 1.45;
    }
double carY = size.height * 0.79;
    if (hasShield) {
      canvas.drawCircle(
        Offset(playerXPos, carY + carHeight / 2),
        carHeight / 2 + 15,
        Paint()
          ..color = Colors.cyan.withValues(alpha: 0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
    }

    _drawCar(canvas, playerXPos, carY, playerVehicleAsset);
  }

  void _drawCar(Canvas canvas, double cx, double y, String asset) {
    final image = vehicleImages[asset];
    if (image == null) return;

    double laneWidth = roadWidth / 3;

    double w;
    double h;

    if (asset.contains('truck')) {
  w = laneWidth * 0.82;
  h = w * 1.05;
} else {
  w = laneWidth * 0.74;
  h = w * 1.00;
}

    double x = cx - w / 2;

    canvas.drawShadow(
      Path()..addRect(Rect.fromLTWH(x + 3, y + 3, w, h)),
      Colors.black,
      8,
      true,
    );

    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH(x, y, w, h),
      Paint(),
    );
  }

  @override
  bool shouldRepaint(covariant RoadPainter oldDelegate) => true;
}
