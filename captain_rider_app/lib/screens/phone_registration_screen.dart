
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_colors.dart';
import '../services/api_service.dart';
import '../providers/captain_provider.dart';
import 'home_screen.dart';
import 'complete_profile_screen.dart';

class PhoneRegistrationScreen extends StatefulWidget {
  final List<String> captainTypes;
  const PhoneRegistrationScreen({super.key, required this.captainTypes});

  @override
  State<PhoneRegistrationScreen> createState() => _PhoneRegistrationScreenState();
}

class _PhoneRegistrationScreenState extends State<PhoneRegistrationScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  bool _isOtpSent = false;
  bool _isLoading = false;

  void _sendOtp() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty || phone.length < 10) {
      _showError('Please enter a valid phone number');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final result = await ApiService.phoneLogin(phone);
      if (mounted) {
        setState(() {
          _isOtpSent = true;
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'OTP sent successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        _showError('Error: ${e.toString()}');
        setState(() => _isLoading = false);
      }
    }
  }

  void _verifyOtp() async {
    final otp = _otpController.text.trim();
    if (otp.isEmpty || otp.length != 6) {
      _showError('Please enter a 6-digit OTP');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final result = await ApiService.verifyOtp(
        _phoneController.text.trim(),
        otp,
        captainTypes: widget.captainTypes,
      );

      if (mounted) {
        if (result['token'] != null) {
          final provider = Provider.of<CaptainProvider>(context, listen: false);
          await provider.saveSession(result['user'], result['token']);
          
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const CompleteProfileScreen()),
            (route) => false,
          );
        } else {
          _showError(result['message'] ?? 'Verification failed');
        }
      }
    } catch (e) {
      if (mounted) _showError('Error: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.black87,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Registration', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isOtpSent ? 'Verify OTP' : 'Phone Number',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _isOtpSent 
                ? 'Enter the 6-digit code sent to ${_phoneController.text}'
                : 'Enter your phone number to continue registration',
              style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            if (!_isOtpSent) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: widget.captainTypes.map((type) => Chip(
                  label: Text(type.replaceAll('_', ' '), style: const TextStyle(fontSize: 12)),
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  side: BorderSide.none,
                )).toList(),
              ),
            ],
            const SizedBox(height: 32),
            if (!_isOtpSent)
              _buildTextField(
                _phoneController,
                'Phone Number',
                Icons.phone_android_outlined,
                keyboardType: TextInputType.phone,
              )
            else
              _buildTextField(
                _otpController,
                '6-Digit OTP (Demo: 123456)',
                Icons.lock_clock_outlined,
                keyboardType: TextInputType.number,
              ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : (_isOtpSent ? _verifyOtp : _sendOtp),
              child: _isLoading 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(_isOtpSent ? 'Verify & Register' : 'Send OTP'),
            ),
            if (_isOtpSent)
              Center(
                child: TextButton(
                  onPressed: _isLoading ? null : () => setState(() => _isOtpSent = false),
                  child: const Text('Change Phone Number', style: TextStyle(color: AppColors.primary)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {TextInputType? keyboardType}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: AppColors.primary),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(vertical: 20),
        ),
      ),
    );
  }
}
