import 'package:flutter/material.dart';
import 'package:galleria_app/screens/signup_screen.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

import 'home_screen.dart';
import 'signup_screen.dart';
import 'signin_screen.dart';

// Modern Color Scheme
class AppColors {
  static const primary = Color(0xFF9B5DE5);
  static const secondary = Color(0xFFF15BB5);
  static const accent = Color(0xFFFE6D73);
  static const background = Color(0xFF1A1A2E);
  static const surface = Color(0xFF2E2E4E);
}

class OnBoardingPage extends StatefulWidget {
  const OnBoardingPage({super.key});

  @override
  _OnBoardingPageState createState() => _OnBoardingPageState();
}

class _OnBoardingPageState extends State<OnBoardingPage> with TickerProviderStateMixin {
  AnimationController? _floatingController;
  AnimationController? _fadeController;
  AnimationController? _scaleController;
  AnimationController? _backgroundController;
  AnimationController? _glowController;
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    
    _floatingController = AnimationController(
      vsync: this, 
      duration: const Duration(seconds: 3)
    )..repeat();
    
    _fadeController = AnimationController(
      vsync: this, 
      duration: const Duration(seconds: 2)
    )..repeat(reverse: true);
    
    _scaleController = AnimationController(
      vsync: this, 
      duration: const Duration(seconds: 4)
    )..repeat(reverse: true);
    
    _backgroundController = AnimationController(
      vsync: this, 
      duration: const Duration(seconds: 20)
    )..repeat();

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatingController?.dispose();
    _fadeController?.dispose();
    _scaleController?.dispose();
    _backgroundController?.dispose();
    _glowController?.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> onDone(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ON_BOARDING', false);

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => SignUpPage(),
        transitionsBuilder: (_, anim, __, child) => SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: anim,
            curve: Curves.easeInOutCubic,
          )),
          child: FadeTransition(opacity: anim, child: child),
        ),
        transitionDuration: const Duration(milliseconds: 1200),
      ),
    );
  }

  Widget buildModernTitle(String text, {double fontSize = 24}) {
    return AnimatedBuilder(
      animation: _fadeController ?? AnimationController(vsync: this, duration: Duration.zero),
      builder: (context, child) {
        double opacity = _fadeController != null 
          ? 0.9 + 0.1 * _fadeController!.value 
          : 1.0;
          
        return TweenAnimationBuilder(
          duration: const Duration(milliseconds: 800),
          tween: Tween<double>(begin: 0, end: 1),
          builder: (context, double value, child) {
            return Transform.translate(
              offset: Offset(0, 30 * (1 - value)),
              child: Opacity(
                opacity: value * opacity,
                child: ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [
                      AppColors.primary,
                      AppColors.secondary,
                      AppColors.accent,
                    ],
                    stops: const [0.0, 0.5, 1.0],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ).createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      height: 1.2,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: AppColors.primary.withOpacity(0.2),
                          blurRadius: 10,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget buildAnimatedImage(String assetPath) {
    return Center(
      child: AnimatedBuilder(
        animation: _floatingController ?? AnimationController(vsync: this, duration: Duration.zero),
        builder: (context, child) {
          double floatOffset = _floatingController != null 
            ? 15 * sin(_floatingController!.value * 2 * pi) 
            : 0;
          double scale = _scaleController != null 
            ? 1 + 0.05 * sin(_scaleController!.value * 2 * pi)
            : 1.0;
          
          return Transform.translate(
            offset: Offset(0, floatOffset),
            child: Transform.scale(
              scale: scale,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(35),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.15),
                      blurRadius: 20,
                      spreadRadius: 2,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(35),
                  child: Image.asset(
                    assetPath,
                    width: 280,
                    height: 280,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 280,
                        height: 280,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primary.withOpacity(0.3),
                              AppColors.secondary.withOpacity(0.3),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(35),
                        ),
                        child: Icon(
                          Icons.image_outlined,
                          size: 80,
                          color: Colors.white.withOpacity(0.5),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildFloatingParticles() {
    return AnimatedBuilder(
      animation: _backgroundController ?? AnimationController(vsync: this, duration: Duration.zero),
      builder: (context, child) {
        return Stack(
          children: List.generate(30, (index) {
            double angle = _backgroundController != null 
              ? (_backgroundController!.value * 2 * pi) + (index * 0.4)
              : index * 0.4;
            double radius = 80 + (index * 20);
            double x = MediaQuery.of(context).size.width / 2 + cos(angle) * radius;
            double y = MediaQuery.of(context).size.height / 2 + sin(angle) * radius;
            
            double size = 3 + (index % 5);
            double opacity = 0.2 + (sin(angle) * 0.15);
            
            Color particleColor = index % 3 == 0 
              ? AppColors.primary
              : index % 3 == 1 
                ? AppColors.secondary
                : AppColors.accent;
            
            return Positioned(
              left: x,
              top: y,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      particleColor.withOpacity(opacity),
                      particleColor.withOpacity(0),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget buildGlowingOrbs() {
    return Stack(
      children: [
        Positioned(
          top: 100,
          left: -50,
          child: AnimatedBuilder(
            animation: _glowController!,
            builder: (context, child) {
              return Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primary.withOpacity(0.15 + _glowController!.value * 0.1),
                      Colors.transparent,
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Positioned(
          bottom: 150,
          right: -80,
          child: AnimatedBuilder(
            animation: _glowController!,
            builder: (context, child) {
              return Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.secondary.withOpacity(0.15 + _glowController!.value * 0.1),
                      Colors.transparent,
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<PageViewModel> pages = [
      PageViewModel(
        titleWidget: buildModernTitle("Welcome to\nBunnyCrepe TopUp"),
        bodyWidget: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Text(
            "Your one-stop app for game top-ups, exclusive coupons, and vibrant gamer community",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
              fontWeight: FontWeight.w500,
              height: 1.5,
              letterSpacing: 0.3,
            ),
          ),
        ),
        image: buildAnimatedImage('assets/images/ob1.png'),
        decoration: const PageDecoration(pageColor: Colors.transparent),
      ),
      
      PageViewModel(
        titleWidget: buildModernTitle("Top-up Games\nwith Ease"),
        bodyWidget: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Text(
            "Choose your favorite game and pay the way you like—fast, secure, and hassle-free.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
              fontWeight: FontWeight.w500,
              height: 1.5,
              letterSpacing: 0.3,
            ),
          ),
        ),
        image: buildAnimatedImage('assets/images/ob2.png'),
        decoration: const PageDecoration(pageColor: Colors.transparent),
      ),
      
      PageViewModel(
        titleWidget: buildModernTitle("Exclusive Game\nCoupons"),
        bodyWidget: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Text(
            "Grab special deals and save big on your favorite top-up packages instantly.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
              fontWeight: FontWeight.w500,
              height: 1.5,
              letterSpacing: 0.3,
            ),
          ),
        ),
        image: buildAnimatedImage('assets/images/ob3.png'),
        decoration: const PageDecoration(pageColor: Colors.transparent),
      ),
      
      PageViewModel(
        titleWidget: buildModernTitle("Connect with\nGamers"),
        bodyWidget: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Text(
            "Share news, chat with friends, and exchange experiences with fellow players worldwide.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
              fontWeight: FontWeight.w500,
              height: 1.5,
              letterSpacing: 0.3,
            ),
          ),
        ),
        image: buildAnimatedImage('assets/images/ob4.png'),
        decoration: const PageDecoration(pageColor: Colors.transparent),
      ),
    ];

    return Scaffold(
      body: Stack(
        children: [
          // Gradient Background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.background,
                  AppColors.surface,
                  AppColors.background,
                ],
              ),
            ),
          ),
          
          // Glowing orbs
          buildGlowingOrbs(),
          
          // Floating particles
          buildFloatingParticles(),
          
          // Main content
          IntroductionScreen(
            globalBackgroundColor: Colors.transparent,
            pages: pages,
            dotsDecorator: DotsDecorator(
              size: const Size(8, 8),
              activeSize: const Size(24, 8),
              color: const Color.fromARGB(255, 236, 73, 195).withOpacity(0.2),
              activeColor: const Color.fromARGB(255, 230, 86, 206),
              activeShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            showDoneButton: true,
            done: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary, AppColors.accent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Text(
                "Start",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            showSkipButton: true,
            skip: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(color: const Color.fromARGB(179, 248, 85, 213)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                "Skip",
                style: TextStyle(
                  color: Color.fromARGB(221, 255, 255, 255),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            showNextButton: true,
            next: Container(
              width: 50,
              height: 50,
              decoration: const BoxDecoration(
              gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary, AppColors.accent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white,
                size: 20,
              ),
            ),
            onDone: () => onDone(context),
            onSkip: () => onDone(context),
            curve: Curves.easeInOutCubic,
            controlsMargin: const EdgeInsets.all(20),
            controlsPadding: const EdgeInsets.all(10),
          ),
        ],
      ),
    );
  }
}