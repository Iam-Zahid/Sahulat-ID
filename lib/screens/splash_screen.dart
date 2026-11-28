import 'package:flutter/material.dart';
import '../services/profile_store.dart';
import 'profile_setup_screen.dart';
import 'qr_card_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimationController _pulseController;
  late Animation<double> _progressAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // Shimmer progress bar animation (2.5 seconds)
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );

    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeOut),
    );

    // Subtle brand pulse animation
    _pulseController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _progressController.forward().then((_) => _checkAndNavigate());
  }

  Future<void> _checkAndNavigate() async {
    final hasProfile = await ProfileStore.hasProfile();
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            hasProfile ? const QRCardScreen() : const ProfileSetupScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  @override
  void dispose() {
    _progressController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF070D1F),
              Color(0xFF070D1F),
              Color(0xFF0E1E45),
            ],
            stops: [0.0, 0.6, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Atmospheric Background Blur Elements
            Positioned(
              top: -50,
              right: -50,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFB2C5FF).withOpacity(0.04),
                ),
              ),
            ),
            Positioned(
              bottom: -50,
              left: -50,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFE6C364).withOpacity(0.03),
                ),
              ),
            ),

            // Main Content
            Center(
              child: ScaleTransition(
                scale: _pulseAnimation,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Top Gold Line
                    Container(
                      width: 140,
                      height: 1,
                      color: const Color(0xFFE6C364).withOpacity(0.35),
                    ),
                    const SizedBox(height: 28),

                    // Shield Icon Stack (Premium Glow and Detail)
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // Soft glow
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFB2C5FF).withOpacity(0.1),
                          ),
                        ),
                        // Inner stack representing shield with heart
                        const Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(
                              Icons.shield,
                              size: 72,
                              color: Colors.white12,
                            ),
                            Icon(
                              Icons.shield_outlined,
                              size: 68,
                              color: Colors.white,
                            ),
                            Icon(
                              Icons.favorite,
                              size: 24,
                              color: Color(0xFFFFB4AB),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // Bottom Gold Line
                    Container(
                      width: 140,
                      height: 1,
                      color: const Color(0xFFE6C364).withOpacity(0.35),
                    ),
                    const SizedBox(height: 36),

                    // Brand Text
                    const Text(
                      'Sahulat ID',
                      style: TextStyle(
                        fontFamily: 'Playfair Display',
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Brand Motto
                    const Text(
                      'Your Emergency Identity. Always Ready.',
                      style: TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: 13,
                        color: Color(0xFF8898B3),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Welcome details
                    Container(
                      width: 32,
                      height: 2,
                      color: const Color(0xFF1E6FFF),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'WELCOME TO THE APP',
                      style: TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4D93FF),
                        letterSpacing: 2.0,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Progress & Metadata
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 48.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Progress Bar
                    Container(
                      width: 140,
                      height: 2,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: AnimatedBuilder(
                        animation: _progressAnimation,
                        builder: (context, child) {
                          return FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: _progressAnimation.value,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(99),
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF1E6FFF),
                                    Color(0xFF4D93FF),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Powered by
                    const Text(
                      'POWERED BY ZAFAS',
                      style: TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Colors.white30,
                        letterSpacing: 1.5,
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
}
