import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'booking_screen.dart';
import '../services/api_service.dart';
import 'home_screen.dart';
import 'package:geolocator/geolocator.dart';

class NearbyRentalVehiclesScreen extends StatefulWidget {
  final String serviceType;
  final String vehicleType;

  const NearbyRentalVehiclesScreen({
    super.key,
    required this.serviceType,
    required this.vehicleType,
  });

  @override
  State<NearbyRentalVehiclesScreen> createState() => _NearbyRentalVehiclesScreenState();
}

class _NearbyRentalVehiclesScreenState extends State<NearbyRentalVehiclesScreen> {
  List<dynamic> _nearbyVehicles = [];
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
          _errorMessage = "Location permissions are permanently denied. We cannot fetch nearby rentals.";
          _isLoading = false;
        });
        return;
      }

      await _fetchNearbyVehicles();
    } catch (e) {
      debugPrint("Permission Error: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchNearbyVehicles() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      Position? position = await Geolocator.getLastKnownPosition();
      
      if (position == null) {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.low,
          timeLimit: const Duration(seconds: 5),
        );
      }

      _currentPosition = position;
      
      // Background reverse geocoding
      _updateLocationName(position);

      final response = await ApiService.getNearbyCaptains(
        latitude: position.latitude,
        longitude: position.longitude,
        radius: 10000,
        serviceType: widget.serviceType,
        vehicleType: widget.vehicleType == 'Cab' ? 'Car' : widget.vehicleType,
      );

      if (mounted) {
        setState(() {
          List<dynamic> allVehicles = [];
          final drivers = (response is Map) ? (response['drivers'] ?? []) : [];
          
          for (var driver in drivers) {
            final vehicles = driver['vehicles'] ?? [];
            final String reqType = widget.vehicleType == 'Cab' ? 'Car' : widget.vehicleType;
            final double distance = double.tryParse(driver['distance']?.toString() ?? '0') ?? 0;
            
            debugPrint("Found rental partner: ${driver['name']} with ${vehicles.length} vehicles");

            for (var v in vehicles) {
              if (v['type'] == reqType && (v['status'] == 'available' || v['status'] == null)) {
                 allVehicles.add({
                    ...v,
                    'captainName': driver['name'],
                    'rating': driver['rating'] ?? 5.0,
                    'totalTrips': driver['totalTrips'] ?? 0,
                    'captainPhone': driver['phone'],
                    'profileImage': driver['profileImage'],
                    'captainId': driver['_id'],
                    'distance': distance,
                    'serviceFares': driver['serviceFares'],
                 });
              }
            }
          }
          
          _nearbyVehicles = allVehicles;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Fetch Error: $e");
      if (mounted) {
        setState(() {
          _errorMessage = "Failed to load nearby vehicles. Please check your connection.";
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
    const Color goldColor = Color(0xFFD4AF37);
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
          'NEARBY ${widget.vehicleType.toUpperCase()} RENTALS',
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
              ? SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Container(
                    height: MediaQuery.of(context).size.height * 0.7,
                    alignment: Alignment.center,
                    child: _buildErrorPlaceholder(),
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final double horizontalPadding = constraints.maxWidth > 600 ? 40 : 20;
                    return CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(child: _buildLocationHeader(constraints.maxWidth)),
                        if (_nearbyVehicles.isEmpty)
                          SliverFillRemaining(child: _buildNoResultsPlaceholder())
                        else
                          SliverPadding(
                            padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 10),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) => _buildVehicleListItem(_nearbyVehicles[index], index, constraints.maxWidth),
                                childCount: _nearbyVehicles.length,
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
          const Icon(Icons.my_location, color: Color(0xFFE53935), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "SHOWING RESULTS WITHIN 10KM",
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
            child: const Text(
              "Refresh",
              style: TextStyle(color: Color(0xFFE53935), fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleListItem(dynamic vehicle, int index, double maxWidth) {
    const Color redTaxiColor = Color(0xFFE53935);
    final String reqType = (widget.vehicleType == 'Cab') ? 'Car' : widget.vehicleType;
    
    // 1. Try vehicle-specific fare first
    String price = "N/A";
    if (vehicle['rentalFare'] != null && vehicle['rentalFare'] > 0) {
      price = "₹${vehicle['rentalFare']}/${vehicle['rentalUnit'] ?? 'hr'}";
    } else {
      // 2. Fallback to category fare
      final List<dynamic> fares = vehicle['serviceFares'] as List? ?? [];
      final fareData = fares.firstWhere(
        (f) => f['serviceType'].toString().toLowerCase() == reqType.toLowerCase(),
        orElse: () => null,
      );

      if (fareData != null) {
        price = "₹${fareData['fare']}/${fareData['unit'] ?? (widget.serviceType == 'rental' ? 'day' : 'hr')}";
      } else {
        // 3. Last resort dummy
        price = widget.serviceType == 'rental' ? "₹1500/day" : "₹300/hr";
      }
    }

    final bool isSmallScreen = maxWidth < 360;
    final double imageWidth = isSmallScreen ? 70 : 90;
    final double imageHeight = isSmallScreen ? 60 : 75;

    // Dynamic Vehicle Image Selection
    String vehicleImage = "https://raw.githubusercontent.com/Ansh-Rathod/uber-clone-flutter/master/assets/uber_go.png";
    if (widget.vehicleType == 'Bike') {
      vehicleImage = "https://raw.githubusercontent.com/Ansh-Rathod/uber-clone-flutter/master/assets/uber_bike.png";
    } else if (widget.vehicleType == 'Auto') {
      vehicleImage = "https://w7.pngwing.com/pngs/423/240/png-transparent-auto-rickshaw-rickshaw-transport-mode-of-transport-vehicle-thumbnail.png";
    } else if (widget.vehicleType == 'Cab' || widget.vehicleType == 'Car') {
      vehicleImage = "https://raw.githubusercontent.com/Ansh-Rathod/uber-clone-flutter/master/assets/uber_go.png";
    } else if (widget.vehicleType == 'Truck' || widget.vehicleType == 'Heavy Driver') {
      vehicleImage = "https://raw.githubusercontent.com/Ansh-Rathod/uber-clone-flutter/master/assets/uber_black.png";
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookingScreen(
              serviceType: widget.serviceType,
              vehicleType: widget.vehicleType,
              driverDetails: {
                'name': vehicle['captainName'],
                'rating': vehicle['rating'],
                'profileImage': vehicle['profileImage'],
                '_id': vehicle['captainId'],
              },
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
              color: Colors.black.withOpacity(0.03),
              blurRadius: 15,
              offset: const Offset(0, 6),
            )
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Vehicle Image Segment
            Stack(
              children: [
                Container(
                  width: imageWidth,
                  height: imageHeight,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: _buildVehicleImage(vehicle['vehicleFrontImage'], vehicleImage),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: const BorderRadius.only(topLeft: Radius.circular(8), bottomRight: Radius.circular(8)),
                    ),
                    child: const Text(
                      'ACTIVE',
                      style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            // Middle Details Segment
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehicle['model'] ?? 'Premium Partner',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 14 : 16,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                      letterSpacing: -0.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    vehicle['plateNumber'] ?? 'TN XX XXXX',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade400,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Rating, Trips and Distance in a Wrap for responsiveness
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.amber.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded, color: Colors.amber, size: 12),
                            const SizedBox(width: 2),
                            Text(
                              "${vehicle['rating'] ?? '4.8'}",
                              style: const TextStyle(fontSize: 10, color: Colors.black87, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        "${vehicle['totalTrips'] ?? '100'}+ Trips",
                        style: TextStyle(fontSize: 10, color: Colors.grey.shade500, fontWeight: FontWeight.w600),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          "${vehicle['distance'] ?? '0.0'} km",
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blue),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Near you • Best Price",
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Price & Select Segment
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  price,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 13 : 15,
                    fontWeight: FontWeight.w900,
                    color: redTaxiColor,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'SELECT',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isSmallScreen ? 9 : 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 12),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultsPlaceholder() {
    final double screenHeight = MediaQuery.of(context).size.height;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.directions_car_filled_outlined, size: screenHeight * 0.1, color: Colors.grey.shade200),
            const SizedBox(height: 20),
            Text(
              'No nearby ${widget.vehicleType.toLowerCase()}s available for rent',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Try another category or check back later',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorPlaceholder() {
    final double screenHeight = MediaQuery.of(context).size.height;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: screenHeight * 0.08, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _fetchNearbyVehicles,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                minimumSize: const Size(140, 45),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Try Again', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleImage(String? source, String fallbackUrl) {
    if (source == null || source.isEmpty || source == '[IMAGE]') {
      return Image.network(fallbackUrl, fit: BoxFit.contain);
    }
    
    try {
      if (source.startsWith('http')) {
        return Image.network(source, fit: BoxFit.contain, errorBuilder: (_,__,___) => Image.network(fallbackUrl));
      }
      
      // Assume Base64
      final clean = source.split(',').last.replaceAll('\n', '').trim();
      return Image.memory(
          base64Decode(clean), 
          fit: BoxFit.contain,
          errorBuilder: (_,__,___) => Image.network(fallbackUrl),
      );
    } catch (e) {
      return Image.network(fallbackUrl);
    }
  }
}
