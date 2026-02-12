import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/captain_provider.dart';
import '../utils/app_colors.dart';
import '../services/api_service.dart';

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  List<dynamic> _reviews = [];
  bool _isLoadingReviews = true;

  @override
  void initState() {
    super.initState();
    _fetchReviews();
  }

  Future<void> _fetchReviews() async {
    final provider = Provider.of<CaptainProvider>(context, listen: false);
    final captain = provider.captain;
    if (captain != null) {
      try {
        // Refresh captain profile to get latest earnings/trips
        final updatedCaptain = await ApiService.getCaptainProfile(captain['_id']);
        await provider.updateCaptainData(updatedCaptain);

        // Fetch reviews
        final reviews = await ApiService.getCaptainReviews(captain['_id']);
        setState(() {
          _reviews = reviews;
          _isLoadingReviews = false;
        });
      } catch (e) {
        debugPrint("Failed to fetch data: $e");
        setState(() => _isLoadingReviews = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Earnings', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<CaptainProvider>(
        builder: (context, provider, child) {
          final captain = provider.captain;
          final totalEarnings = (captain?['totalEarnings'] ?? 0.0).toDouble();
          
          return RefreshIndicator(
            onRefresh: _fetchReviews,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Period Selector
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        _buildPeriodTab('Today', true),
                        _buildPeriodTab('Weekly', false),
                        _buildPeriodTab('Monthly', false),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
    
                  // Main Earnings Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, Color(0xFF6366F1)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: [
                        BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Wallet Balance', style: TextStyle(color: Colors.white70, fontSize: 16)),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => _showWalletInfoDialog(context),
                              child: const Icon(Icons.info_outline, color: Colors.white70, size: 20),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('₹${(captain?['walletBalance'] ?? 0.0).toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Recharge with Admin to add funds.")));
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white.withOpacity(0.2), 
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))
                          ),
                          child: const Text("Recharge Wallet"),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildMiniStat('Trips', '${captain?['totalTrips'] ?? '0'}'),
                            _buildMiniStat('Total Earned', '₹${totalEarnings.toStringAsFixed(0)}'),
                            _buildMiniStat('Fee', '10%'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
    
                  // Earnings Chart Section
                  _buildSectionHeader('Earning Activity'),
                  const SizedBox(height: 16),
                  Container(
                    height: 200,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _buildBar(0.4, 'Mon'),
                        _buildBar(0.6, 'Tue'),
                        _buildBar(0.8, 'Wed'),
                        _buildBar(0.5, 'Thu'),
                        _buildBar(0.9, 'Fri'),
                        _buildBar(0.7, 'Sat'),
                        _buildBar(0.3, 'Sun'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
    
                  // Reviews Section
                  _buildSectionHeader('Recent Reviews'),
                  const SizedBox(height: 16),
                  
                  if (_isLoadingReviews)
                    const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
                  else if (_reviews.isEmpty)
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          children: [
                            Icon(Icons.rate_review_outlined, size: 64, color: Colors.grey[300]),
                            const SizedBox(height: 16),
                            const Text("No reviews yet", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    )
                  else
                    ..._reviews.map((review) {
                      final riderName = review['rider']?['name'] ?? 'User';
                      final riderImage = review['rider']?['profileImage'];
                      final rating = (review['rating'] ?? 5.0).toDouble();
                      final comment = review['review'] ?? '';
                      
                      String timeStr = 'Recently';
                      if (review['createdAt'] != null) {
                        try {
                          final date = DateTime.parse(review['createdAt']);
                          timeStr = DateFormat('dd MMM').format(date);
                        } catch(e) {}
                      }
                      
                      return _buildReviewCard(riderName, rating, comment, timeStr, riderImage);
                    }).toList(),
                    
                  const SizedBox(height: 40),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPeriodTab(String title, bool isActive) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: isActive ? Colors.white : AppColors.textSecondary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _buildBar(double heightFactor, String label) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 30,
          height: 120 * heightFactor,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.8),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
    );
  }

  Widget _buildReviewCard(String name, double rating, String comment, String time, String? imageUrl) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primary.withOpacity(0.1),
                backgroundImage: imageUrl != null && imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
                child: imageUrl == null || imageUrl.isEmpty ? const Icon(Icons.person, size: 18, color: AppColors.primary) : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Row(
                      children: List.generate(5, (index) => Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: index < rating ? Colors.amber : Colors.grey[300],
                      )),
                    ),
                  ],
                ),
              ),
              Text(time, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
            ],
          ),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              comment, 
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, height: 1.4)
            ),
          ],
        ],
      ),
    );
  }

  void _showWalletInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.info_outline, color: AppColors.primary),
            SizedBox(width: 8),
            Text("How it works"),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text("This is your prepaid wallet for service fees.", style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            _BulletPoint("You collect 100% of the Ride Fare directly from the customer (Cash or UPI)."),
            SizedBox(height: 12),
            _BulletPoint("We deduct our small service fee (10%) from this wallet balance automatically."),
            SizedBox(height: 12),
            _BulletPoint("Please keep this wallet recharged to continue receiving new ride requests."),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text("Got it", style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold))
          ),
        ],
      ),
    );
  }
}

class _BulletPoint extends StatelessWidget {
  final String text;
  const _BulletPoint(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("• ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 14, height: 1.4))),
      ],
    );
  }
}
