import 'dart:convert';
import 'dart:math' as math;
import 'package:galleria_app/screens/commu_screen.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:galleria_app/screens/profile_screen.dart';
import 'package:galleria_app/screens/home_screen.dart';
import 'package:galleria_app/screens/shop_screen.dart';
import 'package:intl/intl.dart';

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
class Coupon {
  final String id;
  final String gameId;
  final String gameName;
  final String code;
  final int discountPercent;
  final double? discountAmount;
  final DateTime expiryDate;
  final String description;
  final String terms;
  final bool isClaimed;
  final String imageAsset; // เปลี่ยนจาก imageUrl เป็น imageAsset

  Coupon({
    required this.id,
    required this.gameId,
    required this.gameName,
    required this.code,
    required this.discountPercent,
    this.discountAmount,
    required this.expiryDate,
    required this.description,
    required this.terms,
    this.isClaimed = false,
    required this.imageAsset, // ใช้ชื่อไฟล์รูปภาพใน assets
  });
}

// --- CouponScreen ---
class CouponScreen extends StatefulWidget {
  @override
  State<CouponScreen> createState() => _CouponScreenState();
}

class _CouponScreenState extends State<CouponScreen> with TickerProviderStateMixin {
  int _navIndex = 3; // เปลี่ยนจาก 1 เป็น 3 เพื่อให้ navbar อยู่ที่หน้า coupon
  bool showPromoModal = true;
  String selectedTab = 'Available';
  late AnimationController _particleController;
  late AnimationController _shimmerController;
  List<Particle> particles = [];

  List<Coupon> coupons = [];
  Set<String> claimedCoupons = {};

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

    particles = List.generate(15, (i) => Particle(
      math.Random().nextDouble(),
      math.Random().nextDouble(),
      math.Random().nextDouble() * 3 + 1,
      math.Random().nextDouble(),
    ));

    _loadMockCoupons();
    
    Future.delayed(Duration(milliseconds: 300), () {
      if (showPromoModal && mounted) {
        _showPromoModal();
      }
    });
  }

  @override
  void dispose() {
    _particleController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  void _loadMockCoupons() {
  coupons = [
    Coupon(
      id: 'C001',
      gameId: 'G001',
      gameName: 'Mobile Legends',
      code: 'MLBB20OFF',
      discountPercent: 20,
      expiryDate: DateTime.now().add(Duration(days: 7)),
      description: '20% off on all diamond packages',
      terms: 'Valid for first purchase only. Cannot be combined with other offers.',
      imageAsset: 'assets/images/mb.png', // ชื่อไฟล์รูปภาพใน assets
    ),
    Coupon(
      id: 'C002',
      gameId: 'G002',
      gameName: 'Free Fire',
      code: 'FF30SAVE',
      discountPercent: 30,
      expiryDate: DateTime.now().add(Duration(days: 3)),
      description: 'Get 30% discount on any package',
      terms: 'Limited time offer. Valid until stock lasts.',
      imageAsset: 'assets/images/freefire.png', // ชื่อไฟล์รูปภาพใน assets
    ),
    Coupon(
      id: 'C003',
      gameId: 'G003',
      gameName: 'Genshin Impact',
      code: 'GENSHIN15',
      discountPercent: 15,
      discountAmount: 50,
      expiryDate: DateTime.now().add(Duration(days: 14)),
      description: '15% off + ฿50 extra discount',
      terms: 'Valid for purchases above ฿200.',
      imageAsset: 'assets/images/genshin.png', // ชื่อไฟล์รูปภาพใน assets
    ),
    Coupon(
      id: 'C004',
      gameId: 'G004',
      gameName: 'PUBG Mobile',
      code: 'PUBG25OFF',
      discountPercent: 25,
      expiryDate: DateTime.now().add(Duration(days: 5)),
      description: 'Special 25% discount on UC',
      terms: 'New users only.',
      imageAsset: 'assets/images/pubg.png', // ชื่อไฟล์รูปภาพใน assets
    ),
    Coupon(
      id: 'C005',
      gameId: 'G005',
      gameName: 'Valorant',
      code: 'VAL10SAVE',
      discountPercent: 10,
      expiryDate: DateTime.now().add(Duration(days: 10)),
      description: '10% off on VP purchase',
      terms: 'No minimum purchase required.',
      imageAsset: 'assets/images/valo.png', // ชื่อไฟล์รูปภาพใน assets
    ),
  ];
}

  void _showPromoModal() {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black87,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: TweenAnimationBuilder(
          duration: Duration(milliseconds: 600),
          tween: Tween<double>(begin: 0, end: 1),
          curve: Curves.elasticOut,
          builder: (context, double value, child) {
            return Transform.scale(
              scale: value,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Decorative confetti particles
                  ...List.generate(8, (i) {
                    final angle = (i * 45.0) * math.pi / 180;
                    final distance = 80.0 * value;
                    return Positioned(
                      left: 150 + math.cos(angle) * distance,
                      top: 200 + math.sin(angle) * distance,
                      child: Transform.rotate(
                        angle: angle,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: [
                              Color(0xFFFF1493),
                              Color(0xFFFFD700),
                              Color(0xFF9B5DE5),
                              Color(0xFF00D9FF),
                            ][i % 4],
                            shape: i % 2 == 0 ? BoxShape.circle : BoxShape.rectangle,
                            borderRadius: i % 2 == 0 ? null : BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    );
                  }),

                  // Main coupon card
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF9B5DE5),
                          Color(0xFFF15BB5),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFFFF1493).withOpacity(0.5),
                          blurRadius: 40,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // Close button
                        Positioned(
                          top: 12,
                          left: 12,
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              Navigator.pop(context); // ปิด Dialog โดยไม่เปลี่ยนหน้า
                            },
                            child: Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.3),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.close, color: Colors.white, size: 20),
                            ),
                          ),
                        ),

                        // Main content
                        Padding(
                          padding: EdgeInsets.all(32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(height: 40),
                              Text(
                                'GAME STORE',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                ),
                              ),
                              Text(
                                'X COUPON',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                ),
                              ),
                              SizedBox(height: 24),
                              Text(
                                '20%',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 72,
                                  fontWeight: FontWeight.w900,
                                  height: 0.9,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 10,
                                      offset: Offset(2, 4),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                'OFF',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 64,
                                  fontWeight: FontWeight.w900,
                                  height: 0.9,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 10,
                                      offset: Offset(2, 4),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 32),
                              Container(
                                padding: EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      'Date Validity',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 12,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      '${DateFormat('d.M').format(DateTime.now())} - ${DateFormat('d.M, yyyy').format(DateTime.now().add(Duration(days: 7)))}',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Get the coupon now and save big on your next purchase!',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 11,
                                      ),
                                    ),
                                    SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: List.generate(12, (i) => Container(
                                        width: i % 3 == 0 ? 3 : 2,
                                        height: 40,
                                        margin: EdgeInsets.symmetric(horizontal: 1),
                                        color: Colors.black,
                                      )),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ).then((_) {
      setState(() {
        showPromoModal = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final availableCoupons = coupons.where((c) => !claimedCoupons.contains(c.id)).toList();
    final claimedCouponsList = coupons.where((c) => claimedCoupons.contains(c.id)).toList();
    final displayCoupons = selectedTab == 'Available' ? availableCoupons : claimedCouponsList;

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

          SafeArea(
            child: Column(
              children: [
                // Header
                _buildHeader(),

                // Tabs
                _buildTabs(),

                // Coupons List
                Expanded(
                  child: displayCoupons.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: EdgeInsets.all(20),
                          itemCount: displayCoupons.length,
                          itemBuilder: (context, idx) {
                            return _buildCouponCard(displayCoupons[idx], idx);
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

  Widget _buildHeader() {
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
                  color: Color(0xFFFF1493).withOpacity(0.3),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(Icons.local_offer, color: Colors.white, size: 24),
          ),
          SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Coupons',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              Row(
                children: [
                  Icon(Icons.card_giftcard, size: 14, color: Color(0xFF9B5DE5)),
                  SizedBox(width: 4),
                  Text(
                    '${coupons.length} coupons available',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Spacer(),
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              _showPromoModal();
            },
            child: Container(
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
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Icon(Icons.campaign, color: Colors.black, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      margin: EdgeInsets.all(20),
      padding: EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Color(0xFF1A1F1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Color(0xFF9B5DE5).withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Expanded(child: _buildTab('Available', Icons.local_offer)),
          Expanded(child: _buildTab('My Coupons', Icons.redeem)),
        ],
      ),
    );
  }

  Widget _buildTab(String label, IconData icon) {
    final selected = selectedTab == label;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          selectedTab = label;
        });
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        padding: EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)])
              : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected ? Colors.black : Colors.grey[500],
              size: 18,
            ),
            SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.black : Colors.grey[400],
                fontSize: 13,
                fontWeight: selected ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCouponCard(Coupon coupon, int index) {
    final isClaimed = claimedCoupons.contains(coupon.id);
    final daysLeft = coupon.expiryDate.difference(DateTime.now()).inDays;
    final isExpiringSoon = daysLeft <= 3;

    return TweenAnimationBuilder(
      duration: Duration(milliseconds: 400 + (index * 100)),
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, double value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                _showCouponDetail(coupon);
              },
              child: Container(
                margin: EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isClaimed
                        ? [Color(0xFF1A1F1A), Color(0xFF141814)]
                        : [Color(0xFF9B5DE5).withOpacity(0.1), Color(0xFF1A1F1A)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isClaimed
                        ? Colors.grey.withOpacity(0.2)
                        : Color(0xFF9B5DE5).withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: Stack(
                  children: [
                    // Dotted divider line
                    Positioned(
                      right: 100,
                      top: 0,
                      bottom: 0,
                      child: CustomPaint(
                        painter: DottedLinePainter(),
                        size: Size(1, double.infinity),
                      ),
                    ),

                    Padding(
                      padding: EdgeInsets.all(20),
                      child: Row(
                        children: [
                          // Left side - Coupon info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: _getGameColor(coupon.gameName),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        coupon.gameName,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    if (isExpiringSoon) ...[
                                      SizedBox(width: 6),
                                      Container(
                                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.red,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(Icons.access_time, size: 10, color: Colors.white),
                                            SizedBox(width: 4),
                                            Text(
                                              'Expiring Soon',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                SizedBox(height: 12),
                                Text(
                                  '${coupon.discountPercent}% Discount',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  coupon.description,
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: 12,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 10),
                                Row(
                                  children: [
                                    Icon(Icons.schedule, size: 14, color: Colors.grey[500]),
                                    SizedBox(width: 4),
                                    Text(
                                      'Valid until ${DateFormat('d MMM yyyy').format(coupon.expiryDate)}',
                                      style: TextStyle(
                                        color: Colors.grey[500],
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Right side - Discount badge
                          Container(
                            width: 90,
                            child: Column(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    gradient: isClaimed
                                        ? LinearGradient(colors: [Colors.grey, Colors.grey[700]!])
                                        : LinearGradient(colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)]),
                                    shape: BoxShape.circle,
                                    boxShadow: isClaimed
                                        ? null
                                        : [
                                            BoxShadow(
                                              color: Color(0xFF9B5DE5).withOpacity(0.4),
                                              blurRadius: 20,
                                              spreadRadius: 2,
                                            ),
                                          ],
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        '${coupon.discountPercent}%',
                                        style: TextStyle(
                                          color: isClaimed ? Colors.white : Colors.black,
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      Text(
                                        'OFF',
                                        style: TextStyle(
                                          color: isClaimed ? Colors.white : Colors.black,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 8),
                                Icon(
                                  isClaimed ? Icons.check_circle : Icons.arrow_forward_ios,
                                  color: isClaimed ? Colors.grey : Color(0xFF9B5DE5),
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Claimed overlay
                    if (isClaimed)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Center(
                            child: Transform.rotate(
                              angle: -0.2,
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.grey[800],
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey, width: 2),
                                ),
                                child: Text(
                                  'CLAIMED',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),        );
      },
    );
  }

  void _showCouponDetail(Coupon coupon) {
    final isClaimed = claimedCoupons.contains(coupon.id);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF1A1F1A),
                Color(0xFF0A0E0A),
              ],
            ),
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            border: Border.all(
              color: Color(0xFF9B5DE5).withOpacity(0.3),
              width: 2,
            ),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[700],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Game image banner
                      Container(
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          image: DecorationImage(
                            image: AssetImage(coupon.imageAsset), // ใช้ชื่อไฟล์จาก imageAsset
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      SizedBox(height: 24),

                      // Discount section
                      Container(
                        padding: EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFF9B5DE5).withOpacity(0.4),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'DISCOUNT CODE',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  coupon.code,
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.black,
                                shape: BoxShape.circle,
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    '${coupon.discountPercent}%',
                                    style: TextStyle(
                                      color: Color(0xFF9B5DE5),
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    'OFF',
                                    style: TextStyle(
                                      color: Color(0xFF9B5DE5),
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 24),

                      // Description
                      Text(
                        'Description',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 12),
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Color(0xFF1A1F1A),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Color(0xFF9B5DE5).withOpacity(0.2)),
                        ),
                        child: Text(
                          coupon.description,
                          style: TextStyle(
                            color: Colors.grey[300],
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ),
                      SizedBox(height: 20),

                      // Terms & Conditions
                      Text(
                        'Terms & Conditions',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 12),
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Color(0xFF1A1F1A),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Color(0xFF9B5DE5).withOpacity(0.2)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.info_outline, color: Colors.grey[400], size: 16),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    coupon.terms,
                                    style: TextStyle(
                                      color: Colors.grey[400],
                                      fontSize: 12,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(Icons.schedule, color: Colors.grey[400], size: 16),
                                SizedBox(width: 8),
                                Text(
                                  'Expires: ${DateFormat('d MMMM yyyy').format(coupon.expiryDate)}',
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
                      SizedBox(height: 100),
                    ],
                  ),
                ),
              ),

              // Bottom button
              Container(
                padding: EdgeInsets.all(20),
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
                child: isClaimed
                    ? Container(
                        padding: EdgeInsets.symmetric(vertical: 18),
                        decoration: BoxDecoration(
                          color: Colors.grey[800],
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle, color: Colors.grey[400], size: 22),
                            SizedBox(width: 12),
                            Text(
                              'Already Claimed',
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      )
                    : GestureDetector(
                        onTap: () {
                          HapticFeedback.heavyImpact();
                          setState(() {
                            claimedCoupons.add(coupon.id);
                          });
                          setModalState(() {});
                          
                          // Show success animation
                          Future.delayed(Duration(milliseconds: 500), () {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)],
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(Icons.check, color: Colors.black, size: 20),
                                    ),
                                    SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Coupon Claimed!',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                          Text(
                                            'Use code: ${coupon.code}',
                                            style: TextStyle(
                                              color: Colors.grey[300],
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                backgroundColor: Color(0xFF1A1F1A),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(color: Color(0xFF9B5DE5).withOpacity(0.3)),
                                ),
                                duration: Duration(seconds: 3),
                              ),
                            );
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 18),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xFF9B5DE5).withOpacity(0.5),
                                blurRadius: 20,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.redeem, color: Colors.black, size: 22),
                              SizedBox(width: 12),
                              Text(
                                'Claim This Coupon',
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(32),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1A1F1A), Color(0xFF141814)],
              ),
              shape: BoxShape.circle,
              border: Border.all(color: Color(0xFF9B5DE5).withOpacity(0.2)),
            ),
            child: Icon(
              selectedTab == 'Available' ? Icons.sentiment_dissatisfied : Icons.inbox,
              color: Colors.grey[600],
              size: 60,
            ),
          ),
          SizedBox(height: 24),
          Text(
            selectedTab == 'Available' ? 'No Coupons Available' : 'No Claimed Coupons',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            selectedTab == 'Available'
                ? 'Check back later for new offers!'
                : 'Claim coupons to see them here',
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Color _getGameColor(String gameName) {
    switch (gameName) {
      case 'Mobile Legends':
        return Color(0xFF4169E1);
      case 'Free Fire':
        return Color(0xFFFF6B35);
      case 'Genshin Impact':
        return Color(0xFF9B59B6);
      case 'PUBG Mobile':
        return Color(0xFFE67E22);
      case 'Valorant':
        return Color(0xFFFF4655);
      default:
        return Color(0xFF9B5DE5);
    }
  }
}

// --- Particle Classes ---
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

class DottedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.withOpacity(0.3)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const dashHeight = 5.0;
    const dashSpace = 5.0;
    double startY = 0;

    while (startY < size.height) {
      canvas.drawLine(
        Offset(0, startY),
        Offset(0, startY + dashHeight),
        paint,
      );
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// --- Main ---
void main() {
  runApp(MaterialApp(
    title: 'Coupon System',
    theme: ThemeData(
      primarySwatch: Colors.green,
      fontFamily: 'Roboto',
    ),
    home: CouponScreen(),
    debugShowCheckedModeBanner: false,
  ));
}