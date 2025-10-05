import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:galleria_app/screens/coupon_screen.dart';
import 'package:galleria_app/screens/home_screen.dart';
import 'package:galleria_app/screens/profile_screen.dart';
import 'package:galleria_app/screens/shop_screen.dart';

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

class CommuScreen extends StatefulWidget {
  const CommuScreen({super.key});

  @override
  State<CommuScreen> createState() => _CommuScreenState();
}

class _CommuScreenState extends State<CommuScreen> with TickerProviderStateMixin {
  int _pageIndex = 2;
  int _selectedTab = 0;
  late AnimationController _particleController;
  late List<Particle> particles;

  final List<String> tabs = ['Community', 'Events', 'Ask the Experts'];

  final List<Map<String, dynamic>> recentDiscussions = [
    {
      'author': 'Kazuha',
      'time': '2hr ago',
      'question': 'Genshin Patch 4.1 Review?',
      'content': 'Who has tried the new character? How do you feel about it? Share your thoughts!',
      'likes': 12,
      'comments': 5,
      'shares': 34,
      'avatar': 'assets/images/genshin.png',
    },
    {
      'author': 'Jett',
      'time': '3hr ago',
      'question': 'Valorant Tournament 2025',
      'content': 'Who’s joining the competition this round? See you in the arena!',
      'likes': 20,
      'comments': 8,
      'shares': 50,
      'avatar': 'assets/images/valocommu.png',
    },
    {
      'author': 'PUBG Admin',
      'time': '5hr ago',
      'question': 'PUBG Mobile Lucky Draw',
      'content': 'Lucky draw for UC today! Who got the big prize? Show it off!',
      'likes': 7,
      'comments': 2,
      'shares': 18,
      'avatar': 'assets/images/pubgcommu.png',
    },
    {
      'author': 'Free Fire Creator',
      'time': '6hr ago',
      'question': 'Free Fire Creator Event',
      'content': 'New event for streamers – free items giveaway!',
      'likes': 15,
      'comments': 4,
      'shares': 27,
      'avatar': 'assets/images/freefirecommu.png',
    },
  ];

  // เพิ่มรายชื่อ community ของแต่ละเกม
  final List<Map<String, dynamic>> gameCommunities = [
    {
      'name': 'Genshin Impact',
      'members': '1.2M members',
      'image': 'assets/images/genshincommu.png',
      'isPublic': true,
    },
    {
      'name': 'Valorant',
      'members': '0.8M members',
      'image': 'assets/images/valocommu.png',
      'isPublic': true,
    },
    {
      'name': 'PUBG Mobile',
      'members': '0.5M members',
      'image': 'assets/images/pubgcommu.png',
      'isPublic': true,
    },
    {
      'name': 'Free Fire',
      'members': '0.9M members',
      'image': 'assets/images/freefirecommu.png',
      'isPublic': true,
    },
    {
      'name': 'Honkai: Star Rail',
      'members': '0.3M members',
      'image': 'assets/images/honkaicommu.png',
      'isPublic': true,
    },
     {
      'name': 'Call of Duty: Mobile',
      'members': '0.2M members',
      'image': 'assets/images/callofcommu.png',
      'isPublic': true,
    }, {
      'name': 'Mobile Legends',
      'members': '0.M members',
      'image': 'assets/images/mbcommu.png',
      'isPublic': true,
    },
     {
      'name': 'league of Legends',
      'members': '0.3M members',
      'image': 'assets/images/lolcommu.png',
      'isPublic': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    particles = List.generate(20, (i) => Particle(
      math.Random().nextDouble(),
      math.Random().nextDouble(),
      math.Random().nextDouble() * 3 + 1,
      math.Random().nextDouble(),
    ));
  }

  @override
  void dispose() {
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background, // ใช้สีพื้นหลังจาก AppColors
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: ParticlesPainter(_particleController, particles),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildPremiumHeader(),
                _buildTabNavigation(),
                Expanded(child: _buildContent()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumHeader() {
    return Container(
      margin: const EdgeInsets.only(top: 16, left: 16, right: 16),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.surface, // ใช้สีพื้นผิวจาก AppColors
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.10),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Color(0xFF9B5DE5).withOpacity(0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.groups_rounded, color: Color(0xFF9B5DE5), size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Game Community',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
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
                            color: Color(0xFF9B5DE5).withOpacity(0.7),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Online',
                      style: TextStyle(
                        color: Color(0xFF9B5DE5),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Color(0xFF181C18),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFF9B5DE5).withOpacity(0.10),
                  blurRadius: 12,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(Icons.notifications_none_rounded, color: Color(0xFF9B5DE5), size: 22),
              onPressed: () {
                HapticFeedback.lightImpact();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabNavigation() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.surface, AppColors.background],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final selected = _selectedTab == i;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() => _selectedTab = i);
              },
              child: AnimatedContainer(
                duration: Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  gradient: selected
                      ? LinearGradient(colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)])
                      : null,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  tabs[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? Colors.black : Colors.grey[400],
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildContent() {
    if (_selectedTab == 0) return _buildCommunityTab();
    if (_selectedTab == 1) return _buildEventsTab();
    return _buildExpertsTab();
  }

  Widget _buildCommunityTab() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        _buildFeaturedCommunity(),
        const SizedBox(height: 24),
        _buildSectionHeader('Popular Community', Icons.people),
        const SizedBox(height: 12),
        _buildPopularCommunities(),
        const SizedBox(height: 24),
        _buildSectionHeader('Your Community', Icons.group),
        const SizedBox(height: 12),
        _buildYourCommunities(),
        const SizedBox(height: 24),
        _buildSectionHeader('Recent Post', Icons.article),
        const SizedBox(height: 12),
        _buildRecentPosts(),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildEventsTab() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        const SizedBox(height: 12),
        _buildSectionHeader('Explore Events', Icons.explore),
        const SizedBox(height: 16),
        _buildExploreEvents(),
        const SizedBox(height: 24),
        _buildSectionHeader('Upcoming Events', Icons.calendar_today),
        const SizedBox(height: 16),
        _buildUpcomingEvents(),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildExpertsTab() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        const SizedBox(height: 12),
        _buildExpertCard(),
        const SizedBox(height: 24),
        _buildSectionHeader('Recent Discussion', Icons.chat_bubble_outline),
        const SizedBox(height: 16),
        _buildRecentDiscussions(),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildFeaturedCommunity() {
    return SizedBox(
      height: 220,
      child: PageView.builder(
        itemCount: gameCommunities.length,
        controller: PageController(viewportFraction: 0.92),
        itemBuilder: (context, index) {
          final commu = gameCommunities[index];
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            decoration: BoxDecoration(
              color: Color(0xFF181C18),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFF9B5DE5).withOpacity(0.10),
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ],
              border: Border.all(
                color: Color(0xFF9B5DE5).withOpacity(0.18),
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                  child: Image.asset(
                    commu['image'],
                    height: 110,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              commu['name'],
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Color(0xFF9B5DE5).withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Color(0xFF9B5DE5).withOpacity(0.3),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.public, size: 12, color: Color(0xFF9B5DE5)),
                                      SizedBox(width: 4),
                                      Text(
                                        'Public',
                                        style: TextStyle(
                                          color: Color(0xFF9B5DE5),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  commu['members'],
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        decoration: BoxDecoration(
                          color: Color(0xFF9B5DE5),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFF9B5DE5).withOpacity(0.3),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: Text(
                          'Join',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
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
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)],
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: Colors.black),
        ),
        SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const Spacer(),
        // ลบ See All ออก
      ],
    );
  }

  Widget _buildPopularCommunities() {
    return Row(
      children: [
        Expanded(
          child: _buildCommunityCard('Honkai: Star Rail', '8M members', 'assets/images/honkaicommu.png'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildCommunityCard('League Of Legends', '3M members', 'assets/images/lolcommu.png'),
        ),
      ],
    );
  }

  Widget _buildCommunityCard(String name, String members, String image) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A1F1A), Color(0xFF141814)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Color(0xFF9B5DE5).withOpacity(0.2),
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  image,
                  height: 80,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.public, size: 10, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        'Public',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            name,
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            members,
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 12,
            ),
          ),
          // ลบปุ่ม Join ออก
        ],
      ),
    );
  }

  Widget _buildYourCommunities() {
    return Row(
      children: [
        Expanded(
          child: _buildSmallCommunityCard('Valorant', '0.8M members', 'assets/images/valocommu.png'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSmallCommunityCard('Genshin Impact', '1.2M members', 'assets/images/genshin.png'),
        ),
      ],
    );
  }

  Widget _buildSmallCommunityCard(String name, String members, String image) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A1F1A), Color(0xFF141814)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Color(0xFF9B5DE5).withOpacity(0.2),
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              image,
              height: 50,
              width: 50,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  members,
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentPosts() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A1F1A), Color(0xFF141814)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Color(0xFF9B5DE5).withOpacity(0.2),
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              'assets/images/nongmui5.jpg',
              height: 50,
              width: 50,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Muichiro Tokito',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '21hr ago · Valorant',
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Finally I can hit immortal rank! 🎉',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.more_vert, color: Colors.grey[400], size: 20),
        ],
      ),
    );
  }

  Widget _buildExploreEvents() {
    final events = [
      {
        'title': 'Genshin Top Up Event',
        'icon': Icons.card_giftcard,
        'color': Color(0xFF9B5DE5),
      },
      {
        'title': 'Valorant Tournament',
        'icon': Icons.sports_esports,
        'color': Color(0xFF2979FF),
      },
      {
        'title': 'PUBG Mobile Lucky Draw',
        'icon': Icons.casino,
        'color': Color(0xFFFFD600),
      },
      {
        'title': 'Free Fire Creator Event',
        'icon': Icons.star,
        'color': Color(0xFFE040FB),
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.5,
      ),
      itemCount: events.length,
      itemBuilder: (context, idx) {
        final event = events[idx];
        return Container(
          decoration: BoxDecoration(
            color: Color(0xFF181C18),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Color(0xFF9B5DE5).withOpacity(0.18),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (event['color'] as Color).withOpacity(0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  event['icon'] as IconData,
                  color: event['color'] as Color,
                  size: 28,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                event['title'] as String,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUpcomingEvents() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A1F1A), Color(0xFF141814)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Color(0xFF9B5DE5).withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF9B5DE5).withOpacity(0.15),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
            child: Image.asset(
              'assets/images/valotour.png',
              height: 160,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF2979FF), Color.fromARGB(255, 75, 162, 212)],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Valorant Tournament',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Valorant tournament 2025',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Meet top players and win exciting prizes in our upcoming Valorant tournament. Don\'t miss out!',
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFF9B5DE5).withOpacity(0.3),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: Text(
                      'See more',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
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

  Widget _buildExpertCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A1F1A), Color(0xFF141814)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Color(0xFF9B5DE5).withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF9B5DE5).withOpacity(0.15),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/lol.png',
                  height: 60,
                  width: 60,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/genshin.png',
                  height: 60,
                  width: 60,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/valo.png',
                  height: 60,
                  width: 60,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                height: 60,
                width: 60,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    '50+',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Confused about something? Ask the question!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'Get professional advice on your queries from our game experts.',
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 13,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF9B5DE5), Color(0xFFF15BB5)],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFF9B5DE5).withOpacity(0.4),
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
                },
                borderRadius: BorderRadius.circular(14),
                child: Center(
                  child: Text(
                    'Ask a question',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentDiscussions() {
    return Column(
      children: recentDiscussions.map((discussion) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1A1F1A), Color(0xFF141814)],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Color(0xFF9B5DE5).withOpacity(0.2),
              width: 1.5,
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      discussion['avatar'],
                      height: 40,
                      width: 40,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          discussion['author'],
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          discussion['time'],
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.more_vert, color: Colors.grey[400], size: 20),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                discussion['question'],
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                discussion['content'],
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 13,
                  height: 1.4,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.favorite_border, size: 18, color: Colors.grey[400]),
                  const SizedBox(width: 4),
                  Text(
                    '${discussion['likes']} likes',
                    style: TextStyle(color: Colors.grey[400], fontSize: 12),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.chat_bubble_outline, size: 18, color: Colors.grey[400]),
                  const SizedBox(width: 4),
                  Text(
                    '${discussion['comments']} comments',
                    style: TextStyle(color: Colors.grey[400], fontSize: 12),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.share_outlined, size: 18, color: Colors.grey[400]),
                  const SizedBox(width: 4),
                  Text(
                    '${discussion['shares']} shares',
                    style: TextStyle(color: Colors.grey[400], fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}