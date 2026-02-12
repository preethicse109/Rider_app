
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rider_app/providers/auth_provider.dart';
import 'package:rider_app/screens/home_screen.dart';
import 'package:rider_app/screens/safety_screen.dart';
import 'package:rider_app/screens/services_screen.dart';
import 'package:rider_app/screens/service_selection_screen.dart';

class LandingScreen extends StatelessWidget {
  final VoidCallback? onProfileTap;
  const LandingScreen({super.key, this.onProfileTap});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    final userName = user?['name'] ?? 'Guest';
    final profileImg = user?['profileImage'] ?? "https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200";

    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;
    final screenHeight = size.height;
    final horizontalPadding = screenWidth * 0.06;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Stack(
        children: [
          // 1. Map Background (Responsive Height)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: screenHeight * 0.5,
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
            height: screenHeight * 0.5,      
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
                  _buildHeader(context, userName, profileImg, horizontalPadding),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 10),
                    child: Text(
                      "Hi, $userName!",
                      style: TextStyle(
                        fontSize: screenWidth > 600 ? 36 : 28, 
                        fontWeight: FontWeight.w900, 
                        color: Colors.black87
                      ),
                    ),
                  ),

                  _buildSearchHero(context, horizontalPadding),

                  // Saved Places
                  Padding(
                    padding: EdgeInsets.only(left: horizontalPadding, top: 10, bottom: 20),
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
                        _buildServiceGrid(context, horizontalPadding, screenWidth),
                        _buildRichBanner(horizontalPadding, screenWidth),
                        _buildRidesAsYouLikeIt(context, horizontalPadding, screenWidth),
                        GestureDetector(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SafetyScreen())),
                          child: _buildSafetyCard(horizontalPadding),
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

  Widget _buildHeader(BuildContext context, String name, String img, double padding) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: padding, vertical: 15.0),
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
                radius: padding > 30 ? 25 : 20,
                backgroundImage: NetworkImage(img),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchHero(BuildContext context, double padding) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ServiceSelectionScreen())),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: padding, vertical: 10),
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

  Widget _buildServiceGrid(BuildContext context, double padding, double screenWidth) {
    return Container(
      padding: const EdgeInsets.only(top: 25, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: padding),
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
          const SizedBox(height: 18),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: padding),
            child: Row(
              children: [
                _serviceItem(context, Icons.motorcycle_rounded, "Bike", const Color(0xFFE3F2FD), Colors.blue, screenWidth),
                const SizedBox(width: 25),
                _serviceItem(context, Icons.electric_rickshaw_rounded, "Auto", const Color(0xFFE8F5E9), Colors.green, screenWidth),
                const SizedBox(width: 25),
                _serviceItem(context, Icons.local_taxi_rounded, "Cab", const Color(0xFFFFF3E0), Colors.orange, screenWidth),
                const SizedBox(width: 25),
                _serviceItem(context, Icons.delivery_dining_rounded, "Parcel", const Color(0xFFF3E5F5), Colors.purple, screenWidth),
                const SizedBox(width: 25),
                _serviceItem(context, Icons.key_rounded, "Rental", const Color(0xFFFFEBEE), Colors.red, screenWidth),
                const SizedBox(width: 25),
                _serviceItem(context, Icons.location_city_rounded, "Intercity", const Color(0xFFE0F7FA), Colors.cyan, screenWidth),
                const SizedBox(width: 25),
                _serviceItem(context, Icons.local_shipping_rounded, "Truck", const Color(0xFFEFEBE9), Colors.brown, screenWidth),
                 const SizedBox(width: 25),
                _serviceItem(context, Icons.person_pin_circle_rounded, "Driver", const Color(0xFFFFF8E1), Colors.amber, screenWidth),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _serviceItem(BuildContext context, IconData icon, String label, Color bg, Color iconColor, double screenWidth) {
    // Dynamic icon container size based on screen width
    final itemSize = screenWidth > 600 ? 75.0 : 64.0;
    
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HomeScreen())),
      child: Column(
        children: [
          Container(
            height: itemSize,
            width: itemSize,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(itemSize * 0.3),
              boxShadow: [
                BoxShadow(color: bg.withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Icon(icon, color: iconColor, size: itemSize * 0.45),
          ),
          const SizedBox(height: 10),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildRichBanner(double padding, double screenWidth) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: padding, vertical: 15),
      child: AspectRatio(
        aspectRatio: screenWidth > 600 ? 16 / 5 : 16 / 7,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            image: const DecorationImage(
              image: NetworkImage("https://images.unsplash.com/photo-1558981403-c5f9899a28bc?w=800&q=80"),
              fit: BoxFit.cover,
            ),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 8)),
            ],
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [Colors.black.withOpacity(0.85), Colors.transparent],
                stops: const [0.0, 0.7],
              ),
            ),
            padding: const EdgeInsets.all(25.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: const Color(0xFFFFB300), borderRadius: BorderRadius.circular(6)),
                  child: const Text("PROMO", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1)),
                ),
                const SizedBox(height: 12),
                Text(
                  "50% Off on Bike Rides", 
                  style: TextStyle(
                    color: Colors.white, 
                    fontSize: screenWidth > 600 ? 28 : 22, 
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  )
                ),
                const SizedBox(height: 5),
                const Text("Limited time offer - Apply at checkout", style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSafetyCard(double padding) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: padding, vertical: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.redAccent.withOpacity(0.1)),
      ),
      child: const Row(
        children: [
          Icon(Icons.security_rounded, color: Colors.red),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Safety Center", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red, fontSize: 15)),
                Text("Trip status sharing is enabled", style: TextStyle(fontSize: 12, color: Colors.redAccent)),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios, size: 14, color: Colors.red),
        ],
      ),
    );
  }

  Widget _buildRidesAsYouLikeIt(BuildContext context, double padding, double screenWidth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: padding, vertical: 15),
          child: const Text("Rides as you like it", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(left: padding, bottom: 25, right: padding),
          child: Row(
            children: [
              _suggestionCard(
                context,
                "Book Intercity", 
                "RELIABLE", 
                "Travel across cities with ease and comfort.",
                "https://images.unsplash.com/photo-1469854523086-cc02fe5d8800?w=500&q=80",
                screenWidth
              ),
              _suggestionCard(
                context,
                "Book Premier", 
                "PREMIUM", 
                "Top-rated drivers and luxury high-end cars.",
                "https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?w=500&q=80",
                screenWidth
              ),
              _suggestionCard(
                context,
                "Going out tonight", 
                "NIGHTLIFE", 
                "Safe and reliable rides for your late night plans.",
                "https://images.unsplash.com/photo-1492684223066-81342ee5ff30?w=500&q=80",
                screenWidth
              ),
              _suggestionCard(
                context,
                "Out in a new city", 
                "TRAVEL", 
                "Explore unknown streets like a local with us.",
                "https://images.unsplash.com/photo-1477959858617-67f85cf4f1df?w=500&q=80",
                screenWidth
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _suggestionCard(BuildContext context, String title, String tag, String description, String imgUrl, double screenWidth) {
    final cardWidth = screenWidth > 600 ? 280.0 : 220.0;
    
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HomeScreen())),
      child: Container(
        width: cardWidth,
        margin: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04), 
              blurRadius: 15, 
              offset: const Offset(0, 8)
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                  child: Image.network(
                    imgUrl, 
                    height: cardWidth * 0.65, 
                    width: double.infinity, 
                    fit: BoxFit.cover
                  ),
                ),
                Positioned(
                  top: 15,
                  left: 15,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [const BoxShadow(color: Colors.black12, blurRadius: 4)],
                    ),
                    child: Text(
                      tag, 
                      style: const TextStyle(
                        color: Colors.black87, 
                        fontSize: 10, 
                        fontWeight: FontWeight.w900, 
                        letterSpacing: 0.8
                      )
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title, 
                    style: const TextStyle(
                      fontWeight: FontWeight.w900, 
                      fontSize: 16, 
                      color: Colors.black,
                      letterSpacing: -0.2
                    )
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description, 
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey[600], 
                      fontSize: 12, 
                      height: 1.4
                    )
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}