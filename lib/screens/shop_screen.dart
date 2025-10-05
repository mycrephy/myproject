import 'dart:convert';
import 'dart:math' as math;
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:galleria_app/screens/profile_screen.dart';
import 'package:galleria_app/screens/commu_screen.dart';
import 'package:galleria_app/screens/home_screen.dart';
import 'package:galleria_app/screens/coupon_screen.dart';
import 'package:intl/intl.dart';
import '../constant/app_constant.dart'; // Import AppColors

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


// --- Models ---
class Game {
  final String id;
  final String name;
  final String image;
  final String type;
  Game({required this.id, required this.name, required this.image, required this.type});
}

class Package {
  final String id;
  final String name;
  final double price;
  Package({required this.id, required this.name, required this.price});
}

class PaymentMethod {
  final String id;
  final String name;
  final String icon;
  PaymentMethod({required this.id, required this.name, required this.icon});
}

// --- Animated Background Particles ---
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
      final opacity = (1 - progress) * 0.3;
      
      paint.color = Color(0xFF9B5DE5).withOpacity(opacity);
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

// --- ShopScreen ---
class ShopScreen extends StatefulWidget {
  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> with TickerProviderStateMixin {
  int _navIndex = 1;
  int _bannerIndex = 0;
  String selectedType = 'Mobile';
  late AnimationController _particleController;
  late AnimationController _shimmerController;
  late AnimationController _pulseController;
  late AnimationController _glowController;
  late List<Particle> particles;

  List<Map<String, String>> banners = [];
  List<Game> games = [];
  Map<String, List<Package>> gamePackages = {};
  List<PaymentMethod> paymentMethods = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    particles = List.generate(20, (i) => Particle(
      math.Random().nextDouble(),
      math.Random().nextDouble(),
      math.Random().nextDouble() * 3 + 1,
      math.Random().nextDouble(),
    ));

    fetchAllData();
  }

  @override
  void dispose() {
    _particleController.dispose();
    _shimmerController.dispose();
    _pulseController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  Future<void> fetchAllData() async {
    await Future.wait([
      fetchBanners(),
      fetchGames(),
      fetchPackages(),
      fetchPaymentMethods(),
    ]);
    setState(() {
      isLoading = false;
    });
    Future.delayed(const Duration(seconds: 4), autoScrollBanner);
  }

  Future<void> fetchBanners() async {
    final res = await http.get(Uri.parse('http://10.0.2.2:3000/banners'));
    if (res.statusCode == 200) {
      final List data = json.decode(res.body);
      banners = data.map<Map<String, String>>((b) => {'image': b['image'] as String}).toList();
    }
  }

  Future<void> fetchGames() async {
    final res = await http.get(Uri.parse('http://10.0.2.2:3000/games'));
    if (res.statusCode == 200) {
      final List data = json.decode(res.body);
      games = data.map<Game>((g) => Game(
        id: g['id'],
        name: g['name'],
        image: g['image'],
        type: g['type'],
      )).toList();
    }
  }

  Future<void> fetchPackages() async {
    final res = await http.get(Uri.parse('http://10.0.2.2:3000/packages'));
    if (res.statusCode == 200) {
      final List data = json.decode(res.body);
      Map<String, List<Package>> temp = {};
      for (var p in data) {
        final pkg = Package(
          id: p['id'],
          name: p['name'],
          price: (p['price'] as num).toDouble(),
        );
        final gameId = p['gameId'];
        temp.putIfAbsent(gameId, () => []);
        temp[gameId]!.add(pkg);
      }
      gamePackages = temp;
    }
  }

  Future<void> fetchPaymentMethods() async {
    final res = await http.get(Uri.parse('http://10.0.2.2:3000/paymentMethods'));
    if (res.statusCode == 200) {
      final List data = json.decode(res.body);
      paymentMethods = data.map<PaymentMethod>((m) => PaymentMethod(
        id: m['id'],
        name: m['name'],
        icon: m['icon'] ?? '',
      )).toList();
    }
  }

  void autoScrollBanner() {
    if (mounted && banners.isNotEmpty) {
      setState(() {
        _bannerIndex = (_bannerIndex + 1) % banners.length;
      });
      Future.delayed(const Duration(seconds: 4), autoScrollBanner);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredGames = games.where((g) => g.type == selectedType).toList();

    return Scaffold(
      backgroundColor: AppColors.background, // ใช้สีพื้นหลังจาก AppColors
      body: Stack(
        children: [
          // Animated Particles Background
          Positioned.fill(
            child: CustomPaint(
              painter: ParticlesPainter(_particleController, particles),
            ),
          ),
          
          // Main Content
          SafeArea(
            child: isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [AppColors.primary, AppColors.secondary], // ใช้สีจาก AppColors
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.5),
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: CircularProgressIndicator(
                            color: AppColors.surface,
                            strokeWidth: 3,
                          ),
                        ),
                        SizedBox(height: 24),
                        Text(
                          'Loading Games...',
                          style: TextStyle(
                            color: AppColors.textPrimary, // ใช้สีข้อความจาก AppColors
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      // Premium Header
                      _buildPremiumHeader(),

                      // Banner with Glassmorphism
                      if (banners.isNotEmpty) _buildBannerSection(),

                      // Filter Chips
                      _buildFilterSection(),

                      // Games Grid Header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [AppColors.primary, AppColors.secondary], // ใช้สีจาก AppColors
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(Icons.videogame_asset, size: 18, color: AppColors.surface),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Popular Games',
                              style: TextStyle(
                                color: AppColors.textPrimary, // ใช้สีข้อความจาก AppColors
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                            Spacer(),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                              ),
                              child: Text(
                                '${filteredGames.length} Games',
                                style: TextStyle(
                                  color: AppColors.primary, // ใช้สีข้อความจาก AppColors
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16),

                      // Games List with Premium Cards
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: filteredGames.length,
                          itemBuilder: (context, idx) {
                            final game = filteredGames[idx];
                            return _buildPremiumGameCard(game, idx);
                          },
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1A1F1A).withOpacity(0.8),
            Color(0xFF0A0E0A).withOpacity(0.8),
          ],
        ),
        border: Border(
          bottom: BorderSide(
            color: Color(0xFF9B5DE5).withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFF9B5DE5).withOpacity(0.3),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(Icons.store, color: Colors.black, size: 24),
          ),
          SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Game Store',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Color(0xFF9B5DE5),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFF9B5DE5),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Online',
                    style: TextStyle(
                      color: Color(0xFF9B5DE5),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Spacer(),
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Color(0xFF1A1F1A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Color(0xFF9B5DE5).withOpacity(0.2)),
            ),
            child: Icon(Icons.notifications_active, color: Color(0xFF9B5DE5), size: 22),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerSection() {
    return Container(
      margin: const EdgeInsets.all(20),
      height: 180,
      child: Stack(
        children: [
          // Main Banner
          AnimatedSwitcher(
            duration: Duration(milliseconds: 800),
            switchInCurve: Curves.easeInOut,
            switchOutCurve: Curves.easeInOut,
            child: Container(
              key: ValueKey(_bannerIndex),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF9B5DE5).withOpacity(0.2),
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
                    Image.asset(
                      banners[_bannerIndex]['image']!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                    // Gradient Overlay
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.7),
                          ],
                        ),
                      ),
                    ),
                    // Hot Badge
                    Positioned(
                      top: 16,
                      left: 16,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.red, Colors.orange],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withOpacity(0.5),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.local_fire_department, color: Colors.white, size: 16),
                            SizedBox(width: 4),
                            Text(
                              'HOT',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Banner Indicators
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(banners.length, (i) {
                return AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  margin: EdgeInsets.symmetric(horizontal: 4),
                  width: _bannerIndex == i ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    gradient: _bannerIndex == i
                        ? LinearGradient(colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)])
                        : null,
                    color: _bannerIndex == i ? null : Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      child: Row(
        children: [
          Expanded(child: _buildTypeChip('📱 Mobile Games', 'Mobile', Icons.phone_android)),
          SizedBox(width: 12),
          Expanded(child: _buildTypeChip('💻 PC Games', 'PC', Icons.computer)),
        ],
      ),
    );
  }

  Widget _buildTypeChip(String label, String value, IconData icon) {
    final selected = selectedType == value;
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() {
          selectedType = value;
        });
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)])
              : LinearGradient(colors: [Color(0xFF1A1F1A), Color(0xFF1A1F1A)]),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? Colors.transparent : Color(0xFF9B5DE5).withOpacity(0.2),
            width: 2,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Color(0xFF9B5DE5).withOpacity(0.4),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected ? Colors.black : Colors.grey[500],
              size: 20,
            ),
            SizedBox(width: 8),
            Text(
              label.split(' ').last,
              style: TextStyle(
                color: selected ? Colors.black : Colors.grey[400],
                fontSize: 15,
                fontWeight: selected ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumGameCard(Game game, int index) {
    return TweenAnimationBuilder(
      duration: Duration(milliseconds: 400 + (index * 100)),
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, double value, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) => TopUpScreen(
                      game: game,
                      packages: gamePackages[game.id] ?? [],
                      paymentMethods: paymentMethods,
                    ),
                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: Offset(0.2, 0),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          )),
                          child: child,
                        ),
                      );
                    },
                  ),
                );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 20),
                height: 160,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF1A1F1A),
                      Color(0xFF141814),
                    ],
                  ),
                  border: Border.all(
                    color: Color(0xFF9B5DE5).withOpacity(0.2),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Game Image
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          children: [
                            Image.asset(
                              game.image,
                              fit: BoxFit.cover,
                              width: double.infinity,
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerRight,
                                  end: Alignment.centerLeft,
                                  colors: [
                                    Colors.black.withOpacity(0.95),
                                    Colors.black.withOpacity(0.7),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Content
                    Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0xFF9B5DE5).withOpacity(0.5),
                                      blurRadius: 12,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      game.type == 'Mobile' ? Icons.phone_android : Icons.computer,
                                      size: 14,
                                      color: Colors.black,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      game.type,
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Spacer(),
                              Container(
                                padding: EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.arrow_forward_ios,
                                  color: Color(0xFF9B5DE5),
                                  size: 16,
                                ),
                              ),
                            ],
                          ),
                          Spacer(),
                          Text(
                            game.name,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                              shadows: [
                                Shadow(
                                  color: Colors.black,
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.trending_up, color: Color(0xFF9B5DE5), size: 16),
                              SizedBox(width: 4),
                              Text(
                                'Popular',
                                style: TextStyle(
                                  color: Color(0xFF9B5DE5),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: 12),
                              Icon(Icons.star, color: Colors.amber, size: 16),
                              SizedBox(width: 4),
                              Text(
                                '4.8',
                                style: TextStyle(
                                  color: Colors.amber,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            
            ),          ),
        );
      },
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
        index: _navIndex,
        height: 65,
        backgroundColor: const Color(0xFF0A0E0A),
        color: const Color(0xFF1A1F1A),
        buttonBackgroundColor: const Color(0xFF9B5DE5),
        animationCurve: Curves.easeInOutCubic,
        animationDuration: const Duration(milliseconds: 400),
        items: [
          Icon(Icons.home_rounded, size: 30, color: _navIndex == 0 ? Colors.black : Colors.grey[400]),
          Icon(Icons.shopping_cart_rounded, size: 30, color: _navIndex == 1 ? Colors.black : Colors.grey[400]),
          Icon(Icons.groups_rounded, size: 30, color: _navIndex == 2 ? Colors.black : Colors.grey[400]),
          Icon(Icons.card_giftcard, size: 30, color: _navIndex == 3 ? Colors.black : Colors.grey[400]), // Coupon
          Icon(Icons.person_rounded, size: 30, color: _navIndex == 4 ? Colors.black : Colors.grey[400]),
        ],
        onTap: (idx) {
          HapticFeedback.selectionClick();
          setState(() {
            _navIndex = idx;
          });
          if (idx == 0) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeScreen()));
          } else if (idx == 1) {
            // Already on shop, do nothing
          } else if (idx == 2) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CommuScreen()));
          } else if (idx == 3) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CouponScreen()));
          } else if (idx == 4) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ProfileScreen()));
          }
        },
        letIndexChange: (idx) => true,
      ),
    );
  }
}

// --- TopUpScreen ---
class TopUpScreen extends StatefulWidget {
  final Game game;
  final List<Package> packages;
  final List<PaymentMethod> paymentMethods;
  const TopUpScreen({
    required this.game,
    required this.packages,
    required this.paymentMethods,
  });

  @override
  State<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends State<TopUpScreen> with SingleTickerProviderStateMixin {
  int selectedPackage = 0;
  final TextEditingController playerIdCtrl = TextEditingController();
  final TextEditingController zoneIdCtrl = TextEditingController();
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final packages = widget.packages;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E0A),
      body: SafeArea(
        child: Column(
          children: [
            // Premium Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1A1F1A).withOpacity(0.8),
                    Color(0xFF0A0E0A).withOpacity(0.9),
                  ],
                ),
                border: Border(
                  bottom: BorderSide(
                    color: Color(0xFF9B5DE5).withOpacity(0.1),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF9B5DE5).withOpacity(0.3),
                            blurRadius: 12,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.arrow_back, color: Colors.black, size: 22),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.game.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Row(
                          children: [
                            Icon(Icons.info_outline, size: 14, color: Color(0xFF9B5DE5)),
                            SizedBox(width: 4),
                            Text(
                              'Enter your game credentials',
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Color(0xFF9B5DE5).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Color(0xFF9B5DE5).withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Color(0xFF9B5DE5),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xFF9B5DE5),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Secure',
                          style: TextStyle(
                            color: Color(0xFF9B5DE5),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Game Banner with Glow
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF9B5DE5).withOpacity(0.3),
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
                            Image.asset(
                              widget.game.image,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withOpacity(0.6),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 16,
                              left: 16,
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.flash_on, color: Colors.black, size: 18),
                                    SizedBox(width: 4),
                                    Text(
                                      'Instant Delivery',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Step 1: Player ID
                    _buildStepHeader('1', 'Enter Your Game ID', Icons.person),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildPremiumTextField('Player ID', playerIdCtrl, Icons.videogame_asset),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildPremiumTextField('Tagline', zoneIdCtrl, Icons.tag),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Step 2: Choose Package
                    _buildStepHeader('2', 'Select Your Package', Icons.diamond),
                    const SizedBox(height: 16),

                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: packages.length,
                      itemBuilder: (context, idx) {
                        final pkg = packages[idx];
                        final selected = selectedPackage == idx;
                        return TweenAnimationBuilder(
                          duration: Duration(milliseconds: 300 + (idx * 50)),
                          tween: Tween<double>(begin: 0, end: 1),
                          builder: (context, double value, child) {
                            return Transform.translate(
                              offset: Offset(50 * (1 - value), 0),
                              child: Opacity(
                                opacity: value,
                                child: GestureDetector(
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(() {
                                      selectedPackage = idx;
                                    });
                                  },
                                  child: AnimatedContainer(
                                    duration: Duration(milliseconds: 300),
                                    margin: const EdgeInsets.only(bottom: 16),
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      gradient: selected
                                          ? LinearGradient(
                                              colors: [
                                                Color(0xFF9B5DE5).withOpacity(0.15),
                                                Color(0xFFF15BB5).withOpacity(0.1),
                                              ],
                                            )
                                          : LinearGradient(
                                              colors: [Color(0xFF1A1F1A), Color(0xFF141814)],
                                            ),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: selected ? const Color(0xFF9B5DE5) : Colors.grey.withOpacity(0.2),
                                        width: selected ? 2.5 : 1.5,
                                      ),
                                      boxShadow: selected
                                          ? [
                                              BoxShadow(
                                                color: Color(0xFF9B5DE5).withOpacity(0.3),
                                                blurRadius: 20,
                                                spreadRadius: 2,
                                                offset: Offset(0, 8),
                                              ),
                                            ]
                                          : null,
                                    ),
                                    child: Row(
                                      children: [
                                        AnimatedContainer(
                                          duration: Duration(milliseconds: 300),
                                          padding: const EdgeInsets.all(14),
                                          decoration: BoxDecoration(
                                            gradient: selected
                                                ? LinearGradient(colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)])
                                                : LinearGradient(colors: [Color(0xFF0A0E0A), Color(0xFF0A0E0A)]),
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          child: Icon(
                                            Icons.diamond,
                                            color: selected ? Colors.black : Colors.grey[600],
                                            size: 32,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                pkg.name,
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 17,
                                                  fontWeight: FontWeight.bold,
                                                  letterSpacing: 0.3,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Row(
                                                children: [
                                                  Text(
                                                    '฿${NumberFormat('#,###').format(pkg.price)}',
                                                    style: TextStyle(
                                                      color: selected ? const Color(0xFF9B5DE5) : Colors.grey[400],
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                  SizedBox(width: 8),
                                                  if (selected)
                                                    Container(
                                                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                      decoration: BoxDecoration(
                                                        color: Color(0xFF9B5DE5).withOpacity(0.2),
                                                        borderRadius: BorderRadius.circular(8),
                                                      ),
                                                      child: Text(
                                                        'BEST VALUE',
                                                        style: TextStyle(
                                                          color: Color(0xFF9B5DE5),
                                                          fontSize: 10,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        AnimatedScale(
                                          duration: Duration(milliseconds: 300),
                                          scale: selected ? 1.0 : 0.8,
                                          child: Container(
                                            padding: const EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              gradient: selected
                                                  ? LinearGradient(colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)])
                                                  : null,
                                              color: selected ? null : Colors.grey.withOpacity(0.2),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Icons.check,
                                              color: selected ? Colors.black : Colors.transparent,
                                              size: 20,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),                             
                              ),                            );
                          
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomSheet: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A0E0A).withOpacity(0),
              Color(0xFF0A0E0A),
            ],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            return Container(
              width: double.infinity,
              height: 60,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF9B5DE5).withOpacity(0.4 + (_pulseController.value * 0.2)),
                    blurRadius: 20 + (_pulseController.value * 10),
                    spreadRadius: 2,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) => PaymentScreen(
                          game: widget.game,
                          package: packages[selectedPackage],
                          playerId: playerIdCtrl.text,
                          zoneId: zoneIdCtrl.text,
                          paymentMethods: widget.paymentMethods,
                        ),
                        transitionsBuilder: (context, animation, secondaryAnimation, child) {
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: Offset(0.2, 0),
                                end: Offset.zero,
                              ).animate(CurvedAnimation(
                                parent: animation,
                                curve: Curves.easeOutCubic,
                              )),
                              child: child,
                            ),
                          );
                        },
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_cart, color: Colors.black, size: 22),
                        SizedBox(width: 12),
                        Text(
                          'Proceed to Checkout',
                          style: TextStyle(
                            color: Colors.black,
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
            );
          },
        ),
      ),
    );
  }

  Widget _buildStepHeader(String step, String title, IconData icon) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0xFF9B5DE5).withOpacity(0.4),
                blurRadius: 12,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Center(
            child: Text(
              step,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Icon(icon, color: Color(0xFF9B5DE5), size: 22),
        SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildPremiumTextField(String label, TextEditingController controller, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A1F1A), Color(0xFF141814)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Color(0xFF9B5DE5).withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
          prefixIcon: Icon(icon, color: Color(0xFF9B5DE5), size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(18),
        ),
      ),
    );
  }
}

// --- PaymentScreen ---
class PaymentScreen extends StatefulWidget {
  final Game game;
  final Package package;
  final String playerId;
  final String zoneId;
  final List<PaymentMethod> paymentMethods;

  const PaymentScreen({
    required this.game,
    required this.package,
    required this.playerId,
    required this.zoneId,
    required this.paymentMethods,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> with TickerProviderStateMixin {
  int selectedMethod = 0;
  final TextEditingController promoCtrl = TextEditingController();
  bool promoApplied = false;
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pkg = widget.package;
    final fee = 1.50;
    final discount = promoApplied ? 10.0 : 0.0;
    final total = pkg.price + fee - discount;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E0A),
      body: SafeArea(
        child: Column(
          children: [
            // Premium Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1A1F1A).withOpacity(0.8),
                    Color(0xFF0A0E0A).withOpacity(0.9),
                  ],
                ),
                border: Border(
                  bottom: BorderSide(
                    color: Color(0xFF9B5DE5).withOpacity(0.1),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF9B5DE5).withOpacity(0.3),
                            blurRadius: 12,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.arrow_back, color: Colors.black, size: 22),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Secure Checkout',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.lock, size: 14, color: Color(0xFF9B5DE5)),
                          SizedBox(width: 4),
                          Text(
                            'SSL Encrypted',
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Order Summary Card
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF1A1F1A), Color(0xFF141814)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Color(0xFF9B5DE5).withOpacity(0.2), width: 1.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)]),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(Icons.receipt_long, color: Colors.black, size: 20),
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Order Summary',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                          Divider(color: Color(0xFF9B5DE5).withOpacity(0.2)),
                          SizedBox(height: 12),
                          _buildOrderRow('Game', widget.game.name),
                          SizedBox(height: 8),
                          _buildOrderRow('Package', pkg.name),
                          SizedBox(height: 8),
                          _buildOrderRow('Player ID', widget.playerId.isEmpty ? 'Not Set' : widget.playerId),
                        ],
                      ),
                    ),
                    SizedBox(height: 24),

                    // Payment Methods
                    _buildSectionTitle('Payment Method', Icons.payment),
                    const SizedBox(height: 16),

                    ...List.generate(widget.paymentMethods.length, (idx) {
                      final method = widget.paymentMethods[idx];
                      final selected = selectedMethod == idx;
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            selectedMethod = idx;
                          });
                        },
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: selected
                                ? LinearGradient(colors: [Color(0xFF9B5DE5).withOpacity(0.15), Color(0xFFF15BB5).withOpacity(0.1)])
                                : LinearGradient(colors: [Color(0xFF1A1F1A), Color(0xFF141814)]),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: selected ? const Color(0xFF9B5DE5) : Colors.grey.withOpacity(0.2),
                              width: selected ? 2.5 : 1.5,
                            ),
                            boxShadow: selected
                                ? [
                                    BoxShadow(
                                      color: Color(0xFF9B5DE5).withOpacity(0.3),
                                      blurRadius: 20,
                                      spreadRadius: 2,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  gradient: selected
                                      ? LinearGradient(colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)])
                                      : null,
                                  color: selected ? null : Color(0xFF0A0E0A),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Center(
                                  child: Text(method.icon, style: const TextStyle(fontSize: 28)),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  method.name,
                                  style: TextStyle(
                                    color: selected ? const Color(0xFF9B5DE5) : Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              AnimatedScale(
                                duration: Duration(milliseconds: 300),
                                scale: selected ? 1.0 : 0.8,
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    gradient: selected
                                        ? LinearGradient(colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)])
                                        : null,
                                    border: Border.all(
                                      color: selected ? Colors.transparent : Colors.grey,
                                      width: 2,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: selected
                                      ? const Icon(Icons.check, color: Colors.black, size: 18)
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 24),

                    // Promo Code
                    _buildSectionTitle('Promo Code', Icons.local_offer),
                    const SizedBox(height: 16),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [Color(0xFF1A1F1A), Color(0xFF141814)]),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Color(0xFF9B5DE5).withOpacity(0.2), width: 1.5),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: promoCtrl,
                              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500),
                              decoration: InputDecoration(
                                hintText: 'Enter promo code',
                                hintStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.all(18),
                                prefixIcon: Icon(Icons.discount, color: Color(0xFF9B5DE5), size: 22),
                              ),
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)]),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () {
                                  if (promoCtrl.text.isNotEmpty) {
                                    HapticFeedback.mediumImpact();
                                    setState(() {
                                      promoApplied = true;
                                    });
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Row(
                                          children: [
                                            Icon(Icons.check_circle, color: Colors.black),
                                            SizedBox(width: 12),
                                            Text(
                                              'Promo code applied!',
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                        backgroundColor: const Color(0xFF9B5DE5),
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                    );
                                  }
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                                  child: Text(
                                    'Apply',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Payment Summary
                    _buildSectionTitle('Payment Details', Icons.account_balance_wallet),
                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF1A1F1A),
                            Color(0xFF141814),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Color(0xFF9B5DE5).withOpacity(0.3),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF9B5DE5).withOpacity(0.1),
                            blurRadius: 20,
                            offset: Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _buildSummaryRow('Payment Method', widget.paymentMethods[selectedMethod].name, false),
                          const SizedBox(height: 14),
                          _buildSummaryRow(pkg.name, '฿${NumberFormat('#,###').format(pkg.price)}', false),
                          const SizedBox(height: 14),
                          _buildSummaryRow('Service Fee', '฿${fee.toStringAsFixed(2)}', false),
                          if (promoApplied) ...[
                            const SizedBox(height: 14),
                            _buildSummaryRow('Discount', '- ฿${discount.toStringAsFixed(2)}', false, isDiscount: true),
                          ],
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 18),
                            child: Container(
                              height: 2,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    Color(0xFF9B5DE5),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),
                          _buildSummaryRow('Total Payment', '฿${total.toStringAsFixed(2)}', true),
                        ],
                      ),
                    ),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomSheet: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A0E0A).withOpacity(0),
              Color(0xFF0A0E0A),
            ],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: AnimatedBuilder(
          animation: _glowController,
          builder: (context, child) {
            return Container(
              width: double.infinity,
              height: 60,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF9B5DE5).withOpacity(0.5 + (_glowController.value * 0.3)),
                    blurRadius: 25 + (_glowController.value * 15),
                    spreadRadius: 3,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.heavyImpact();
                    _showSuccessDialog(context, total);
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lock, color: Colors.black, size: 20),
                        SizedBox(width: 12),
                        Text(
                          'Pay ฿${total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showSuccessDialog(BuildContext context, double total) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF1A1F1A),
                Color(0xFF141814),
              ],
            ),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: Color(0xFF9B5DE5).withOpacity(0.5),
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0xFF9B5DE5).withOpacity(0.3),
                blurRadius: 40,
                spreadRadius: 10,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFF9B5DE5).withOpacity(0.5),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_circle_outline,
                  color: Colors.black,
                  size: 60,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Payment Successful!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Your transaction has been completed',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFF0A0E0A),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Color(0xFF9B5DE5).withOpacity(0.2),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Amount Paid',
                          style: TextStyle(color: Colors.grey[400], fontSize: 14),
                        ),
                        Text(
                          '฿${total.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: Color(0xFF9B5DE5),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Status',
                          style: TextStyle(color: Colors.grey[400], fontSize: 14),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Completed',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Container(
                width: double.infinity,
                height: 54,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => HomeScreen()),
                        (route) => false,
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.home, color: Colors.black, size: 22),
                          SizedBox(width: 12),
                          Text(
                            'Back to Home',
                            style: TextStyle(
                              color: Colors.black,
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
            ],
          ),
        ),
      ),    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)]),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.black, size: 18),
        ),
        SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildOrderRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value, bool isTotal, {bool isDiscount = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isTotal ? Colors.white : Colors.grey[400],
            fontSize: isTotal ? 17 : 15,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isDiscount ? Colors.red : (isTotal ? const Color(0xFF9B5DE5) : Colors.white),
            fontSize: isTotal ? 20 : 15,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// --- Main ---
void main() {
  runApp(MaterialApp(
    title: 'Game Top Up',
    theme: ThemeData(
      primarySwatch: Colors.green,
      fontFamily: 'Roboto',
    ),
    home: ShopScreen(),
    debugShowCheckedModeBanner: false,
  ));
}