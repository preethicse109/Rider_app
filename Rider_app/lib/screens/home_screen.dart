import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rider_app/models/ride_option.dart';
import 'package:rider_app/providers/auth_provider.dart';
import 'package:rider_app/services/api_service.dart';
import 'package:rider_app/widgets/location_input.dart';
import 'package:rider_app/widgets/ride_option_card.dart';
import 'package:rider_app/screens/ride_tracking_screen.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:math';

class HomeScreen extends StatefulWidget {
  final String? initialDestination;
  final String? serviceType; // 'acting_driver' or 'rental'
  final String? vehicleType; // 'Bike', 'Auto', 'Car'
  
  const HomeScreen({
    super.key, 
    this.initialDestination,
    this.serviceType,
    this.vehicleType,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // late TabController _tabController; // Removed

  final MapController _mapController = MapController();
  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  List<Marker> _markers = [];
  int _riderCount = 0;
  LatLng _center = const LatLng(12.9716, 77.5946); 
  LatLng? _currentLocation;
  LatLng? _pickupLatLng;
  LatLng? _destinationLatLng;
  bool _isLocationEntered = false;
  bool _isLoading = false;
  
  String? _selectedRideType;
  String? _selectedPrice;
  List<dynamic> _nearbyCaptains = [];
  List<dynamic> _suggestions = [];
  bool _showSuggestions = false;
  bool _isSearchingPickup = true;
  Timer? _debounce;
  Timer? _captainPollTimer;
  Map<String, dynamic>? _fareEstimates;

  @override
  void initState() {
    super.initState();
    // _tabController = TabController(length: 4, vsync: this); // Removed

    
    _getCurrentLocation();

    if (widget.initialDestination != null && widget.initialDestination!.isNotEmpty) {
      _destinationController.text = widget.initialDestination!;
      // Use destination search logic
       WidgetsBinding.instance.addPostFrameCallback((_) {
        _searchDestination(widget.initialDestination!);
      });
    }

    if (widget.vehicleType != null) {
      _selectedRideType = widget.vehicleType;
      if (widget.vehicleType == 'Bike') _selectedPrice = '₹45';
      else if (widget.vehicleType == 'Auto') _selectedPrice = '₹85';
      else if (widget.vehicleType == 'Cab') _selectedPrice = '₹150';
    }

    _startCaptainPolling();
  }

  void _startCaptainPolling() {
     _captainPollTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
       if (mounted && !_isLoading) {
         _fetchNearbyCaptains(showLoading: false);
       }
     });
  }

  // Wrapper for old method name
  void _searchRiders(String query) => _searchDestination(query);

  Future<void> _getCurrentLocation() async {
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

    try {
      Position position = await Geolocator.getCurrentPosition();
      LatLng currentLatLng = LatLng(position.latitude, position.longitude);
      setState(() {
        _currentLocation = currentLatLng;
        _pickupLatLng = currentLatLng;
        _center = currentLatLng;
        // _isLocationEntered = true; // Removed to prevent searching/pricing popup before destination is set
      });
      try {
        _mapController.move(_center, 14.0);
      } catch (e) {
        debugPrint("Map not ready: $e");
      }
      _fetchNearbyCaptains();

      // Reverse Geocoding to get address
      final url = Uri.parse('https://nominatim.openstreetmap.org/reverse?lat=${position.latitude}&lon=${position.longitude}&format=json');
      final response = await http.get(url, headers: {'User-Agent': 'rider_app_technical_demo'});
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final address = data['display_name'] ?? "Current Location";
        setState(() {
          _pickupController.text = address;
        });
      }

      // If we have an initial destination, search for it
      if (widget.initialDestination != null) {
        _destinationController.text = widget.initialDestination!;
        _searchDestination(widget.initialDestination!);
      }
    } catch (e) {
      debugPrint("Error getting location: $e");
    }
  }

  Future<void> _fetchNearbyCaptains({bool showLoading = true}) async {
    final searchPoint = _pickupLatLng ?? _center;
    
    if (showLoading && mounted) setState(() => _isLoading = true);
    try {
      final response = await ApiService.getNearbyCaptains(
        latitude: searchPoint.latitude,
        longitude: searchPoint.longitude,
        vehicleType: widget.vehicleType == 'Cab' ? 'Car' : widget.vehicleType,
        serviceType: widget.serviceType,
      );
      
      if (!mounted) return;
      
      final List<dynamic> drivers = response['drivers'] ?? [];
      final int count = response['count'] ?? 0;
      
      List<Marker> newMarkers = [];

      // Add Pickup Marker
      if (_pickupLatLng != null) {
        newMarkers.add(Marker(
          point: _pickupLatLng!,
          width: 40, height: 40,
          child: const Icon(Icons.location_on, color: Colors.blue, size: 40),
        ));
      }

      // Add Destination Marker
      if (_destinationLatLng != null) {
        newMarkers.add(Marker(
          point: _destinationLatLng!,
          width: 40, height: 40,
          child: const Icon(Icons.flag_circle, color: Colors.red, size: 40),
        ));
      }

      if (count > 0) {
        for (var driver in drivers) {
          final location = driver['location'];
          if (location == null || location['coordinates'] == null || location['coordinates'].length < 2) continue;
          
          final double lat = (location['coordinates'][1] as num).toDouble();
          final double lng = (location['coordinates'][0] as num).toDouble();
          
          newMarkers.add(
            Marker(
              point: LatLng(lat, lng),
              width: 50,
              height: 50,
              child: GestureDetector(
                onTap: () {
                   final bool isRental = widget.serviceType == 'rental';
                   final int index = drivers.indexOf(driver);
                   final String basePrice = isRental ? "₹500" : "₹150";
                   final String price = isRental ? "$basePrice/day" : "₹${150 + (index * 25)}"; 
                   _showCaptainProfile(driver, price);
                },
                child: _getVehicleIcon(((driver['vehicles'] != null && driver['vehicles'].isNotEmpty) ? driver['vehicles'][0]['type'] : null) ?? widget.vehicleType),
              ),
            ),
          );
        }
      }

      setState(() {
        _markers = newMarkers;
        _riderCount = count;
        _nearbyCaptains = drivers;
      });
    } catch (e) {
      debugPrint("API Error: $e");
      setState(() {
        _riderCount = 0;
        _nearbyCaptains = [];
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showCaptainProfile(dynamic driver, [String price = "₹0"]) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.72,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 16),
              width: 50,
              height: 5,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with Price
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.amber.shade400, width: 2),
                              ),
                              child: CircleAvatar(
                                radius: 42,
                                backgroundColor: Colors.amber.shade50,
                                backgroundImage: driver['profileImage'] != null ? NetworkImage(driver['profileImage']) : null,
                                child: driver['profileImage'] == null ? const Icon(Icons.person, size: 45, color: Colors.black) : null,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  driver['name'] ?? 'Captain',
                                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.black),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.green.shade50,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                                          const SizedBox(width: 4),
                                          Text(
                                            driver['rating']?.toStringAsFixed(1) ?? '5.0',
                                            style: TextStyle(color: Colors.green.shade900, fontWeight: FontWeight.bold, fontSize: 13),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "${driver['totalTrips'] ?? 0}+ Rides",
                                      style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w600, fontSize: 13),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                price,
                                style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.w900, fontSize: 20),
                              ),
                              Text(
                                widget.serviceType == 'acting_driver' ? "Est. Fare" : "Per Day",
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Action Buttons (Call, Chat)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.call_rounded, color: Colors.green, size: 20),
                            label: const Text("Call Partner", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.all(16),
                              side: BorderSide(color: Colors.grey.shade200),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(Icons.chat_bubble_rounded, color: Colors.black54, size: 20),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),
                    
                    Text("SERVICE DETAILS", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.2, color: Colors.grey.shade500)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey.shade100),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                            ),
                            child: Icon(
                              widget.serviceType == 'acting_driver' ? Icons.verified_user_rounded : Icons.directions_car_rounded,
                              color: Colors.amber.shade700,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.serviceType == 'acting_driver' ? 'Expert Driver' : ((driver['vehicles'] != null && driver['vehicles'].isNotEmpty) ? driver['vehicles'][0]['model'] : 'Standard Vehicle'),
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.black87),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.check_circle, color: Colors.blue, size: 14),
                                    const SizedBox(width: 4),
                                    Text(
                                      widget.serviceType == 'acting_driver' ? 'Verified Professional' : ((driver['vehicles'] != null && driver['vehicles'].isNotEmpty) ? driver['vehicles'][0]['plateNumber'] : 'Verified Vehicle'),
                                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    Text("ABOUT CAPTAIN", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.2, color: Colors.grey.shade500)),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        "${driver['name']} is a top-rated partner with years of experience. Fully background verified and trained for road safety.",
                        style: TextStyle(color: Colors.grey.shade800, fontSize: 14, height: 1.5, fontWeight: FontWeight.w500),
                      ),
                    ),
                    
                    const SizedBox(height: 40),
                    
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _bookRide();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        minimumSize: const Size(double.infinity, 60),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: const Text(
                        "Confirm This Captain",
                        style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: 0.5),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _getVehicleIcon(String? type) {
    // If acting driver service, show person icon regardless of type
    if (widget.serviceType == 'acting_driver') {
      return Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.blue.shade700, width: 2),
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4, offset: const Offset(0, 2))],
        ),
        child: const CircleAvatar(
          radius: 12,
          backgroundColor: Colors.blue,
          child: Icon(Icons.person, color: Colors.white, size: 18),
        ),
      );
    }

    IconData iconData = _getVehicleIconData(type);
    Color iconColor = Colors.black;
    
    if (type == 'Bike') {
      iconColor = Colors.blue;
    } else if (type == 'Auto') {
      iconColor = Colors.green;
    } else if (type == 'Cab' || type == 'Car') {
      iconColor = Colors.red;
    }
    
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 3)
          )
        ],
        border: Border.all(color: iconColor.withOpacity(0.3), width: 1),
      ),
      child: Icon(iconData, color: iconColor, size: 24),
    );
  }

  IconData _getVehicleIconData(String? type) {
    switch (type) {
      case 'Bike':
        return Icons.motorcycle;
      case 'Auto':
        return Icons.electric_rickshaw;
      case 'Cab':
      case 'Car':
        return Icons.directions_car;
      default:
        return Icons.local_taxi;
    }
  }

  Future<void> _searchPickup(String query) async {
    if (query.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final url = Uri.parse('https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=1');
      final response = await http.get(url, headers: {'User-Agent': 'rider_app_technical_demo'});
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        if (data.isNotEmpty) {
          final double lat = double.parse(data[0]['lat']);
          final double lon = double.parse(data[0]['lon']);
          final newPos = LatLng(lat, lon);
          setState(() {
            _pickupLatLng = newPos;
            _center = newPos;
            _pickupController.text = data[0]['display_name']?.toString() ?? query;
          });
          try {
            _mapController.move(newPos, 14.0);
          } catch (e) {
            debugPrint("Map not ready: $e");
          }
          _fetchNearbyCaptains();
          _fetchFareEstimates();
        }
      }
    } catch (e) {
      debugPrint("Error searching pickup: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _searchDestination(String query) async {
     if (query.isEmpty) return;
     setState(() => _isLoading = true);
     try {
       final url = Uri.parse('https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=1');
       final response = await http.get(url, headers: {'User-Agent': 'rider_app_technical_demo'});
       if (response.statusCode == 200) {
         final List data = json.decode(response.body);
         if (data.isNotEmpty) {
           final double lat = double.parse(data[0]['lat']);
           final double lon = double.parse(data[0]['lon']);
           final newPos = LatLng(lat, lon);
           setState(() {
             _destinationLatLng = newPos;
             _center = newPos;
             _isLocationEntered = true;
             _destinationController.text = data[0]['display_name'] ?? query;
           });
           try {
             _mapController.move(newPos, 14.0);
           } catch (e) {
             debugPrint("Map not ready: $e");
           }
           _fetchNearbyCaptains();
           _fetchFareEstimates();
         }
       }
     } catch (e) {
       debugPrint("Error searching: $e");
     } finally {
       if (mounted) setState(() => _isLoading = false);
     }
  }

  void _onSearchChanged(String query, bool isPickup) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (query.length > 2) {
        _fetchSuggestions(query, isPickup);
      } else {
        if (mounted) setState(() => _showSuggestions = false);
      }
    });
  }

  Future<void> _fetchSuggestions(String query, bool isPickup) async {
    try {
      final url = Uri.parse('https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=5&addressdetails=1&countrycodes=in');
      final response = await http.get(url, headers: {'User-Agent': 'rider_app_technical_demo'});
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        if (mounted) {
          setState(() {
            _suggestions = data;
            _showSuggestions = true;
            _isSearchingPickup = isPickup;
          });
        }
      }
    } catch (e) {
      debugPrint("Suggestion Error: $e");
    }
  }

  Future<void> _fetchFareEstimates() async {
    if (_pickupLatLng == null || _destinationLatLng == null) return;

    setState(() => _isLoading = true);

    final double distanceKm = _calculateDistance(
      _pickupLatLng!.latitude,
      _pickupLatLng!.longitude,
      _destinationLatLng!.latitude,
      _destinationLatLng!.longitude
    );
    // Rough estimate of duration: 2.5 min per km + 5 min base
    final int durationMin = (distanceKm * 2.5).round() + 5;

    try {
      final response = await ApiService.getFareEstimate(
        "${distanceKm.toStringAsFixed(1)} km",
        "$durationMin min"
      );
      if (mounted) {
        setState(() {
          _fareEstimates = response['estimates'];
        });
      }
    } catch (e) {
      debugPrint("Fare Estimate Error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _bookRide() async {
    if (_selectedRideType == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select a ride type")));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final riderId = authProvider.user?['_id'];
      
      if (riderId == null) throw Exception("User not logged in");

      final fareStr = _selectedPrice?.replaceAll('₹', '') ?? '0';
      final fare = int.tryParse(fareStr) ?? 0;

      final double distanceKm = _calculateDistance(
        _pickupLatLng?.latitude ?? 12.9716, 
        _pickupLatLng?.longitude ?? 77.5946,
        _destinationLatLng?.latitude ?? _center.latitude,
        _destinationLatLng?.longitude ?? _center.longitude
      );
      final int durationMin = (distanceKm * 2.5).round() + 5; 

      final rideData = {
        'rider': riderId,
        'pickupLocation': {
          'address': _pickupController.text,
          'latitude': _pickupLatLng?.latitude ?? 12.9716, 
          'longitude': _pickupLatLng?.longitude ?? 77.5946,
        },
        'destinationLocation': {
          'address': _destinationController.text,
          'latitude': _destinationLatLng?.latitude ?? _center.latitude,
          'longitude': _destinationLatLng?.longitude ?? _center.longitude,
        },
        'fare': fare,
        'distance': "${distanceKm.toStringAsFixed(1)} km",
        'duration': "$durationMin min",
        'vehicleType': _selectedRideType == 'Cab' ? 'Car' : _selectedRideType,
        'serviceType': widget.serviceType, // Add service type (e.g. acting_driver, rental)
        'status': 'requested',
      };

      final rideResponse = await ApiService.requestRide(rideData);

      if (mounted) {
        // Navigate
        Navigator.of(context).push(
           MaterialPageRoute(
             builder: (ctx) => RideTrackingScreen(
               rideId: rideResponse['_id'], 
               initialRideData: rideResponse
             )
           )
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Booking failed: $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    var p = 0.017453292519943295;
    var c = cos;
    var a = 0.5 - c((lat2 - lat1) * p) / 2 + 
          c(lat1 * p) * c(lat2 * p) * 
          (1 - c((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _captainPollTimer?.cancel();
    _captainPollTimer?.cancel();
    // _tabController.dispose(); // Removed

    _pickupController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          if (_currentLocation != null || _pickupLatLng != null || _isLocationEntered)
             FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _center,
                initialZoom: 14.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.rider_app',
                ),
                MarkerLayer(markers: _markers),
              ],
            )
          else
            Container(color: Colors.white),

          if (_isLoading) const Center(child: CircularProgressIndicator(color: Colors.amber)),
          
          if (_isLocationEntered && !_isLoading && _riderCount > 0)     
            Positioned(
              top: 320, left: 30, right: 30,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 15,
                        offset: const Offset(0, 5)
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10, height: 10,
                        decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        widget.serviceType == 'acting_driver' 
                          ? "$_riderCount Drivers Nearby" 
                          : (widget.serviceType == 'rental' ? "$_riderCount Vehicles Available" : "$_riderCount Riders Nearby"), 
                        style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          letterSpacing: 0.2
                        ), 
                      ),
                    ],
                  ),
                ),
              ),
            ),

          Positioned(
            top: 50, left: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context)),
            ),
          ),

          Positioned(
            top: 110, left: 16, right: 16,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 10)
                  )
                ],
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.centerRight,
                          children: [
                            LocationInput(
                              icon: Icons.my_location, 
                              hint: "Pickup Location", 
                              isFrom: true,
                              controller: _pickupController,
                              onSubmitted: (val) => _searchPickup(val),
                              onChanged: (val) => _onSearchChanged(val, true),
                            ),
                            Positioned(
                              right: 8,
                              child: IconButton(
                                icon: const Icon(Icons.gps_fixed, color: Colors.black, size: 20),
                                onPressed: _getCurrentLocation,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        LocationInput(
                          icon: Icons.location_on, 
                          hint: "Destination Location",
                          isFrom: false,
                          controller: _destinationController,
                          onSubmitted: (val) => _searchDestination(val),
                          onChanged: (val) => _onSearchChanged(val, false),
                        ),
                      ],
                    ),
                  ),
                  if (_isLocationEntered && !_isLoading && widget.serviceType != 'acting_driver' && widget.serviceType != 'rental')
                    const SizedBox.shrink(), // TabBar removed
                    
                  if (!_isLocationEntered && !_isLoading)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Divider(height: 24, thickness: 0.5),
                          const Text("SAVED PLACES", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
                          const SizedBox(height: 10),
                          
                          // Saved Place 1
                          InkWell(
                            onTap: () {
                              _destinationController.text = "123, Luxury Apartments, Bangalore";
                              _searchDestination(_destinationController.text);
                            },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey.shade100),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.history, size: 18, color: Colors.grey.shade600),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Text(
                                      "123, Luxury Apartments, Bangalore", 
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                                      overflow: TextOverflow.ellipsis
                                    )
                                  ),
                                ],
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 8),

                          // Saved Place 2
                          InkWell(
                            onTap: () {
                              _destinationController.text = "Global Tech Park, Outer Ring Road";
                              _searchDestination(_destinationController.text);
                            },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey.shade100),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.history, size: 18, color: Colors.grey.shade600),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Text(
                                      "Global Tech Park, Outer Ring Road", 
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                                      overflow: TextOverflow.ellipsis
                                    )
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),

          if (_showSuggestions && _suggestions.isNotEmpty)
            Positioned(
              top: 220, left: 16, right: 16,
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: _suggestions.length,
                  separatorBuilder: (ctx, i) => const Divider(height: 1),
                  itemBuilder: (ctx, i) {
                    final suggestion = _suggestions[i];
                    return ListTile(
                      leading: const Icon(Icons.location_on_outlined, color: Colors.grey),
                      title: Text(suggestion['display_name'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
                      onTap: () {
                        final double lat = double.tryParse(suggestion['lat']?.toString() ?? '0') ?? 0;
                        final double lon = double.tryParse(suggestion['lon']?.toString() ?? '0') ?? 0;
                        final pos = LatLng(lat, lon);
                        setState(() {
                          if (_isSearchingPickup) {
                            _pickupLatLng = pos;
                            _pickupController.text = suggestion['display_name']?.toString() ?? '';
                          } else {
                            _destinationLatLng = pos;
                            _destinationController.text = suggestion['display_name']?.toString() ?? '';
                            _isLocationEntered = true;
                          }
                          _center = pos;
                          _showSuggestions = false;
                        });
                        try {
                          _mapController.move(pos, 14.0);
                        } catch (e) {
                          debugPrint("Map not ready: $e");
                        }
                        _fetchNearbyCaptains();
                        _fetchFareEstimates();
                      },
                    );
                  },
                ),
              ),
            ),



          if (_isLocationEntered && !_isLoading)
            DraggableScrollableSheet(
              initialChildSize: 0.45,
              minChildSize: 0.2,
              maxChildSize: 0.8,
              builder: (context, scrollController) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white, 
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(35)), 
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 30, 
                        color: Colors.black.withOpacity(0.1),
                        offset: const Offset(0, -10)
                      )
                    ]
                  ),
                  child: Column(
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 16), 
                        width: 50, 
                        height: 6, 
                        decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10))
                      ),
                      Expanded(
                        child: (widget.serviceType == 'acting_driver' || widget.serviceType == 'rental')
                        ? _buildNearbyCaptainsList(scrollController)
                        : _buildRideList(
                              scrollController,
                              title: "Standard Ride",
                              items: [
                                RideOption(
                                  type: "Bike", 
                                  etaOrRating: "2 min", 
                                  price: _fareEstimates != null ? "₹${_fareEstimates!['Bike']['finalFare']}" : "₹45", 
                                  icon: Icons.motorcycle
                                ),
                                RideOption(
                                  type: "Auto", 
                                  etaOrRating: "5 min", 
                                  price: _fareEstimates != null ? "₹${_fareEstimates!['Auto']['finalFare']}" : "₹85", 
                                  icon: Icons.electric_rickshaw
                                ),
                                RideOption(
                                  type: "Cab", 
                                  etaOrRating: "8 min", 
                                  price: _fareEstimates != null ? "₹${_fareEstimates!['Cab Mini']['finalFare']}" : "₹150", 
                                  icon: Icons.local_taxi
                                ),
                              ],
                            ),

                      ),
                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: ElevatedButton(
                          onPressed: (_isLoading || 
                                     (widget.serviceType == 'acting_driver' && _riderCount == 0) || 
                                     (widget.serviceType == 'rental' && _riderCount == 0)) 
                                     ? null : _bookRide,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber, 
                            disabledBackgroundColor: Colors.grey.shade200,
                            elevation: 0,
                            minimumSize: const Size(double.infinity, 60), 
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))
                          ),
                          child: Text(
                            widget.serviceType == 'acting_driver' 
                              ? (_riderCount > 0 ? "Hire Acting Driver" : "No Drivers Available")
                              : (widget.serviceType == 'rental' 
                                  ? (_riderCount > 0 ? "Rent ${widget.vehicleType ?? 'Vehicle'}" : "No Vehicles Available")
                                  : "Book ${_selectedRideType ?? 'Now'}"), 
                            style: const TextStyle(
                              color: Colors.black, 
                              fontSize: 18, 
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8
                            )
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          
          Positioned(
            bottom: (_isLocationEntered && !_isLoading) ? 460 : 100,
            right: 20,
            child: Column(
              children: [
                FloatingActionButton(
                  mini: true,
                  heroTag: "gps_fab",
                  backgroundColor: Colors.white,
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  onPressed: _getCurrentLocation,
                  child: const Icon(Icons.my_location_rounded, color: Colors.black),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNearbyCaptainsList(ScrollController scrollController) {
    if (_nearbyCaptains.isEmpty) {
      return SingleChildScrollView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          height: 300,
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.serviceType == 'rental' ? Icons.search_off_rounded : Icons.person_off_rounded, 
                size: 60, 
                color: Colors.grey
              ),
              const SizedBox(height: 16),
              Text(
                widget.serviceType == 'rental' ? "No Vehicles found nearby" : "No Acting Drivers found nearby", 
                style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)
              ),
              const SizedBox(height: 8),
              TextButton(onPressed: _fetchNearbyCaptains, child: const Text("Refetch")),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      itemCount: _nearbyCaptains.length,
      itemBuilder: (context, index) {
        final driver = _nearbyCaptains[index];
        final bool isRental = widget.serviceType == 'rental';
        
        // Logical Data Mapping
        final String name = driver['name'] ?? 'Partner ${index + 1}';
        final List<dynamic> vehicles = driver['vehicles'] ?? [];
        final Map<String, dynamic> vehicle = vehicles.isNotEmpty ? vehicles[0] : {};
        
        final String vehicleModel = vehicle['model'] ?? 'Premium ${widget.vehicleType ?? 'Vehicle'}';
        final String plateNumber = vehicle['plateNumber'] ?? 'AVAILABLE';
        final String rating = driver['rating']?.toStringAsFixed(1) ?? '5.0';
        final String? profileImage = driver['profileImage'];
        
        // Price Calculation Logic
        final String basePrice = isRental ? "₹500" : "₹150";
        final String price = isRental ? "$basePrice/day" : "₹${150 + (index * 25)}"; 
        
        final bool isSelected = _selectedRideType == (isRental ? vehicleModel : name);

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: 15),
          decoration: BoxDecoration(
            color: isSelected ? Colors.amber.withOpacity(0.08) : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected ? Colors.amber.shade700 : Colors.grey.shade100,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isSelected ? 0.08 : 0.03),
                blurRadius: 15,
                offset: const Offset(0, 5)
              )
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: isSelected ? Colors.amber : Colors.grey.shade200, width: 2),
              ),
              child: CircleAvatar(
                radius: 30,
                backgroundColor: Colors.grey.shade100,
                backgroundImage: profileImage != null ? NetworkImage(profileImage) : null,
                child: profileImage == null 
                  ? Icon(isRental ? Icons.directions_car : Icons.person, color: Colors.grey.shade600) 
                  : null,
              ),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    isRental ? vehicleModel : name, 
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.black)
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                      const SizedBox(width: 4),
                      Text(rating, style: TextStyle(color: Colors.amber.shade900, fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                if (isRental)
                   Container(
                     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                     decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(6)),
                     child: Text(plateNumber, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
                   )
                else
                   Text(
                     "Professional ${widget.vehicleType ?? 'Driver'}",
                     style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.w500),
                   ),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  price, 
                  style: TextStyle(
                    fontWeight: FontWeight.w900, 
                    fontSize: 18, 
                    color: isSelected ? Colors.amber.shade900 : Colors.black
                  )
                ),
                Text(
                  isRental ? "per day" : "est. total", 
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 11, fontWeight: FontWeight.bold)
                ),
              ],
            ),
            onTap: () {
              setState(() {
                _selectedRideType = isRental ? vehicleModel : name;
                _selectedPrice = price;
              });
              _showCaptainProfile(driver, price);
            },
          ),
        );
      },
    );
  }



  Widget _initialPlaceItem(IconData icon, String title, String sub) {
    return GestureDetector(
      onTap: () {
        _destinationController.text = sub;
        _searchDestination(sub);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4)
            )
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10), 
              decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(12)), 
              child: Icon(icon, color: Colors.black, size: 22)
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, 
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.black87)), 
                  const SizedBox(height: 2),
                  Text(sub, style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)
                ]
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey.shade300),
          ],
        ),
      ),
    );
  }

  Widget _buildRideList(ScrollController scrollController, {required String title, required List<RideOption> items}) {
    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return RideOptionCard(
          type: item.type,
          etaOrRating: item.etaOrRating,
          price: item.price,
          icon: item.icon,
          isSelected: _selectedRideType == item.type,
          onTap: () {
            setState(() {
              _selectedRideType = item.type;
              _selectedPrice = item.price;
            });
          },
        );
      },
    );
  }
}
