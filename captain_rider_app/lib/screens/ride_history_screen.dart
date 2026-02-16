
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../utils/app_colors.dart';
import '../providers/captain_provider.dart';
import '../services/api_service.dart';
import 'package:url_launcher/url_launcher.dart';

class RideHistoryScreen extends StatefulWidget {
  const RideHistoryScreen({super.key});

  @override
  State<RideHistoryScreen> createState() => _RideHistoryScreenState();
}

class _RideHistoryScreenState extends State<RideHistoryScreen> {
  bool _isLoading = true;
  List<dynamic> _rides = [];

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
    _fetchRides();
  }

  Future<void> _fetchRides() async {
    final captain = Provider.of<CaptainProvider>(context, listen: false).captain;
    if (captain != null) {
      try {
        final rides = await ApiService.getCaptainRides(captain['_id']);
        if (mounted) {
          setState(() {
            _rides = rides;
            _isLoading = false;
          });
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Ride History', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _rides.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No rides yet', style: TextStyle(fontSize: 18, color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _rides.length,
                  itemBuilder: (context, index) {
                    final ride = _rides[index];
                    return _buildRideCard(ride);
                  },
                ),
    );
  }

  Widget _buildRideCard(Map<String, dynamic> ride) {
    final date = DateTime.parse(ride['createdAt']);
    final formattedDate = DateFormat('MMM d, yyyy • h:mm a').format(date);
    final status = ride['status'] ?? 'unknown';
    
    Color statusColor;
    if (status == 'completed') statusColor = Colors.green;
    else if (status == 'cancelled') statusColor = Colors.red;
    else statusColor = Colors.orange;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(formattedDate, style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildLocationRow(Icons.circle_outlined, AppColors.primary, ride['pickupLocation']?['address'] ?? 'Unknown Pickup'),
          const SizedBox(height: 8), 
          Padding(
             padding: const EdgeInsets.only(left: 11),
             child: Container(height: 15, width: 2, color: Colors.grey[300]),
          ),
          const SizedBox(height: 8),
          _buildLocationRow(Icons.location_on, Colors.red, ride['destinationLocation']?['address'] ?? 'Unknown Destination'),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Rider', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                       CircleAvatar(
                         radius: 10,
                         backgroundImage: ride['rider']?['profileImage'] != null 
                             ? NetworkImage(ride['rider']['profileImage']) 
                             : null,
                         child: ride['rider']?['profileImage'] == null 
                             ? const Icon(Icons.person, size: 12) 
                             : null,
                       ),
                       const SizedBox(width: 8),
                       Text(ride['rider']?['name'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold)),
                       if (ride['rider']?['phone'] != null && (status == 'accepted' || status == 'on_trip' || status == 'arrived'))
                         IconButton(
                           onPressed: () => _makePhoneCall(ride['rider']['phone']),
                           icon: const Icon(Icons.call, size: 16, color: Colors.green),
                           padding: EdgeInsets.zero,
                           constraints: const BoxConstraints(),
                         ),
                    ],
                  )
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('Earnings', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Text('₹${(ride['fare'] ?? 0).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationRow(IconData icon, Color color, String address) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Text(address, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis, maxLines: 2),
        ),
      ],
    );
  }
}
