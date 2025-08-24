import 'package:flutter/material.dart';
import '../constant/app_constant.dart';

class ProfileSrceen extends StatelessWidget {
  const ProfileSrceen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(Icons.arrow_back_ios_new_rounded, size: 22, color: Colors.grey[700]),
                    Text(
                      "Profile",
                      style: headingtextStyle.copyWith(
                        color: Colors.black, // เปลี่ยนเป็นดำ
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(Icons.more_vert, size: 26, color: Colors.grey[700]),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Avatar
              CircleAvatar(
                radius: 44,
                backgroundImage: AssetImage(
                  'assets/images/nongmui.jpg',
                ),
              ),
              const SizedBox(height: 14),
              // Name
              Text(
                "Muichiro Tokito",
                style: headingtextStyle.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black, // เปลี่ยนเป็นดำ
                ),
              ),
              const SizedBox(height: 4),
              // Subtitle
              Text(
                "Mist hashira",
                style: TextStyle(color: Colors.grey[600], fontSize: 15),
              ),
              const SizedBox(height: 12),
              // Description
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  "Muichiro Tokito, a 14-year-old boy, rose to become the youngest Hashira in just a few years.",
                  style: TextStyle(color: Colors.grey[700], fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 18),
              // Stats
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _StatItem(count: "2", label: "Projects"),
                  _StatItem(count: "14", label: "Years"),
                  _StatItem(count: "100", label: "Awards"),
                ],
              ),
              const SizedBox(height: 18),
              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black, // เปลี่ยนเป็นดำ
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 12,
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {},
                    child: const Text("Follow"),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black, // เปลี่ยนเป็นดำ
                      side: const BorderSide(color: Colors.black), // เปลี่ยนขอบเป็นดำ
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 12,
                      ),
                    ),
                    onPressed: () {},
                    child: const Text("Message"),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              // Tabs
              DefaultTabController(
                length: 3,
                child: Column(
                  children: [
                    TabBar(
                      labelColor: Colors.black, // เปลี่ยนเป็นดำ
                      unselectedLabelColor: Colors.grey[500],
                      indicatorColor: Colors.black, // เปลี่ยนเป็นดำ
                      labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                      tabs: const [
                        Tab(text: "Projects"),
                        Tab(text: "About"),
                        Tab(text: "Reviews"),
                      ],
                    ),
                    SizedBox(
                      height: 260,
                      child: TabBarView(
                        children: [
                          // Projects Tab (แทนที่ Row เดิม)
                          SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                            child: Column(
                              children: [
                                _ProjectGimmickCard(
                                  image: 'assets/images/nongmui2.jpg',
                                  title: 'The Mist of Determination',
                                  subtitle: 'Battle against the Fifth Moon Demon, 3th',
                                  isTop: true,
                                  progress: 0.95,
                                ),
                                const SizedBox(height: 18),
                                _ProjectGimmickCard(
                                  image: 'assets/images/nongmui3.jpg',
                                  title: "The Hashira's Teachings",
                                  subtitle: 'Guiding Strength Through Silence and Determination, 4th',
                                  isTop: false,
                                  progress: 0.82,
                                ),
                              ],
                            ),
                          ),
                          // About Tab
                          SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.grey.withOpacity(0.25),
                                        blurRadius: 12,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                      width: 2,
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(8),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: Image.asset(
                                      'assets/images/nongmui8.jpg',
                                      height: 110,
                                      width: 110,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                // Gimmick: ไอคอนหมอก
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.cloud, color: Colors.blueGrey[200], size: 28),
                                    const SizedBox(width: 8),
                                    const Text(
                                      "Mist Hashira",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: Colors.blueGrey,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                // Gimmick: Divider
                                Divider(
                                  color: Colors.grey[300],
                                  thickness: 1,
                                  height: 24,
                                  indent: 30,
                                  endIndent: 30,
                                ),
                                const Text(
                                  "About Muichiro Tokito",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  "Muichiro Tokito is the Mist Hashira of the Demon Slayer Corps. Despite his young age, he is a prodigy swordsman known for his calm demeanor and sharp mind. He values logic and efficiency, and his mist breathing techniques are both beautiful and deadly.",
                                  style: TextStyle(
                                    color: Colors.grey[700],
                                    fontSize: 14,
                                    height: 1.4,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 18),
                                // Gimmick: Quote
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  margin: const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.blueGrey[50],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Icon(Icons.format_quote, color: Colors.blueGrey, size: 20),
                                      SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          "\"To be logical is to be strong.\"",
                                          style: TextStyle(
                                            fontStyle: FontStyle.italic,
                                            color: Colors.blueGrey,
                                            fontSize: 13,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                                // Gimmick: Skill bar
                                const Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    "Mist Breathing Skill",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: 0.95,
                                    minHeight: 10,
                                    backgroundColor: Colors.grey[200],
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blueGrey),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  "Mastered",
                                  style: TextStyle(
                                    color: Colors.blueGrey,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Reviews Tab
                          SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Gimmick: สรุปคะแนนเฉลี่ย
                                Row(
                                  children: [
                                    Icon(Icons.star_rounded, color: Colors.cyan[700], size: 32),
                                    const SizedBox(width: 8),
                                    const Text(
                                      "4.9",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 28,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "(128 reviews)",
                                      style: TextStyle(
                                        color: Colors.blueGrey[400],
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 18),
                                // Gimmick: Divider
                                Divider(
                                  color: Colors.blueGrey[100],
                                  thickness: 1,
                                  height: 16,
                                ),
                                // Gimmick: รีวิวแต่ละคน
                                _ReviewCard(
                                  avatarUrl: "assets/images/tanjiro.jpg",
                                  name: "Tanjiro Kamado",
                                  date: "2 days ago",
                                  rating: 5,
                                  comment: "Muichiro's techniques are truly inspiring. His calmness in battle is unmatched!",
                                ),
                                const SizedBox(height: 14),
                                _ReviewCard(
                                  avatarUrl: "assets/images/shinobu.jpg",
                                  name: "Shinobu ochou",
                                  date: "1 week ago",
                                  rating: 5,
                                  comment: "He is so cool and strong! I learned a lot from his mist breathing.",
                                ),
                                const SizedBox(height: 14),
                                _ReviewCard(
                                  avatarUrl: "assets/images/giyu.jpg",
                                  name: "Giyu Tomioka",
                                  date: "3 weeks ago",
                                  rating: 4,
                                  comment: "Very logical and efficient. A true prodigy among Hashira.",
                                ),
                                const SizedBox(height: 18),
                                // Gimmick: ปุ่มดูรีวิวทั้งหมด
                                Center(
                                  child: TextButton.icon(
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.cyan[700],
                                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    onPressed: () {},
                                    icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
                                    label: const Text("See all reviews"),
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String count;
  final String label;
  const _StatItem({required this.count, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: [
          Text(
            count,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Colors.black, // เปลี่ยนเป็นดำ
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
        ],
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final String image;
  final String title;
  final String subtitle;
  const _ProjectCard({
    required this.image,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              image,
              height: 110,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final String avatarUrl;
  final String name;
  final String date;
  final int rating;
  final String comment;

  const _ReviewCard({
    required this.avatarUrl,
    required this.name,
    required this.date,
    required this.rating,
    required this.comment,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blueGrey.shade800, Colors.blueGrey.shade600, Colors.blueGrey.shade100],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blueGrey.withOpacity(0.10),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile avatar (ใช้ AssetImage สำหรับ assets)
          CircleAvatar(
            radius: 22,
            backgroundImage: AssetImage(avatarUrl),
            backgroundColor: Colors.grey[200],
          ),
          const SizedBox(width: 14),
          // Review content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.verified_rounded, color: Colors.cyan, size: 16),
                    const Spacer(),
                    Text(
                      date,
                      style: TextStyle(
                        color: Colors.cyan[100],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: List.generate(
                    5,
                    (i) => Icon(
                      i < rating ? Icons.star_rounded : Icons.star_border_rounded,
                      color: Colors.cyan[300],
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  comment,
                  style: TextStyle(
                    color: Colors.cyan[50],
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectGimmickCard extends StatelessWidget {
  final String image;
  final String title;
  final String subtitle;
  final bool isTop;
  final double progress;

  const _ProjectGimmickCard({
    required this.image,
    required this.title,
    required this.subtitle,
    this.isTop = false,
    this.progress = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.only(top: 18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.blueGrey.shade900,
                Colors.blueGrey.shade700,
                Colors.blueGrey.shade100,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.blueGrey.withOpacity(0.18),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Row(
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        image,
                        height: 90,
                        width: 90,
                        fit: BoxFit.cover,
                      ),
                    ),
                    // Gimmick: หมอก overlay
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 28,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(14),
                            bottomRight: Radius.circular(14),
                          ),
                          gradient: LinearGradient(
                            colors: [
                              Colors.blueGrey.withOpacity(0.0),
                              Colors.blueGrey.withOpacity(0.25),
                              Colors.blueGrey.withOpacity(0.5),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                        child: const Icon(Icons.cloud, color: Colors.white54, size: 22),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.cloud, color: Colors.cyan[200], size: 20),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 16,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Colors.cyan[50],
                          fontSize: 13,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 10),
                      // Gimmick: Progress bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: Colors.blueGrey[200],
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.cyan.shade400),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.auto_awesome, color: Colors.cyan[200], size: 16),
                          const SizedBox(width: 4),
                          Text(
                            progress > 0.9 ? "Mastered" : "In Progress",
                            style: TextStyle(
                              color: Colors.cyan[100],
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.cyan[200],
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () {},
                            child: const Text("Details"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Gimmick: Badge
        if (isTop)
          Positioned(
            top: 8,
            right: 18,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.cyan[700],
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.cyan.withOpacity(0.2),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: const Text(
                "TOP PROJECT",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// Dummy curved navigation bar (replace with your own if you have one)
class _CurvedNavBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: 3, // Last item index for 4 items
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.black,
      unselectedItemColor: Colors.grey,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
        BottomNavigationBarItem(
          icon: Icon(Icons.favorite_border),
          label: "Saved",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.people_alt_outlined),
          label: "Artists",
        ),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
      ],
    );
  }
}
