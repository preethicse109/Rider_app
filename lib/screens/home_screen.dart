
import 'package:flutter/material.dart';
import 'package:rider_app/models/ride_option.dart';
import 'package:rider_app/widgets/location_input.dart';
import 'package:rider_app/widgets/ride_option_card.dart';



class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Map Background (Placeholder)
          Container(
            color: Colors.grey[200],
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.map, size: 100, color: Colors.grey),
                  Text("Map Area", style: TextStyle(color: Colors.grey, fontSize: 24)),
                ],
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
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  // From / To Inputs
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        LocationInput(icon: Icons.my_location, hint: "Current Location", isFrom: true),
                        Divider(height: 1, thickness: 1),
                        LocationInput(icon: Icons.location_on, hint: "Where are you going?", isFrom: false),
                      ],
                    ),
                  ),
                  
                  // Custom Tab Bar
                  TabBar(
                    controller: _tabController,
                    labelColor: Colors.black,
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: Colors.amber,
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

          // 3. Bottom Sheet for Ride Options
          DraggableScrollableSheet(
            initialChildSize: 0.3,
            minChildSize: 0.2,
            maxChildSize: 0.6,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black12)],
                ),
                child: Column(
                  children: [
                    // Handle bar
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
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

  Widget _buildRideList(ScrollController scrollController, {required String title, required String description, required List<RideOption> items}) {
    // Note: We use the scrollController here to enable drag-to-expand behavior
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
          ),
          child: const Text("Book Now", style: TextStyle(color: Colors.black, fontSize: 18)),
        ),
      ],
    );
  }
}
