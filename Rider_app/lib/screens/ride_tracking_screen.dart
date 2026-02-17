import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import '../services/api_service.dart';

class RideTrackingScreen extends StatefulWidget {
  final String rideId;
  final Map<String, dynamic>? initialRideData;

  const RideTrackingScreen({super.key, required this.rideId, this.initialRideData});

  @override
  State<RideTrackingScreen> createState() => _RideTrackingScreenState();
}

class _RideTrackingScreenState extends State<RideTrackingScreen> with TickerProviderStateMixin {
  Map<String, dynamic>? _rideData;
  Timer? _pollTimer;
  bool _isLoading = true;
  List<LatLng> _routePoints = [];
  bool _isRouteFetching = false;
  String _lastStatus = '';
  
  // Navigation & Network State
  final MapController _mapController = MapController();
  String _mapUrlTemplate = 'https://mt1.google.com/vt/lyrs=m,traffic&x={x}&y={y}&z={z}';
  bool _isNetworkLagging = false;
  Timer? _networkCheckTimer;
  bool _isFollowingCaptain = true;
  bool _isStatusUpdating = false;

  // Animation controllers
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _rideData = widget.initialRideData;
    
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _pulseAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );

    _startNetworkMonitoring();
    _startPolling();
  }

  void _startNetworkMonitoring() {
    _networkCheckTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      _checkNetworkQuality();
    });
    _checkNetworkQuality();
  }

  Future<void> _checkNetworkQuality() async {
    const googleUrl = 'https://mt1.google.com/vt/lyrs=m&x=0&y=0&z=0';
    try {
      final stopwatch = Stopwatch()..start();
      final response = await http.get(Uri.parse(googleUrl)).timeout(const Duration(seconds: 3));
      stopwatch.stop();

      if (response.statusCode == 200 && stopwatch.elapsedMilliseconds < 2000) {
        if (mounted && _isNetworkLagging) {
          setState(() {
            _isNetworkLagging = false;
            _mapUrlTemplate = 'https://mt1.google.com/vt/lyrs=m,traffic&x={x}&y={y}&z={z}';
          });
        }
      } else {
        throw Exception("Slow");
      }
    } catch (e) {
      if (mounted && !_isNetworkLagging) {
        setState(() {
          _isNetworkLagging = true;
          _mapUrlTemplate = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
        });
      }
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _networkCheckTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _startPolling() {
    _fetchRideStatus(); 
    _pollTimer = Timer.periodic(const Duration(milliseconds: 800), (timer) {
      _fetchRideStatus();
    });
  }
  Future<void> _fetchRideStatus() async {
    if (_isStatusUpdating) return;
    _isStatusUpdating = true;
    try {
      final ride = await ApiService.getRide(widget.rideId);
      if (!mounted) return;

      final oldStatus = _rideData?['status'];
      final newStatus = ride['status'];

      // Optimistic UI/Fast reflection: update state only if changed
      if (newStatus != oldStatus || ride['captain']?['location'] != _rideData?['captain']?['location']) {
        setState(() {
          _rideData = ride;
          _isLoading = false;
        });
      }

      // Handle Route Updates
      final captain = ride['captain'];
      final captainLoc = _getLatLng(captain?['location']);
      final pickup = _getLatLng(ride['pickupLocation']);
      final dest = _getLatLng(ride['destinationLocation']);

      // Instant camera follow if active
      if (captainLoc != null && _isFollowingCaptain) {
        _animatedMapMove(captainLoc, 16.5, 0);
      }

      // Only fetch route if status changed or moved significantly (> 15m)
      if (newStatus != _lastStatus || (captainLoc != null && distMoved(captainLoc) > 15)) {
        if ((newStatus == 'accepted' || newStatus == 'arrived') && captainLoc != null && pickup != null) {
          _fetchRoute(captainLoc, pickup);
        } else if (newStatus == 'on_trip' && captainLoc != null && dest != null) {
          _fetchRoute(captainLoc, dest);
        }
        _lastStatus = newStatus ?? '';
      }

      if (newStatus == 'completed') {
        _pollTimer?.cancel();
        if (oldStatus != 'completed') {
          _showReviewDialog();
        }
      }
    } catch (e) {
      debugPrint("Error fetching ride status: $e");
    } finally {
      _isStatusUpdating = false;
    }
  }

  LatLng? _lastCaptainPos;
  double distMoved(LatLng current) {
    if (_lastCaptainPos == null) {
      _lastCaptainPos = current;
      return 999.0;
    }
    double d = Geolocator.distanceBetween(_lastCaptainPos!.latitude, _lastCaptainPos!.longitude, current.latitude, current.longitude);
    if (d > 10) _lastCaptainPos = current;
    return d;
  }

  Future<void> _fetchRoute(LatLng start, LatLng end) async {
    if (_isRouteFetching) return;
    _isRouteFetching = true;
    
    try {
      final coords = await ApiService.getRoute(start.latitude, start.longitude, end.latitude, end.longitude);
      if (coords != null && mounted) {
        setState(() {
          _routePoints = coords.map((c) => LatLng(c[1].toDouble(), c[0].toDouble())).toList();
        });
      }
    } finally {
      _isRouteFetching = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _rideData == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: Colors.amber)));
    }

    final status = _rideData?['status'] ?? 'requested';
    final captain = _rideData?['captain'];
    final vehicle = captain?['vehicleInfo'];
    
    final pickup = _getLatLng(_rideData?['pickupLocation']);
    final dest = _getLatLng(_rideData?['destinationLocation']);
    final captainLoc = _getLatLng(captain?['location']); 

    LatLng center = pickup ?? const LatLng(12.9716, 77.5946);
    if (status == 'accepted' && captainLoc != null && pickup != null) {
      center = LatLng(
        (captainLoc.latitude + pickup.latitude) / 2,
        (captainLoc.longitude + pickup.longitude) / 2,
      );
    } else if (status == 'on_trip' && captainLoc != null) {
       center = captainLoc;
    }

    return Scaffold(
      body: Stack(
        children: [
          // 1. Live Map
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: status == 'requested' ? 15.5 : 14.5,
              interactionOptions: const InteractionOptions(flags: InteractiveFlag.all),
              onPositionChanged: (pos, hasGesture) {
                if (hasGesture && _isFollowingCaptain) {
                  setState(() => _isFollowingCaptain = false);
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: _mapUrlTemplate,
                userAgentPackageName: 'com.example.rider_app',
              ),
              PolylineLayer(
                polylines: [
                  // Outer casing
                  Polyline(
                    points: _routePoints,
                    strokeWidth: 8.0,
                    color: Colors.white,
                  ),
                  // Inner route
                  Polyline(
                    points: _routePoints,
                    strokeWidth: 6.0,
                    color: const Color(0xFF0D1B2A), // Dark Indigo
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  if (captainLoc != null)
                    Marker(
                      point: captainLoc,
                      width: 60,
                      height: 60,
                      child: _buildCustomMarker(Icons.directions_car_filled, Colors.black, Colors.white),
                    ),
                  if (pickup != null)
                    Marker(
                      point: pickup,
                      width: 50,
                      height: 50,
                      child: _buildCustomMarker(Icons.my_location, Colors.green, Colors.white),
                    ),
                  if (dest != null)
                    Marker(
                      point: dest,
                      width: 50,
                      height: 50,
                      child: _buildCustomMarker(Icons.location_on, Colors.red, Colors.white),
                    ),
                ],
              ),
            ],
          ),

          // 2. Back Button & Recenter
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Material(
                  elevation: 8,
                  shadowColor: Colors.black26,
                  shape: const CircleBorder(),
                  color: Colors.white,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                if (!_isFollowingCaptain && status != 'requested')
                  Material(
                    elevation: 8,
                    shadowColor: Colors.black26,
                    borderRadius: BorderRadius.circular(30),
                    color: Colors.amber,
                    child: InkWell(
                      onTap: () {
                        setState(() => _isFollowingCaptain = true);
                        if (captainLoc != null) {
                          _animatedMapMove(captainLoc, 16.5, 0);
                        }
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Row(
                          children: [
                            Icon(Icons.navigation, size: 18, color: Colors.black),
                            SizedBox(width: 8),
                            Text("RECENTER", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // 3. UI Overlay
          if (status == 'requested')
            _buildSearchingUI()
          else
            _buildTripUI(status, captain, vehicle, _rideData?['otp']),
        ],
      ),
    );
  }

  Widget _buildCustomMarker(IconData icon, Color color, Color bg) {
    return Container(
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))],
        border: Border.all(color: color, width: 2),
      ),
      padding: const EdgeInsets.all(6),
      child: Icon(icon, color: color, size: 28),
    );
  }

  Widget _buildSearchingUI() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 5)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 120,
              width: 120,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Container(
                        width: 120 * _pulseAnimation.value,
                        height: 120 * _pulseAnimation.value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.amber.withOpacity(0.3 * (1 - _pulseAnimation.value)),
                        ),
                      );
                    },
                  ),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade400,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Colors.amber.withOpacity(0.4), blurRadius: 15, spreadRadius: 2)],
                    ),
                    child: const Icon(Icons.search_rounded, color: Colors.black, size: 40),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "Finding your Captain",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5),
            ),
            const SizedBox(height: 8),
            Text(
              "Connecting you to nearby drivers...",
              style: TextStyle(color: Colors.grey[600], fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 30),
            Container(
              width: double.infinity,
              height: 4,
              decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(2)),
              child: const LinearProgressIndicator(color: Colors.black, backgroundColor: Colors.transparent),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: Colors.red.shade200),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  backgroundColor: Colors.red.shade50,
                ),
                child: Text("Cancel Request", style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTripUI(String status, Map<String, dynamic>? captain, Map<String, dynamic>? vehicle, String? otp) {
    // Status Logic
    String title = "On the way";
    String subtitle = "Arriving in 2 mins";
    Color statusColor = Colors.black;
    LinearGradient bgGradient = LinearGradient(colors: [Colors.white, Colors.white]);

    if (status == 'accepted') {
       title = "Captain Accepted";
       subtitle = "Your ride is confirmed";
    } else if (status == 'arrived') {
       title = "Captain Arrived";
       subtitle = "Waiting at pickup location";
       statusColor = Colors.green;
    } else if (status == 'on_trip') {
       title = "Ride in Progress";
       subtitle = "Reaching destination soon";
       statusColor = Colors.blue;
    } else if (status == 'completed') {
       title = "Ride Completed";
       subtitle = "We hope you had a safe journey";
       statusColor = Colors.green;
    }

    return DraggableScrollableSheet(
      initialChildSize: 0.45,
      minChildSize: 0.4,
      maxChildSize: 0.6,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 25, offset: const Offset(0, -5))],
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 20),
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                
                // 1. Status & OTP Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: statusColor)),
                          const SizedBox(height: 4),
                          Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 13, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      if (status == 'accepted' || status == 'arrived')
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.amber.withOpacity(0.5)),
                          ),
                          child: Column(
                            children: [
                              Text("OTP", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.amber[900])),
                              Text(otp ?? '---', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                const Divider(thickness: 1, height: 1),
                
                // 2. Captain Profile Header
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.amber, width: 2),
                        ),
                        child: CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.grey[200],
                          backgroundImage: captain?['profileImage'] != null ? NetworkImage(captain!['profileImage']) : null,
                          child: captain?['profileImage'] == null ? Icon(Icons.person, size: 35, color: Colors.grey[400]) : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(captain?['name'] ?? "Captain", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(4)),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.star, size: 14, color: Colors.green),
                                      const SizedBox(width: 4),
                                      Text(captain?['rating']?.toStringAsFixed(1) ?? "5.0", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.green)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text("${captain?['totalTrips'] ?? '120'} Trips", style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Quick Actions
                      Row(
                        children: [
                          _actionButton(Icons.call, () => _launchCall(captain?['phone'] ?? '')),
                          const SizedBox(width: 12),
                          _actionButton(Icons.message, () => _launchSms(captain?['phone'] ?? '')),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // 3. Vehicle Info
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.directions_car_filled_rounded, size: 32, color: Colors.grey[800]),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(vehicle?['model'] ?? "Vehicle Model", style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                          Text(vehicle?['plateNumber'] ?? "NO PLATE", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey[600], letterSpacing: 0.5)),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                
                // 4. Trip Timeline Logic (Simplified visual)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                       _timelineRow(Icons.my_location, "Pickup", _rideData?['pickupLocation']?['address'] ?? "Current Location", true),
                       Container(
                         margin: const EdgeInsets.only(left: 11),
                         height: 20,
                         decoration: BoxDecoration(
                           border: Border(left: BorderSide(color: Colors.grey.shade300, width: 2))
                         ),
                       ),
                       _timelineRow(Icons.location_on, "Drop", _rideData?['destinationLocation']?['address'] ?? "Destination", false),
                    ],
                  ),
                ),

                const SizedBox(height: 30),
                
                // 5. Safety Banner
                Container(
                  color: Colors.blue[50],
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.security_rounded, color: Colors.blue[800], size: 20),
                      const SizedBox(width: 10),
                      Text("Emergency Safety Toolkit", style: TextStyle(color: Colors.blue[900], fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _actionButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 45,
        width: 45,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade300),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
        ),
        child: Icon(icon, color: Colors.black87, size: 22),
      ),
    );
  }
  
  Widget _timelineRow(IconData icon, String label, String address, bool isPickup) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
         Icon(icon, color: isPickup ? Colors.green : Colors.red, size: 24),
         const SizedBox(width: 16),
         Expanded(
           child: Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               Text(label.toUpperCase(), style: TextStyle(color: Colors.grey[500], fontSize: 11, fontWeight: FontWeight.bold)),
               const SizedBox(height: 2),
               Text(address, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis),
             ],
           ),
         )
      ],
    );
  }

  LatLng? _getLatLng(dynamic locationData) {
    if (locationData == null || locationData is! Map) return null;
    
    // GeoJSON
    if (locationData['coordinates'] is List && (locationData['coordinates'] as List).length >= 2) {
       final coords = locationData['coordinates'] as List;
       final lon = coords[0];
       final lat = coords[1];
       if (lon != null && lat != null) {
         return LatLng((lat as num).toDouble(), (lon as num).toDouble());
       }
    }
    
    // Legacy
    if (locationData['latitude'] != null && locationData['longitude'] != null) {
      return LatLng(
        (locationData['latitude'] as num).toDouble(), 
        (locationData['longitude'] as num).toDouble()
      );
    }
    return null;
  }

  Future<void> _launchCall(String phone) async {
    final Uri url = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      debugPrint('Could not launch call to $phone');
    }
  }

   Future<void> _launchSms(String phone) async {
    final Uri url = Uri(scheme: 'sms', path: phone);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      debugPrint('Could not launch SMS to $phone');
    }
  }

  void _showReviewDialog() {
    double selectedRating = 5.0;
    final reviewController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                 const Text("Trip Completed!", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                 const SizedBox(height: 10),
                 Text("How was your ride?", style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                 const SizedBox(height: 25),
                 Row(
                   mainAxisAlignment: MainAxisAlignment.center,
                   children: List.generate(5, (index) {
                     return GestureDetector(
                       onTap: () {
                          setDialogState(() {
                            selectedRating = index + 1.0;
                          });
                       },
                       child: Padding(
                         padding: const EdgeInsets.symmetric(horizontal: 4.0),
                         child: Icon(
                           index < selectedRating ? Icons.star_rounded : Icons.star_outline_rounded, 
                           color: Colors.amber, 
                           size: 40
                         ),
                       ),
                     );
                   }),
                 ),
                 const SizedBox(height: 25),
                 TextField(
                   controller: reviewController,
                   decoration: InputDecoration(
                     hintText: "Add a comment...",
                     filled: true,
                     fillColor: Colors.grey[100],
                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                     contentPadding: const EdgeInsets.all(16),
                   ),
                   maxLines: 3,
                 ),
                 const SizedBox(height: 30),
                 SizedBox(
                   width: double.infinity,
                   height: 55,
                   child: ElevatedButton(
                    onPressed: () {
                       // OPTIMISTIC CLOSING: Exit instantly
                       final r = selectedRating;
                       final t = reviewController.text;
                       Navigator.pop(ctx);
                       Navigator.pop(context); // Go back home
                       
                       ApiService.updateRide(widget.rideId, {
                          'rating': r,
                          'review': t,
                       }).catchError((e) => debugPrint("Review sync failed: $e"));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      elevation: 0,
                    ),
                    child: const Text("Submit Review", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                   ),
                 )
              ],
            ),
          ),
        ),
      )
    );
  }

  void _animatedMapMove(LatLng destLocation, double destZoom, double destRotation) {
    if (!mounted) return;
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
}
