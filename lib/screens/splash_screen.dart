import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weathor/blocs/auth/auth_bloc.dart';
import 'package:weathor/screens/login_screen.dart';
import 'package:weathor/screens/home_screen.dart';
import 'package:weathor/utils/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _hammerController;
  late AnimationController _lightningController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _hammerRotation;
  late Animation<double> _lightningFlash;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _hammerController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    _lightningController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));

    _hammerRotation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _hammerController,
      curve: Curves.linear,
    ));

    _lightningFlash = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _lightningController,
      curve: Curves.easeInOut,
    ));

    _animationController.forward();
    _hammerController.repeat();
    _lightningController.repeat(reverse: true);

    // Start auth check immediately
    context.read<AuthBloc>().add(CheckAuthStatus());
  }

  void _checkAuthAndNavigate() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _hammerController.dispose();
    _lightningController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDarkMode 
        ? const Color(0xFF121212) 
        : const Color(0xFF4A90E2);
    final secondaryColor = isDarkMode 
        ? const Color(0xFF1E1E1E) 
        : const Color(0xFF87CEEB);
    
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          // Wait for minimum animation time before navigating
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              if (state is Authenticated) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => const HomeScreen()),
                );
              } else if (state is Unauthenticated) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              }
            }
          });
        },
        child: Container(
          decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
                backgroundColor,
                secondaryColor,
            ],
          ),
        ),
          child: SafeArea(
        child: Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Thor's Hammer Container
                      Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(40),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withOpacity(0.4),
                              blurRadius: 30,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Lightning effects
                            ...List.generate(12, (index) {
                              return AnimatedBuilder(
                                animation: _lightningController,
                                builder: (context, child) {
                                  return Transform.rotate(
                                    angle: (index * 30) * (3.14159 / 180),
                                    child: Container(
                                      width: 3,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.blue.withOpacity(_lightningFlash.value * 0.9),
                                            Colors.white.withOpacity(_lightningFlash.value * 0.7),
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );
                            }),
                            
                            // Thor's Hammer
                            AnimatedBuilder(
                              animation: _hammerRotation,
                              builder: (context, child) {
                                return Transform.rotate(
                                  angle: _hammerRotation.value * 2 * 3.14159,
                                  child: Container(
                                    width: 100,
                                    height: 100,
                                    child: CustomPaint(
                                      painter: ThorHammerPainter(),
                        ),
                      ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // App Title with Thor theme
                      Column(
                        children: [
                          Text(
                            'WEATHOR',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontFamily: 'Inter',
                              letterSpacing: 2,
                              shadows: [
                                Shadow(
                                  color: Colors.blue.withOpacity(0.8),
                                  blurRadius: 10,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                        ),
                      ),
                          const SizedBox(height: 8),
                          Text(
                            'Thor\'s Weather Realm',
                        style: TextStyle(
                          fontSize: 16,
                              color: Colors.white.withOpacity(0.8),
                          fontFamily: 'Inter',
                              letterSpacing: 1,
                        ),
                      ),
                        ],
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Loading text
                      AnimatedBuilder(
                        animation: _lightningController,
                        builder: (context, child) {
                          return Text(
                            'Summoning the power of storms...',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(_lightningFlash.value),
                              fontFamily: 'Inter',
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Thor's Hammer (Mjölnir) Custom Painter for Splash Screen
class ThorHammerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;
    
    final strokePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    
    // Hammer head (rectangular)
    final hammerHeadWidth = size.width * 0.6;
    final hammerHeadHeight = size.height * 0.3;
    final hammerHeadRect = Rect.fromCenter(
      center: Offset(centerX, centerY - size.height * 0.15),
      width: hammerHeadWidth,
      height: hammerHeadHeight,
    );
    
    // Rounded corners for hammer head
    final hammerHeadRRect = RRect.fromRectAndRadius(
      hammerHeadRect,
      const Radius.circular(10),
    );
    
    // Hammer handle
    final handleWidth = size.width * 0.08;
    final handleHeight = size.height * 0.6;
    final handleRect = Rect.fromCenter(
      center: Offset(centerX, centerY + size.height * 0.2),
      width: handleWidth,
      height: handleHeight,
    );
    
    // Draw hammer head
    canvas.drawRRect(hammerHeadRRect, paint);
    canvas.drawRRect(hammerHeadRRect, strokePaint);
    
    // Draw hammer handle
    canvas.drawRRect(
      RRect.fromRectAndRadius(handleRect, const Radius.circular(6)),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(handleRect, const Radius.circular(6)),
      strokePaint,
    );
    
    // Add metallic shine effect
    final shinePaint = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..style = PaintingStyle.fill;
    
    final shineRect = Rect.fromLTWH(
      hammerHeadRect.left + hammerHeadWidth * 0.1,
      hammerHeadRect.top + hammerHeadHeight * 0.1,
      hammerHeadWidth * 0.3,
      hammerHeadHeight * 0.8,
    );
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(shineRect, const Radius.circular(6)),
      shinePaint,
    );
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
} 