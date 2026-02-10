
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rider_app/providers/auth_provider.dart';
import 'package:rider_app/screens/home_screen.dart';
import 'package:rider_app/screens/safety_screen.dart';
import 'package:rider_app/screens/services_screen.dart';

class LandingScreen extends StatelessWidget {
  final VoidCallback? onProfileTap;
  const LandingScreen({super.key, this.onProfileTap});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    final userName = user?['name'] ?? 'Guest';
    final profileImg = user?['profileImage'] ?? "https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200";

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Stack(
        children: [
          // 1. Map Background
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
          // Gradient Overlay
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
                    Colors.white.withOpacity(0.9),
                    Colors.white.withOpacity(0.6),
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
                  _buildHeader(context, userName, profileImg),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 10),
                    child: Text(
                      "Hi, $userName!",
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.black87),
                    ),
                  ),

                  _buildSearchHero(context),

                  // Saved Places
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
                        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildServiceGrid(context),
                        _buildRichBanner(),
                        _buildRidesAsYouLikeIt(context),
                        GestureDetector(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SafetyScreen())),
                          child: _buildSafetyCard(),
                        ),
                        const SizedBox(height: 100),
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

  Widget _buildHeader(BuildContext context, String name, String img) {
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
                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4)),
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
                BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 4)),
              ],
            ),
            child: const Row(
              children: [
                Icon(Icons.circle, size: 10, color: Colors.green),
                SizedBox(width: 8),
                Text("Online", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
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
                   BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4)),
                ]
              ),
              child: CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(img),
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
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: const Row(
          children: [
            Icon(Icons.search_rounded, color: Colors.black87, size: 26),
            SizedBox(width: 15),
            Text(
              "Where to?",
              style: TextStyle(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.bold),
            ),
            Spacer(),
            Icon(Icons.access_time_filled, size: 18, color: Colors.black38),
            SizedBox(width: 4),
            Text("Now", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black38)),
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
             BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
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
                  child: const Text("See all", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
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
              children: [
                _serviceItem(context, Icons.motorcycle_rounded, "Bike", const Color(0xFFE3F2FD), Colors.blue),
                const SizedBox(width: 20),
                _serviceItem(context, Icons.electric_rickshaw_rounded, "Auto", const Color(0xFFE8F5E9), Colors.green),
                const SizedBox(width: 20),
                _serviceItem(context, Icons.local_taxi_rounded, "Cab", const Color(0xFFFFF3E0), Colors.orange),
                const SizedBox(width: 20),
                _serviceItem(context, Icons.delivery_dining_rounded, "Parcel", const Color(0xFFF3E5F5), Colors.purple),
                const SizedBox(width: 20),
                _serviceItem(context, Icons.key_rounded, "Rental", const Color(0xFFFFEBEE), Colors.red),
                const SizedBox(width: 20),
                _serviceItem(context, Icons.location_city_rounded, "Intercity", const Color(0xFFE0F7FA), Colors.cyan),
                const SizedBox(width: 20),
                _serviceItem(context, Icons.local_shipping_rounded, "Truck", const Color(0xFFEFEBE9), Colors.brown),
                 const SizedBox(width: 20),
                _serviceItem(context, Icons.person_pin_circle_rounded, "Driver", const Color(0xFFFFF8E1), Colors.amber),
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
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildRichBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: const DecorationImage(
          image: NetworkImage("https://images.unsplash.com/photo-1558981403-c5f9899a28bc?w=800&q=80"),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(colors: [Colors.black.withOpacity(0.8), Colors.transparent]),
        ),
        padding: const EdgeInsets.all(20.0),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("PROMO", style: TextStyle(color: Color(0xFFFFB300), fontWeight: FontWeight.bold, fontSize: 12)),
            SizedBox(height: 5),
            Text("50% Off on Bike Rides", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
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
      ),
      child: const Row(
        children: [
          Icon(Icons.security_rounded, color: Colors.red),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Safety Center", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                Text("Trip status sharing is enabled", style: TextStyle(fontSize: 12, color: Colors.redAccent)),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios, size: 14, color: Colors.red),
        ],
      ),
    );
  }

  Widget _buildRidesAsYouLikeIt(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 25.0, vertical: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Rides as you like it", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          SizedBox(height: 15),
          // Shortened for brevity in dynamic version
          Text("Suggestions tailored for you...", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
