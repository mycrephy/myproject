import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:galleria_app/screens/profile_screen.dart';
import 'package:galleria_app/screens/shop_screen.dart';
import 'package:galleria_app/screens/commu_screen.dart';
import 'package:galleria_app/screens/coupon_screen.dart';
import '../constant/app_constant.dart';

// Modern Color Scheme
class AppColors {
  static const primary = Color(0xFF9B5DE5); // สีม่วง
  static const secondary = Color(0xFFF15BB5); // สีชมพู
  static const accent = Color(0xFFFE6D73); // สีแดงอมชมพู
  static const background = Color(0xFF1A1A2E); // สีพื้นหลังเข้ม
  static const surface = Color(0xFF2E2E4E); // สีพื้นผิว
  static const cardBg = Color(0xFF3A3A5E); // สีพื้นหลังการ์ด
  static const textPrimary = Color(0xFFFFFFFF); // สีข้อความหลัก
  static const textSecondary = Color(0xFFB4B4C8); // สีข้อความรอง
}

// Particle Classes
class ParticlesPainter extends CustomPainter {
  final Animation<double> animation;
  final List<Particle> particles;

  ParticlesPainter(this.animation, this.particles) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (var particle in particles) {
      final progress = (animation.value + particle.offset) % 1.0;
      final x = particle.x * size.width;
      final y = (particle.y + progress * 0.3) % 1.0 * size.height;
      final opacity = (1 - progress) * 0.2;

      paint.color = AppColors.primary.withOpacity(opacity);
      canvas.drawCircle(Offset(x, y), particle.size, paint);
    }
  }

  @override
  bool shouldRepaint(ParticlesPainter oldDelegate) => true;
}

class Particle {
  final double x;
  final double y;
  final double size;
  final double offset;

  Particle(this.x, this.y, this.size, this.offset);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _pageIndex = 0;
  int _selectedType = 0;
  late AnimationController _shimmerController;
  late AnimationController _particleController;
  late AnimationController _pulseController;
  late List<Particle> particles;

  final List<String> gameTypes = ['All Games', 'Mobile', 'PC'];

  final List<Map<String, String>> popularGames = [
    {'image': 'assets/images/mb.png', 'title': 'Mobile Legends', 'type': 'Mobile'},
    {'image': 'assets/images/freefire.png', 'title': 'Free Fire', 'type': 'Mobile'},
    {'image': 'assets/images/pubg.png', 'title': 'PUBG Mobile', 'type': 'Mobile'},
    {'image': 'assets/images/callof.png', 'title': 'Call of Duty', 'type': 'Mobile'},
    {'image': 'assets/images/genshin.png', 'title': 'Genshin Impact', 'type': 'PC'},
    {'image': 'assets/images/valo.png', 'title': 'Valorant', 'type': 'PC'},
    {'image': 'assets/images/lol.png', 'title': 'League Of Legends', 'type': 'PC'},
    {'image': 'assets/images/honkai.png', 'title': 'Honkai: Star Rail', 'type': 'Mobile'},
  ];

  final List<Map<String, String>> flashSaleGames = [
    {'image': 'assets/images/pubgposter.png', 'title': 'PUBG Mobile'},
    {'image': 'assets/images/lolposter.png', 'title': 'League of Legends'},
    {'image': 'assets/images/valoposter.png', 'title': 'Valorant'},
  ];

  List<Map<String, String>> get filteredGames {
    if (_selectedType == 0) return popularGames;
    if (_selectedType == 1) {
      return popularGames.where((g) => g['type'] == 'Mobile').toList();
    }
    return popularGames.where((g) => g['type'] == 'PC').toList();
  }

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    particles = List.generate(30, (i) => Particle(
      math.Random().nextDouble(),
      math.Random().nextDouble(),
      math.Random().nextDouble() * 2 + 1,
      math.Random().nextDouble(),
    ));
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    _particleController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Animated Gradient Background
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topRight,
                  radius: 1.5,
                  colors: [
                    AppColors.primary.withOpacity(0.08),
                    AppColors.background,
                    AppColors.background,
                  ],
                ),
              ),
            ),
          ),

          // Animated Particles Background
          Positioned.fill(
            child: CustomPaint(
              painter: ParticlesPainter(_particleController, particles),
            ),
          ),

          // Main Content
          SafeArea(
            child: IndexedStack(
              index: _pageIndex,
              children: [
                // Home Page Content
                Column(
                  children: [
                    _buildModernHeader(),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 0),
                        children: [
                          _buildHeroBanner(),
                          const SizedBox(height: 8),
                          _buildQuickStats(),
                          _buildSectionHeader('Popular Games', Icons.sports_esports_rounded),
                          _buildFilterSection(),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 4,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.85,
                              ),
                              itemCount: filteredGames.length,
                              itemBuilder: (context, idx) {
                                final game = filteredGames[idx];
                                return _buildModernGameCard(game, idx);
                              },
                            ),
                          ),
                          _buildMembershipBanner(),
                          _buildSectionHeader('Flash Sale', Icons.local_fire_department_rounded),
                          _buildFlashSaleSection(),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ],
                ),
                ShopScreen(),
                CommuScreen(),
                CouponScreen(),
                ProfileScreen(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildModernHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.surface.withOpacity(0.9),
            AppColors.background.withOpacity(0.3),
          ],
        ),
      ),
      child: Row(
        children: [
          // Profile Avatar with Glow Effect
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.secondary],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.5),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: Icon(Icons.person_rounded, color: Colors.white, size: 26),
            ),
          ),
          const SizedBox(width: 14),

          // Welcome Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome Back!',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Ready to Top-up?',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),

          // Notification Button
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.primary.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Icon(
                    Icons.notifications_outlined,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.secondary,
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.4),
            blurRadius: 30,
            spreadRadius: 5,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary,
                      AppColors.secondary,
                    ],
                  ),
                ),
              ),
            ),
            Image.asset(
              'assets/images/banner.png',
              fit: BoxFit.cover,
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(Icons.star, '4.8', 'Rating'),
          _buildStatItem(Icons.access_time, '2 mins', 'Response Time'),
          _buildStatItem(Icons.games, '120+', 'Games Played'),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.primary, size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.secondary], // เปลี่ยนสีเป็นม่วงและชมพู
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: Colors.white), // เปลี่ยนสี Icon เป็นสีขาว
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18, // ลดขนาดฟอนต์ให้พอดีกับกรอบ
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: List.generate(gameTypes.length, (i) {
          final selected = _selectedType == i;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i < gameTypes.length - 1 ? 12 : 0),
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() {
                    _selectedType = i;
                  });
                },
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    gradient: selected
                        ? LinearGradient(colors: [AppColors.primary, AppColors.secondary])
                        : LinearGradient(colors: [AppColors.surface, AppColors.surface]),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected ? Colors.transparent : AppColors.primary.withOpacity(0.2),
                      width: 2,
                    ),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.4),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    gameTypes[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: selected ? Colors.white : AppColors.textSecondary,
                      fontSize: 14,
                      fontWeight: selected ? FontWeight.bold : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildModernGameCard(Map<String, String> game, int index) {
    return TweenAnimationBuilder(
      duration: Duration(milliseconds: 400 + (index * 50)),
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, double value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(
            opacity: value,
            child: GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                _showGameDetailModal(context, game);
              },
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary.withOpacity(0.15),
                      AppColors.secondary.withOpacity(0.15),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.3),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.2),
                      blurRadius: 12,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [
                            AppColors.primary.withOpacity(0.15),
                            Colors.transparent,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          game['image']!,
                          height: 36,
                          width: 36,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4), // ลดระยะห่างระหว่างภาพและข้อความ
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        game['title']!,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 9, // ลดขนาดฟอนต์ลง
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis, // ป้องกันข้อความล้น
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showGameDetailModal(BuildContext context, Map<String, String> game) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.surface, // สีพื้นหลังเข้ม
              AppColors.background, // สีพื้นหลังเข้ม
            ],
          ),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border: Border.all(
            color: AppColors.primary.withOpacity(0.3), // สีม่วง
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.2), // สีม่วง
              blurRadius: 30,
              offset: const Offset(0, -10),
            ),
          ],
        ),
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary], // สีม่วงและชมพู
                ),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.15), // สีม่วง
                    Colors.transparent,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.3), // สีม่วง
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.2), // สีม่วง
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  game['image']!,
                  height: 100,
                  width: 100,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              game['title']!,
              style: TextStyle(
                color: AppColors.textPrimary, // สีข้อความหลัก
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.secondary, AppColors.accent], // สีชมพูและแดงอมชมพู
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.secondary.withOpacity(0.3), // สีชมพู
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    game['type'] == 'Mobile' ? Icons.phone_android : Icons.computer,
                    color: AppColors.textPrimary, // สีข้อความหลัก
                    size: 16,
                  ),
                  SizedBox(width: 6),
                  Text(
                    game['type']!,
                    style: TextStyle(
                      color: AppColors.textPrimary, // สีข้อความหลัก
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary], // สีม่วงและชมพู
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.4), // สีม่วง
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    Navigator.pop(context);
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_card, color: AppColors.textPrimary, size: 22), // สีข้อความหลัก
                        SizedBox(width: 12),
                        Text(
                          'Top-up Now',
                          style: TextStyle(
                            color: AppColors.textPrimary, // สีข้อความหลัก
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMembershipBanner() {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.secondary,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.4),
            blurRadius: 30,
            spreadRadius: 5,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withOpacity(0.1),
                      Colors.white.withOpacity(0.05),
                    ],
                  ),
                ),
              ),
            ),
            Image.asset(
              'assets/images/banner2.png',
              fit: BoxFit.cover,
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFlashSaleSection() {
    return SizedBox(
      height: 200,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: flashSaleGames.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, idx) {
          final game = flashSaleGames[idx];
          return TweenAnimationBuilder(
            duration: Duration(milliseconds: 400 + (idx * 100)),
            tween: Tween<double>(begin: 0, end: 1),
            builder: (context, double value, child) {
              return Transform.translate(
                offset: Offset(50 * (1 - value), 0),
                child: Opacity(
                  opacity: value,
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.mediumImpact();
                    },
                    child: Container(
                      width: 140,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.primary.withOpacity(0.15),
                            AppColors.secondary.withOpacity(0.15),
                          ],
                        ),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.3),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.2),
                            blurRadius: 20,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.asset(
                              game['image']!,
                              fit: BoxFit.cover,
                              width: 140,
                              height: 200,
                            ),
                          ),
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [AppColors.secondary, AppColors.accent],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.secondary.withOpacity(0.5),
                                    blurRadius: 12,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Text(
                                '-50%',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  ),              );
            },
          );
        },
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: CurvedNavigationBar(
        index: _pageIndex,
        height: 65,
        backgroundColor: AppColors.background,
        color: AppColors.surface,
        buttonBackgroundColor: AppColors.primary,
        animationCurve: Curves.easeInOutCubic,
        animationDuration: const Duration(milliseconds: 400),
        items: [
          Icon(Icons.home_rounded, size: 30, color: _pageIndex == 0 ? Colors.white : AppColors.textSecondary),
          Icon(Icons.shopping_cart_rounded, size: 30, color: _pageIndex == 1 ? Colors.white : AppColors.textSecondary),
          Icon(Icons.groups_rounded, size: 30, color: _pageIndex == 2 ? Colors.white : AppColors.textSecondary),
          Icon(Icons.card_giftcard, size: 30, color: _pageIndex == 3 ? Colors.white : AppColors.textSecondary),
          Icon(Icons.person_rounded, size: 30, color: _pageIndex == 4 ? Colors.white : AppColors.textSecondary),
        ],
        onTap: (idx) {
          HapticFeedback.selectionClick();
          setState(() {
            _pageIndex = idx;
          });
        },
        letIndexChange: (idx) => true,
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _pageIndex = 0;

  final List<Widget> _pages = [
    HomeScreen(),
    ShopScreen(),
    CommuScreen(),
    CouponScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _pageIndex,
        children: _pages,
      ),
      bottomNavigationBar: CurvedNavigationBar(
        index: _pageIndex,
        height: 65,
        backgroundColor: const Color(0xFF0A0E0A),
        color: const Color(0xFF1A1F1A),
        buttonBackgroundColor: const Color(0xFF00FF87),
        animationCurve: Curves.easeInOutCubic,
        animationDuration: const Duration(milliseconds: 400),
        items: [
          Icon(Icons.home_rounded, size: 30, color: _pageIndex == 0 ? Colors.black : Colors.grey[400]),
          Icon(Icons.shopping_cart_rounded, size: 30, color: _pageIndex == 1 ? Colors.black : Colors.grey[400]),
          Icon(Icons.groups_rounded, size: 30, color: _pageIndex == 2 ? Colors.black : Colors.grey[400]),
          Icon(Icons.card_giftcard, size: 30, color: _pageIndex == 3 ? Colors.black : Colors.grey[400]),
          Icon(Icons.person_rounded, size: 30, color: _pageIndex == 4 ? Colors.black : Colors.grey[400]),
        ],
        onTap: (idx) {
          setState(() {
            _pageIndex = idx; // เปลี่ยน index ให้ตรงกับหน้าที่เลือก
          });
        },
        letIndexChange: (idx) => true,
      ),
    );
  }
}