import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'booking_screen.dart';
import '../services/api_service.dart';
import 'home_screen.dart';
import 'package:geolocator/geolocator.dart';

class NearbyDriversScreen extends StatefulWidget {
  final String vehicleType; // 'Bike', 'Auto', 'Car', 'Truck'

  const NearbyDriversScreen({
    super.key,
    required this.vehicleType,
  });

  @override
  State<NearbyDriversScreen> createState() => _NearbyDriversScreenState();
}

class _NearbyDriversScreenState extends State<NearbyDriversScreen> {
  List<dynamic> _nearbyDrivers = [];
  bool _isLoading = true;
  String _errorMessage = '';
  String _currentLocationName = 'Fetching location...';
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _checkPermissionAndFetch();
  }

  Future<void> _checkPermissionAndFetch() async {
    setState(() => _isLoading = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
           setState(() {
             _errorMessage = "Location permissions are denied. Please enable them in settings.";
             _isLoading = false;
           });
           return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _errorMessage = "Location permissions are permanently denied.";
          _isLoading = false;
        });
        return;
      }

      await _fetchNearbyDrivers();
    } catch (e) {
      debugPrint("Permission Error: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchNearbyDrivers() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      Position? position = await Geolocator.getLastKnownPosition();
      
      // If last known is older than 2 mins or null, get current
      if (position == null) {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.low,
          timeLimit: const Duration(seconds: 5),
        );
      }

      _currentPosition = position;
      
      // Fire and forget reverse geocoding (don't await it here)
      _updateLocationName(position);

      final response = await ApiService.getNearbyCaptains(
        latitude: position.latitude,
        longitude: position.longitude,
        radius: 10000,
        vehicleType: widget.vehicleType == 'Cab' ? 'Car' : widget.vehicleType,
        serviceType: 'acting_driver',
      );

      if (mounted) {
        setState(() {
          List<dynamic> allMatchResults = [];
          final drivers = (response is Map) ? (response['drivers'] ?? []) : [];
          for (var driver in drivers) {
            final double distance = double.tryParse(driver['distance']?.toString() ?? '0') ?? 0;
            final String drvSrvType = (driver['serviceType']?.toString() ?? '').toLowerCase();
            final List<dynamic> regTypes = (driver['registeredServiceTypes'] as List? ?? []).map((t) => t.toString().toLowerCase()).toList();

            // Normalize search terms: 'Cab' -> 'car'
            final String searchType = (widget.vehicleType.toLowerCase() == 'cab' || widget.vehicleType.toLowerCase() == 'car') 
                ? 'car' : widget.vehicleType.toLowerCase();
            final String normalizedDrvSrvType = (drvSrvType == 'cab') ? 'car' : drvSrvType;

            // STRICT MATCH: Only show captains whose CURRENT active serviceType matches the search
            bool isCategoryMatch = normalizedDrvSrvType == searchType;

            if (isCategoryMatch) {
              final vehicles = driver['vehicles'] ?? [];
              dynamic matchedVehicle;

              // Extract fare for this category
              final List<dynamic> fares = driver['serviceFares'] ?? [];
              // Use normalized mapping for fare lookup
              final String fareLookupType = (widget.vehicleType == 'Cab') ? 'Car' : widget.vehicleType;
              final fareData = fares.firstWhere(
                (f) => f['serviceType'].toString().toLowerCase() == fareLookupType.toLowerCase(),
                orElse: () => null,
              );

              String fareDisplay = "N/A";
              if (fareData != null) {
                fareDisplay = "₹${fareData['fare']}/${fareData['unit'] ?? 'hr'}";
              }

              // Priority: Find the actual vehicle object that matches the type
              for (var v in vehicles) {
                final String vType = (v['type']?.toString() ?? '').toLowerCase();
                final String normVType = (vType == 'cab') ? 'car' : vType;
                if (normVType == searchType) {
                  matchedVehicle = v;
                  break;
                }
              }

              // Build display item
              allMatchResults.add({
                'driverData': driver,
                'vehicleData': matchedVehicle ?? {
                  'model': '${searchType.toUpperCase()} Specialist',
                  'plateNumber': 'Verified Prof.',
                  'type': searchType,
                },
                'distance': distance,
                'fareDisplay': fareDisplay,
              });
            }
          }
          
          _nearbyDrivers = allMatchResults;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Fetch Error: $e");
      if (mounted) {
        setState(() {
          _errorMessage = "Failed to load nearby drivers. Please check your connection.";
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _updateLocationName(Position position) async {
    try {
      final url = Uri.parse('https://nominatim.openstreetmap.org/reverse?lat=${position.latitude}&lon=${position.longitude}&format=json');
      final geoResponse = await http.get(url, headers: {'User-Agent': 'rider_app_technical_demo'});
      if (geoResponse.statusCode == 200) {
        final data = json.decode(geoResponse.body);
        if (mounted) {
          setState(() {
            _currentLocationName = data['display_name']?.split(',').take(2).join(',') ?? "Current Location";
          });
        }
      }
    } catch (e) {
      debugPrint("Reverse geocoding failed: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color redTaxiColor = Color(0xFFE53935);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'AVAILABLE ${widget.vehicleType.toUpperCase()} DRIVERS',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 14,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _checkPermissionAndFetch,
        color: redTaxiColor,
        child: _isLoading 
          ? const Center(child: CircularProgressIndicator(color: redTaxiColor))
          : _errorMessage.isNotEmpty
              ? _buildErrorPlaceholder()
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final double horizontalPadding = constraints.maxWidth > 600 ? 40 : 20;
                    return CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(child: _buildLocationHeader(constraints.maxWidth)),
                        if (_nearbyDrivers.isEmpty)
                          SliverFillRemaining(child: _buildNoResultsPlaceholder())
                        else
                          SliverPadding(
                            padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 10),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) => _buildDriverListItem(_nearbyDrivers[index], index, constraints.maxWidth),
                                childCount: _nearbyDrivers.length,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
      ),
    );
  }

  Widget _buildLocationHeader(double maxWidth) {
    final double margin = maxWidth > 600 ? 40 : 20;
    return Container(
      padding: const EdgeInsets.all(16),
      margin: EdgeInsets.symmetric(horizontal: margin, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          const Icon(Icons.person_pin_circle_rounded, color: Color(0xFFE53935), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "SHOWING DRIVERS WITHIN 10KM",
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5),
                ),
                Text(
                  _currentLocationName,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _checkPermissionAndFetch,
            child: const Text("Refresh", style: TextStyle(color: Color(0xFFE53935), fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildDriverListItem(dynamic item, int index, double maxWidth) {
    final bool isSmallScreen = maxWidth < 360;
    final double imageSize = isSmallScreen ? 60 : 75;
    
    final driver = item['driverData'];
    final vehicle = item['vehicleData'];
    final double distance = item['distance'] ?? 0.0;
    final String fareDisplay = item['fareDisplay'] ?? "N/A";

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookingScreen(
              serviceType: 'acting_driver',
              vehicleType: widget.vehicleType,
              driverDetails: driver,
              vehicleDetails: vehicle,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.grey.shade100, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Driver Profile Image
            Stack(
              children: [
                Container(
                  width: imageSize,
                  height: imageSize,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.blueAccent.withOpacity(0.2), width: 2),
                  ),
                  child: ClipOval(
                    child: _buildProfileImage(driver['profileImage']),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(color: Colors.blueAccent, shape: BoxShape.circle),
                    child: const Icon(Icons.verified_rounded, color: Colors.white, size: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    driver['name'] ?? 'Expert Driver',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 14 : 15,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                      letterSpacing: -0.3,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "Expert in ${vehicle['model'] ?? widget.vehicleType}",
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueAccent,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(color: Colors.amber.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                        child: Row(
                          children: [
                            const Icon(Icons.star_rounded, color: Colors.amber, size: 10),
                            const SizedBox(width: 2),
                            Text("${driver['rating'] ?? '4.9'}", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text("${driver['totalTrips'] ?? '200'}+ Trips", style: TextStyle(fontSize: 10, color: Colors.grey.shade500, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 8),
                      Text("${distance.toStringAsFixed(1)} km", style: const TextStyle(fontSize: 10, color: Colors.blue, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Price & Hire
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  fareDisplay,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFFE53935)),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('HIRE', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }

  Widget _buildProfileImage(String? source) {
    if (source == null || source.isEmpty || source == '[IMAGE]') {
      return const Icon(Icons.person, size: 40, color: Colors.grey);
    }
    try {
      if (source.startsWith('http')) {
        return Image.network(source, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.person));
      }
      final clean = source.split(',').last.replaceAll('\n', '').trim();
      return Image.memory(base64Decode(clean), fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.person));
    } catch (e) {
      return const Icon(Icons.person);
    }
  }

  Widget _buildNoResultsPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_search_rounded, size: 80, color: Colors.grey.shade200),
          const SizedBox(height: 20),
          const Text(
            'No drivers available nearby',
            style: TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Try increasing your search range', style: TextStyle(color: Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildErrorPlaceholder() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, size: 60, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(_errorMessage, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _fetchNearbyDrivers,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
              child: const Text('Try Again', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
