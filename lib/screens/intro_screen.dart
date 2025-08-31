import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

import 'home_screen.dart';

class OnBoardingPage extends StatefulWidget {
  const OnBoardingPage({super.key});

  @override
  _OnBoardingPageState createState() => _OnBoardingPageState();
}

class _OnBoardingPageState extends State<OnBoardingPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..repeat(); // หมุนวนต่อเนื่อง
  }

  @override
  void dispose() {
    _controller.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> onDone(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ON_BOARDING', false);

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  // Gradient Text
  Widget buildGradientText(String text,
      {double fontSize = 26, FontWeight fontWeight = FontWeight.bold}) {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [Colors.cyanAccent, Colors.blueAccent, Colors.deepPurpleAccent],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: Colors.white,
          fontFamily: 'SawarabiMincho',
          shadows: const [
            Shadow(blurRadius: 8, color: Colors.black45, offset: Offset(0, 2)),
          ],
        ),
      ),
    );
  }

  // Profile Image Floating
  Widget buildAnimatedProfileImage(String assetPath) {
    return Center(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          double offset = 10 * sin(_controller.value * 2 * pi);
          return Transform.translate(
            offset: Offset(0, offset),
            child: Container(
              width: 230,
              height: 230,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [
                    Colors.cyanAccent,
                    Colors.blueAccent,
                    Colors.deepPurpleAccent
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: const [
                  BoxShadow(
                      color: Colors.black38, blurRadius: 12, offset: Offset(0, 4)),
                  BoxShadow(color: Colors.cyanAccent, blurRadius: 30, spreadRadius: 2),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  assetPath,
                  width: 220,
                  height: 220,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // เพิ่ม Parallax Effect
  Widget buildParallaxImage(String assetPath, double pageOffset) {
    return Transform.translate(
      offset: Offset(40 * pageOffset, 0), // ขยับตามการเลื่อน
      child: buildAnimatedProfileImage(assetPath),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<PageViewModel> pages = [
      PageViewModel(
        titleWidget: buildGradientText("The Mist of Stillness"),
        body:
            "Muichiro Tokito, the Mist Hashira — calm, quiet, and mysterious.",
        image: AnimatedBuilder(
          animation: _pageController,
          builder: (context, child) {
            return buildParallaxImage('assets/images/muichiro.gif',
                _pageController.hasClients ? _pageController.page ?? 0 : 0);
          },
        ),
        decoration: const PageDecoration(
          pageColor: Colors.transparent,
          bodyTextStyle: TextStyle(
            fontSize: 16,
            color: Colors.white70,
            fontStyle: FontStyle.italic,
            shadows: [
              Shadow(blurRadius: 5, color: Colors.black45, offset: Offset(0, 0)),
            ],
          ),
        ),
      ),
      PageViewModel(
        titleWidget: buildGradientText("Power Through Memory"),
        body: "Even with lost memories, he fights with unwavering resolve.",
        image: AnimatedBuilder(
          animation: _pageController,
          builder: (context, child) {
            return buildParallaxImage('assets/images/muichiro1.gif',
                _pageController.hasClients ? _pageController.page ?? 0 : 0);
          },
        ),
        decoration: const PageDecoration(
          pageColor: Colors.transparent,
          bodyTextStyle: TextStyle(
            fontSize: 16,
            color: Colors.white70,
            fontStyle: FontStyle.italic,
            shadows: [
              Shadow(blurRadius: 5, color: Colors.black45, offset: Offset(0, 0)),
            ],
          ),
        ),
      ),
      PageViewModel(
        titleWidget: buildGradientText("Enter the Mist Realm"),
        body: "Step into the drifting world of mist and silence.",
        image: AnimatedBuilder(
          animation: _pageController,
          builder: (context, child) {
            return buildParallaxImage('assets/images/muichiro2.gif',
                _pageController.hasClients ? _pageController.page ?? 0 : 0);
          },
        ),
        decoration: const PageDecoration(
          pageColor: Colors.transparent,
          bodyTextStyle: TextStyle(
            fontSize: 16,
            color: Colors.white70,
            fontStyle: FontStyle.italic,
            shadows: [
              Shadow(blurRadius: 5, color: Colors.black45, offset: Offset(0, 0)),
            ],
          ),
        ),
      ),
    ];

    return Stack(
      children: [
        // Background Image
        Positioned.fill(
          child: Image.asset(
            'assets/images/mist_bg.png',
            fit: BoxFit.cover,
          ),
        ),
        // Gradient Overlay
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.black54, Colors.transparent],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ),
        IntroductionScreen(
          globalBackgroundColor: Colors.transparent,
          pages: pages,
          dotsDecorator: DotsDecorator(
            size: const Size(10, 10),
            activeSize: const Size(22, 10),
            color: Colors.white38,
            activeColor: Colors.cyanAccent,
            activeShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
          showDoneButton: true,
          done: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              double scale = 1 + 0.05 * sin(_controller.value * 2 * pi);
              return Transform.scale(
                scale: scale,
                child: child,
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Colors.cyan, Colors.blue]),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(color: Colors.cyanAccent, blurRadius: 12)
                ],
              ),
              child: const Text(
                "Enter",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          showSkipButton: true,
          skip: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Colors.cyan, Colors.blue]),
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [BoxShadow(color: Colors.cyanAccent, blurRadius: 8)],
            ),
            child: const Text(
              "Skip",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          showNextButton: true,
          next: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              double scale = 1 + 0.1 * sin(_controller.value * 2 * pi);
              return Transform.scale(
                scale: scale,
                child: child,
              );
            },
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Colors.cyan, Colors.blue]),
                shape: BoxShape.circle,
                boxShadow: const [BoxShadow(color: Colors.cyanAccent, blurRadius: 8)],
              ),
              child: const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.white),
            ),
          ),
          onDone: () => onDone(context),
          curve: Curves.easeInOut,
          controlsMargin: const EdgeInsets.all(16),
          controlsPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        ),
      ],
    );
  }
}
