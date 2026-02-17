import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../main.dart'; // Access navigatorKey
import '../utils/app_colors.dart';
import '../providers/captain_provider.dart';
import 'profile_screen.dart';
import 'earnings_screen.dart';
import 'login_screen.dart';
import '../services/api_service.dart';
import 'ride_history_screen.dart';
import 'documents_screen.dart';
import 'settings_screen.dart';
import 'help_screen.dart';
import 'qr_code_screen.dart';
import 'rental_management_screen.dart';
import 'complete_profile_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  bool isOnline = false;
  bool isRideActive = false;
  String rideStatus = 'idle'; // idle, pickup, started, on_trip
  Map<String, dynamic>? activeRide;
  int _selectedIndex = 0;
  bool _isFollowingUser = true;
  
  // Timer for polling new rides
  Timer? _ridePollTimer;
  StreamSubscription<Position>? _positionStream;
  
  final MapController _mapController = MapController();
  final LatLng _initialPosition = LatLng(12.9716, 77.5946); // Bangalore
  
  String _mapUrlTemplate = 'https://mt1.google.com/vt/lyrs=m,traffic&x={x}&y={y}&z={z}';
  bool _isNetworkLagging = false;
  Timer? _networkCheckTimer;
  
  final List<Marker> _markers = [];
  final List<Polyline> _polylines = [];

  @override
  void initState() {
    super.initState();
    _loadLastKnownLocation();
    _checkLocationPermission();
    _refreshCaptainStatus();
    _startNetworkMonitoring();
  }

  Future<void> _refreshCaptainStatus() async {
    final provider = Provider.of<CaptainProvider>(context, listen: false);
    if (provider.captain?['_id'] != null) {
      try {
        final updatedCaptain = await ApiService.getCaptainProfile(provider.captain!['_id']);
        debugPrint("Refreshed Captain Status: ${updatedCaptain['status']}");
        await provider.updateCaptainData(updatedCaptain);
      } catch (e) {
        debugPrint("Status refresh failed: $e");
      }
    }
  }

  Future<void> _loadLastKnownLocation() async {
    try {
      Position? position = await Geolocator.getLastKnownPosition();
      if (position != null) {
        final newLatLng = LatLng(position.latitude, position.longitude);
        if (mounted) {
           setState(() => _currentLatLng = newLatLng);
           _mapController.move(newLatLng, 15.0);
           _addMarkers();
        }
      }
    } catch (e) {
      debugPrint("Could not load last known location: $e");
    }
  }

  @override
  void dispose() {
    _ridePollTimer?.cancel();
    _networkCheckTimer?.cancel();
    _positionStream?.cancel();
    super.dispose();
  }

  Position? _lastUpdatePos;
  void _startPolling() {
     _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 2, // Only update every 2 meters for better performance
      ),
    ).listen((Position position) {
      LatLng newLatLng = LatLng(position.latitude, position.longitude);
      
      // Calculate distance from last heavy update
      double dist = _lastUpdatePos != null 
          ? Geolocator.distanceBetween(_lastUpdatePos!.latitude, _lastUpdatePos!.longitude, position.latitude, position.longitude)
          : 999.0;

      if (mounted) {
        setState(() => _currentLatLng = newLatLng);
      }
      
      if (isRideActive && mounted && ModalRoute.of(context)?.isCurrent == true) {
        if (_isFollowingUser) {
          _animatedMapMove(newLatLng, 18.0, position.heading != 0 ? -position.heading : _mapController.camera.rotation);
        }
        
        // Only run heavy logic if moved more than 5 meters
        if (dist > 5) {
          _lastUpdatePos = position;
          _addMarkers();
          if (rideStatus == 'on_trip' || rideStatus == 'pickup') {
            _addPolylines();
          }
        }
      } else if (mounted) {
         if (_mapController.camera.rotation != 0) {
            _mapController.rotate(0);
         }
         if (dist > 10) {
           _lastUpdatePos = position;
           _addMarkers();
         }
      }
      
      // Throttled backend sync - Super-fast (1m threshold) during active rides
      if (isOnline && (dist > (isRideActive ? 1 : 10))) {
        _lastUpdatePos = position; 
        final provider = Provider.of<CaptainProvider>(context, listen: false);
        final captainId = provider.captain?['_id'];
        if (captainId != null) {
          ApiService.updateCaptainStatus(captainId, {
            'location': {
              'type': 'Point',
              'coordinates': [position.longitude, position.latitude]
            }
          }).catchError((e) => debugPrint("Loc update failed: $e"));
        }
      }
    });

    _ridePollTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (isOnline && !isRideActive) {
        _checkForNewRides();
      }
    });
  }

  void _startNetworkMonitoring() {
    _networkCheckTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      _checkNetworkQuality();
    });
    // Initial check
    _checkNetworkQuality();
  }

  Future<void> _checkNetworkQuality() async {
    const googleUrl = 'https://mt1.google.com/vt/lyrs=m&x=0&y=0&z=0'; // Tiny tile check
    const osmUrl = 'https://tile.openstreetmap.org/0/0/0.png';
    
    try {
      final stopwatch = Stopwatch()..start();
      final response = await http.get(Uri.parse(googleUrl)).timeout(const Duration(seconds: 3));
      stopwatch.stop();

      if (response.statusCode == 200 && stopwatch.elapsedMilliseconds < 2000) {
        // Good connection to Google
        if (mounted && _isNetworkLagging) {
          setState(() {
            _isNetworkLagging = false;
            _mapUrlTemplate = 'https://mt1.google.com/vt/lyrs=m,traffic&x={x}&y={y}&z={z}';
          });
          debugPrint("Switched to Google Maps (Good connection)");
        }
      } else {
        throw Exception("Slow connection");
      }
    } catch (e) {
      // Lagging or Offline - Switch to OSM
      if (mounted && !_isNetworkLagging) {
        setState(() {
          _isNetworkLagging = true;
          _mapUrlTemplate = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
        });
        debugPrint("Switched to OSM (Network Lag/Offline detected)");
      }
    }
  }

  void _stopPolling() {
    _ridePollTimer?.cancel();
    _ridePollTimer = null;
    _positionStream?.cancel();
    _positionStream = null;
  }

  LatLng? _currentLatLng;
  Future<void> _checkForNewRides() async {
    try {
      if (_currentLatLng == null) {
        debugPrint("Current location not available for ride check.");
        return;
      }
      
      final provider = Provider.of<CaptainProvider>(context, listen: false);
      final captainId = provider.captain?['_id'];
      final String? vehicleType = provider.primaryVehicleType; // Can be 'Car' even for rentals
      final List<dynamic> types = provider.captain?['captainTypes'] ?? [];
      
      String? serviceTypeFilter;
      // Determine service capabilities
      if (types.contains('rental_only') && !types.contains('acting_driver') && !types.contains('acting_driver_self_vehicle')) {
        serviceTypeFilter = 'rental';
      } else if (types.contains('acting_driver') || types.contains('acting_driver_self_vehicle')) {
        serviceTypeFilter = 'acting_driver';
      }

      // If we have no vehicle and no specific service role, we can't fetch meaningful rides
      if (vehicleType == null && serviceTypeFilter == null) {
        // However, if we are just a 'Driver' with no vehicle allocated yet? 
        // We probably shouldn't show anything.
        // debugPrint("No vehicle/service type found for captain. Skipping ride fetch.");
        return;
      }

      try {
        final rides = await ApiService.getPendingRides(
            lat: _currentLatLng!.latitude, 
            lon: _currentLatLng!.longitude,
            vehicleType: vehicleType,
            serviceType: serviceTypeFilter,
        );
        
        // Filter for requested rides with no captain assigned
        final requestedRides = rides.where((r) {
           bool statusMatch = r['status'] == 'requested' && r['captain'] == null;
           
           // Relaxed Client-Side Filtering:
           // We trust the backend to return rides matching EITHER our vehicleType OR our serviceTypeFilter.
           // Previously, strict matching (reqType == myType) blocked Acting Driver requests (Car) for Bike captains.
           /*
           String reqType = r['vehicleType'] ?? '';
           if (reqType == 'Cab') reqType = 'Car';
           String myType = vehicleType ?? '';
           if (myType == 'Cab') myType = 'Car';
           bool typeMatch = reqType == myType;
           */
           
           return statusMatch; // && typeMatch; Removed strict check
        }).toList();
        
        if (requestedRides.isNotEmpty) {
          debugPrint("Found ${requestedRides.length} matching rides!");
          // Show the first one found
          final ride = requestedRides[0];
          _showIncomingRequest(ride);
        }
      } catch(e) {
         debugPrint("Skipping ride update due to error: $e");
      }
    } catch (e) {
      debugPrint("Error fetching rides: $e");
    }
  }

  Future<void> _updateStatusInBackend(bool online) async {
    final captainId = Provider.of<CaptainProvider>(context, listen: false).captain?['_id'];
    if (captainId != null) {
      await ApiService.updateCaptainStatus(captainId, {'isOnline': online});
    }
  }

  Future<void> _checkLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      return;
    }
  }

  void _addMarkers() {
    setState(() {
      _markers.clear();
      
      // Captain Current Location Marker (Premium 3D-like Icon)
      if (_currentLatLng != null) {
        _markers.add(
          Marker(
            point: _currentLatLng!,
            width: 80,
            height: 80,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Pulse Effect (Theoretical - just a circle for now)
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                ),
                // The Indicator
                Transform.rotate(
                  angle: _mapController.camera.rotation * (3.14159 / 180), // Counter-rotate to stay upright if needed or keep it dynamic
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5))],
                    ),
                    child: const Icon(Icons.navigation, color: Colors.blue, size: 24),
                  ),
                ),
              ],
            ),
          ),
        );
      }

      if (isRideActive && activeRide != null) {
        final pickup = _getLatLng(activeRide!['pickupLocation']);
        final dropoff = _getLatLng(activeRide!['destinationLocation']);
        
        // Pickup Marker (Modern)
        _markers.add(
          Marker(
            point: pickup,
            width: 140,
            height: 140,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
                  ),
                  child: const Text("PICKUP POINT", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
                const Icon(Icons.location_on, color: AppColors.primary, size: 50),
              ],
            ),
          ),
        );

        // Dropoff Marker (Modern)
        _markers.add(
          Marker(
            point: dropoff,
            width: 140,
            height: 140,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
                  ),
                  child: const Text("DROP POINT", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
                const Icon(Icons.location_on, color: Colors.red, size: 50),
              ],
            ),
          ),
        );
      }
    });
  }

  Widget _buildMapStack(Map<String, dynamic>? captain) {
    return Stack(
      children: [
        // Open Source Map View (FlutterMap)
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _initialPosition,
            initialZoom: 14.0,
            onPositionChanged: (position, hasGesture) {
              if (hasGesture && _isFollowingUser) {
                setState(() => _isFollowingUser = false);
              }
            },
          ),
          children: [
            TileLayer(
              urlTemplate: _mapUrlTemplate,
              userAgentPackageName: 'com.example.captain_rider_app',
            ),
            PolylineLayer(
              polylines: [
                // Route Outline/Casing (Premium Look)
                ..._polylines.map((p) => Polyline(
                  points: p.points,
                  color: Colors.white,
                  strokeWidth: p.strokeWidth + 2,
                )),
                // Main Route Line
                ..._polylines,
              ],
            ),
            MarkerLayer(markers: _markers),
          ],
        ),

        // Online/Offline Status Indicator
        Positioned(
          top: 100,
          left: 0,
          right: 0,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: isRideActive ? AppColors.primary : (isOnline ? AppColors.online : AppColors.error),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: (isRideActive ? AppColors.primary : (isOnline ? AppColors.online : AppColors.error)).withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: Text(
                isRideActive 
                  ? (rideStatus == 'pickup' ? "GOING TO PICKUP" : "RIDE IN PROGRESS")
                  : (isOnline ? "YOU'RE ONLINE" : "YOU'RE OFFLINE"),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ),

        // Network Lag Indicator (Small toast-like)
        if (_isNetworkLagging)
          Positioned(
            top: 160,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.wifi_off_rounded, color: Colors.white, size: 14),
                    SizedBox(width: 8),
                    Text("Low Network: Using Lite Maps", style: TextStyle(color: Colors.white, fontSize: 10)),
                  ],
                ),
              ),
            ),
          ),

        // Bottom Controls
        Positioned(
          bottom: 30,
          left: 20,
          right: 20,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isRideActive) ...[
                // Earnings Summary Card (Luxurious Glassy Look)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 40,
                        offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatColumn('EARNINGS', '₹${(captain?['totalEarnings'] ?? 0).toStringAsFixed(2)}'),
                      _buildDivider(),
                      _buildStatColumn('TRIPS', '${captain?['totalTrips'] ?? '0'}'),
                      _buildDivider(),
                      _buildStatColumn('RATING', '${captain?['rating'] ?? '5.0'}★'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Toggle Button
                _buildToggleButton(),
                const SizedBox(height: 12),
                Text(
                  isOnline ? 'Go Offline' : 'Go Online',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, letterSpacing: 1),
                ),
              ] else ...[
                _buildActiveRideCard(),
              ],
            ],
          ),
        ),
        
        // Current Location Button
        Positioned(
          right: 20,
          bottom: isRideActive ? 280 : 250,
          child: FloatingActionButton(
            mini: true,
            backgroundColor: Colors.white,
            elevation: 4,
            onPressed: () {
              _mapController.move(_initialPosition, 14.0);
            },
            child: const Icon(Icons.my_location, color: AppColors.primary),
          ),
        ),

        // Verification Warning (Non-blocking card at top)
        if (captain != null && captain['status'] != 'active') 
          Positioned(
            top: 150,
            left: 20,
            right: 20,
            child: _buildVerificationWarning(captain),
          ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(height: 40, width: 1, color: Colors.grey[200]);
  }

  Widget _buildToggleButton() {
    return GestureDetector(
      onTap: () {
        setState(() => isOnline = !isOnline);
        _updateStatusInBackend(isOnline);
        isOnline ? _startPolling() : _stopPolling();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 84,
        width: 84,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isOnline 
              ? [const Color(0xFFFF5F6D), const Color(0xFFFFC371)]
              : [const Color(0xFF11998E), const Color(0xFF38EF7D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: (isOnline ? Colors.red : Colors.green).withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 10),
            )
          ],
        ),
        child: Icon(
          isOnline ? Icons.power_settings_new : Icons.play_arrow_rounded,
          color: Colors.white,
          size: 44,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final captain = Provider.of<CaptainProvider>(context).captain;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: CircleAvatar(
            backgroundColor: Colors.white,
            child: Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu, color: AppColors.textPrimary),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.notifications_outlined, color: AppColors.textPrimary),
                onPressed: () {},
              ),
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(context, captain),
      body: _buildBody(captain),
      bottomNavigationBar: _buildBottomNav(captain),
    );
  }

  Widget _buildBody(Map<String, dynamic>? captain) {
    bool hasRentalRole = _hasRole(captain, ['rental_only']);
    
    // If user is on the Rentals tab (index 1), show Rental Management
    if (_selectedIndex == 1) {
       return const RentalManagementScreen();
    }
    
    // Default: Show Map (Home)
    return _buildMapStack(captain);
  }

  bool _hasRole(Map<String, dynamic>? captain, List<String> types) {
    if (captain == null || captain['captainTypes'] == null) return false;
    final List<String> userTypes = List<String>.from(captain['captainTypes']);
    return userTypes.any((t) => types.contains(t));
  }

  Widget? _buildBottomNav(Map<String, dynamic>? captain) {
    // Show navigation if captain has Rental capability (so they can access Rental tab)
    bool hasRentalRole = _hasRole(captain, ['rental_only']);
    bool hasDriverRole = _hasRole(captain, ['acting_driver', 'acting_driver_self_vehicle']);

    // If they have rental role (even if pure rental), show tabs so they can access Map + Rentals
    // "show my vehicle in separate page that has named as rent next to map"
    if (hasRentalRole) {
      return Container(    
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          selectedItemColor: AppColors.primary,   
          unselectedItemColor: Colors.grey,
          backgroundColor: Colors.white,
          elevation: 0,     
          type: BottomNavigationBarType.fixed,
          items: [
            const BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Map'),
            // If they are also a driver, maybe call it 'Drive'? But 'Map' covers both.
            // User specifically asked for "Rent" next to "Map".
            const BottomNavigationBarItem(icon: Icon(Icons.car_rental), label: 'Rent'),
          ],
        ),
      );
    }
    return null; // No tabs for pure acting drivers (just Map)
  }

  Widget _buildVerificationWarning(Map<String, dynamic> captain) {
    final String status = captain['status']?.toString().toLowerCase() ?? 'pending';
    bool isRejected = status == 'rejected';
    
    final bool isDriver = _hasRole(captain, ['acting_driver', 'acting_driver_self_vehicle']);
    final bool isProfileIncomplete = isDriver && (captain['licenseNumber'] == null || captain['licenseNumber'].toString().isEmpty);

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  isRejected ? Icons.error_outline : Icons.pending_actions_rounded,
                  color: isRejected ? AppColors.error : AppColors.primary,
                  size: 32,
                ),
                const SizedBox(width: 16),
                Expanded(     
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isRejected ? 'Account Rejected' : (isProfileIncomplete ? 'Registration Incomplete' : 'Verification Under Review'),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        isRejected ? 'Check details' : 'You can still sync location',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _refreshCaptainStatus(),
                  icon: const Icon(Icons.refresh, color: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                if (isProfileIncomplete) {
                  Navigator.push(context, MaterialPageRoute(builder: (context) =>  CompleteProfileScreen()));
                } else {
                  _refreshCaptainStatus();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(double.infinity, 45),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(isProfileIncomplete ? 'Complete Registration' : 'Refresh Status', style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, Map<String, dynamic>? captain) {
    return Drawer(
      backgroundColor: AppColors.background,
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: AppColors.primary),
            currentAccountPicture: CircleAvatar(
              backgroundImage: _getProfileImageProvider(captain?['profileImage']),
              child: captain?['profileImage'] == null || captain!['profileImage'] == '[IMAGE]' ? const Icon(Icons.person, size: 40, color: Colors.white) : null,
            ),
            accountName: Text(captain?['name'] ?? 'Captain', style: const TextStyle(fontWeight: FontWeight.bold)),
            accountEmail: Text(captain?['phone'] ?? ''),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('My Profile'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: const Text('Earnings & Wallet'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const EarningsScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.qr_code_2_rounded),
            title: const Text('My QR Code'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const QRCodeScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Ride History'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const RideHistoryScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.document_scanner_outlined),
            title: const Text('Documents'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const DocumentsScreen()));
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Help & Support'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const HelpSupportScreen()));
            },
          ),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: const Text('Logout', style: TextStyle(color: AppColors.error)),
            onTap: () async {
              Navigator.pop(context);
              await Provider.of<CaptainProvider>(context, listen: false).logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildActiveRideCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, -5)),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundImage: _getProfileImageProvider(activeRide?['rider']?['profileImage']),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Rider: ${activeRide?['rider']?['name'] ?? 'Rider'}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('${activeRide?['rider']?['rating'] ?? '4.8'} ★ | Cash Payment', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
               IconButton(
                onPressed: () {
                  final phone = activeRide?['rider']?['phone'];
                  if (phone != null) {
                    _makePhoneCall(phone);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Phone number not available"))
                    );
                  }
                },
                icon: const Icon(Icons.call, color: AppColors.success),
                style: IconButton.styleFrom(backgroundColor: AppColors.success.withOpacity(0.1)),
              ),
            ],
          ),
          const Divider(height: 32),
          _buildLocationRow(
            rideStatus == 'pickup' ? Icons.circle_outlined : Icons.location_on,
            rideStatus == 'pickup' ? AppColors.primary : Colors.red,
            rideStatus == 'pickup' ? 'PICKUP' : 'DROPOFF',
            rideStatus == 'pickup' 
              ? (activeRide?['pickupLocation']?['address'] ?? 'Loading...') 
              : (activeRide?['destinationLocation']?['address'] ?? 'Loading...'),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              if (rideStatus == 'pickup') ...[
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // OPTIMISTIC UI: Update instantly
                      setState(() {
                        rideStatus = 'started';
                        if (activeRide != null) activeRide!['status'] = 'arrived';
                      });
                      _addMarkers();
                      _addPolylines();
                      _fitRideOnMap();
                      
                      ApiService.updateRideStatus(activeRide!['_id'], 'arrived').catchError((e) {
                         if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
                      });
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                    child: const Text('ARRIVED'),
                  ),
                ),
              ] else if (rideStatus == 'started') ...[
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _showOtpDialog(),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                    child: const Text('START TRIP'),
                  ),
                ),
              ] else ...[
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // OPTIMISTIC UI: Clear instantly
                      final rideId = activeRide!['_id'];
                      setState(() {
                        isRideActive = false;
                        rideStatus = 'idle';
                        activeRide = null;
                        _markers.clear();
                        _polylines.clear();
                        _mapController.rotate(0);
                      });
                      
                      ApiService.updateRideStatus(rideId, 'completed').catchError((e) {
                         if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Completion Sync Error: $e")));
                      });
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                    child: const Text('END TRIP'),
                  ),
                ),
              ],
              const SizedBox(width: 12),
              Container(
                decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(16)),
                child: IconButton(
                  onPressed: () {
                    if (activeRide != null) {
                      final dest = (rideStatus == 'pickup' || rideStatus == 'started') 
                        ? activeRide!['pickupLocation'] 
                        : activeRide!['destinationLocation'];
                      final latLng = _getLatLng(dest);
                      _launchNavigation(latLng.latitude, latLng.longitude);
                    }
                  },
                  icon: const Icon(Icons.navigation_outlined, color: AppColors.primary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  bool _isFetchingRoute = false;
  List<LatLng> _fullRouteToPickup = [];
  List<LatLng> _fullRouteToDropoff = [];

  Future<void> _addPolylines() async {
    if (activeRide == null || _isFetchingRoute) return;
    
    final current = _currentLatLng;
    if (current == null) return;

    // Use current active polylines as base if network is lagging
    if (_isNetworkLagging && _fullRouteToPickup.isNotEmpty) {
      _updatePolylinesFromCache(current);
      return;
    }

    _isFetchingRoute = true;
    try {
      LatLng pickup = _getLatLng(activeRide!['pickupLocation']);
      LatLng dropoff = _getLatLng(activeRide!['destinationLocation']);

      // Only fetch the COMPLETE routes if we don't have them yet or if trip status changed
      if (_fullRouteToPickup.isEmpty || _fullRouteToDropoff.isEmpty) {
        final pickupRes = await ApiService.getRoute(current.latitude, current.longitude, pickup.latitude, pickup.longitude);
        if (pickupRes != null) {
          _fullRouteToPickup = pickupRes.map((c) => LatLng(c[1].toDouble(), c[0].toDouble())).toList();
        }
        
        final dropRes = await ApiService.getRoute(pickup.latitude, pickup.longitude, dropoff.latitude, dropoff.longitude);
        if (dropRes != null) {
          _fullRouteToDropoff = dropRes.map((c) => LatLng(c[1].toDouble(), c[0].toDouble())).toList();
        }
      }

      // If we are on_trip, we might need a direct route from Current to Dropoff
      if (rideStatus == 'on_trip') {
        final journeyRes = await ApiService.getRoute(current.latitude, current.longitude, dropoff.latitude, dropoff.longitude);
        if (journeyRes != null) {
           _fullRouteToDropoff = journeyRes.map((c) => LatLng(c[1].toDouble(), c[0].toDouble())).toList();
        }
      }

      _updatePolylinesFromCache(current);
    } finally {
      _isFetchingRoute = false;
    }
  }

  void _updatePolylinesFromCache(LatLng current) {
    List<Polyline> newPolylines = [];

    if (rideStatus == 'pickup' || rideStatus == 'idle' || rideStatus == 'started') {
      if (_fullRouteToPickup.isNotEmpty) {
        // Trim route: find closest point to current location and show from there
        final trimmedPickup = _trimRoute(_fullRouteToPickup, current);
        newPolylines.add(Polyline(
          points: trimmedPickup,
          color: const Color(0xFF0D1B2A),
          strokeWidth: 8,
        ));
      }

      if (_fullRouteToDropoff.isNotEmpty) {
        newPolylines.add(Polyline(
          points: _fullRouteToDropoff,
          color: const Color(0xFF1B263B).withOpacity(0.3),
          strokeWidth: 5,
        ));
      }
    } else if (rideStatus == 'on_trip') {
      if (_fullRouteToDropoff.isNotEmpty) {
        final trimmedDrop = _trimRoute(_fullRouteToDropoff, current);
        newPolylines.add(Polyline(
          points: trimmedDrop,
          color: const Color(0xFF0D1B2A),
          strokeWidth: 8,
        ));
      }
    }

    if (mounted) {
      setState(() {
        _polylines.clear();
        _polylines.addAll(newPolylines);
      });
    }
  }

  List<LatLng> _trimRoute(List<LatLng> route, LatLng current) {
    if (route.length < 2) return route;
    
    // Optimization: Only scan 20 points around the last known closest point
    // For simplicity, we scan the whole thing but filter out points that are obviously far
    int closestIndex = 0;
    double minDistance = double.infinity;

    for (int i = 0; i < route.length; i++) {
      final d = (current.latitude - route[i].latitude).abs() + (current.longitude - route[i].longitude).abs();
      if (d < minDistance) {
        minDistance = d;
        closestIndex = i;
      }
      // If we find a point very close, we can break early if we assume the route is sequential
      if (d < 0.0001) break; 
    }
    
    return [current, ...route.sublist(closestIndex)];
  }

  LatLng _getLatLng(dynamic locationData) {
    final fallback = LatLng(12.9716, 77.5946);
    if (locationData == null || locationData is! Map) return fallback;

    // Handle GeoJSON
    if (locationData['coordinates'] is List && (locationData['coordinates'] as List).length >= 2) {
       final coords = locationData['coordinates'] as List;
       final lon = coords[0];
       final lat = coords[1];
       if (lon != null && lat != null) {
         return LatLng((lat as num).toDouble(), (lon as num).toDouble());
       }
    }

    // Handle legacy
    if (locationData['latitude'] != null && locationData['longitude'] != null) {
      return LatLng(
        (locationData['latitude'] as num).toDouble(),
        (locationData['longitude'] as num).toDouble()
      );
    }

    return fallback;
  }

  ImageProvider _getProfileImageProvider(String? source) {
    const fallback = NetworkImage('https://cdn-icons-png.flaticon.com/512/3135/3135715.png'); // Generic person
    if (source == null || source.isEmpty || source == '[IMAGE]') {
      return fallback;
    }
    try {
      if (source.startsWith('http')) {
        return NetworkImage(source);
      }
      final clean = source.split(',').last.replaceAll('\n', '').trim();
      return MemoryImage(base64Decode(clean));
    } catch (e) {
      debugPrint("Image decode error: $e");
      return fallback;
    }
  }

  bool _isRequestShowing = false;
  void _showIncomingRequest(Map<String, dynamic> ride) {
    if (_isRequestShowing) return;
    _isRequestShowing = true;
    
    // Use Global Navigator Key to find top-most context
    final context = navigatorKey.currentContext; // Access global key from main.dart
    if (context == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useRootNavigator: true, // IMPORTANT: Show above everything
      builder: (context) => RideRequestSheet(
        ride: ride,
        onAccept: () {
          // OPTIMISTIC UI: Update state immediately
          setState(() {
            activeRide = ride;
            isRideActive = true;
            rideStatus = 'pickup';
            _fullRouteToPickup = []; 
            _fullRouteToDropoff = []; 
          });
          
          if (mounted) {
            _addMarkers();
            _addPolylines();
            _fitRideOnMap();
          }

          final captainId = Provider.of<CaptainProvider>(context, listen: false).captain?['_id'];
          ApiService.acceptRide(ride['_id'], captainId!).then((_) {
            debugPrint("Ride accepted on backend");
          }).catchError((e) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Acceptance failed: $e")));
          });

          _isRequestShowing = false;
          if (navigatorKey.currentState?.canPop() == true) {
             navigatorKey.currentState?.popUntil((route) => route.isFirst);
          }
        },
        onReject: () {
          _isRequestShowing = false;
        },
      ),
    ).then((_) => _isRequestShowing = false);
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 18, color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildLocationRow(IconData icon, Color color, String label, String address) {
    return Row(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              Text(address, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    );
  }

  void _showOtpDialog() {
    final otpController = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Verify Ride OTP", style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Ask the rider for the 4-digit OTP to start the trip."),
            const SizedBox(height: 20),
            TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 8),
              decoration: InputDecoration(
                hintText: "0000",
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("CANCEL", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () {
              if (otpController.text.length < 4) return;
              
              // OPTIMISTIC UI: Close and update local state
              Navigator.pop(ctx);
              setState(() => rideStatus = 'on_trip');
              _addPolylines();
              _fitRideOnMap();

              ApiService.updateRideStatusWithOTP(activeRide!['_id'], 'on_trip', otpController.text).then((_) {
                debugPrint("OTP Verified and trip started");
              }).catchError((e) {
                // If it fails, we should revert state or show error
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("OTP Error: $e"), backgroundColor: Colors.red));
                }
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text("VERIFY & START"),
          ),
        ],
      ),
    );
  }

  Future<void> _launchNavigation(double lat, double lng) async {
    // Instead of launching external map, we stay in-app and center the map
    // with a high zoom level and rotation for a "Navigation" feel.
    setState(() => _isFollowingUser = true);
    if (_currentLatLng != null) {
      _animatedMapMove(_currentLatLng!, 18.0, 0);
      _fitRideOnMap(); // Attempt to show route
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Navigation started in-app"),
          duration: Duration(seconds: 2),
          backgroundColor: AppColors.success,
        )
      );
    }
  }

  void _animatedMapMove(LatLng destLocation, double destZoom, double destRotation) {
    final camera = _mapController.camera;
    final latTween = Tween<double>(begin: camera.center.latitude, end: destLocation.latitude);
    final lngTween = Tween<double>(begin: camera.center.longitude, end: destLocation.longitude);
    final zoomTween = Tween<double>(begin: camera.zoom, end: destZoom);
    final rotationTween = Tween<double>(begin: camera.rotation, end: destRotation);

    final controller = AnimationController(duration: const Duration(milliseconds: 500), vsync: this);
    final Animation<double> animation = CurvedAnimation(parent: controller, curve: Curves.fastOutSlowIn);

    controller.addListener(() {
      if (!mounted) return;
      _mapController.move(
        LatLng(latTween.evaluate(animation), lngTween.evaluate(animation)),
        zoomTween.evaluate(animation),
      );
      _mapController.rotate(rotationTween.evaluate(animation));
    });

    animation.addStatusListener((status) {
      if (status == AnimationStatus.completed || status == AnimationStatus.dismissed) {
        controller.dispose();
      }
    });

    controller.forward();
  }

  void _fitRideOnMap() async {
    if (!isRideActive || activeRide == null) return;
    
    try {
      Position position = await Geolocator.getCurrentPosition();
      final currentLatLng = LatLng(position.latitude, position.longitude);
      
      final targetLocation = (rideStatus == 'pickup' || rideStatus == 'started')
          ? activeRide!['pickupLocation'] 
          : activeRide!['destinationLocation'];
      final targetLatLng = _getLatLng(targetLocation);

      // Create bounds that include both current location and destination
      double minLat = currentLatLng.latitude < targetLatLng.latitude ? currentLatLng.latitude : targetLatLng.latitude;
      double minLng = currentLatLng.longitude < targetLatLng.longitude ? currentLatLng.longitude : targetLatLng.longitude;
      double maxLat = currentLatLng.latitude > targetLatLng.latitude ? currentLatLng.latitude : targetLatLng.latitude;
      double maxLng = currentLatLng.longitude > targetLatLng.longitude ? currentLatLng.longitude : targetLatLng.longitude;
      
      LatLngBounds bounds = LatLngBounds(
        LatLng(minLat, minLng),
        LatLng(maxLat, maxLng),
      );

      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.all(100),
        ),
      );
    } catch (e) {
      debugPrint("Error fitting map: $e");
    }
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Could not launch dialer for $phoneNumber"))
        );
      }
    }
  }
}

class RideRequestSheet extends StatelessWidget {
  final Map<String, dynamic> ride;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const RideRequestSheet({
    super.key, 
    required this.ride, 
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final pickup = ride['pickupLocation'];
    final destination = ride['destinationLocation'];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'New Ride Request!',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          _buildLocationRow(Icons.circle_outlined, AppColors.primary, 'Pickup', pickup['address'] ?? 'Loading...'),
          const Padding(
            padding: EdgeInsets.only(left: 11),
            child: SizedBox(height: 20, child: VerticalDivider(thickness: 2)),
          ),
          _buildLocationRow(Icons.location_on, Colors.red, 'Dropoff', destination['address'] ?? 'Loading...'),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoChip(Icons.currency_rupee, '₹${ride['fare'] ?? '0'}'),
              _buildInfoChip(Icons.ads_click, ride['distance'] ?? '---'),
              _buildInfoChip(Icons.timer_outlined, ride['duration'] ?? '---'),
            ],
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    onReject();
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('REJECT', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    onAccept();
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    backgroundColor: AppColors.success,
                  ),
                  child: const Text('ACCEPT', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildLocationRow(IconData icon, Color color, String label, String address) {
    return Row(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              Text(address, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
