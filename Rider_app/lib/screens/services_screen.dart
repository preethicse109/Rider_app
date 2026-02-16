import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'nearby_drivers_screen.dart';
import 'nearby_rental_vehicles_screen.dart';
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
        radius: 10000,
        serviceType: 'acting_driver',
      );
      
      final rentalRes = await ApiService.getNearbyCaptains(
        latitude: position.latitude,
        longitude: position.longitude,
        radius: 10000,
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
    final bool isSmallScreen = screenWidth < 360;
    final bool isTablet = screenWidth > 600;
    
    final double horizontalPadding = isTablet ? 40.0 : 20.0;
    const Color goldColor = Color(0xFFD4AF37);
    const Color bgWhite = Colors.white;
    const Color lightGrey = Color(0xFFF8F9FA);

    return Scaffold(
      backgroundColor: bgWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: isSmallScreen ? 50 : 60,
        title: Text(
          'PREMIUM SERVICES',
          style: TextStyle(
            color: Colors.black, 
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
            fontSize: isSmallScreen ? 14 : 16,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: goldColor.withOpacity(0.1), height: 1),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _fetchLiveAvailability,
        color: goldColor,
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'What do you need?',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 20 : 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Experience luxury and comfort',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 11 : 12,
                      color: goldColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Service Cards Layout (Grid for tablets, Column for mobile)
                  if (isTablet)
                    Row(
                      children: [
                        Expanded(
                          child: _buildServiceCard(
                            context,
                            icon: Icons.person_pin_circle_rounded,
                            title: 'Acting Drivers',
                            subtitle: 'Hire for trips',
                            description: 'Professional drivers',
                            liveCount: _driverCount,
                            isLoading: _isLoadingCounts,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1A1A1A), Color(0xFF333333)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            onTap: () => _showVehicleTypeSelection(context, 'acting_driver'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildServiceCard(
                            context,
                            icon: Icons.directions_car_rounded,
                            title: 'Rentals',
                            subtitle: 'Bikes & Cars',
                            description: 'Rent with ease',
                            liveCount: _rentalCount,
                            isLoading: _isLoadingCounts,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF333333), Color(0xFF1A1A1A)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            onTap: () => _showVehicleTypeSelection(context, 'rental'),
                          ),
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildServiceCard(
                          context,
                          icon: Icons.person_pin_circle_rounded,
                          title: 'Acting Drivers',
                          subtitle: 'Hire for local or long trips',
                          description: 'Professional drivers at your service',
                          liveCount: _driverCount,
                          isLoading: _isLoadingCounts,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1A1A1A), Color(0xFF333333)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          onTap: () => _showVehicleTypeSelection(context, 'acting_driver'),
                        ),
                        const SizedBox(height: 12),
                        _buildServiceCard(
                          context,
                          icon: Icons.directions_car_rounded,
                          title: 'Vehicle Rentals',
                          subtitle: 'Rent Bikes, Autos & Cars',
                          description: 'Premium vehicles for your needs',
                          liveCount: _rentalCount,
                          isLoading: _isLoadingCounts,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF333333), Color(0xFF1A1A1A)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          onTap: () => _showVehicleTypeSelection(context, 'rental'),
                        ),
                      ],
                    ),
                  
                  const SizedBox(height: 24),
                  
                  // Info footer
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: lightGrey,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: goldColor.withOpacity(0.05)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(color: goldColor.withOpacity(0.1), shape: BoxShape.circle),
                          child: const Icon(Icons.workspace_premium_rounded, color: goldColor, size: 18),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Premium Experience',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black),
                              ),
                              Text(
                                'Elite-class service quality guaranteed.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                  height: 1.2,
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
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < 360;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(isSmallScreen ? 14 : 18),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -15,
              bottom: -15,
              child: Icon(icon, size: 70, color: goldColor.withOpacity(0.05)),
            ),
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(isSmallScreen ? 10 : 12),
                  decoration: BoxDecoration(
                    color: goldColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: goldColor.withOpacity(0.15)),
                  ),
                  child: Icon(icon, size: isSmallScreen ? 20 : 24, color: goldColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title.toUpperCase(),
                              style: TextStyle(
                                fontSize: isSmallScreen ? 12 : 13,
                                fontWeight: FontWeight.w900,
                                color: goldColor,
                                letterSpacing: 1.0,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (isLoading)
                             SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 1.5, color: goldColor.withOpacity(0.4)))
                          else if (liveCount != null && liveCount > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.greenAccent.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(width: 4, height: 4, decoration: const BoxDecoration(color: Colors.greenAccent, shape: BoxShape.circle)),
                                  const SizedBox(width: 4),
                                  Text("$liveCount LIVE", style: const TextStyle(color: Colors.greenAccent, fontSize: 8, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: isSmallScreen ? 13 : 14,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: isSmallScreen ? 10 : 11,
                          color: Colors.white.withOpacity(0.5),
                          height: 1.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: goldColor, size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }


  void _showVehicleTypeSelection(BuildContext context, String serviceType) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < 360;
    final int crossAxisCount = screenWidth > 900 ? 5 : (screenWidth > 600 ? 4 : (isSmallScreen ? 2 : 3));
    const Color goldColor = Color(0xFFD4AF37);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        margin: EdgeInsets.all(isSmallScreen ? 8 : 10),
        padding: EdgeInsets.fromLTRB(
          isSmallScreen ? 16 : 24, 
          12, 
          isSmallScreen ? 16 : 24, 
          isSmallScreen ? 16 : 24
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isSmallScreen ? 28 : 35),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20)
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        serviceType == 'acting_driver' ? 'CHOOSE CATEGORY' : 'ELITE RENTALS',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 18 : 20,
                          fontWeight: FontWeight.w900,
                          color: Colors.black,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        serviceType == 'acting_driver' 
                          ? 'Select vehicle type'
                          : 'Select vehicle to rent',
                        style: TextStyle(fontSize: isSmallScreen ? 12 : 13, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, size: isSmallScreen ? 20 : 24, color: Colors.black54),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: isSmallScreen ? 12 : 16,
              crossAxisSpacing: isSmallScreen ? 12 : 16,
              childAspectRatio: isSmallScreen ? 0.95 : 0.85,
              children: serviceType == 'acting_driver' 
                ? [
                    _buildVehicleGridOption(context, Icons.two_wheeler_rounded, 'Bike Driver', 'From ₹150/hr', 'Bike', serviceType),
                    _buildVehicleGridOption(context, Icons.electric_rickshaw_rounded, 'Auto Driver', 'From ₹200/hr', 'Auto', serviceType),
                    _buildVehicleGridOption(context, Icons.local_taxi_rounded, 'Car Driver', 'From ₹300/hr', 'Car', serviceType),
                    _buildVehicleGridOption(context, Icons.local_shipping_rounded, 'Heavy Driver', 'From ₹500/hr', 'Truck', serviceType),
                  ]
                : [
                    _buildVehicleGridOption(context, Icons.motorcycle_rounded, 'Bike Rental', 'From ₹400/day', 'Bike', serviceType),
                    _buildVehicleGridOption(context, Icons.directions_car_rounded, 'Car Rental', 'From ₹1500/day', 'Car', serviceType),
                    _buildVehicleGridOption(context, Icons.local_taxi_rounded, 'Luxury Cab', 'From ₹2500/day', 'Cab', serviceType),
                    _buildVehicleGridOption(context, Icons.local_shipping_rounded, 'Truck Rental', 'From ₹5000/day', 'Truck', serviceType),
                    _buildVehicleGridOption(context, Icons.commute_rounded, 'Intercity', 'From ₹18/km', 'Intercity', serviceType),
                  ],
            ),
            const SizedBox(height: 16),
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
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < 360;

    return GestureDetector(
      onTap: () {
        Navigator.pop(context); // Close bottom sheet
        if (serviceType == 'acting_driver') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NearbyDriversScreen(
                vehicleType: vehicleType,
              ),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NearbyRentalVehiclesScreen(
                serviceType: serviceType,
                vehicleType: vehicleType,
              ),
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isSmallScreen ? 18 : 22),
          border: Border.all(color: Colors.grey.shade100, width: 1.5),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
              decoration: BoxDecoration(
                color: goldColor.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: isSmallScreen ? 22 : 28, color: goldColor),
            ),
            SizedBox(height: isSmallScreen ? 6 : 10),
            Text(
              title,
              style: TextStyle(
                fontSize: isSmallScreen ? 11 : 12,
                fontWeight: FontWeight.w800,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 1),
            Text(
              price,
              style: TextStyle(
                fontSize: isSmallScreen ? 9 : 10,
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
