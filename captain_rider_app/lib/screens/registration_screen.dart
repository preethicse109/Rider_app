
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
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
  int _currentStep = 0;
  bool _isLoading = false;

  // Step 1: Basic
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  // Step 2: Vehicle
  String selectedVehicle = 'Car';
  final _modelController = TextEditingController();
  final _plateController = TextEditingController();
  final _colorController = TextEditingController();
  final _experienceController = TextEditingController();
  final _fareController = TextEditingController(); // Added
  String _fareUnit = 'hr'; // Added

  // Step 3: Documents
  File? _licenseImage;
  File? _rcImage;
  File? _idProofImage;
  final _licenseNumberController = TextEditingController();

  // Step 4: Bank
  final _bankHolderController = TextEditingController();
  final _bankAccountController = TextEditingController();
  final _bankIfscController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _upiIdController = TextEditingController(); // Added

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(String type) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        if (type == 'license') _licenseImage = File(image.path);
        if (type == 'rc') _rcImage = File(image.path);
        if (type == 'id') _idProofImage = File(image.path);
      });
    }
  }

  bool _validateStep() {
    switch (_currentStep) {
      case 0:
        if (_nameController.text.isEmpty || _emailController.text.isEmpty || _phoneController.text.isEmpty || _passwordController.text.isEmpty) {
          _showError('Please fill all basic details');
          return false;
        }
        if (!_emailController.text.contains('@')) {
          _showError('Please enter a valid email');
          return false;
        }
        break;
      case 1:
        if (_modelController.text.isEmpty || _plateController.text.isEmpty || _colorController.text.isEmpty || _experienceController.text.isEmpty || _fareController.text.isEmpty) {
          _showError('Please fill all vehicle and fare details');
          return false;
        }
        break;
      case 2:
        if (_licenseNumberController.text.isEmpty || _licenseImage == null || _rcImage == null || _idProofImage == null) {
          _showError('Please upload all required documents');
          return false;
        }
        break;
      case 3:
        if (_bankHolderController.text.isEmpty || _bankAccountController.text.isEmpty || _bankIfscController.text.isEmpty || _bankNameController.text.isEmpty) {
          _showError('Please fill all bank details');
          return false;
        }
        break;
    }
    return true;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.red));
  }

  void _handleRegister() async {
    if (!_validateStep()) return;
    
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
        'vehicleColor': _colorController.text,
        'experience': int.tryParse(_experienceController.text) ?? 0,
        'serviceFares': [{
          'serviceType': selectedVehicle,
          'fare': double.tryParse(_fareController.text) ?? 0,
          'unit': _fareUnit
        }],
        'licenseNumber': _licenseNumberController.text,
        'licenseImage': _licenseImage?.path ?? '',
        'idProofImage': _idProofImage?.path ?? '',
        'vehicleRCImage': _rcImage?.path ?? '',
        'bankDetails': {
          'accountHolderName': _bankHolderController.text,
          'accountNumber': _bankAccountController.text,
          'ifscCode': _bankIfscController.text,
          'bankName': _bankNameController.text,
          'upiId': _upiIdController.text, // Added UPI
        }
      });

      if (mounted) {
        if (result['token'] != null) {
          final provider = Provider.of<CaptainProvider>(context, listen: false);
          await provider.saveSession(result['user'], result['token']);

          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Registration Under Review', style: TextStyle(fontWeight: FontWeight.bold)),
              content: const Text('Thank you for registering! Our team is reviewing your documents. You will be able to access the app once approved.'),
              actions: [
                ElevatedButton(
                  onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen())),
                  child: const Text('Understood'),
                ),
              ],
            ),
          );
        } else {
          _showError(result['message'] ?? 'Registration failed');
        }
      }
    } catch (e) {
      if (mounted) _showError('Error: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Captain Onboarding', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: _currentStep > 0
            ? IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => setState(() => _currentStep--))
            : null,
      ),
      body: Column(
        children: [
          _buildProgressIndicator(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: _buildStepContent(),
            ),
          ),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(4, (index) {
          bool isCompleted = index < _currentStep;
          bool isCurrent = index == _currentStep;
          return Expanded(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: isCompleted ? Colors.green : (isCurrent ? AppColors.primary : Colors.grey[300]),
                  child: isCompleted
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : Text('${index + 1}', style: TextStyle(fontSize: 12, color: isCurrent ? Colors.white : Colors.black54)),
                ),
                if (index < 3)
                  Expanded(
                    child: Container(
                      height: 2,
                      color: isCompleted ? Colors.green : Colors.grey[300],
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildStep1();
      case 1:
        return _buildStep2();
      case 2:
        return _buildStep3();
      case 3:
        return _buildStep4();
      default:
        return Container();
    }
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader('Basic Details', 'Create your captain account to start earning'),
        const SizedBox(height: 24),
        _buildTextField('Full Name', Icons.person_outline, _nameController),
        const SizedBox(height: 16),
        _buildTextField('Email Address', Icons.email_outlined, _emailController),
        const SizedBox(height: 16),
        _buildTextField('Phone Number', Icons.phone_android_outlined, _phoneController),
        const SizedBox(height: 16),
        _buildTextField('Password', Icons.lock_outline, _passwordController, isPassword: true),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader('Vehicle Information', 'Tell us about the vehicle you will use'),
        const SizedBox(height: 24),
        _buildVehicleSelector(),
        const SizedBox(height: 16),
        _buildTextField('Vehicle Model (e.g. Toyota Camry)', Icons.directions_car_outlined, _modelController),
        const SizedBox(height: 16),
        _buildTextField('Number Plate (e.g. ABC 1234)', Icons.numbers_outlined, _plateController),
        const SizedBox(height: 16),
        _buildTextField('Vehicle Color', Icons.palette_outlined, _colorController),
        const SizedBox(height: 16),
        _buildTextField('Driving Experience (Years)', Icons.history, _experienceController, keyboardType: TextInputType.number),
        const SizedBox(height: 24),
        const Text('Fare Amount', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: _buildTextField('Amount', Icons.payments_outlined, _fareController, keyboardType: TextInputType.number),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.withOpacity(0.2)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _fareUnit,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(value: 'hr', child: Text('/ hr')),
                      DropdownMenuItem(value: 'day', child: Text('/ day')),
                    ],
                    onChanged: (val) => setState(() => _fareUnit = val!),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader('Document Upload', 'Required for verification and approval'),
        const SizedBox(height: 24),
        _buildTextField('Driver License Number', Icons.featured_play_list_outlined, _licenseNumberController),
        const SizedBox(height: 24),
        _buildImagePicker('Driving License', _licenseImage, () => _pickImage('license')),
        const SizedBox(height: 16),
        _buildImagePicker('Vehicle RC (Registration)', _rcImage, () => _pickImage('rc')),
        const SizedBox(height: 16),
        _buildImagePicker('Identity Proof (Aadhar/Passport)', _idProofImage, () => _pickImage('id')),
      ],
    );
  }

  Widget _buildStep4() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader('Bank Details', 'For direct payouts of your weekly earnings'),
        const SizedBox(height: 24),
        _buildTextField('Account Holder Name', Icons.account_box_outlined, _bankHolderController),
        const SizedBox(height: 16),
        _buildTextField('Account Number', Icons.numbers, _bankAccountController),
        const SizedBox(height: 16),
        _buildTextField('IFSC Code', Icons.code, _bankIfscController),
        const SizedBox(height: 16),
        _buildTextField('Bank Name', Icons.account_balance_outlined, _bankNameController),
        const SizedBox(height: 16),
        _buildTextField('UPI ID (for instant pay)', Icons.qr_code_2_rounded, _upiIdController),
      ],
    );
  }

  Widget _buildHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(subtitle, style: const TextStyle(fontSize: 14, color: Colors.grey)),
      ],
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))]),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _currentStep--),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                child: const Text('Back'),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: _isLoading ? null : () {
                if (_currentStep < 3) {
                  if (_validateStep()) {
                    setState(() => _currentStep++);
                  }
                } else {
                  _handleRegister();
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              child: _isLoading 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text(_currentStep < 3 ? 'Continue' : 'Submit Registration', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String hint, IconData icon, TextEditingController controller, {bool isPassword = false, TextInputType? keyboardType}) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.withOpacity(0.2))),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: AppColors.primary),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        ),
      ),
    );
  }

  Widget _buildImagePicker(String label, File? image, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.withOpacity(0.3), style: BorderStyle.solid),
        ),
        child: image != null
            ? ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.file(image, fit: BoxFit.cover))
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_outlined, color: AppColors.primary, size: 32),
                  const SizedBox(height: 8),
                  Text('Upload $label', style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
                ],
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
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? Colors.white : AppColors.textPrimary),
              const SizedBox(height: 8),
              Text(type, style: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}
