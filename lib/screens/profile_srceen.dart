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
                    Icon(Icons.arrow_back_ios_new_rounded, size: 22),
                    Text("Profile", style: headingtextStyle),
                    Icon(Icons.more_vert, size: 26),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Avatar
              CircleAvatar(
                radius: 44,
                backgroundImage: AssetImage(
                  'assets/images/frieren.jpg',
                ), // Use an existing image
              ),
              const SizedBox(height: 14),
              // Name
              Text(
                "Frieren",
                style: headingtextStyle.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              // Subtitle
              Text(
                "Mage, former member of the hero party",
                style: TextStyle(color: Colors.grey[700], fontSize: 15),
              ),
              const SizedBox(height: 12),
              // Description
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  "An elven mage on a journey to understand emotions, long after defeating the Demon King.",
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 18),
              // Stats
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _StatItem(count: "2", label: "Projects"),
                  _StatItem(count: "1000", label: "Years"),
                  _StatItem(count: "45", label: "Awards"),
                ],
              ),
              const SizedBox(height: 18),
              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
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
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Colors.black12),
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
                      labelColor: Colors.black,
                      unselectedLabelColor: Colors.grey,
                      indicatorColor: Colors.black,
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
                          // Projects Tab
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            child: Row(
                              children: [
                                _ProjectCard(
                                  image:
                                      'assets/images/frieren7.avif', // Use an existing image
                                  title: 'Flower Blooming Spell',
                                  subtitle: 'Granat’s forest, Before Year 250',
                                ),
                                const SizedBox(width: 16),
                                _ProjectCard(
                                  image:
                                      'assets/images/frieren3.jpg', // Use another existing image
                                  title: 'Anti-Demon Barrier',
                                  subtitle: 'Magic Academy in Ende, 503th Year',
                                ),
                              ],
                            ),
                          ),
                          // About Tab
                          Center(
                            child: Text(
                              "About info...",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                          // Reviews Tab
                          Center(
                            child: Text(
                              "Reviews info...",
                              style: TextStyle(color: Colors.grey),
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
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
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
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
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
