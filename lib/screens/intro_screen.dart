import 'package:flutter/material.dart';
import 'package:galleria_app/screens/signup_screen.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

import 'home_screen.dart';
import 'signup_screen.dart';
import 'signin_screen.dart';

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
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    
    // Initialize controllers safely
    _floatingController = AnimationController(
      vsync: this, 
      duration: const Duration(seconds: 4)
    )..repeat();
    
    _fadeController = AnimationController(
      vsync: this, 
      duration: const Duration(seconds: 2)
    )..repeat(reverse: true);
    
    _scaleController = AnimationController(
      vsync: this, 
      duration: const Duration(seconds: 3)
    )..repeat();
    
    _backgroundController = AnimationController(
      vsync: this, 
      duration: const Duration(seconds: 15)
    )..repeat();
  }

  @override
  void dispose() {
    _floatingController?.dispose();
    _fadeController?.dispose();
    _scaleController?.dispose();
    _backgroundController?.dispose();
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

  Widget buildModernTitle(String text, {double fontSize = 32}) {
    return AnimatedBuilder(
      animation: _fadeController ?? AnimationController(vsync: this, duration: Duration.zero),
      builder: (context, child) {
        double opacity = _fadeController != null 
          ? 0.85 + 0.15 * _fadeController!.value 
          : 1.0;
          
        return Opacity(
          opacity: opacity,
          child: ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: [
                Colors.black,
                Colors.grey.shade800,
                Colors.black,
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
                fontWeight: FontWeight.w300,
                letterSpacing: 1.5,
                height: 1.2,
                color: Colors.black,
                fontFamily: 'SawarabiMincho',
              ),
            ),
          ),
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
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(35),
                      ),
                      child: Icon(
                        Icons.image_outlined,
                        size: 80,
                        color: Colors.grey.shade400,
                      ),
                    );
                  },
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
          children: List.generate(25, (index) {
            double angle = _backgroundController != null 
              ? (_backgroundController!.value * 2 * pi) + (index * 0.3)
              : index * 0.3;
            double radius = 60 + (index * 15);
            double x = MediaQuery.of(context).size.width / 2 + cos(angle) * radius;
            double y = MediaQuery.of(context).size.height / 2 + sin(angle) * radius;
            
            double size = 2 + (index % 4);
            double opacity = 0.15 + (sin(angle) * 0.1);
            
            return Positioned(
              left: x,
              top: y,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(opacity),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: size,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<PageViewModel> pages = [
      PageViewModel(
        titleWidget: buildModernTitle("Welcome to\nYour Gallery"),
        bodyWidget: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Text(
            "Discover and collect your favorite characters in a beautiful, personalized gallery experience.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w400,
              height: 1.6,
              letterSpacing: 0.3,
            ),
          ),
        ),
        image: buildAnimatedImage('assets/images/photo3.png'),
        decoration: const PageDecoration(pageColor: Colors.transparent),
      ),
      
      PageViewModel(
        titleWidget: buildModernTitle("Curate Your\nCollection"),
        bodyWidget: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Text(
            "Organize your characters into stunning collections and create your own unique digital gallery.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w400,
              height: 1.6,
              letterSpacing: 0.3,
            ),
          ),
        ),
        image: buildAnimatedImage('assets/images/photo4.png'),
        decoration: const PageDecoration(pageColor: Colors.transparent),
      ),
      
      PageViewModel(
        titleWidget: buildModernTitle("Share &\nConnect"),
        bodyWidget: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Text(
            "Share your collections with friends and discover amazing galleries from the community.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w400,
              height: 1.6,
              letterSpacing: 0.3,
            ),
          ),
        ),
        image: buildAnimatedImage('assets/images/photo5.png'),
        decoration: const PageDecoration(pageColor: Colors.transparent),
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Clean white background with subtle texture
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white,
                  Colors.grey.shade50,
                  Colors.white,
                ],
              ),
            ),
          ),
          
          // Floating particles
          buildFloatingParticles(),
          
          // Main content
          IntroductionScreen(
            globalBackgroundColor: Colors.transparent,
            pages: pages,
            dotsDecorator: DotsDecorator(
              size: const Size(8, 8),
              activeSize: const Size(24, 8),
              color: Colors.black.withOpacity(0.2),
              activeColor: Colors.black,
              activeShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            showDoneButton: true,
            done: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black,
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
                border: Border.all(color: Colors.black.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                "Skip",
                style: TextStyle(
                  color: Colors.black87,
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
                color: Colors.black,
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