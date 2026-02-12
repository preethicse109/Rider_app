
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_colors.dart';
import '../providers/captain_provider.dart';

class QRCodeScreen extends StatelessWidget {
  const QRCodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final captain = Provider.of<CaptainProvider>(context).captain;
    final String phoneNumber = captain?['phone'] ?? '0000000000';
    final String name = captain?['name'] ?? 'Captain';
    final String upiId = '$phoneNumber@fetchride';
    
    // Standard UPI Link format
    final String upiData = 'upi://pay?pa=$upiId&pn=$name&mc=0000&mode=02&purpose=00';
    // Using a reliable public API for QR code generation to ensure it works immediately without new native dependencies
    final String qrImageUrl = 'https://api.qrserver.com/v1/create-qr-code/?size=300x300&data=$upiData&color=1B3A57';

    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('My Payment QR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.primary, width: 2),
                          ),
                          child: CircleAvatar(
                            radius: 40,
                            backgroundImage: captain?['profileImage'] != null 
                                ? NetworkImage(captain!['profileImage']) 
                                : const NetworkImage('https://i.pravatar.cc/150?u=captain'),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text('Verified', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      name,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    Text(
                      phoneNumber,
                      style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 32),
                    
                    // QR Code Display
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                        boxShadow: [
                          BoxShadow(color: Colors.grey.shade100, blurRadius: 10, spreadRadius: 5),
                        ],
                      ),
                      child: Image.network(
                        qrImageUrl,
                        height: 200,
                        width: 200,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const SizedBox(
                            height: 200, 
                            width: 200, 
                            child: Center(child: CircularProgressIndicator())
                          );
                        },
                        errorBuilder: (ctx, err, _) => const SizedBox(
                           height: 200, 
                           width: 200,
                           child: Column(
                             mainAxisAlignment: MainAxisAlignment.center,
                             children: [
                               Icon(Icons.broken_image, color: Colors.grey, size: 50),
                               Text("Could not load QR", style: TextStyle(fontSize: 10)),
                             ],
                           )
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    const Text(
                      'Scan to pay directly',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary, letterSpacing: 1.5, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.qr_code_2, size: 16, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(upiId, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              const Text(
                "FetchRide Certified Captain",
                style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w500),
              )
            ],
          ),
        ),
      ),
    );
  }
}
