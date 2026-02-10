import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:rider_app/models/ride_option.dart';
import 'package:rider_app/widgets/location_input.dart';
import 'package:rider_app/widgets/ride_option_card.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:math';

class HomeScreen extends StatefulWidget {
  final String? initialDestination;
  const HomeScreen({super.key, this.initialDestination});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final MapController _mapController = MapController();
  final TextEditingController _destinationController = TextEditingController();
  List<Marker> _markers = [];
  int _riderCount = 0;
  LatLng _center = const LatLng(12.9716, 77.5946); // Default: Bangalore
  bool _isLocationEntered = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    
    if (widget.initialDestination != null && widget.initialDestination!.isNotEmpty) {
      _destinationController.text = widget.initialDestination!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _searchRiders(widget.initialDestination!);
      });
    }
  }

  void _generateRandomRiders(LatLng center) {
    final random = Random();
    List<Marker> newMarkers = [];
    
    // Generate 5-10 random riders around center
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

     setState(() {
       _isLoading = true;
     });

     try {
       // Geocoding using Nominatim (OpenStreetMap)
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
           
           ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(content: Text("Found $_riderCount riders near $query!"))
           );
         } else {
             ScaffoldMessenger.of(context).showSnackBar(
               const SnackBar(content: Text("Location not found. Please try again."))
             );
         }
       } else {
          throw Exception("Failed to load location");
       }
     } catch (e) {
       ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text("Error: ${e.toString()}"))
       );
     } finally {
       setState(() {
         _isLoading = false;
       });
     }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. Map Layer (Conditional)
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
            // Clean Initial Entry
            Container(color: Colors.white),

          // Loading Indicator
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(color: Colors.amber),
            ),
          
          // Rider Count Overlay (Conditional)
          if (_isLocationEntered && !_isLoading && _riderCount > 0)     
            Positioned(
              top: 350, 
              left: 20, 
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "$_riderCount Riders Nearby",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

          // Back Button
          Positioned(
            top: 50,
            left: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // 2. Top Floating Card (From/To & Tabs)
          Positioned(
            top: 110,
            left: 16,
            right: 16,
            child: Card(
              elevation: _isLocationEntered ? 4 : 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Column(
                children: [
                  // From / To Inputs
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        LocationInput(
                          icon: Icons.my_location, 
                          hint: "Current Location", 
                          isFrom: true,
                          onSubmitted: (val) => _searchRiders(val),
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
                  
                  // Custom Tab Bar (Only show when map is visible)
                  if (_isLocationEntered && !_isLoading)
                    TabBar(
                      controller: _tabController,
                      labelColor: Colors.black,
                      unselectedLabelColor: Colors.grey,
                      indicatorColor: Colors.amber,
                      dividerColor: Colors.transparent,
                      tabs: const [
                        Tab(text: "Normal"),
                        Tab(text: "Shared"),
                        Tab(text: "Temp"),
                        Tab(text: "Rental"),
                      ],
                    ),
                ],
              ),
            ),
          ),

          // 3. Initial Entry Help (Conditional)
          if (!_isLocationEntered && !_isLoading)
            Positioned(
              top: 320,
              left: 30,
              right: 30,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("SAVED PLACES", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.0)),
                  const SizedBox(height: 20),
                  _initialPlaceItem(Icons.home_rounded, "Home", "123, Luxury Apartments, Bangalore"),
                  _initialPlaceItem(Icons.work_rounded, "Office", "Global Tech Park, Outer Ring Road"),
                  _initialPlaceItem(Icons.history_rounded, "Recent Search", "Bengaluru International Airport"),
                ],
              ),
            ),

          // 4. Bottom Sheet for Ride Options (Conditional)
          if (_isLocationEntered && !_isLoading)
            DraggableScrollableSheet(
              initialChildSize: 0.3,
              minChildSize: 0.2,
              maxChildSize: 0.6,
              builder: (context, scrollController) {
                return Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                    boxShadow: [BoxShadow(blurRadius: 20, color: Colors.black12)],
                  ),
                  child: Column(
                    children: [
                      // Handle bar
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 12),
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildRideList(
                              scrollController,
                              title: "Normal Ride",
                              description: "Nearby Available Taxis",
                              items: const [
                                RideOption(type: "Bike", etaOrRating: "2 min", price: "₹45", icon: Icons.motorcycle),
                                RideOption(type: "Auto", etaOrRating: "5 min", price: "₹85", icon: Icons.electric_rickshaw),
                                RideOption(type: "Cab", etaOrRating: "8 min", price: "₹150", icon: Icons.local_taxi),
                              ],
                            ),
                            _buildRideList(
                              scrollController,
                              title: "Shared Ride",
                              description: "Carpool with others",
                              items: const [
                                RideOption(type: "Bike Pool", etaOrRating: "1 seat left", price: "₹25", icon: Icons.motorcycle),
                                RideOption(type: "Cab Pool", etaOrRating: "2 seats left", price: "₹60", icon: Icons.local_taxi),
                              ],
                            ),
                            _buildRideList(
                              scrollController,
                              title: "Temp Drivers",
                              description: "Hire a driver for your vehicle",
                              items: const [
                                RideOption(type: "Car Driver", etaOrRating: "4.8 ★", price: "₹300/hr", icon: Icons.person),
                                RideOption(type: "Truck Driver", etaOrRating: "4.5 ★", price: "₹500/hr", icon: Icons.local_shipping),
                              ],
                            ),
                            _buildRideList(
                              scrollController,
                              title: "Rental Cars",
                              description: "Self Drive or With Driver",
                              items: const [
                                RideOption(type: "Swift Dzire", etaOrRating: "Available", price: "₹1200/day", icon: Icons.directions_car),
                                RideOption(type: "Innova", etaOrRating: "Available", price: "₹2500/day", icon: Icons.directions_car_filled),
                              ],
                            ),
                          ],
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
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: Colors.blueGrey, size: 22),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  Text(sub, style: const TextStyle(color: Colors.grey, fontSize: 13), overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRideList(ScrollController scrollController, {required String title, required String description, required List<RideOption> items}) {
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(description, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 10),
        ...items.map((item) => RideOptionCard(
          type: item.type,
          etaOrRating: item.etaOrRating,
          price: item.price,
          icon: item.icon,
        )),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber, 
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          child: const Text("Book Now", style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

