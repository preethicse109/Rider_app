import 'package:flutter/material.dart';
import 'home_screen.dart';
import '../services/api_service.dart';
import 'package:geolocator/geolocator.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  int _driverCount = 0;
  int _rentalCount = 0;
  bool _isLoadingCounts = true;

  @override
  void initState() {
    super.initState();
    _fetchLiveAvailability();
  }

  Future<void> _fetchLiveAvailability() async {
    if (!mounted) return;
    setState(() => _isLoadingCounts = true);
    try {
      // Permission Handling
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
           debugPrint("Location permissions are denied");
           if (mounted) setState(() => _isLoadingCounts = false);
           return;
        }
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low
      );
      
      // Fetch dynamic counts from API
      final driverRes = await ApiService.getNearbyCaptains(
        latitude: position.latitude,
        longitude: position.longitude,
        serviceType: 'acting_driver',
      );
      
      final rentalRes = await ApiService.getNearbyCaptains(
        latitude: position.latitude,
        longitude: position.longitude,
        serviceType: 'rental',
      );

      if (mounted) {
        setState(() {
          _driverCount = (driverRes is Map) ? (driverRes['count'] ?? 0) : 0;
          _rentalCount = (rentalRes is Map) ? (rentalRes['count'] ?? 0) : 0;
          _isLoadingCounts = false;
        });
        // Feedback snackbar for real-time update
        if (_driverCount > 0 || _rentalCount > 0) {
           ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(
               content: Text("Updated: ${_driverCount + _rentalCount} partners found nearby"),
               duration: const Duration(seconds: 1),
               backgroundColor: const Color(0xFFD4AF37).withOpacity(0.9),
               behavior: SnackBarBehavior.floating,
             )
           );
        }
      }
    } catch (e) {
      debugPrint("Error fetching counts: $e");
      if (mounted) setState(() => _isLoadingCounts = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double padding = screenWidth > 600 ? 40.0 : 24.0;
    const Color goldColor = Color(0xFFD4AF37);
    const Color bgWhite = Colors.white;
    const Color lightGrey = Color(0xFFF8F9FA);

    return Scaffold(
      backgroundColor: bgWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'PREMIUM SERVICES',
          style: TextStyle(
            color: Colors.black, 
            fontWeight: FontWeight.w900,
            letterSpacing: 2.0,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: goldColor.withOpacity(0.2), height: 1),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _fetchLiveAvailability,
        color: goldColor,
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'What do you need today?',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Experience luxury and comfort',
                    style: TextStyle(
                      fontSize: 14,
                      color: goldColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 30),
                  
                  // Acting Drivers Card
                  _buildServiceCard(
                    context,
                    icon: Icons.person_pin_circle_rounded,
                    title: 'Acting Drivers',
                    subtitle: 'Drivers at your service',
                    description: 'Hire for local or long trips',
                    liveCount: _driverCount,
                    isLoading: _isLoadingCounts,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1A1A1A), Color(0xFF333333)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    onTap: () {
                      _showVehicleTypeSelection(context, 'acting_driver');
                    },
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Vehicle Rentals Card
                  _buildServiceCard(
                    context,
                    icon: Icons.directions_car_rounded,
                    title: 'Vehicle Rentals',
                    subtitle: 'Bikes, Autos & Cars',
                    description: 'Rent vehicles with ease',
                    liveCount: _rentalCount,
                    isLoading: _isLoadingCounts,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF333333), Color(0xFF1A1A1A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    onTap: () {
                      _showVehicleTypeSelection(context, 'rental');
                    },
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Info footer
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: lightGrey,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: goldColor.withOpacity(0.1)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: goldColor.withOpacity(0.1), shape: BoxShape.circle),
                          child: const Icon(Icons.workspace_premium_rounded, color: goldColor, size: 20),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Premium Experience',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black),
                              ),
                              Text(
                                'Elite-class service quality guaranteed.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildServiceCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String description,
    required Gradient gradient,
    required VoidCallback onTap,
    int? liveCount,
    bool isLoading = false,
  }) {
    const Color goldColor = Color(0xFFD4AF37);
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -10,
              top: -10,
              child: Icon(icon, size: 90, color: goldColor.withOpacity(0.08)),
            ),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: goldColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: goldColor.withOpacity(0.2)),
                  ),
                  child: Icon(icon, size: 30, color: goldColor),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            title.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: goldColor,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(width: 10),
                          if (isLoading)
                             SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: goldColor.withOpacity(0.5)))
                          else if (liveCount != null && liveCount > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.greenAccent.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.greenAccent.withOpacity(0.3)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(width: 5, height: 5, decoration: const BoxDecoration(color: Colors.greenAccent, shape: BoxShape.circle)),
                                  const SizedBox(width: 4),
                                  Text("$liveCount NEARBY", style: const TextStyle(color: Colors.greenAccent, fontSize: 9, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.5),
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: goldColor, size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showVehicleTypeSelection(BuildContext context, String serviceType) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final int crossAxisCount = screenWidth > 900 ? 5 : (screenWidth > 600 ? 4 : 3);
    const Color goldColor = Color(0xFFD4AF37);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        margin: const EdgeInsets.all(10),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(35),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20)
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        serviceType == 'acting_driver' ? 'CHOOSE CATEGORY' : 'ELITE RENTALS',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Colors.black,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        serviceType == 'acting_driver' 
                          ? 'Select your vehicle type for the driver'
                          : 'Select an exclusive vehicle to rent',
                        style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 24, color: Colors.black54),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 32),
            
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.85,
              children: serviceType == 'acting_driver' 
                ? [
                    _buildVehicleGridOption(context, Icons.two_wheeler_rounded, 'Bike Driver', '₹150/hr', 'Bike', serviceType),
                    _buildVehicleGridOption(context, Icons.electric_rickshaw_rounded, 'Auto Driver', '₹200/hr', 'Auto', serviceType),
                    _buildVehicleGridOption(context, Icons.local_taxi_rounded, 'Car Driver', '₹300/hr', 'Cab', serviceType),
                    _buildVehicleGridOption(context, Icons.local_shipping_rounded, 'Heavy Driver', '₹500/hr', 'Truck', serviceType),
                  ]
                : [
                    _buildVehicleGridOption(context, Icons.motorcycle_rounded, 'Bike Rental', '₹400/day', 'Bike', serviceType),
                    _buildVehicleGridOption(context, Icons.directions_car_rounded, 'Car Rental', '₹1500/day', 'Cab', serviceType),
                    _buildVehicleGridOption(context, Icons.local_taxi_rounded, 'Luxury Cab', '₹2500/day', 'Cab', serviceType),
                    _buildVehicleGridOption(context, Icons.commute_rounded, 'Intercity', '₹18/km', 'Intercity', serviceType),
                  ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleGridOption(
    BuildContext context,
    IconData icon,
    String title,
    String price,
    String vehicleType,
    String serviceType,
  ) {
    const Color goldColor = Color(0xFFD4AF37);

    return GestureDetector(
      onTap: () {
        Navigator.pop(context); // Close bottom sheet
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => HomeScreen(
              serviceType: serviceType,
              vehicleType: vehicleType,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.grey.shade100, width: 1.5),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: goldColor.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: goldColor),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              price,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: goldColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
