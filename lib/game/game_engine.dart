import 'dart:math';
import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../constants/game_constants.dart';
import '../models/obstacle.dart';
import '../models/particle_effect.dart';
import '../models/power_up.dart';
import '../models/achievement.dart';
import '../services/game_storage.dart';

class GameEngine {
  final GameMode gameMode;
  final Difficulty difficulty;
  final VehicleType vehicleType;
  final GameStorage storage = GameStorage();
  final Random random = Random();

  int targetLane = 1;
  double playerX = 0;
  double roadOffset = 0;
  double speed = 5;
  double baseSpeed = 5;
  int score = 0;
  int lives = 3;
  int targetTime = 0;
  int elapsedTime = 0;
  bool gameOver = false;
  bool isAccelerating = false;
  bool hasShield = false;
  bool isNitroActive = false;
  bool isSlowTimeActive = false;
  bool showCollisionEffect = false;

  List<Obstacle> obstacles = [];
  List<ParticleEffect> exhaustParticles = [];
  List<PowerUp> powerUps = [];
  List<Achievement> unlockedAchievements = [];

  double obstacleSpawnRate = 0.025;

  double roadHeight = 600;

  GameEngine({
    required this.gameMode,
    required this.difficulty,
    required this.vehicleType,
  });

  void init() {
    baseSpeed = GameConstants.initialSpeed(difficulty);
    obstacleSpawnRate = GameConstants.obstacleSpawnRate(difficulty);
    speed = baseSpeed;
    targetTime = GameConstants.targetTime(difficulty);
  }

  void reset() {
    targetLane = 1;
    playerX = 1.0;
    speed = baseSpeed;
    score = 0;
    lives = 3;
    elapsedTime = 0;
    obstacles = [];
    exhaustParticles = [];
    powerUps = [];
    gameOver = false;
    hasShield = false;
    isNitroActive = false;
    isSlowTimeActive = false;
    showCollisionEffect = false;
    roadOffset = 0;
  }

  void moveLeft() {
    if (targetLane > 0 && !gameOver) {
      targetLane--;
    }
  }

  void moveRight() {
    if (targetLane < 2 && !gameOver) {
      targetLane++;
    }
  }

  void update() {
    if (gameOver) return;

    double currentSpeed = isNitroActive ? speed * 1.8 : speed;
    if (isSlowTimeActive) currentSpeed *= 0.5;

    roadOffset = (roadOffset + currentSpeed) % 80;

    speed = isAccelerating
        ? (speed + 0.01).clamp(baseSpeed, baseSpeed * 2.5)
        : (speed - 0.005).clamp(baseSpeed, baseSpeed * 2);

    playerX += (targetLane.toDouble() - playerX) * 0.3;

    _spawnEntities(currentSpeed);
    _updateObstacles(currentSpeed);
    _updatePowerUps(currentSpeed);
    _updateExhaustParticles();
    _checkCollisions();
  }

  void _spawnEntities(double currentSpeed) {
    if (random.nextDouble() < obstacleSpawnRate + (score / 10000)) {
      _spawnObstacle();
    }
    if (random.nextDouble() < 0.005) {
      _spawnPowerUp();
    }
  }

  void _spawnObstacle() {
    int lane = random.nextInt(GameConstants.roadLanes);
    String asset = GameConstants.trafficAssets[random.nextInt(GameConstants.trafficAssets.length)];
    bool laneOccupied = obstacles.any((o) => o.lane == lane && o.y < 250);
    if (!laneOccupied) {
obstacles.add(
  Obstacle(
    lane: lane,
    y: -150,
    vehicleAsset: asset,
  ),
);    }
  }

  void _spawnPowerUp() {
    int lane = random.nextInt(GameConstants.roadLanes);
    bool laneOccupied = powerUps.any((p) => p.lane == lane && p.y < 250);
    if (!laneOccupied) {
      List<PowerUpType> types = PowerUpType.values;
      powerUps.add(PowerUp(lane: lane, y: -120, type: types[random.nextInt(types.length)]));
    }
  }

  void _updateObstacles(double currentSpeed) {
    for (int i = obstacles.length - 1; i >= 0; i--) {
      double obsSpeed = isSlowTimeActive ? currentSpeed * 0.5 : currentSpeed;
      obstacles[i].y += obsSpeed;
      if (obstacles[i].y > roadHeight + 200) {
        obstacles.removeAt(i);
        score += 10;
        if (gameMode == GameMode.endless) {
          speed += 0.05;
        }
      }
    }
  }

  void _updatePowerUps(double currentSpeed) {
    for (int i = powerUps.length - 1; i >= 0; i--) {
      if (i < powerUps.length) {
        powerUps[i].y += currentSpeed;
        if (powerUps[i].y > roadHeight + 200) {
          powerUps.removeAt(i);
        } else if (_checkPowerUpCollision(powerUps[i])) {
          _activatePowerUp(powerUps[i]);
          if (i < powerUps.length) powerUps.removeAt(i);
        }
      }
    }
  }

  void _updateExhaustParticles() {
    _createExhaustParticles();
    for (int i = exhaustParticles.length - 1; i >= 0; i--) {
      exhaustParticles[i].life--;
      exhaustParticles[i].x += exhaustParticles[i].vx;
      exhaustParticles[i].y += exhaustParticles[i].vy;
      if (exhaustParticles[i].life <= 0) {
        exhaustParticles.removeAt(i);
      }
    }
  }

  void _createExhaustParticles() {
    double playerXPos = playerX * GameConstants.laneWidth + GameConstants.laneWidth / 2;
    for (int i = 0; i < 2; i++) {
      exhaustParticles.add(
        ParticleEffect(
          x: playerXPos + random.nextDouble() * 10 - 5,
          y: _playerCarY + 70,
          vx: (random.nextDouble() - 0.5) * 2,
          vy: 3 + random.nextDouble() * 2,
          color: isNitroActive
              ? Colors.cyan
              : Colors.orange.withValues(alpha: 0.7),
          life: 15,
        ),
      );
    }
  }

  void _checkCollisions() {
    List<int> collidedIndices = [];
    for (int i = 0; i < obstacles.length; i++) {
      if (_checkCollision(obstacles[i])) {
        collidedIndices.add(i);
      }
    }
    for (int i = collidedIndices.length - 1; i >= 0; i--) {
      if (collidedIndices[i] < obstacles.length) {
        int idx = collidedIndices[i];
        var obs = obstacles[idx];
        if (hasShield) {
          hasShield = false;
          _createShieldEffect();
          if (idx < obstacles.length) obstacles.removeAt(idx);
        } else {
          _createExplosion(obs.lane * (GameConstants.roadWidth / 3) + GameConstants.roadWidth / 2, _playerCarY + 20);
          lives--;
          if (idx < obstacles.length) obstacles.removeAt(idx);
          showCollisionEffect = true;
          if (lives <= 0) {
            endGame();
          }
        }
      }
    }
  }

  double get _playerCarY => roadHeight * 5 / 6;

  bool _checkCollision(Obstacle obs) {
    double playerY = _playerCarY;
    double playerWidth = 70;
double obsWidth = 70;
double obsHeight = 90;
    double dx = (obs.lane - playerX) * GameConstants.laneWidth;
    return obs.y + obsHeight > playerY &&
        obs.y < playerY + 60 &&
        dx.abs() < (playerWidth + obsWidth) / 2 + 5;
  }

  bool _checkPowerUpCollision(PowerUp powerUp) {
    double playerY = _playerCarY;
double playerWidth = 78;    double powerUpWidth = 30;
    double dx = (powerUp.lane - playerX) * GameConstants.laneWidth;
    return powerUp.y + 30 > playerY &&
        powerUp.y < playerY + 50 &&
        dx.abs() < (playerWidth + powerUpWidth) / 2 + 5;
  }

  void _activatePowerUp(PowerUp powerUp) {
    switch (powerUp.type) {
      case PowerUpType.shield:
        hasShield = true;
        _unlockAchievement('shield_pro');
      case PowerUpType.nitro:
        isNitroActive = true;
        _unlockAchievement('speed_demon');
      case PowerUpType.slowTime:
        isSlowTimeActive = true;
        _unlockAchievement('time_warp');
      case PowerUpType.extraLife:
        lives++;
        _unlockAchievement('survivor');
    }
  }

  void _createExplosion(double x, double y) {
    for (int i = 0; i < 20; i++) {
      double angle = random.nextDouble() * 2 * pi;
      double pSpeed = random.nextDouble() * 5 + 2;
      exhaustParticles.add(
        ParticleEffect(
          x: x, y: y,
          vx: cos(angle) * pSpeed,
          vy: sin(angle) * pSpeed - 2,
          color: i < 10 ? Colors.orange : Colors.red,
          life: 30,
        ),
      );
    }
  }

  void _createShieldEffect() {
    for (int i = 0; i < 15; i++) {
      double angle = random.nextDouble() * 2 * pi;
      double pSpeed = random.nextDouble() * 3 + 1;
      exhaustParticles.add(
        ParticleEffect(
          x: playerX * GameConstants.laneWidth + GameConstants.laneWidth / 2,
          y: _playerCarY + 25,
          vx: cos(angle) * pSpeed,
          vy: sin(angle) * pSpeed,
          color: Colors.cyan,
          life: 20,
        ),
      );
    }
  }

  void _unlockAchievement(String id) {
    if (!unlockedAchievements.any((a) => a.id == id)) {
      Achievement achievement = Achievement(id: id, name: _getAchievementName(id));
      unlockedAchievements.add(achievement);
      storage.saveAchievement(id);
    }
  }

  String _getAchievementName(String id) {
    return switch (id) {
      'shield_pro' => 'Shield Pro',
      'speed_demon' => 'Speed Demon',
      'time_warp' => 'Time Warp',
      'survivor' => 'Survivor',
      'first_win' => 'First Win',
      'high_scorer' => 'High Scorer',
      _ => 'Achievement',
    };
  }

  void endGame() {
    gameOver = true;
    storage.saveScore(score);
    storage.saveHighScore(score);
    if (gameMode == GameMode.endless) {
      storage.saveHighScore(score);
    }
  }

  void winGame() {
    gameOver = true;
    score += 1000;
    storage.saveScore(score);
    storage.saveHighScore(score);
    _unlockAchievement('first_win');
  }

  void clearCollisionEffect() {
    showCollisionEffect = false;
  }

  void clearNitro() {
    isNitroActive = false;
  }

  void clearSlowTime() {
    isSlowTimeActive = false;
  }
}
