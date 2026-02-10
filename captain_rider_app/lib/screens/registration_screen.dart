
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_colors.dart';
import '../providers/captain_provider.dart';
import '../services/api_service.dart';
import 'home_screen.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  String selectedVehicle = 'Car';
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _plateController = TextEditingController();
  
  bool _isLoading = false;

  void _handleRegister() async {
    if (_nameController.text.isEmpty || 
        _emailController.text.isEmpty || 
        _phoneController.text.isEmpty || 
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all basic details')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await ApiService.register({
        'name': _nameController.text,
        'email': _emailController.text,
        'phone': _phoneController.text,
        'password': _passwordController.text,
        'vehicleType': selectedVehicle,
        'vehicleModel': _modelController.text,
        'plateNumber': _plateController.text,
      });

      if (mounted) {
        if (result['token'] != null) {
          final provider = Provider.of<CaptainProvider>(context, listen: false);
          await provider.saveSession(result['user'], result['token']);

          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Registration successful!')));
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'] ?? 'Registration failed')));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Captain Registration', style: TextStyle(fontWeight: FontWeight.bold)), elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Basic Details'),
            const SizedBox(height: 16),
            _buildTextField('Full Name', Icons.person_outline, _nameController),
            const SizedBox(height: 16),
            _buildTextField('Email Address', Icons.email_outlined, _emailController),
            const SizedBox(height: 16),
            _buildTextField('Phone Number', Icons.phone_android_outlined, _phoneController),
            const SizedBox(height: 16),
            _buildTextField('Password', Icons.lock_outline, _passwordController, isPassword: true),
            const SizedBox(height: 32),
            _buildSectionTitle('Vehicle Details'),
            const SizedBox(height: 16),
            _buildVehicleSelector(),
            const SizedBox(height: 16),
            _buildTextField('Vehicle Model', Icons.directions_car_outlined, _modelController),
            const SizedBox(height: 16),
            _buildTextField('Number Plate', Icons.numbers_outlined, _plateController),
            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: _isLoading ? null : _handleRegister,
              child: _isLoading 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white))
                : const Text('Register & Start Earning', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) => Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold));

  Widget _buildTextField(String hint, IconData icon, TextEditingController controller, {bool isPassword = false}) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))]),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        decoration: InputDecoration(hintText: hint, prefixIcon: Icon(icon, color: AppColors.primary), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(vertical: 20)),
      ),
    );
  }

  Widget _buildVehicleSelector() {
    return Row(
      children: [
        _buildVehicleType('Bike', Icons.motorcycle),
        const SizedBox(width: 12),
        _buildVehicleType('Auto', Icons.electric_rickshaw),
        const SizedBox(width: 12),
        _buildVehicleType('Car', Icons.directions_car),
      ],
    );
  }

  Widget _buildVehicleType(String type, IconData icon) {
    bool isSelected = selectedVehicle == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedVehicle = type),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(color: isSelected ? AppColors.primary : Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: isSelected ? AppColors.primary : Colors.grey.withOpacity(0.2))),
          child: Column(children: [Icon(icon, color: isSelected ? Colors.white : AppColors.textPrimary), const SizedBox(height: 8), Text(type, style: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.bold))]),
        ),
      ),
    );
  }
}
