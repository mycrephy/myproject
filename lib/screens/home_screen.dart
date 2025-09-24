import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:galleria_app/screens/profile_srceen.dart';
import 'package:galleria_app/screens/shop_screen.dart'; // เพิ่ม import นี้ด้านบน
import '../constant/app_constant.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _pageIndex = 0;
  int _selectedFilter = 0;
  final List<String> filters = ['All', 'Architecture', 'Interior', 'Art'];

  final List<Map<String, String>> items = [
    {
      'image': 'assets/images/nongmui4.jpg',
      'title': 'The Mist Hashira',
      'description': 'A skilled warrior in the mist',
      'category': 'Architecture',
    },
    {
      'image': 'assets/images/nongmui5.jpg',
      'title': 'Silent Strength',
      'description': 'Quiet, yet powerful',
      'category': 'Interior',
    },
    {
      'image': 'assets/images/nongmui6.jpg',
      'title': 'Fighting the Darkness',
      'description': 'A hope in the darkness',
      'category': 'Art',
    },
    {
      'image': 'assets/images/nongmui7.jpg',
      'title': 'Mist in the City',
      'description': 'Mist in the City',
      'category': 'Architecture',
    },
  ];

  List<Map<String, String>> get filteredItems {
    if (_selectedFilter == 0) return items;
    return items.where((item) => item['category'] == filters[_selectedFilter]).toList();
  }

  List<Widget> get _pages => [
        // Gallery Page
        Container(
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    const Text(
                      "GALLERIA",
                      style: TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.search, color: Colors.black54),
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(Icons.menu, color: Colors.black54),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
              // Filter buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(filters.length, (index) {
                      final selected = _selectedFilter == index;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: ChoiceChip(
                          label: Text(
                            filters[index],
                            style: TextStyle(
                              color: selected ? Colors.white : Colors.black54,
                              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                          selected: selected,
                          selectedColor: Colors.black,
                          backgroundColor: Colors.grey[200],
                          onSelected: (val) {
                            setState(() {
                              _selectedFilter = index;
                            });
                          },
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: selected ? 2 : 0,
                        ),
                      );
                    }),
                  ),
                ),
              ),
              // Grid
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16.0,
                    mainAxisSpacing: 16.0,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: filteredItems.length,
                  itemBuilder: (context, index) {
                    final item = filteredItems[index];
                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 2,
                      color: Colors.white,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                            child: Image.asset(
                              item['image']!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 120,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 12, top: 10, right: 12),
                            child: Text(
                              item['title']!,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 12, top: 2, right: 12),
                            child: Text(
                              item['description']!,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        // Saved Page
        Container(
          color: Colors.white,
          child: const Center(child: Text('Saved Page', style: TextStyle(fontSize: 20))),
        ),
        // Shop Page (เปลี่ยนจาก Artists Page)
        ShopScreen(), // เพิ่มตรงนี้แทน Container หรือ Artists Page
        // Profile Page
        const ProfileSrceen(),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _pages[_pageIndex],
      bottomNavigationBar: CurvedNavigationBar(
        backgroundColor: Colors.transparent,
        color: Colors.white,
        buttonBackgroundColor: Colors.grey[200],
        animationDuration: const Duration(milliseconds: 400),
        items: const [
          Icon(Icons.home, size: 28, color: Colors.black54),
          Icon(Icons.favorite_border, size: 28, color: Colors.black54),
          Icon(Icons.storefront_outlined, size: 28, color: Colors.black54), // เปลี่ยนเป็นไอคอนร้านค้า
          Icon(Icons.person_outline, size: 28, color: Colors.black54),
        ],
        onTap: (index) {
          setState(() {
            _pageIndex = index;
          });
        },
      ),
    );
  }
}