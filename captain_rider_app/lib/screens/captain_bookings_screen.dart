import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/captain_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class CaptainBookingsScreen extends StatefulWidget {
  const CaptainBookingsScreen({super.key});

  @override
  State<CaptainBookingsScreen> createState() => _CaptainBookingsScreenState();
}

class _CaptainBookingsScreenState extends State<CaptainBookingsScreen> {
  List<dynamic> _bookings = [];
  bool _isLoading = true;
  String? _error;

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Could not launch dialer for $phoneNumber"))
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchBookings();
  }

  Future<void> _fetchBookings() async {
    try {
      final captainProvider = Provider.of<CaptainProvider>(context, listen: false);
      final captainId = captainProvider.captain?['_id'];
      
      if (captainId == null) {
        setState(() {
          _error = "User not logged in";
          _isLoading = false;
        });
        return;
      }

      final bookings = await ApiService.getCaptainBookings(captainId);
      setState(() {
        _bookings = bookings;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = "Failed to load bookings: $e";
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _updateStatus(String bookingId, String newStatus) async {
    try {
      showDialog(context: context,  barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));
      
      await ApiService.updateBookingStatus(bookingId, newStatus);
      
      if (!mounted) return;
      Navigator.pop(context); // close loader
      
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Booking $newStatus")));
      _fetchBookings(); // refresh list
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed': return Colors.green;
      case 'pending': return Colors.orange;
      case 'completed': return Colors.blue;
      case 'cancelled': return Colors.red;
      case 'rejected': return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('BOOKING REQUESTS', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 16)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.black))
        : _error != null 
          ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
          : _bookings.isEmpty
            ? const Center(child: Text("No booking requests yet", style: TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.bold)))
            : RefreshIndicator(
                onRefresh: _fetchBookings,
                color: Colors.black,
                child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _bookings.length,
                    itemBuilder: (context, index) {
                  final booking = _bookings[index];
                  final rider = booking['rider'];
                  final date = DateTime.tryParse(booking['scheduledDate'] ?? '') ?? DateTime.now();
                  final status = booking['status'] ?? 'pending';
                  
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade100),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              booking['serviceType'] == 'acting_driver' ? 'DRIVER REQUEST' : 'VEHICLE RENTAL',
                              style: TextStyle(
                                fontSize: 12, 
                                fontWeight: FontWeight.w900, 
                                color: Colors.grey.shade500,
                                letterSpacing: 1.0
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getStatusColor(status).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                status.toUpperCase(),
                                style: TextStyle(
                                  color: _getStatusColor(status),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: Colors.grey.shade100,
                              child: const Icon(Icons.person, color: Colors.grey),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    rider?['name'] ?? 'Unknown User',
                                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                                  ),
                                   Text(
                                    rider?['phone'] ?? '',
                                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            if (rider?['phone'] != null && status == 'confirmed')
                              IconButton(
                                onPressed: () => _makePhoneCall(rider['phone']),
                                icon: const Icon(Icons.call, color: Colors.green, size: 20),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.green.withOpacity(0.05),
                                  padding: const EdgeInsets.all(8),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow(Icons.calendar_today_rounded, DateFormat('dd MMM yyyy').format(date)),
                        const SizedBox(height: 8),
                        _buildInfoRow(Icons.access_time_filled_rounded, "${booking['scheduledTime']}"),
                        const SizedBox(height: 8),
                        _buildInfoRow(Icons.my_location_rounded, booking['pickupLocation']?['address'] ?? 'Pickup'),
                        const SizedBox(height: 8),
                        _buildInfoRow(Icons.location_on_rounded, booking['dropoffLocation']?['address'] ?? 'Dropoff'),
                        
                        // Action Buttons if Pending
                        if (status == 'pending') ...[
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => _updateStatus(booking['_id'], 'rejected'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.red,
                                    side: const BorderSide(color: Colors.red),
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                                  ),
                                  child: const Text("REJECT", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => _updateStatus(booking['_id'], 'confirmed'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                                  ),
                                  child: const Text("ACCEPT", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                                ),
                              ),
                            ],
                          )
                        ],
                        // Complete Button if Confirmed
                        if (status == 'confirmed') ...[
                           const SizedBox(height: 20),
                           SizedBox(
                             width: double.infinity,
                             child: ElevatedButton(
                               onPressed: () => _updateStatus(booking['_id'], 'completed'),
                               style: ElevatedButton.styleFrom(
                                 backgroundColor: Colors.black,
                                 foregroundColor: Colors.white,
                                 padding: const EdgeInsets.symmetric(vertical: 12),
                                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                               ),
                               child: const Text("MARK COMPLETED", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                             ),
                           ),
                        ]
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade400),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text, 
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
