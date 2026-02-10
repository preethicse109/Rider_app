import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:rider_app/screens/home_screen.dart';

import 'package:rider_app/screens/safety_screen.dart';
import 'package:rider_app/screens/services_screen.dart';

class LandingScreen extends StatelessWidget {
  final VoidCallback? onProfileTap;
  const LandingScreen({super.key, this.onProfileTap});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Stack(
        children: [
          // 1. Map Background (Fixed at top)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 450,
            child: Image.network(
              "https://images.unsplash.com/photo-1569336415962-a4bd9f69cd83?w=800&q=80", 
              fit: BoxFit.cover,
            ),
          ),
          // Gradient Overlay for visibility
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 450,      
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.9),
                    Colors.white.withValues(alpha: 0.6),
                    Colors.transparent,
                    const Color(0xFFF8F9FA),
                  ],
                  stops: const [0.0, 0.3, 0.6, 1.0],
                ),
              ),
            ),
          ),

          // 2. Scrollable Content
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   // Header
                  _buildHeader(context),

                  // Search Hero (Floating)
                  _buildSearchHero(context),

                  // Saved Places (Floating Chips)
                  Padding(
                    padding: const EdgeInsets.only(left: 25.0, top: 10, bottom: 20),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _savedChip(context, Icons.home_rounded, "Home", "123 Street"),
                          _savedChip(context, Icons.work_rounded, "Office", "Tech Park"),
                          _savedChip(context, Icons.history_rounded, "Airport", "Terminal 1"),
                        ],
                      ),
                    ),
                  ),

                  // Main Content Sheet
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, -5)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Service Grid
                        _buildServiceGrid(context),

                        // Promo Banner
                        _buildRichBanner(),

                        // Rides as you like it
                        _buildRidesAsYouLikeIt(context),

                        // Safety Info
                        GestureDetector(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SafetyScreen())),
                          child: _buildSafetyCard(),
                        ),

                        const SizedBox(height: 100), // Bottom nav padding
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 15.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 4)),
              ],
            ),
            child: const Icon(Icons.grid_view_rounded, color: Colors.black87, size: 20),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 4)),
              ],
            ),
            child: const Row(
              children: [
                Icon(Icons.circle, size: 10, color: Colors.green),
                SizedBox(width: 8),
                Text("Bangalore", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Icon(Icons.keyboard_arrow_down, size: 18, color: Colors.grey),
              ],
            ),
          ),
          GestureDetector(
            onTap: onProfileTap,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                   BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 4)),
                ]
              ),
              child: const CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage("https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200"),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchHero(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HomeScreen())),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, color: Colors.black87, size: 26),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Where to?",
                  style: TextStyle(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.access_time_filled, size: 14, color: Colors.black54),
                  SizedBox(width: 4),
                  Text("Now", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  Icon(Icons.keyboard_arrow_down, size: 14, color: Colors.black54),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _savedChip(BuildContext context, IconData icon, String title, String sub) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => HomeScreen(initialDestination: sub))),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
             BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFFFFB300), size: 18),
            const SizedBox(width: 8),
             Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceGrid(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 20, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Ways to Rider", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ServicesScreen())),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                       color: Colors.grey[200],
                       borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Row(
                      children: [
                         Text("See all", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                         SizedBox(width: 2),
                         Icon(Icons.arrow_forward_rounded, size: 12, color: Colors.black54),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _serviceItem(context, Icons.motorcycle_rounded, "Bike", const Color(0xFFE3F2FD), Colors.blue),
                const SizedBox(width: 20),
                _serviceItem(context, Icons.electric_rickshaw_rounded, "Auto", const Color(0xFFE8F5E9), Colors.green),
                const SizedBox(width: 20),
                _serviceItem(context, Icons.local_taxi_rounded, "Cab", const Color(0xFFFFF3E0), Colors.orange),
                const SizedBox(width: 20),
                _serviceItem(context, Icons.delivery_dining_rounded, "Parcel", const Color(0xFFF3E5F5), Colors.purple),
                const SizedBox(width: 20),
                _serviceItem(context, Icons.commute_rounded, "Intercity", const Color(0xFFE0F7FA), Colors.cyan),
                const SizedBox(width: 20),
                _serviceItem(context, Icons.car_rental_rounded, "Rentals", const Color(0xFFFFEBEE), Colors.redAccent),
                const SizedBox(width: 20),
                _serviceItem(context, Icons.workspace_premium_rounded, "Premier", const Color(0xFFFAFAFA), Colors.black87),
                const SizedBox(width: 20),
                _serviceItem(context, Icons.person_pin_circle_rounded, "Driver", const Color(0xFFFFF8E1), Colors.amber),
                const SizedBox(width: 20),
                _serviceItem(context, Icons.local_shipping_rounded, "Truck", const Color(0xFFEFEBE9), Colors.brown),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _serviceItem(BuildContext context, IconData icon, String label, Color bg, Color iconColor) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HomeScreen())),
      child: Column(
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildRichBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      height: 140,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: const DecorationImage(
          image: NetworkImage("https://images.unsplash.com/photo-1558981403-c5f9899a28bc?w=800&q=80"), // Bike image
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 15, offset: const Offset(0, 8)),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
             begin: Alignment.centerLeft,
             end: Alignment.centerRight,
             colors: [Colors.black.withValues(alpha: 0.8), Colors.transparent],
          ),
        ),
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: const Color(0xFFFFB300), borderRadius: BorderRadius.circular(8)),
              child: const Text("PROMO", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            const Text(
              "50% Off on Bike Rides",
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              maxLines: 2,
            ),
            const SizedBox(height: 5),
            const Text(
              "Use code: RIDER50",
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildSafetyCard() {
    return Container(
      margin: const EdgeInsets.all(25),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.red.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
            child: const Icon(Icons.security_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Safety Center", style: TextStyle(fontWeight: FontWeight.w900, color: Colors.red)),
                Text("Share trip status with loved ones", style: TextStyle(fontSize: 12, color: Colors.redAccent)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.red),
        ],
      ),
    );
  }

  Widget _buildRidesAsYouLikeIt(BuildContext context) {
    final items = [
      {
        'label': "Book Intercity", 
        'sub': "Travel across cities",
        'image': "https://images.unsplash.com/photo-1469854523086-cc02fe5d8800?w=500&q=60",
        'color': Colors.blueAccent
      },
      {
        'label': "Book Premier", 
        'sub': "Luxury at your doorstep",
        'image': "https://images.unsplash.com/photo-1563720223185-11003d516935?w=500&q=60",
        'color': Colors.amber
      },
      {
        'label': "Rentals", 
        'sub': "Flexibility for hours",
        'image': "https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?w=500&q=60",
        'color': Colors.greenAccent
      },
      {
        'label': "RideGreen", 
        'sub': "Eco-friendly travels",
        'image': "https://images.unsplash.com/photo-1594535182308-8ffefbb661e1?w=500&q=60",
        'color': Colors.teal
      },
      {
        'label': "Group Ride", 
        'sub': "Travel together",
        'image': "https://images.unsplash.com/photo-1503376780353-7e6692767b70?w=500&q=60",
        'color': Colors.deepOrange
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 25.0, vertical: 15),
          child: Text(
            "Rides as you like it", 
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5)
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Row(
            children: items.map((item) {
              return GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HomeScreen())),
                child: Container(
                  margin: const EdgeInsets.only(right: 20, bottom: 10),
                  width: 170,
                  height: 220,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: (item['color'] as Color).withValues(alpha: 0.2),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(25),
                    child: Stack(
                      children: [
                        // Background Image
                        Positioned.fill(
                          child: Image.network(
                            item['image'] as String,
                            fit: BoxFit.cover,
                          ),
                        ),
                        // Soft Gradient Overlay
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.1),
                                  Colors.black.withValues(alpha: 0.6),
                                  Colors.black.withValues(alpha: 0.9),
                                ],
                                stops: const [0.0, 0.4, 0.7, 1.0],
                              ),
                            ),
                          ),
                        ),
                        // Tag
                        Positioned(
                          top: 15,
                          left: 15,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  "POPULAR", 
                                  style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1)
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Text Content
                        Positioned(
                          bottom: 20,
                          left: 20,
                          right: 20,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['label'] as String,
                                style: const TextStyle(
                                  color: Colors.white, 
                                  fontSize: 18, 
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.2
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item['sub'] as String,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7), 
                                  fontSize: 11,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        // Arrow Action
                        Positioned(
                          bottom: 15,
                          right: 15,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: item['color'] as Color,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildSliderSection(BuildContext context, String title, List<Map<String, dynamic>> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 10),
          child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Row(
            children: items.map((item) {
              return GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HomeScreen())),
                child: Container(
                  margin: const EdgeInsets.only(right: 15),
                  width: 140,
                  height: 100,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    image: DecorationImage(
                      image: NetworkImage(item['image']),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(Colors.black.withValues(alpha: 0.3), BlendMode.darken),
                    ),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4)),
                    ],
                  ),
                  padding: const EdgeInsets.all(12),
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    item['label'] as String,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold, 
                      fontSize: 14, 
                      color: Colors.white,
                      shadows: [Shadow(offset: Offset(0, 1), blurRadius: 4, color: Colors.black45)]
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }
}
