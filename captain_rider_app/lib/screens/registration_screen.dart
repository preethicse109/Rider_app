import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_colors.dart';
import '../providers/captain_provider.dart';
import 'document_upload_screen.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  String selectedVehicle = 'Car';
  final TextEditingController _nameController = TextEditingController(text: 'Captain Arun Kumar');
  final TextEditingController _emailController = TextEditingController(text: 'arun.kumar@example.com');
  final TextEditingController _modelController = TextEditingController(text: 'Maruti Suzuki Swift');
  final TextEditingController _plateController = TextEditingController(text: 'KA 01 MG 1234');
  final TextEditingController _colorController = TextEditingController(text: 'Midnight Blue');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Just a few more steps to get you on the road.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
            ),
            const SizedBox(height: 32),
            
            // Basic Details
            _buildSectionTitle('Basic Details'),
            const SizedBox(height: 16),
            _buildTextField('Full Name', Icons.person_outline, _nameController),
            const SizedBox(height: 16),
            _buildTextField('Email Address', Icons.email_outlined, _emailController),
            
            const SizedBox(height: 32),
            
            // Vehicle Details
            _buildSectionTitle('Vehicle Details'),
            const SizedBox(height: 16),
            _buildVehicleSelector(),
            const SizedBox(height: 16),
            _buildTextField('Vehicle Model (e.g. Swift, Alto)', Icons.directions_car_outlined, _modelController),
            const SizedBox(height: 16),
            _buildTextField('Vehicle Number Plate', Icons.numbers_outlined, _plateController),
            const SizedBox(height: 16),
            _buildTextField('Vehicle Color', Icons.color_lens_outlined, _colorController),
            
            const SizedBox(height: 48),
            
            ElevatedButton(
              onPressed: () {
                // Save data to provider
                final provider = Provider.of<CaptainProvider>(context, listen: false);
                provider.updateCaptain(CaptainModel(
                  name: _nameController.text,
                  email: _emailController.text,
                  vehicleType: selectedVehicle,
                  vehicleModel: _modelController.text,
                  plateNumber: _plateController.text,
                  vehicleColor: _colorController.text,
                ));

                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DocumentUploadScreen()),
                );
              },
              child: const Text('Next: Upload Documents', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
    );
  }

  Widget _buildTextField(String hint, IconData icon, TextEditingController controller) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: AppColors.primary),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(vertical: 20),
        ),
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
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isSelected ? AppColors.primary : Colors.grey.withOpacity(0.2)),
            boxShadow: isSelected ? [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))] : [],
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? Colors.white : AppColors.textPrimary),
              const SizedBox(height: 8),
              Text(
                type,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
