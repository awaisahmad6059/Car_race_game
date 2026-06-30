import 'package:flutter/material.dart';
import '../widgets/effects.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen>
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
              top: 40,
              right: 50,
              child: FloatingOrb(
                size: 90,
                color: const Color(0xFFFF5722).withValues(alpha: 0.2),
              ),
            ),
            Positioned(
              bottom: 120,
              left: 20,
              child: FloatingOrb(
                size: 70,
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
                    GlowingAppBar(context: context, title: 'Privacy Policy'),
                    Expanded(
                      child: FadeTransition(
                        opacity: _fadeAnim,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GlassCard(
                                borderColor: const Color(0xFF95E1D3),
                                padding: const EdgeInsets.all(20),
                                child: const Column(
                                  children: [
                                    Icon(
                                      Icons.shield_rounded,
                                      color: Color(0xFF95E1D3),
                                      size: 40,
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      'Your Privacy Matters',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 5),
                                    Text(
                                      'We are committed to protecting your personal data',
                                      style: TextStyle(
                                        color: Colors.white54,
                                        fontSize: 13,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 25),
                              StaggeredListItem(
                                index: 0,
                                child: GlassCard(
                                  borderColor: const Color(0xFF4ECDC4),
                                  child: _buildSection(
                                    'Data Collection',
                                    'We do not collect any personal information from our users. This game is completely offline.',
                                    Icons.storage_rounded,
                                    const Color(0xFF4ECDC4),
                                  ),
                                ),
                              ),
                              StaggeredListItem(
                                index: 1,
                                child: GlassCard(
                                  borderColor: const Color(0xFFFF6B6B),
                                  child: _buildSection(
                                    'Location Services',
                                    'We do not use or collect any location data.',
                                    Icons.location_off_rounded,
                                    const Color(0xFFFF6B6B),
                                  ),
                                ),
                              ),
                              StaggeredListItem(
                                index: 2,
                                child: GlassCard(
                                  borderColor: const Color(0xFFFFD700),
                                  child: _buildSection(
                                    'AdMob',
                                    'This game does not contain any advertisements.',
                                    Icons.not_interested_rounded,
                                    const Color(0xFFFFD700),
                                  ),
                                ),
                              ),
                              StaggeredListItem(
                                index: 3,
                                child: GlassCard(
                                  borderColor: const Color(0xFF69F0AE),
                                  child: _buildSection(
                                    'Children\'s Privacy',
                                    'This game is suitable for all ages.',
                                    Icons.child_care_rounded,
                                    const Color(0xFF69F0AE),
                                  ),
                                ),
                              ),
                              StaggeredListItem(
                                index: 4,
                                child: GlassCard(
                                  borderColor: const Color(0xFF00CED1),
                                  child: _buildSection(
                                    'Third-Party Services',
                                    'We do not share any data with third parties.',
                                    Icons.link_off_rounded,
                                    const Color(0xFF00CED1),
                                  ),
                                ),
                              ),
                              StaggeredListItem(
                                index: 5,
                                child: GlassCard(
                                  borderColor: const Color(0xFFDDA0DD),
                                  child: _buildSection(
                                    'Changes to Policy',
                                    'We may update this privacy policy from time to time.',
                                    Icons.update_rounded,
                                    const Color(0xFFDDA0DD),
                                  ),
                                ),
                              ),
                              StaggeredListItem(
                                index: 6,
                                child: GlassCard(
                                  borderColor: const Color(0xFFFF6B6B),
                                  child: _buildSection(
                                    'Contact',
                                    'If you have any questions, please contact us.',
                                    Icons.contact_mail_rounded,
                                    const Color(0xFFFF6B6B),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 25),
                              Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'Last updated: April 2026',
                                    style: TextStyle(
                                      color: Colors.white54,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 40),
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

  Widget _buildSection(
    String title,
    String content,
    IconData icon,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          content,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 13,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
