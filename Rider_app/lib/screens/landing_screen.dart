
import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:rider_app/providers/auth_provider.dart';
import 'package:rider_app/screens/home_screen.dart';
import 'package:rider_app/screens/safety_screen.dart';
import 'package:rider_app/screens/services_screen.dart';
import 'package:rider_app/screens/service_selection_screen.dart';
import 'package:rider_app/services/api_service.dart';

class LandingScreen extends StatefulWidget {
  final VoidCallback? onProfileTap;
  const LandingScreen({super.key, this.onProfileTap});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  final MapController _mapController = MapController();
  LatLng _currentLocation = const LatLng(12.9716, 77.5946); // Bangalore default
  List<Marker> _markers = [];
  bool _isLoadingMap = true;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _initializeLocation();
    // Refresh nearby drivers every 30 seconds
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) => _fetchNearbyCaptains());
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _initializeLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    if (permission == LocationPermission.deniedForever) return;

    try {
      Position position = await Geolocator.getCurrentPosition();
      if (mounted) {
        setState(() {
          _currentLocation = LatLng(position.latitude, position.longitude);
          _isLoadingMap = false;
        });
        _mapController.move(_currentLocation, 14.0);
        _fetchNearbyCaptains();
      }
    } catch (e) {
      debugPrint("Error getting location: $e");
    }
  }

  Future<void> _fetchNearbyCaptains() async {
    try {
      final response = await ApiService.getNearbyCaptains(
        latitude: _currentLocation.latitude,
        longitude: _currentLocation.longitude,
        radius: 5000, 
      );

      if (mounted) {
        final List<dynamic> drivers = response['drivers'] ?? [];
        _updateMarkers(drivers);
      }
    } catch (e) {
      debugPrint("Error fetching nearby captains: $e");
    }
  }

  void _updateMarkers(List<dynamic> drivers) {
    List<Marker> newMarkers = [];

    // Add User Current Location Marker (Pulse Effect)
    newMarkers.add(
      Marker(
        point: _currentLocation,
        width: 20, height: 20,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.5),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 10, spreadRadius: 2)],
          ),
          child: Center(
            child: Container(
              width: 10, height: 10,
              decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
            ),
          ),
        ),
      ),
    );

    for (var driver in drivers) {
      final location = driver['location'];
      if (location == null || location['coordinates'] == null || location['coordinates'].length < 2) continue;

      final double lat = (location['coordinates'][1] as num).toDouble();
      final double lng = (location['coordinates'][0] as num).toDouble();

      // Determine Icon based on Vehicle Type or Acting Driver Role
      Widget iconWidget = _getDriverIcon(driver);

      newMarkers.add(
        Marker(
          point: LatLng(lat, lng),
          width: 40,
          height: 40,
          child: iconWidget,
        ),
      );
    }

    setState(() {
      _markers = newMarkers;
    });
  }

  Widget _getDriverIcon(dynamic driver) {
    // Prioritize the current active service type of the captain
    String? currentService = driver['serviceType']; 
    
    // 1. If currently in Acting Driver mode
    if (currentService == 'acting_driver') {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4)],
        ),
        padding: const EdgeInsets.all(4),
        child: const Icon(Icons.person_rounded, color: Colors.orange, size: 20),
      );
    }

    IconData iconData = Icons.local_taxi;
    Color color = Colors.black;
    String? vehicleTypeToDisplay;

    // 2. If currently in a specific Vehicle mode
    if (currentService != null && ['Bike', 'Auto', 'Car', 'Cab', 'Truck'].contains(currentService)) {
      vehicleTypeToDisplay = currentService;
    } 
    // 3. Fallback: Check registered vehicles if serviceType isn't explicit
    else if (driver['vehicles'] != null && (driver['vehicles'] as List).isNotEmpty) {
      vehicleTypeToDisplay = driver['vehicles'][0]['type'];
    }

    if (vehicleTypeToDisplay != null) {
      switch (vehicleTypeToDisplay) {
        case 'Bike':
          iconData = Icons.motorcycle_rounded;
          color = Colors.blue;
          break;
        case 'Auto':
          iconData = Icons.electric_rickshaw_rounded;
          color = Colors.green;
          break;
        case 'Cab':
        case 'Car':
          iconData = Icons.directions_car_rounded;
          color = Colors.black87;
          break;
        case 'Truck':
          iconData = Icons.local_shipping_rounded;
          color = Colors.indigo;
          break;
        default:
          iconData = Icons.directions_car_rounded;
      }
    } else {
      // 4. Fallback: Check for acting driver capability if no vehicle found
      final List types = driver['captainTypes'] ?? [];
      if (types.contains('acting_driver')) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4)],
          ),
          padding: const EdgeInsets.all(4),
          child: const Icon(Icons.person_rounded, color: Colors.orange, size: 20),
        );
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      padding: const EdgeInsets.all(6),
      child: Icon(iconData, color: color, size: 20),
    );
  }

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
          // 1. Live Map Background
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: screenHeight * 0.45, // Slightly taller to peek behind content
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _currentLocation,
                initialZoom: 14.5,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.none, // Static map background (non-interactive)
                  // Remove 'flags' if you want user to pan/zoom, but for landing page header, static is often better context
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.rider_app',
                ),
                MarkerLayer(markers: _markers),
              ],
            ),
          ),
          
          // Gradient Overlay to ensure text readability and fade into white body
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: screenHeight * 0.46,      
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withOpacity(0.8),
                    Colors.white.withOpacity(0.3),
                    const Color(0xFFF8F9FA).withOpacity(0.6),
                    const Color(0xFFF8F9FA),
                  ],
                  stops: const [0.0, 0.4, 0.7, 1.0],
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
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 8),
                    child: Text(
                      "Hi, $userName!",
                      style: TextStyle(
                        fontSize: screenWidth > 600 ? 28 : 22, 
                        fontWeight: FontWeight.w900, 
                        color: Colors.black,
                        letterSpacing: -0.5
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2)),
              ],
            ),
            child: const Row(
              children: [
                Icon(Icons.circle, size: 8, color: Colors.green),
                SizedBox(width: 6),
                Text("Online", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
              ],
            ),
          ),
          GestureDetector(
            onTap: widget.onProfileTap,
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
                backgroundColor: Colors.amber,
                backgroundImage: img.startsWith('http') ? NetworkImage(img) : null,
                child: !img.startsWith('http') ? Icon(
                  Icons.person_rounded, 
                  color: Colors.black, 
                  size: padding > 30 ? 30 : 24
                ) : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchHero(BuildContext context, double padding) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HomeScreen())),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: padding, vertical: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: const Row(
          children: [
            Icon(Icons.search_rounded, color: Colors.black, size: 22),
            SizedBox(width: 12),
            Text(
              "Where to?",
              style: TextStyle(fontSize: 15, color: Colors.black, fontWeight: FontWeight.w800),
            ),
            Spacer(),
            Icon(Icons.access_time_filled, size: 16, color: Colors.amber),
            SizedBox(width: 4),
            Text("Now", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Colors.black)),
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
            child: const Text("Ways to Rider", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: padding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _serviceItem(context, Icons.motorcycle_rounded, "Bike", const Color(0xFFE3F2FD), Colors.blue, screenWidth),
                _serviceItem(context, Icons.electric_rickshaw_rounded, "Auto", const Color(0xFFE8F5E9), Colors.green, screenWidth),
                _serviceItem(context, Icons.local_taxi_rounded, "Cab", const Color(0xFFFFF3E0), Colors.orange, screenWidth),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _serviceItem(BuildContext context, IconData icon, String label, Color bg, Color iconColor, double screenWidth) {
    // Tighter item size
    final itemSize = screenWidth > 600 ? 68.0 : 58.0;
    
    return GestureDetector(
      onTap: () => Navigator.push(
        context, 
        MaterialPageRoute(
          builder: (context) => HomeScreen(
            vehicleType: label,
          )
        )
      ),
      child: Column(
        children: [
          Container(
            height: itemSize,
            width: itemSize,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(itemSize * 0.3),
              border: Border.all(color: Colors.grey.shade100),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 4)),
              ],
            ),
            child: Icon(icon, color: Colors.black, size: itemSize * 0.45),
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
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(4)),
                  child: const Text("PROMO", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 9, letterSpacing: 0.5)),
                ),
                const SizedBox(height: 10),
                Text(
                  "50% Off on Bike Rides", 
                  style: TextStyle(
                    color: Colors.white, 
                    fontSize: screenWidth > 600 ? 22 : 18, 
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.2,
                  )
                ),
                const SizedBox(height: 4),
                const Text("Limited time offer - Valid today", style: TextStyle(color: Colors.white70, fontSize: 11)),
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
                screenWidth,
                serviceType: 'intercity'
              ),
              _suggestionCard(
                context,
                "Book Premier", 
                "PREMIUM", 
                "Top-rated drivers and luxury high-end cars.",
                "https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?w=500&q=80",
                screenWidth,
                serviceType: 'rental',
                vehicleType: 'Cab'
              ),
              _suggestionCard(
                context,
                "Going out tonight", 
                "NIGHTLIFE", 
                "Safe and reliable rides for your late night plans.",
                "https://images.unsplash.com/photo-1492684223066-81342ee5ff30?w=500&q=80",
                screenWidth,
                serviceType: 'normal'
              ),
              _suggestionCard(
                context,
                "Out in a new city", 
                "TRAVEL", 
                "Explore unknown streets like a local with us.",
                "https://images.unsplash.com/photo-1477959858617-67f85cf4f1df?w=500&q=80",
                screenWidth,
                serviceType: 'normal'
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _suggestionCard(BuildContext context, String title, String tag, String description, String imgUrl, double screenWidth, {String? serviceType, String? vehicleType}) {
    final cardWidth = screenWidth > 600 ? 280.0 : 220.0;
    
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => HomeScreen(serviceType: serviceType, vehicleType: vehicleType))),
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
