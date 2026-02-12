import 'package:http/http.dart' as http;
import 'dart:convert';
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

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final MapController _mapController = MapController();
  final TextEditingController _pickupController = TextEditingController(text: "Current Location");
  final TextEditingController _destinationController = TextEditingController();
  List<Marker> _markers = [];
  int _riderCount = 0;
  LatLng _center = const LatLng(12.9716, 77.5946); 
  LatLng? _currentLocation;
  bool _isLocationEntered = false;
  bool _isLoading = false;
  
  String? _selectedRideType;
  String? _selectedPrice;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    
    _getCurrentLocation();

    if (widget.initialDestination != null && widget.initialDestination!.isNotEmpty) {
      _destinationController.text = widget.initialDestination!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _searchRiders(widget.initialDestination!);
      });
    }
  }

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
        _center = currentLatLng;
        _isLocationEntered = true;
      });
      _mapController.move(_center, 14.0);
      _generateRandomRiders(_center);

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
    } catch (e) {
      debugPrint("Error getting location: $e");
    }
  }

  void _generateRandomRiders(LatLng center) {
    final random = Random();
    List<Marker> newMarkers = [];
    int count = 5 + random.nextInt(6);
    for (int i = 0; i < count; i++) {
      double lat = center.latitude + (random.nextDouble() - 0.5) * 0.02;
      double lng = center.longitude + (random.nextDouble() - 0.5) * 0.02;
      newMarkers.add(
        Marker(
          point: LatLng(lat, lng),
          width: 40,
          height: 40,
          child: const Icon(Icons.directions_car, color: Colors.black, size: 30),
        ),
      );
    }
    setState(() {
      _markers = newMarkers;
      _riderCount = count;
    });
  }

  Future<void> _searchRiders(String query) async {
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
           final newCenter = LatLng(lat, lon);
           if (_isLocationEntered) {
              _mapController.move(newCenter, 14.0);
           }
           setState(() {
             _center = newCenter;
             _isLocationEntered = true;
           });
           _generateRandomRiders(newCenter);
         }
       }
     } catch (e) {
       debugPrint("Error searching: $e");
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
        _currentLocation?.latitude ?? 12.9716, 
        _currentLocation?.longitude ?? 77.5946,
        _center.latitude,
        _center.longitude
      );
      final int durationMin = (distanceKm * 2.5).round() + 5; // Simple estimate: 2.5 min/km + 5 min buffer

      final rideData = {
        'rider': riderId,
        'pickupLocation': {
          'address': _pickupController.text,
          'latitude': _currentLocation?.latitude ?? 12.9716, 
          'longitude': _currentLocation?.longitude ?? 77.5946,
        },
        'destinationLocation': {
          'address': _destinationController.text,
          'latitude': _center.latitude,
          'longitude': _center.longitude,
        },
        'fare': fare,
        'distance': "${distanceKm.toStringAsFixed(1)} km",
        'duration': "$durationMin min",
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
    _tabController.dispose();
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
          if (_isLocationEntered)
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
              top: 350, left: 20, right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(20)),
                child: Text("$_riderCount Riders Nearby", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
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
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        LocationInput(
                          icon: Icons.my_location, 
                          hint: "Current Location", 
                          isFrom: true,
                          controller: _pickupController,
                        ),
                        const Divider(height: 20, thickness: 1),
                        LocationInput(
                          icon: Icons.location_on, 
                          hint: "Where are you going?",
                          isFrom: false,
                          controller: _destinationController,
                          onSubmitted: (val) => _searchRiders(val),
                        ),
                      ],
                    ),
                  ),
                  if (_isLocationEntered && !_isLoading)
                    TabBar(
                      controller: _tabController,
                      labelColor: Colors.black,
                      unselectedLabelColor: Colors.grey,
                      indicatorColor: Colors.amber,
                      dividerColor: Colors.transparent,
                      tabs: const [Tab(text: "Normal"), Tab(text: "Shared"), Tab(text: "Temp"), Tab(text: "Rental")],
                    ),
                ],
              ),
            ),
          ),

          if (!_isLocationEntered && !_isLoading)
            Positioned(
              top: 320, left: 30, right: 30,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("SAVED PLACES", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.0)),
                  const SizedBox(height: 20),
                  _initialPlaceItem(Icons.home_rounded, "Home", "123, Luxury Apartments, Bangalore"),
                  _initialPlaceItem(Icons.work_rounded, "Office", "Global Tech Park, Outer Ring Road"),
                ],
              ),
            ),

          if (_isLocationEntered && !_isLoading)
            DraggableScrollableSheet(
              initialChildSize: 0.35,
              minChildSize: 0.2,
              maxChildSize: 0.7,
              builder: (context, scrollController) {
                return Container(
                  decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30)), boxShadow: [BoxShadow(blurRadius: 20, color: Colors.black12)]),
                  child: Column(
                    children: [
                      Container(margin: const EdgeInsets.symmetric(vertical: 12), width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10))),
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildRideList(
                              scrollController,
                              title: "Normal Ride",
                              items: const [
                                RideOption(type: "Bike", etaOrRating: "2 min", price: "₹45", icon: Icons.motorcycle),
                                RideOption(type: "Auto", etaOrRating: "5 min", price: "₹85", icon: Icons.electric_rickshaw),
                                RideOption(type: "Cab", etaOrRating: "8 min", price: "₹150", icon: Icons.local_taxi),
                              ],
                            ),
                            _buildRideList(
                              scrollController,
                              title: "Shared Ride",
                              items: const [
                                RideOption(type: "Bike Pool", etaOrRating: "1 seat", price: "₹25", icon: Icons.motorcycle),
                                RideOption(type: "Cab Pool", etaOrRating: "2 seats", price: "₹60", icon: Icons.local_taxi),
                              ],
                            ),
                            _buildRideList(
                              scrollController,
                              title: "Temp Drivers",
                              items: const [
                                RideOption(type: "Car Driver", etaOrRating: "4.8 ★", price: "₹300", icon: Icons.person),
                              ],
                            ),
                            _buildRideList(
                              scrollController,
                              title: "Rentals",
                              items: const [
                                RideOption(type: "Swift Dzire", etaOrRating: "Available", price: "₹1200", icon: Icons.directions_car),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: ElevatedButton(
                          onPressed: _bookRide,
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, minimumSize: const Size(double.infinity, 55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                          child: Text("Book ${_selectedRideType ?? 'Now'}", style: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _initialPlaceItem(IconData icon, String title, String sub) {
    return GestureDetector(
      onTap: () {
        _destinationController.text = sub;
        _searchRiders(sub);
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Row(
          children: [
            Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: Colors.blueGrey, size: 22)),
            const SizedBox(width: 15),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)), Text(sub, style: const TextStyle(color: Colors.grey, fontSize: 13), overflow: TextOverflow.ellipsis)]),
            ),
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
