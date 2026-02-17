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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isOnline = false;
  bool isRideActive = false;
  String rideStatus = 'idle'; // idle, pickup, started, on_trip
  Map<String, dynamic>? activeRide;
  int _selectedIndex = 0;
  
  // Timer for polling new rides
  Timer? _ridePollTimer;
  StreamSubscription<Position>? _positionStream;
  
  final MapController _mapController = MapController();
  final LatLng _initialPosition = LatLng(12.9716, 77.5946); // Bangalore
  
  final List<Marker> _markers = [];
  final List<Polyline> _polylines = [];

  @override
  void initState() {
    super.initState();
    _loadLastKnownLocation();
    _checkLocationPermission();
    _refreshCaptainStatus();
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
    _positionStream?.cancel();
    super.dispose();
  }

  void _startPolling() {
     _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 0, // Update continuously for smooth movement
      ),
    ).listen((Position position) {
      LatLng newLatLng = LatLng(position.latitude, position.longitude);
      setState(() => _currentLatLng = newLatLng);
      
      if (isRideActive && mounted && ModalRoute.of(context)?.isCurrent == true) {
        // Navigation Mode: Zoom in and Rotate
        _mapController.move(newLatLng, 18.0);
        if (position.heading != 0) {
          _mapController.rotate(-position.heading);
        }
        _addMarkers();
        // Only update polylines if significant distance moved to avoid flickering
        if (rideStatus == 'on_trip') {
          _addPolylines();
        }
      } else if (mounted) {
         // Idle Mode: Keep North Up.
         if (_mapController.camera.rotation != 0) {
            _mapController.rotate(0);
         }
         _addMarkers();
      }
      
      // Sync to backend
      final provider = Provider.of<CaptainProvider>(context, listen: false);
      final captainId = provider.captain?['_id'];
      if (isOnline && captainId != null) {
        ApiService.updateCaptainStatus(captainId, {
          'location': {
            'type': 'Point',
            'coordinates': [position.longitude, position.latitude]
          }
        }).catchError((e) => debugPrint("Loc update failed: $e"));
      }
    });

    _ridePollTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (isOnline && !isRideActive) {
        _checkForNewRides();
      }
    });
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
      
      // Captain Current Location Marker
      if (_currentLatLng != null) {
        _markers.add(
          Marker(
            point: _currentLatLng!,
            width: 60,
            height: 60,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            child: Transform.rotate(
              angle: -0.785398, // Rotate -45 degrees (pi/4) because Icons.navigation points NE by default
              child: const Icon(Icons.navigation, color: Colors.blue, size: 30),
            ),
            ),
          ),
        );
      }

      if (isRideActive && activeRide != null) {
        final pickup = _getLatLng(activeRide!['pickupLocation']);
        final dropoff = _getLatLng(activeRide!['destinationLocation']);
        
        _markers.add(
          Marker(
            point: pickup,
            width: 80,
            height: 80,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)]),
                  child: const Text("PICKUP", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                ),
                const Icon(Icons.location_on, color: AppColors.primary, size: 40),
              ],
            ),
          ),
        );
        _markers.add(
          Marker(
            point: dropoff,
            width: 80,
            height: 80,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)]),
                  child: const Text("DROP", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                ),
                const Icon(Icons.location_on, color: Colors.red, size: 40),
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
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.captain_rider_app',
            ),
            PolylineLayer(polylines: _polylines),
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
                    onPressed: () async {
                      await ApiService.updateRideStatus(activeRide!['_id'], 'arrived');
                      setState(() => rideStatus = 'started');
                      _addMarkers();
                      _addPolylines();
                      _fitRideOnMap();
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
                    onPressed: () async {
                      await ApiService.updateRideStatus(activeRide!['_id'], 'completed');
                      setState(() {
                        isRideActive = false;
                        rideStatus = 'idle';
                        activeRide = null;
                        _markers.clear();
                        _polylines.clear();
                        _mapController.rotate(0); // Reset rotation to North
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

  Future<void> _addPolylines() async {
    if (activeRide == null) return;
    
    LatLng start;
    if (rideStatus == 'on_trip') {
      try {
        Position pos = await Geolocator.getCurrentPosition();
        start = LatLng(pos.latitude, pos.longitude);
      } catch (e) {
        start = _getLatLng(activeRide!['pickupLocation']);
      }
    } else {
      start = _getLatLng(activeRide!['pickupLocation']);
    }
    
    final dropoff = _getLatLng(activeRide!['destinationLocation']);

    setState(() {
      _polylines.clear();
      _polylines.add(
        Polyline(
          points: [start, dropoff],
          color: AppColors.primary,
          strokeWidth: 5,
        ),
      );
    });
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
        onAccept: () async {
          final captainId = Provider.of<CaptainProvider>(context, listen: false).captain?['_id'];
          await ApiService.acceptRide(ride['_id'], captainId!);
          setState(() {
            activeRide = ride;
            isRideActive = true;
            rideStatus = 'pickup';
          });
          // Only add markers if map controller is available (e.g. we are on home screen)
          if (mounted) {
            _addMarkers();
            _addPolylines();
            _fitRideOnMap();
          }
          _isRequestShowing = false;
          // Navigate to Home if not there?
          // For now, assume global popup handles acceptance, but user might be on Profile.
          // Acceptance updates state in HomeScreen, but if we are on Profile, we won't see map.
          // We should probably navigate to Home after acceptance.
          if (navigatorKey.currentState?.canPop() == true) {
             navigatorKey.currentState?.popUntil((route) => route.isFirst); // Go to Home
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
            onPressed: () async {
              if (otpController.text.length < 4) return;
              try {
                await ApiService.updateRideStatusWithOTP(activeRide!['_id'], 'on_trip', otpController.text);
                if (mounted) {
                  Navigator.pop(ctx);
                   setState(() => rideStatus = 'on_trip');
                   _addPolylines();
                   _fitRideOnMap();
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text("VERIFY & START"),
          ),
        ],
      ),
    );
  }

  Future<void> _launchNavigation(double lat, double lng) async {
    // Basic URL for navigation
    final url = Uri.parse('google.navigation:q=$lat,$lng&mode=d');
    // Fallback URL for browser/iOS
    final fallbackUrl = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving');
    
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(fallbackUrl)) {
        await launchUrl(fallbackUrl, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Could not open maps application"))
          );
        }
      }
    } catch (e) {
       debugPrint("Navigation error: $e");
       // Try launching fallback directly on error
       try {
         await launchUrl(fallbackUrl, mode: LaunchMode.externalApplication);
       } catch (e2) {
         debugPrint("Fallback error: $e2");
       }
    }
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
