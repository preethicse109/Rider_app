import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../utils/app_colors.dart';
import '../providers/captain_provider.dart';
import 'profile_screen.dart';
import 'earnings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isOnline = false;
  bool isRideActive = false;
  String rideStatus = 'idle'; // idle, pickup, started, on_trip
  
  late GoogleMapController mapController;
  final LatLng _initialPosition = const LatLng(12.9716, 77.5946); // Bangalore
  
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    _checkLocationPermission();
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

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  void _addMarkers() {
    setState(() {
      _markers.clear();
      if (isRideActive) {
        _markers.add(
          Marker(
            markerId: MarkerId('pickup'),
            position: LatLng(12.9716, 77.5946),
            infoWindow: InfoWindow(title: 'Pickup Location'),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          ),
        );
        _markers.add(
          const Marker(
            markerId: MarkerId('dropoff'),
            position: LatLng(12.9800, 77.6500),
            infoWindow: InfoWindow(title: 'Dropoff Location'),
          ),
        );
      }
    });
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
      body: Stack(
        children: [
          // Google Map View
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: _initialPosition,
              zoom: 14.0,
            ),
            markers: _markers,
            polylines: _polylines,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapType: MapType.normal,
          ),

          // Online/Offline/Ride Status Indicator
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
                  // Earnings Summary Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, -5),
                        )
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatColumn('EARNINGS', '₹1,250'),
                        const SizedBox(height: 40, child: VerticalDivider()),
                        _buildStatColumn('TRIPS', '12'),
                        const SizedBox(height: 40, child: VerticalDivider()),
                        _buildStatColumn('RATING', '4.9★'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Toggle Button
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        isOnline = !isOnline;
                      });
                      if (isOnline) {
                        _showIncomingRequest();
                      }
                    },
                    child: Container(
                      height: 80,
                      width: 80,
                      decoration: BoxDecoration(
                        color: isOnline ? AppColors.error : AppColors.online,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: (isOnline ? AppColors.error : AppColors.online).withOpacity(0.4),
                            blurRadius: 20,
                            spreadRadius: 2,
                          )
                        ],
                      ),
                      child: Icon(
                        isOnline ? Icons.power_settings_new : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isOnline ? 'Go Offline' : 'Go Online',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                ] else ...[
                  // Active Ride Card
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
              onPressed: () {
                mapController.animateCamera(CameraUpdate.newLatLng(_initialPosition));
              },
              child: const Icon(Icons.my_location, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, CaptainModel captain) {
    return Drawer(
      backgroundColor: AppColors.background,
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: AppColors.primary),
            currentAccountPicture: const CircleAvatar(
              backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=captain'),
            ),
            accountName: Text(captain.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            accountEmail: Text(captain.phone),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('My Profile'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: const Text('Earnings & Wallet'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const EarningsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Ride History'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.document_scanner_outlined),
            title: const Text('Documents'),
            onTap: () => Navigator.pop(context),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Help & Support'),
            onTap: () => Navigator.pop(context),
          ),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: const Text('Logout', style: TextStyle(color: AppColors.error)),
            onTap: () => Navigator.pop(context),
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
              const CircleAvatar(
                radius: 24,
                backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=rider'),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Rider: Sarah Wilson', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('4.8 ★ | Cash Payment', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {},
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
            rideStatus == 'pickup' ? '123, Luxury Heights, Indiranagar' : 'Tech Park, Whitefield - Block C',
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              if (rideStatus == 'pickup') ...[
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() => rideStatus = 'started');
                      _addMarkers();
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                    child: const Text('ARRIVED'),
                  ),
                ),
              ] else if (rideStatus == 'started') ...[
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() => rideStatus = 'on_trip');
                      _addPolylines();
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                    child: const Text('START TRIP'),
                  ),
                ),
              ] else ...[
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        isRideActive = false;
                        rideStatus = 'idle';
                        _markers.clear();
                        _polylines.clear();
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
                  onPressed: () {},
                  icon: const Icon(Icons.navigation_outlined, color: AppColors.primary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _addPolylines() {
    setState(() {
      _polylines.add(
        const Polyline(
          polylineId: PolylineId('route'),
          points: [
            LatLng(12.9716, 77.5946),
            LatLng(12.9750, 77.6200),
            LatLng(12.9800, 77.6500),
          ],
          color: AppColors.primary,
          width: 5,
        ),
      );
    });
  }

  void _showIncomingRequest() {
    // Basic simulation of a request
    Future.delayed(const Duration(seconds: 2), () {
      if (isOnline && mounted) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => RideRequestSheet(
            onAccept: () {
              setState(() {
                isRideActive = true;
                rideStatus = 'pickup';
              });
              _addMarkers();
            },
          ),
        );
      }
    });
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
}

class RideRequestSheet extends StatelessWidget {
  final VoidCallback onAccept;
  const RideRequestSheet({super.key, required this.onAccept});

  @override
  Widget build(BuildContext context) {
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
          _buildLocationRow(Icons.circle_outlined, AppColors.primary, 'Pickup', '123, Luxury Heights, Indiranagar'),
          const Padding(
            padding: EdgeInsets.only(left: 11),
            child: SizedBox(height: 20, child: VerticalDivider(thickness: 2)),
          ),
          _buildLocationRow(Icons.location_on, Colors.red, 'Dropoff', 'Tech Park, Whitefield - Block C'),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoChip(Icons.currency_rupee, '₹450.00'),
              _buildInfoChip(Icons.ads_click, '8.5 km'),
              _buildInfoChip(Icons.timer_outlined, '15 min'),
            ],
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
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
