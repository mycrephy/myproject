import 'package:flutter/material.dart';
import 'package:galleria_app/screens/signup_screen.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

import 'home_screen.dart';
import 'signup_screen.dart';  // เพิ่มการนำเข้า SignUpPage
import 'signin_screen.dart';  // เพิ่มการนำเข้า SignInPage

class OnBoardingPage extends StatefulWidget {
  const OnBoardingPage({super.key});

  @override
  _OnBoardingPageState createState() => _OnBoardingPageState();
}

class _OnBoardingPageState extends State<OnBoardingPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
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
        pageBuilder: (_, __, ___) => SignUpPage(),  // นำทางไปหน้า SignUpPage
        transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  Widget buildGradientText(String text, {double fontSize = 26, FontWeight fontWeight = FontWeight.bold}) {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [Colors.white, Colors.white],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: Colors.black,
          fontFamily: 'SawarabiMincho',
          shadows: const [
            Shadow(blurRadius: 8, color: Colors.black45, offset: Offset(0, 2)),
          ],
        ),
      ),
    );
  }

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
                color: Colors.black,
                boxShadow: const [
                  BoxShadow(color: Colors.black38, blurRadius: 12, offset: Offset(0, 4)),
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

  Widget buildParallaxImage(String assetPath, double pageOffset) {
    return Transform.translate(
      offset: Offset(40 * pageOffset, 0),
      child: buildAnimatedProfileImage(assetPath),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<PageViewModel> pages = [
      PageViewModel(
        titleWidget: buildGradientText("Welcome to Our App!"),
        body: "Choose your favorite characters and create your own collection!",
        image: AnimatedBuilder(
          animation: _pageController,
          builder: (context, child) {
            return buildParallaxImage('assets/images/muichiro.gif', _pageController.hasClients ? _pageController.page ?? 0 : 0);
          },
        ),
        decoration: const PageDecoration(
          pageColor: Colors.white,
          bodyTextStyle: TextStyle(
            fontSize: 16,
            color: Colors.black,
            fontStyle: FontStyle.italic,
            shadows: [
              Shadow(blurRadius: 5, color: Colors.black45, offset: Offset(0, 0)),
            ],
          ),
        ),
      ),
      PageViewModel(
        titleWidget: buildGradientText("Create Your Personal Collection"),
        body: "Organize your favorite characters into themed collections.",
        image: AnimatedBuilder(
          animation: _pageController,
          builder: (context, child) {
            return buildParallaxImage('assets/images/muichiro1.gif', _pageController.hasClients ? _pageController.page ?? 0 : 0);
          },
        ),
        decoration: const PageDecoration(
          pageColor: Colors.white,
          bodyTextStyle: TextStyle(
            fontSize: 16,
            color: Colors.black,
            fontStyle: FontStyle.italic,
            shadows: [
              Shadow(blurRadius: 5, color: Colors.black45, offset: Offset(0, 0)),
            ],
          ),
        ),
      ),
      PageViewModel(
        titleWidget: buildGradientText("Share and Connect with Friends"),
        body: "Share your character collections with friends and connect with others who have similar tastes!",
        image: AnimatedBuilder(
          animation: _pageController,
          builder: (context, child) {
            return buildParallaxImage('assets/images/muichiro2.gif', _pageController.hasClients ? _pageController.page ?? 0 : 0);
          },
        ),
        decoration: const PageDecoration(
          pageColor: Colors.white,
          bodyTextStyle: TextStyle(
            fontSize: 16,
            color: Colors.black,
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
        Positioned.fill(
          child: Container(
            color: Colors.black,
          ),
        ),
        IntroductionScreen(
          globalBackgroundColor: Colors.transparent,
          pages: pages,
          dotsDecorator: DotsDecorator(
            size: const Size(10, 10),
            activeSize: const Size(22, 10),
            color: Colors.white38,
            activeColor: Colors.white,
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
                color: Colors.black,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(color: Colors.black, blurRadius: 12)
                ],
              ),
              child: const Text(
                "Get Started",  // เปลี่ยนข้อความจาก "Enter" เป็น "Get Started"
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
              color: Colors.black,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [BoxShadow(color: Colors.black, blurRadius: 8)],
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
                color: Colors.black,
                shape: BoxShape.circle,
                boxShadow: const [BoxShadow(color: Colors.black, blurRadius: 8)],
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
