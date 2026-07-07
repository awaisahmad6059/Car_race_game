import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../constants/game_constants.dart';
import '../painters/starfield_painter.dart';
import 'game_screen.dart';
import 'how_to_play_screen.dart';
import 'contact_us_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _animController;
  GameMode selectedMode = GameMode.classic;
  Difficulty selectedDifficulty = Difficulty.medium;
  VehicleType selectedVehicle = VehicleType.car;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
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
            Positioned(top: 10, left: 16, child: _buildMenuButton()),
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 80),
                  _buildTitle(),
                  const SizedBox(height: 35),
                  _buildModeSelector(),
                  const SizedBox(height: 25),
                  _buildDifficultySelector(),
                  const SizedBox(height: 25),
                  _buildVehicleSelector(),
                  const Spacer(),
                  _buildPlayButton(),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton() {
    return GestureDetector(
      onTap: _showMainMenu,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white.withValues(alpha: 0.15), Colors.white.withValues(alpha: 0.05)],
          ),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_rounded, color: Colors.white, size: 22),
            SizedBox(width: 8),
            Text('MENU', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1)),
          ],
        ),
      ),
    );
  }

  void _showMainMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.7),
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(child: Container(margin: const EdgeInsets.only(bottom: 20), width: 50, height: 5,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(3)))),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [const Color(0xFFFF1744).withValues(alpha: 0.3), const Color(0xFFFF9100).withValues(alpha: 0.1)]),
                ),
                child: const Icon(Icons.directions_car, size: 40, color: Color(0xFFFF1744)),
              ),
              const SizedBox(height: 15),
              const Text('CAR RACING', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2)),
              const SizedBox(height: 20),
              _buildMenuItem(Icons.help_outline, 'How to Play', const Color(0xFF69F0AE), () { Navigator.pop(ctx); Navigator.push(ctx, MaterialPageRoute(builder: (_) => const HowToPlayScreen())); }),
              const SizedBox(height: 10),
              _buildMenuItem(Icons.emoji_events, 'Achievements', const Color(0xFFFFD700), () { Navigator.pop(ctx); _showAchievements(); }),
              const SizedBox(height: 10),
              _buildMenuItem(Icons.info_outline, 'About', const Color(0xFF448AFF), () { Navigator.pop(ctx); _showAbout(); }),
              const SizedBox(height: 10),
              _buildMenuItem(Icons.privacy_tip_outlined, 'Privacy Policy', const Color(0xFF69F0AE), () { Navigator.pop(ctx); _showPrivacy(); }),
              const SizedBox(height: 10),
              _buildMenuItem(Icons.email_outlined, 'Contact Us', const Color(0xFFFF6B6B), () { Navigator.pop(ctx); Navigator.push(ctx, MaterialPageRoute(builder: (_) => const ContactUsScreen())); }),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [color.withValues(alpha: 0.15), color.withValues(alpha: 0.05)]),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.2), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(child: Text(title, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold))),
            Icon(Icons.arrow_forward_ios, color: color.withValues(alpha: 0.5), size: 18),
          ],
        ),
      ),
    );
  }

  void _showAchievements() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.65),
        padding: const EdgeInsets.fromLTRB(25, 25, 25, 0),
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF1A1A2E), Color(0xFF16213E)]),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(margin: const EdgeInsets.only(bottom: 20), width: 50, height: 5,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(3))),
              const Row(children: [Icon(Icons.emoji_events, color: Color(0xFFFFD700), size: 28), SizedBox(width: 10),
                Text('Achievements', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))]),
              const SizedBox(height: 20),
              _buildAchievementItem('First Race', 'Complete your first race', true),
              _buildAchievementItem('Speed Demon', 'Reach 2x speed', true),
              _buildAchievementItem('Survivor', 'Survive 60 seconds', false),
              _buildAchievementItem('Collector', 'Collect 10 power-ups', false),
              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAchievementItem(String title, String desc, bool unlocked) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: unlocked ? const Color(0xFFFFD700).withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: unlocked ? const Color(0xFFFFD700).withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(children: [
        Icon(unlocked ? Icons.check_circle : Icons.lock_outline, color: unlocked ? const Color(0xFFFFD700) : Colors.grey, size: 24),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(color: unlocked ? Colors.white : Colors.grey, fontWeight: FontWeight.bold)),
          Text(desc, style: const TextStyle(color: Colors.white60, fontSize: 12)),
        ])),
      ]),
    );
  }

  void _showAbout() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(25),
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF1A1A2E), Color(0xFF16213E)]),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(margin: const EdgeInsets.only(bottom: 20), width: 50, height: 5,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(3))),
          const Text('About Us', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          const Text('Car Racing Game v1.0.0\n\nExperience the thrill of high-speed racing with stunning graphics and smooth gameplay.',
            style: TextStyle(color: Colors.white70, fontSize: 14), textAlign: TextAlign.center),
        ]),
      ),
    );
  }

  void _showPrivacy() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(25),
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF1A1A2E), Color(0xFF16213E)]),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(margin: const EdgeInsets.only(bottom: 20), width: 50, height: 5,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(3))),
          const Text('Privacy Policy', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          const Text('Your privacy is important to us. This game does not collect any personal information.',
            style: TextStyle(color: Colors.white70, fontSize: 14), textAlign: TextAlign.center),
        ]),
      ),
    );
  }

  Widget _buildTitle() {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(colors: [Color(0xFFFF1744), Color(0xFFFF9100)]).createShader(bounds),
      child: const Text('CAR\nRACING', style: TextStyle(color: Colors.white, fontSize: 52, fontWeight: FontWeight.bold, letterSpacing: 4, height: 1.1), textAlign: TextAlign.center),
    );
  }

  Widget _buildModeSelector() {
    return Column(children: [
      const Text('GAME MODE', style: TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 2)),
      const SizedBox(height: 10),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: GameMode.values.map((mode) {
        bool isSelected = selectedMode == mode;
        return GestureDetector(
          onTap: () => setState(() => selectedMode = mode),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 5),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: isSelected ? const LinearGradient(colors: [Color(0xFFFF1744), Color(0xFFFF9100)]) : null,
              color: isSelected ? null : Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isSelected ? Colors.transparent : Colors.white24),
            ),
            child: Text(mode.name.toUpperCase(), style: TextStyle(color: isSelected ? Colors.white : Colors.white70, fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        );
      }).toList()),
    ]);
  }

  Widget _buildDifficultySelector() {
    return Column(children: [
      const Text('DIFFICULTY', style: TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 2)),
      const SizedBox(height: 10),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: Difficulty.values.map((diff) {
        bool isSelected = selectedDifficulty == diff;
        Color color = switch (diff) { Difficulty.easy => const Color(0xFF69F0AE), Difficulty.medium => const Color(0xFFFF9100), Difficulty.hard => const Color(0xFFFF1744) };
        return GestureDetector(
          onTap: () => setState(() => selectedDifficulty = diff),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 5),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? color : Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withValues(alpha: isSelected ? 1 : 0.3)),
            ),
            child: Text(diff.name.toUpperCase(), style: TextStyle(color: isSelected ? Colors.white : color, fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        );
      }).toList()),
    ]);
  }

  Widget _buildVehicleSelector() {
    return Column(children: [
      const Text('VEHICLE', style: TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 2)),
      const SizedBox(height: 10),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: VehicleType.values.map((vehicle) {
        bool isSelected = selectedVehicle == vehicle;
        String asset = GameConstants.vehicleAssets[vehicle]!;
        return GestureDetector(
          onTap: () => setState(() => selectedVehicle = vehicle),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 8),
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFFF1744).withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isSelected ? const Color(0xFFFF1744) : Colors.white24, width: isSelected ? 3 : 1),
            ),
            padding: const EdgeInsets.all(8),
            child: Image.asset(asset, fit: BoxFit.contain),
          ),
        );
      }).toList()),
    ]);
  }

  Widget _buildPlayButton() {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, PageRouteBuilder(
          pageBuilder: (_, _, _) => GameScreen(gameMode: selectedMode, difficulty: selectedDifficulty, vehicleType: selectedVehicle),
          transitionDuration: const Duration(milliseconds: 500),
          transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child),
        ));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFFF1744), Color(0xFFFF9100)]),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [BoxShadow(color: const Color(0xFFFF1744).withValues(alpha: 0.5), blurRadius: 20, spreadRadius: 2, offset: const Offset(0, 5))],
        ),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
          SizedBox(width: 8),
          Text('PLAY', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 2)),
        ]),
      ),
    );
  }
}
