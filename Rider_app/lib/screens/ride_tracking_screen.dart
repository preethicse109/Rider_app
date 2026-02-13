
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/api_service.dart';

class RideTrackingScreen extends StatefulWidget {
  final String rideId;
  final Map<String, dynamic>? initialRideData;

  const RideTrackingScreen({super.key, required this.rideId, this.initialRideData});
  @override
  State<RideTrackingScreen> createState() => _RideTrackingScreenState();
}

class _RideTrackingScreenState extends State<RideTrackingScreen> {
  Map<String, dynamic>? _rideData;
  Timer? _pollTimer;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _rideData = widget.initialRideData;
    _startPolling();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  void _startPolling() {
    _fetchRideStatus(); // Initial fetch
    _pollTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      _fetchRideStatus();
    });
  }

  Future<void> _fetchRideStatus() async {
    try {
      final ride = await ApiService.getRide(widget.rideId);
      if (mounted) {
        final oldStatus = _rideData?['status'];
        setState(() {
          _rideData = ride;
          _isLoading = false;
        });

        if (ride['status'] == 'completed' && oldStatus != 'completed') {
          _showReviewDialog();
        }
      }
    } catch (e) {
      debugPrint("Error fetching ride status: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _rideData == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final status = _rideData?['status'] ?? 'requested';
    final captain = _rideData?['captain'];
    final vehicle = captain?['vehicleInfo'];
    
    // Extract locations
    // Parse GeoJSON or old format
    final pickup = _getLatLng(_rideData?['pickupLocation']);
    final dest = _getLatLng(_rideData?['destinationLocation']);
    final captainLoc = _getLatLng(captain?['location']); 

    // Use captain location if available, else pickup, else fallback
    final driverLoc = captainLoc ?? pickup ?? const LatLng(12.9716, 77.5946); 

    String statusText = "Looking for nearby captains...";
    String statusSubtext = "Please wait";
    Color statusColor = Colors.orange;

    if (status == 'accepted') {
      statusText = "Captain is on the way";
      statusSubtext = "Arriving soon";
      statusColor = Colors.blue;
    } else if (status == 'arrived') {
      statusText = "Captain has arrived";
      statusSubtext = "Meet at pickup point";
      statusColor = Colors.green;
    } else if (status == 'on_trip') {
      statusText = "Ride in Progress";
      statusSubtext = "Heading to destination";
      statusColor = Colors.blueAccent;
    } else if (status == 'completed') {
      statusText = "Ride Completed";
      statusSubtext = "Thank you for riding!";
      statusColor = Colors.green;
    }

    return Scaffold(
      body: Stack(
        children: [
          // 1. Live Map
          FlutterMap(
            options: MapOptions(
              initialCenter: driverLoc,
              initialZoom: 15.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.rider_app',
              ),
              MarkerLayer(
                markers: [
                  if (captainLoc != null)
                    Marker(
                      point: captainLoc,
                      width: 50,
                      height: 50,
                      child: const Icon(Icons.directions_car, color: Colors.blue, size: 40),
                    ),
                  if (pickup != null)
                    Marker(
                      point: pickup,
                      width: 50,
                      height: 50,
                      child: const Icon(Icons.location_on, color: Colors.green, size: 40),
                    ),
                  if (dest != null)
                    Marker(
                      point: dest,
                      width: 50,
                      height: 50,
                      child: const Icon(Icons.flag, color: Colors.red, size: 40),
                    ),
                ],
              ),
            ],
          ),

          // 2. Back button
          Positioned(
            top: 50,
            left: 20,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // 3. Driver Info Bottom Sheet
          if (status != 'requested' && captain != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                padding: const EdgeInsets.all(25),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Status Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(statusText, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: statusColor)),
                            Text(statusSubtext, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)),
                          child: const Row(
                            children: [
                              Icon(Icons.shield_rounded, color: Colors.green, size: 16),
                              SizedBox(width: 5),
                              Text("Safe Ride", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (status == 'accepted' || status == 'arrived')
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                        decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(10)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text("OTP: ", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                            Text(_rideData?['otp'] ?? '----', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.blue, letterSpacing: 2)),
                          ],
                        ),
                      ),
                    const Divider(height: 40, thickness: 1),

                    // Driver details
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: const Color(0xFFF8F9FA),
                          backgroundImage: captain['profileImage'] != null ? NetworkImage(captain['profileImage']) : null,
                          child: captain['profileImage'] == null ? const Icon(Icons.person, size: 35, color: Colors.grey) : null,
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(captain['name'] ?? "Driver", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                              Row(
                                children: [
                                  const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                                  Text(
                                    (captain['numberOfReviews'] ?? 0) > 0 
                                      ? " ${captain['rating'] ?? '5.0'} (${captain['numberOfReviews']})"
                                      : " New", 
                                    style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)
                                  ),
                                  const SizedBox(width: 8),
                                  Text("• ${captain['totalTrips'] ?? '0'} trips", style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                                ],
                              ),
                              Text("${vehicle?['model'] ?? ''} • ${vehicle?['plateNumber'] ?? ''}", style: const TextStyle(color: Colors.grey, fontSize: 13)),
                            ],
                          ),
                        ),
                        _callButton(Icons.message_rounded, Colors.blue),
                        const SizedBox(width: 10),
                        _callButton(Icons.call_rounded, Colors.green),
                      ],
                    ),
                    
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            )
          else
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    const LinearProgressIndicator(), 
                    const SizedBox(height: 20),
                    Text(statusText, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: statusColor)),
                    const SizedBox(height: 10),
                    const Text("Connecting you with nearby captains...", style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _callButton(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
      child: Icon(icon, color: color, size: 20),
    );
  }
  
  LatLng? _getLatLng(dynamic locationData) {
    if (locationData == null || locationData is! Map) return null;
    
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
    
    return null;
  }

  void _showReviewDialog() {
    double selectedRating = 5.0;
    final reviewController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Center(child: Text("How was your trip?", style: TextStyle(fontWeight: FontWeight.bold))),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
               const Text("Rate your experience with the captain"),
               const SizedBox(height: 20),
               Row(
                 mainAxisAlignment: MainAxisAlignment.center,
                 children: List.generate(5, (index) {
                   return IconButton(
                     icon: Icon(
                       Icons.star, 
                       color: index < selectedRating ? Colors.amber : Colors.grey[300], 
                       size: 40
                     ),
                     onPressed: () {
                        setDialogState(() {
                          selectedRating = index + 1.0;
                        });
                     },
                   );
                 }),
               ),
               const SizedBox(height: 20),
               TextField(
                 controller: reviewController,
                 decoration: const InputDecoration(
                   hintText: "Write a review (optional)",
                   border: OutlineInputBorder(),
                 ),
                 maxLines: 3,
               ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                 // Update ride with rating and review
                 await ApiService.updateRide(widget.rideId, {
                    'rating': selectedRating,
                    'review': reviewController.text,
                 });
                 if (context.mounted) {
                   Navigator.pop(ctx);
                   Navigator.pop(context); // Exit tracking screen
                 }
              },
              child: const Text("SUBMIT", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
            )
          ],
        ),
      )
    );
  }
}
