import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../widgets/location_input.dart';
import '../services/api_service.dart';
import '../providers/auth_provider.dart';

class BookingScreen extends StatefulWidget {
  final String serviceType;
  final String vehicleType;
  final dynamic driverDetails;
  final dynamic vehicleDetails;

  const BookingScreen({
    super.key,
    required this.serviceType,
    required this.vehicleType,
    this.driverDetails,
    this.vehicleDetails,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _dropoffController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  int _selectedDays = 1;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.black,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.black,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _dropoffController.dispose();
    super.dispose();
  }

  Future<void> _confirmBooking() async {
    if (_pickupController.text.isEmpty || _dropoffController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter pickup and dropoff locations")),
      );
      return;
    }
    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select date and time")),
      );
      return;
    }

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final riderId = authProvider.user?['_id'];
      
      if (riderId == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("User not logged in")));
        return;
      }

      // Calculate fare for booking
      int fare = 0;
      final fares = widget.driverDetails?['serviceFares'] as List? ?? [];
      final String searchType = (widget.vehicleType == 'Cab') ? 'Car' : widget.vehicleType;
      final fareData = fares.firstWhere(
        (f) => f['serviceType'].toString().toLowerCase() == searchType.toLowerCase(),
        orElse: () => null,
      );
      if (fareData != null) {
        fare = int.tryParse(fareData['fare'].toString()) ?? 0;
      }

      final bookingData = {
        'rider': riderId,
        'captain': widget.driverDetails?['_id'],
        'serviceType': widget.serviceType,
        'vehicleType': widget.vehicleType,
        'pickupLocation': {
           'address': _pickupController.text,
           'latitude': 0.0, 
           'longitude': 0.0
        },
        'dropoffLocation': {
           'address': _dropoffController.text,
           'latitude': 0.0,
           'longitude': 0.0
        },
        'scheduledDate': _selectedDate!.toIso8601String(),
        'scheduledTime': _selectedTime!.format(context),
        'fare': fare,
        'vehicleDetails': widget.vehicleDetails ?? {},
        'status': 'pending',
        'durationDays': _selectedDays,
      };

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => const Center(child: CircularProgressIndicator(color: Colors.black)),
      );

      print("Sending Booking Data: $bookingData");
      final response = await ApiService.createBooking(bookingData);
      print("Booking Success Response: $response");

      if (!mounted) return;
      Navigator.pop(context); // Dismiss loading

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Booking Confirmed"),
          content: Text(
            "Your ${widget.vehicleType} has been booked for ${DateFormat('yyyy-MM-dd').format(_selectedDate!)} at ${_selectedTime!.format(context)}."
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text("OK", style: TextStyle(color: Colors.black)),
            ),
          ],
        ),
      );

    } catch (e) {
      print("Booking Error: $e");
      if (mounted) {
        Navigator.pop(context); // Dismiss loading if showing
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Booking failed: $e"),
          backgroundColor: Colors.red.shade800,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(label: "Details", textColor: Colors.white, onPressed: () {
            showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text("Error Details"), content: SingleChildScrollView(child: Text(e.toString()))));
          }),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "BOOKING DETAILS",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 16,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.driverDetails != null) ...[
              _buildDriverInfo(),
              const SizedBox(height: 32),
            ],

            if (widget.serviceType == 'rental') ...[
              const Text("DURATION", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.0)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Number of Days", style: TextStyle(fontWeight: FontWeight.bold)),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: _selectedDays > 1 ? () => setState(() => _selectedDays--) : null,
                        ),
                        Text("$_selectedDays", style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () => setState(() => _selectedDays++),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],

            const Text("LOCATION", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.0)),
            const SizedBox(height: 16),
            LocationInput(
              icon: Icons.my_location_rounded,
              hint: "Pickup Location",
              isFrom: true,
              controller: _pickupController,
            ),
            const SizedBox(height: 16),
            LocationInput(
              icon: Icons.location_on_rounded,
              hint: "Dropoff Location",
              isFrom: false,
              controller: _dropoffController,
            ),
            
            const SizedBox(height: 32),
            
            const Text("SCHEDULE", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.0)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildTimeParams(
                    context, 
                    title: "Date", 
                    value: _selectedDate == null ? "Select Date" : DateFormat('dd MMM yyyy').format(_selectedDate!), 
                    icon: Icons.calendar_today_rounded,
                    onTap: () => _selectDate(context),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTimeParams(
                    context, 
                    title: "Time", 
                    value: _selectedTime == null ? "Select Time" : _selectedTime!.format(context), 
                    icon: Icons.access_time_rounded,
                    onTap: () => _selectTime(context),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 48),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _confirmBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: const Text(
                  "CONFIRM BOOKING",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDriverInfo() {
    final driver = widget.driverDetails;
    final String name = driver['name'] ?? 'Captain';
    final String rating = driver['rating']?.toString() ?? '5.0';
    final String image = driver['profileImage'] ?? '';
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              shape: BoxShape.circle,
              image: image.isNotEmpty 
                ? DecorationImage(image: NetworkImage(image), fit: BoxFit.cover)
                : null,
            ),
            child: image.isEmpty ? const Icon(Icons.person, color: Colors.grey) : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.black),
                ),
                const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        rating, 
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.vehicleType,
                        style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const Spacer(),
                      _buildFareDisplay(),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    Widget _buildFareDisplay() {
      final fares = widget.driverDetails?['serviceFares'] as List? ?? [];
      final String searchType = (widget.vehicleType == 'Cab') ? 'Car' : widget.vehicleType;
      
      final fareData = fares.firstWhere(
        (f) => f['serviceType'].toString().toLowerCase() == searchType.toLowerCase(),
        orElse: () => null,
      );

      if (fareData == null) return const SizedBox();

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFE53935).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          "₹${fareData['fare']}/${fareData['unit'] ?? 'hr'}",
          style: const TextStyle(
            color: Color(0xFFE53935),
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      );
    }

  Widget _buildTimeParams(BuildContext context, {required String title, required String value, required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.black),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
