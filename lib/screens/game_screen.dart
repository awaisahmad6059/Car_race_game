import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_constants.dart';
import '../constants/game_constants.dart';
import '../painters/starfield_painter.dart';
import '../painters/road_painter.dart';
import '../game/game_engine.dart';
import '../widgets/game_widgets.dart';

class GameScreen extends StatefulWidget {
  final GameMode gameMode;
  final Difficulty difficulty;
  final VehicleType vehicleType;

  const GameScreen({
    super.key,
    required this.gameMode,
    required this.difficulty,
    required this.vehicleType,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late GameEngine engine;
  late AnimationController _controller;
  late AnimationController _pulseController;
  Map<String, ui.Image>? vehicleImages;

  bool showIntro = true;

  @override
  void initState() {
    super.initState();
    engine = GameEngine(
      gameMode: widget.gameMode,
      difficulty: widget.difficulty,
      vehicleType: widget.vehicleType,
    );
    engine.init();
    engine.reset();

    _loadVehicleImages();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 16),
    )..addListener(_update);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _controller.repeat();

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => showIntro = false);
    });

    if (widget.gameMode == GameMode.timeAttack) {
      _startTimeAttack();
    }
  }

  Future<void> _loadVehicleImages() async {
    final assets = <String>{
      ...GameConstants.vehicleAssets.values,
      ...GameConstants.trafficAssets,
    }.toSet().toList();

    final map = <String, ui.Image>{};
    for (final asset in assets) {
      try {
        final data = await rootBundle.load(asset);
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final frame = await codec.getNextFrame();
        map[asset] = frame.image;
      } catch (_) {}
    }
    if (mounted) {
      setState(() => vehicleImages = map);
    }
  }

  void _startTimeAttack() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && !engine.gameOver) {
        setState(() => engine.elapsedTime++);
        if (engine.elapsedTime >= engine.targetTime &&
            widget.gameMode == GameMode.timeAttack) {
          engine.winGame();
        } else if (!engine.gameOver) {
          _startTimeAttack();
        }
      }
    });
  }

  void _update() {
    if (engine.gameOver) return;
    engine.update();
    if (engine.showCollisionEffect) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) engine.clearCollisionEffect();
      });
    }
    setState(() {});
  }

  void _moveLeft() => engine.moveLeft();
  void _moveRight() => engine.moveRight();
  void _setAccelerating(bool val) =>
      setState(() => engine.isAccelerating = val);

  void _restartGame() {
    engine.init();
    engine.reset();
    showIntro = true;
    setState(() {});
    _controller.repeat();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => showIntro = false);
    });
  }

  void _showPauseMenu() {
    _controller.stop();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => PauseMenuSheet(
        onResume: () {
          Navigator.pop(ctx);
          _controller.repeat();
        },
        onRestart: () {
          Navigator.pop(ctx);
          _restartGame();
        },
        onMainMenu: () {
          Navigator.pop(ctx);
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _pulseController.dispose();
    for (final image in (vehicleImages ?? {}).values) {
      image.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    final playerAsset = GameConstants.vehicleAssets[widget.vehicleType]!;

    return Scaffold(
      body: GestureDetector(
        onTapDown: (details) {
          double x = details.localPosition.dx;
          if (x < screenWidth / 3) {
            _moveLeft();
          } else if (x > screenWidth * 2 / 3) {
            _moveRight();
          }
        },
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0F0F23), Color(0xFF1A1A2E), Color(0xFF16213E)],
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: StarfieldPainter())),
              if (engine.isSlowTimeActive)
                Positioned.fill(
                  child: Container(color: Colors.blue.withValues(alpha: 0.1)),
                ),
              if (engine.showCollisionEffect)
                Positioned.fill(
                  child: Container(color: Colors.red.withValues(alpha: 0.3)),
                ),
              SafeArea(
                child: Column(
                  children: [
                    GameHeader(engine: engine, onPause: _showPauseMenu),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          double roadHeight = constraints.maxHeight;
                          engine.roadHeight = roadHeight;
                          return Center(
                            child: Container(
                              width: GameConstants.roadContainerWidth,
                              height: roadHeight,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFF2D2D2D),
                                    Color(0xFF1A1A1A),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(
                                    0xFFFF1744,
                                  ).withValues(alpha: 0.3),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFFFF1744,
                                    ).withValues(alpha: 0.2),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: CustomPaint(
                                  size: Size(
                                    GameConstants.roadContainerWidth,
                                    roadHeight,
                                  ),
                                  painter: RoadPainter(
                                    roadOffset: engine.roadOffset,
                                    roadX: 20,
                                    roadWidth: GameConstants.roadWidth,
                                    obstacles: engine.obstacles,
                                    powerUps: engine.powerUps,
                                    exhaustParticles: engine.exhaustParticles,
                                    playerX: engine.playerX,
                                    hasShield: engine.hasShield,
                                    playerVehicleAsset: playerAsset,
                                    vehicleImages: vehicleImages ?? {},
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    if (engine.gameOver)
                      widget.gameMode == GameMode.timeAttack && engine.lives > 0
                          ? WinScreen(
                              score: engine.score,
                              onPlayAgain: _restartGame,
                            )
                          : GameOverScreen(
                              score: engine.score,
                              onPlayAgain: _restartGame,
                              onBackToMenu: () => Navigator.pop(context),
                            )
                    else
                      GameControls(
                        engine: engine,
                        pulseController: _pulseController,
                        onMoveLeft: _moveLeft,
                        onMoveRight: _moveRight,
                        onAccelerate: _setAccelerating,
                      ),
                  ],
                ),
              ),
              if (showIntro)
                IntroOverlay(
                  modeName: widget.gameMode.name.toUpperCase(),
                  difficultyName: widget.difficulty.name.toUpperCase(),
                  difficultyColor: switch (widget.difficulty) {
                    Difficulty.easy => const Color(0xFF69F0AE),
                    Difficulty.medium => const Color(0xFFFF9100),
                    Difficulty.hard => const Color(0xFFFF1744),
                  },
                  vehicleAsset: playerAsset,
                ),
              if (engine.unlockedAchievements.isNotEmpty)
                AchievementPopup(
                  achievementName: engine.unlockedAchievements.last.name,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
