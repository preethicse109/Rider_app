
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import '../utils/app_colors.dart';
import '../providers/captain_provider.dart';
import '../services/api_service.dart';
import 'home_screen.dart';

class CompleteProfileScreen extends StatefulWidget {
  final int? startStep;
  const CompleteProfileScreen({super.key, this.startStep});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  late int _currentStep;
  bool _isLoading = false;

  // Step 1: Personal Details
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _dobController = TextEditingController();
  final _bloodGroupController = TextEditingController();
  String _gender = 'male';
  final _currentAddressController = TextEditingController();
  final _permanentAddressController = TextEditingController();

  // Step 2: Emergency & References
  final _emergencyNameController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _emergencyRelationController = TextEditingController();
  
  // References (2 required)
  final _ref1NameController = TextEditingController();
  final _ref1PhoneController = TextEditingController();
  final _ref2NameController = TextEditingController();
  final _ref2PhoneController = TextEditingController();

  // Step 3: Licenses & IDs
  final _licenseNumberController = TextEditingController();
  File? _profileImage;
  File? _licenseImage;
  File? _idProofImage;
  File? _panImage;

  // Step 4: Vehicle Details (Multiple supported)
  final List<VehicleData> _addedVehicles = [VehicleData()];
  int _activeVehicleIndex = 0; // For image picking context

  // Step 5: Bank Details
  final _bankHolderController = TextEditingController();
  final _bankAccountController = TextEditingController();
  final _bankIfscController = TextEditingController();
  final _bankNameController = TextEditingController();
  File? _passbookImage;
  String? _remoteProfile;
  String? _remoteLicense;
  String? _remoteId;
  String? _remotePan;
  String? _remoteBank;
  String _serviceType = 'Car'; // Default for acting_driver
  final _fareController = TextEditingController();
  String _fareUnit = 'hr'; // 'hr' or 'day' - will be updated based on captain type

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _currentStep = widget.startStep ?? 0;
    // Fetch fresh data before prefilling to avoid [IMAGE] loss
    WidgetsBinding.instance.addPostFrameCallback((_) async {
       await _fetchFreshData();
    });
  }

  Future<void> _fetchFreshData() async {
      final provider = Provider.of<CaptainProvider>(context, listen: false);
      if (provider.captain?['_id'] != null) {
        setState(() => _isLoading = true);
        try {
          final freshData = await ApiService.getCaptainProfile(provider.captain!['_id']);
          await provider.updateCaptainData(freshData);
          
          // Set default fare unit based on captain type
          final types = List<String>.from(freshData['captainTypes'] ?? []);
          if (types.contains('rental_only')) {
            _fareUnit = 'day'; // Rental captains default to daily pricing
          }
          
          _prefillData(); 
        } catch (e) {
          debugPrint("Error fetching fresh profile data: $e");
          if (mounted) _showError("Failed to load full profile. Please check internet connection.");
          // Fallback but warn
          _prefillData();
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      } else {
        _prefillData();
      }
  }

  void _prefillData() {
    final captain = Provider.of<CaptainProvider>(context, listen: false).captain;
    if (captain != null) {
      final types = List<String>.from(captain['captainTypes'] ?? []);
      
      _nameController.text = captain['name'] ?? '';
      _dobController.text = (captain['dob'] ?? '').toString().split('T')[0];
      _bloodGroupController.text = captain['bloodGroup'] ?? '';
      _gender = captain['gender'] ?? 'male';
      _currentAddressController.text = captain['address']?['current'] ?? '';
      _permanentAddressController.text = captain['address']?['permanent'] ?? '';
      _emergencyNameController.text = captain['emergencyContact']?['name'] ?? '';
      _emergencyPhoneController.text = captain['emergencyContact']?['phone'] ?? '';
      _emergencyRelationController.text = captain['emergencyContact']?['relationship'] ?? '';
      _licenseNumberController.text = captain['licenseNumber'] ?? '';

      // Prefill references
      final List<dynamic> refs = captain['references'] ?? [];
      if (refs.isNotEmpty) {
        _ref1NameController.text = refs[0]['name'] ?? '';
        _ref1PhoneController.text = refs[0]['phone'] ?? '';
        if (refs.length > 1) {
          _ref2NameController.text = refs[1]['name'] ?? '';
          _ref2PhoneController.text = refs[1]['phone'] ?? '';
        }
      }

      // Prefill remote images
      _remoteProfile = captain['profileImage'];
      _remoteLicense = captain['licenseImage'];
      _remoteId = captain['idProofImage'];
      _remotePan = captain['panCardImage'];
      _remoteBank = captain['bankDetails']?['passbookImage'];
      
      if (captain['bankDetails'] != null) {
        _bankNameController.text = captain['bankDetails']['bankName'] ?? '';
        _bankHolderController.text = captain['bankDetails']['accountHolderName'] ?? '';
        _bankAccountController.text = captain['bankDetails']['accountNumber'] ?? '';
        _bankIfscController.text = captain['bankDetails']['ifscCode'] ?? '';
      }

      // Resets vehicle entry for adding NEW vehicle. Existing ones are read-only.
      _addedVehicles.clear();
      _addedVehicles.add(VehicleData());
      
      // Prefill service type and fare for acting drivers
      if (types.contains('acting_driver') && captain['serviceType'] != null) {
        String srv = captain['serviceType'].toString();
        _serviceType = (srv == 'Cab' || srv == 'car') ? 'Car' : srv;
      }
      
      // Prefill fare for both acting drivers and rental captains
      final List<dynamic> fares = captain['serviceFares'] ?? [];
      if (fares.isNotEmpty) {
        // For acting drivers, find fare by service type
        if (types.contains('acting_driver') && _serviceType.isNotEmpty) {
          final serviceFare = fares.firstWhere(
            (f) => f['serviceType'] == _serviceType,
            orElse: () => null,
          );
          if (serviceFare != null) {
            _fareController.text = (serviceFare['fare'] ?? '').toString();
            _fareUnit = serviceFare['unit'] ?? 'hr';
          }
        }
        // For rental captains, just use the first fare (they only have one rate)
        else if (types.contains('rental_only')) {
          final firstFare = fares.first;
          _fareController.text = (firstFare['fare'] ?? '').toString();
          _fareUnit = firstFare['unit'] ?? 'day';
        }
      }
      
      setState(() {}); // Refresh UI
    }
  }

  Future<void> _pickImage(String type, ImageSource source) async {
    final XFile? image = await _picker.pickImage(
      source: source, 
      imageQuality: 30, // Higher compression
      maxWidth: 800,   // Smaller dimensions
      maxHeight: 800,
    );
    if (image != null) {
      setState(() {
        switch (type) {
          case 'profile': _profileImage = File(image.path); break;
          case 'license': _licenseImage = File(image.path); break;
          case 'id': _idProofImage = File(image.path); break;
          case 'pan': _panImage = File(image.path); break;
          case 'rc': _addedVehicles[_activeVehicleIndex].rc = File(image.path); break;
          case 'insurance': _addedVehicles[_activeVehicleIndex].insurance = File(image.path); break;
          case 'permit': _addedVehicles[_activeVehicleIndex].permit = File(image.path); break;
          case 'vehicle': _addedVehicles[_activeVehicleIndex].photo = File(image.path); break;
          case 'passbook': _passbookImage = File(image.path); break;
        }
      });
    }
  }

  void _showImageSourceDialog(String type) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Select Image Source', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _sourceOption(Icons.camera_alt, 'Camera', () {
                  Navigator.pop(context);
                  _pickImage(type, ImageSource.camera);
                }),
                _sourceOption(Icons.photo_library, 'Gallery', () {
                  Navigator.pop(context);
                  _pickImage(type, ImageSource.gallery);
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sourceOption(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: Icon(icon, color: AppColors.primary, size: 30),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  bool _validateStep() {
    switch (_currentStep) {
      case 0:
        if (_nameController.text.isEmpty || _passwordController.text.isEmpty || _dobController.text.isEmpty) {
          _showError('Please fill basic personal details');
          return false;
        }
        if (_profileImage == null && (_remoteProfile == null || _remoteProfile!.isEmpty || _remoteProfile == "[IMAGE]")) {
          _showError('Please capture or upload your profile photo');
          return false;
        }
        break;
      case 1:
        final captain = Provider.of<CaptainProvider>(context, listen: false).captain;
        final types = List<String>.from(captain?['captainTypes'] ?? []);
        bool isDriver = types.contains('acting_driver') || types.contains('acting_driver_self_vehicle');

        if (_emergencyPhoneController.text.isEmpty) {
          _showError('Emergency contact phone number is required');
          return false;
        }
        if (isDriver && _ref1PhoneController.text.isEmpty) {
          _showError('At least one reference phone number is required for drivers');
          return false;
        }
        break;
      case 2:
        final captain = Provider.of<CaptainProvider>(context, listen: false).captain;
        final types = List<String>.from(captain?['captainTypes'] ?? []);
        bool isDriver = types.contains('acting_driver') || types.contains('acting_driver_self_vehicle');

        if (isDriver) {
          if (_licenseNumberController.text.isEmpty) {
            _showError('Please enter license number');
            return false;
          }
          if (_licenseImage == null && (_remoteLicense == null || _remoteLicense!.isEmpty || _remoteLicense == "[IMAGE]")) {
            _showError('Please upload license photo');
            return false;
          }
        }
        if ((_idProofImage == null && (_remoteId == null || _remoteId!.isEmpty || _remoteId == "[IMAGE]")) || 
            (_panImage == null && (_remotePan == null || _remotePan!.isEmpty || _remotePan == "[IMAGE]"))) {
          _showError('Please upload both Aadhar/ID and PAN card photos');
          return false;
        }
        break;
      case 3: // Service Type and Fare (Acting Driver and Rental Captains)
        final captain = Provider.of<CaptainProvider>(context, listen: false).captain;
        final types = List<String>.from(captain?['captainTypes'] ?? []);
        
        // For acting drivers: require service type selection
        if (types.contains('acting_driver')) {
          if (_serviceType.isEmpty) {
             _serviceType = 'Car'; // Default
          }
        }
        
        // For both acting drivers and rental captains: require fare
        if (_fareController.text.isEmpty) {
          _showError('Please enter your fare amount');
          return false;
        }
        break;
      case 4: // Vehicle Details (Rental/Self Vehicle)
        final captain = Provider.of<CaptainProvider>(context, listen: false).captain;
        final types = List<String>.from(captain?['captainTypes'] ?? []);
        bool needsVehicle = types.contains('acting_driver_self_vehicle') || types.contains('rental_only');
        
        if (needsVehicle) {
           if (_addedVehicles.isEmpty) {
             // If accessed via "Add Vehicle" flow, there might be one empty slot. 
             // We check effective vehicles.
           }
           bool hasValid = false;
          // ... validaton loop ...
          for (var v in _addedVehicles) {
            // Ignore empty slots if we have at least one valid
            if (v.plate.text.isEmpty && v.model.text.isEmpty) continue;
            
            if (v.model.text.isEmpty || v.plate.text.isEmpty) {
              _showError('Please fill model and plate for all vehicles');
              return false;
            }
             if (v.rc == null && (v.remoteRc == null || v.remoteRc!.isEmpty || v.remoteRc == "[IMAGE]")) {
              _showError('Please upload RC for vehicle ${v.plate.text}');
              return false;
            }
            if (v.insurance == null && (v.remoteInsurance == null || v.remoteInsurance!.isEmpty || v.remoteInsurance == "[IMAGE]")) {
              _showError('Please upload Insurance for vehicle ${v.plate.text}');
              return false;
            }
            if (v.photo == null && (v.remotePhoto == null || v.remotePhoto!.isEmpty || v.remotePhoto == "[IMAGE]")) {
              _showError('Please upload photo for vehicle ${v.plate.text}');
              return false;
            }
            hasValid = true;
          }
          if (!hasValid) {
               _showError('Please add at least one vehicle');
               return false;
          }
        }
        break;
      case 5:
        if (_bankNameController.text.isEmpty || _bankAccountController.text.isEmpty || _bankIfscController.text.isEmpty) {
          _showError('Please fill out your bank details');
          return false;
        }
        if (_passbookImage == null && (_remoteBank == null || _remoteBank!.isEmpty || _remoteBank == "[IMAGE]")) {
          _showError('Please upload a photo of your Bank Passbook or Cancelled Cheque');
          return false;
        }
        break;
    }
    return true;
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

  Future<String?> _toBase64(File? file) async {
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    print("File size: ${(bytes.length / 1024).toStringAsFixed(2)} KB");
    return 'data:image/jpeg;base64,${base64Encode(bytes)}';
  }

  String? _cleanValue(String? val) {
    if (val == null || val.isEmpty || val == "[IMAGE]") return null;
    return val;
  }

  void _handleSubmit() async {
    print("Submitting profile application...");
    
    final provider = Provider.of<CaptainProvider>(context, listen: false);
    final captain = provider.captain;

    // Safety Check: Ensure no [IMAGE] placeholders exist in NEW vehicles
    for (var v in _addedVehicles) {
        if (v.plate.text.isNotEmpty) {
             if (v.rc == null && v.remoteRc == "[IMAGE]") {
                 _showError("Error: Vehicle RC image missing (New Vehicle). Please re-upload.");
                 return;
             }
        }
    }

    // Safety Check: Ensure no [IMAGE] placeholders exist in EXISTING vehicles
    final List<dynamic> existingVehicles = captain?['vehicles'] ?? [];
    for (var v in existingVehicles) {
        // If an existing vehicle has [IMAGE] as rcImage, we risk data loss if we submit now.
        // We only check rcImage as a proxy for completeness, or check all.
        if (v['rcImage'] == '[IMAGE]' || v['insuranceImage'] == '[IMAGE]' || v['vehicleFrontImage'] == '[IMAGE]') {
             _showError("Error: Existing vehicle data is incomplete (images missing). Please wait for profile to fully load or check connection.");
             return;
        }
    }

    setState(() => _isLoading = true);
    try {
      final captainId = captain?['_id'];
      
      if (captainId == null) {
        throw Exception("Captain identity not found. Please log in again.");
      }
      
      print("Processing images for Captain: $captainId");
      
      // Keep existing images if new ones aren't picked, filtering out placeholders
      final String? profileBase64 = _profileImage != null ? await _toBase64(_profileImage) : _cleanValue(captain?['profileImage']);
      final String? licenseBase64 = _licenseImage != null ? await _toBase64(_licenseImage) : _cleanValue(captain?['licenseImage']);
      final String? idBase64 = _idProofImage != null ? await _toBase64(_idProofImage) : _cleanValue(captain?['idProofImage']);
      final String? panBase64 = _panImage != null ? await _toBase64(_panImage) : _cleanValue(captain?['panCardImage']);
      final String? bankBase64 = _passbookImage != null ? await _toBase64(_passbookImage) : _cleanValue(captain?['bankDetails']?['passbookImage']);

      List<Map<String, dynamic>> vehiclesData = [];

      // 1. Add Existing Vehicles (Preserve them)
      for (var v in existingVehicles) {
          vehiclesData.add({
              'model': v['model'],
              'plateNumber': v['plateNumber'],
              'color': v['color'] ?? 'white',
              'type': v['type'],
              'isPrimary': v['isPrimary'] ?? false,
              // We trust these are full Base64 strings because of safety check above
              'rcImage': v['rcImage'], 
              'insuranceImage': v['insuranceImage'],
              'permitImage': v['permitImage'],
              'vehicleFrontImage': v['vehicleFrontImage'],
              'status': v['status'] ?? 'available',
          });
      }

      // Prepare Service Fares
      final List<dynamic> existingFares = captain?['serviceFares'] ?? [];
      final Map<String, dynamic> faresMap = {
        for (var f in existingFares) f['serviceType'].toString(): f
      };
      
      // Handle fare submission based on captain type
      final types = List<String>.from(captain?['captainTypes'] ?? []);
      
      if (types.contains('acting_driver') && _serviceType.isNotEmpty) {
        // For acting drivers: update fare for selected service type
        faresMap[_serviceType] = {
          'serviceType': _serviceType,
          'fare': double.tryParse(_fareController.text) ?? 0,
          'unit': _fareUnit
        };
      } else if (types.contains('rental_only')) {
        // For rental captains: update with a generic service type or use first existing
        String fareKey = existingFares.isNotEmpty ? existingFares.first['serviceType'].toString() : 'rental';
        faresMap[fareKey] = {
          'serviceType': fareKey,
          'fare': double.tryParse(_fareController.text) ?? 0,
          'unit': _fareUnit
        };
      }
      
      final List<Map<String, dynamic>> finalServiceFares = faresMap.values.map((e) => Map<String, dynamic>.from(e)).toList();

      // 2. Add New Vehicles
      for (int i = 0; i < _addedVehicles.length; i++) {
        final v = _addedVehicles[i];
        if (v.plate.text.isEmpty) continue;
        
        vehiclesData.add({
          'model': v.model.text,
          'plateNumber': v.plate.text,
          'color': 'white',
          'type': v.type,
          'isPrimary': vehiclesData.isEmpty && i == 0, // Primary if it's the first ever vehicle
          'rcImage': v.rc != null ? await _toBase64(v.rc) : _cleanValue(v.remoteRc),
          'insuranceImage': v.insurance != null ? await _toBase64(v.insurance) : _cleanValue(v.remoteInsurance),
          'permitImage': v.permit != null ? await _toBase64(v.permit) : _cleanValue(v.remotePermit),
          'vehicleFrontImage': v.photo != null ? await _toBase64(v.photo) : _cleanValue(v.remotePhoto),
          'status': 'available',
        });
      }

      // Determine correct serviceType based on role
      String finalServiceType;
      if (types.contains('acting_driver')) {
        // For acting drivers: use the manually selected service type from Step 3
        finalServiceType = _serviceType.isNotEmpty ? _serviceType : 'Car';
      } else {
        // For rental captains and others: keep existing service type or default
        finalServiceType = captain?['serviceType']?.toString() ?? 'Car';
      }

      final updateData = {
        'name': _nameController.text,
        'password': _passwordController.text.isNotEmpty ? _passwordController.text : null,
        'dob': _dobController.text,
        'gender': _gender,
        'bloodGroup': _bloodGroupController.text,
        'profileImage': profileBase64,
        'address': {
          'current': _currentAddressController.text,
          'permanent': _permanentAddressController.text,
        },
        'emergencyContact': {
          'name': _emergencyNameController.text,
          'phone': _emergencyPhoneController.text,
          'relationship': _emergencyRelationController.text,
        },
        'references': [
          {'name': _ref1NameController.text, 'phone': _ref1PhoneController.text, 'address': 'N/A'},
          {'name': _ref2NameController.text, 'phone': _ref2PhoneController.text, 'address': 'N/A'},
        ],
        'licenseNumber': _licenseNumberController.text,
        'licenseImage': licenseBase64,
        'idProofImage': idBase64,
        'panCardImage': panBase64,
        'vehicles': vehiclesData,
        'serviceType': finalServiceType,
        'serviceFares': finalServiceFares,
        'bankDetails': {
          'accountHolderName': _bankHolderController.text,
          'accountNumber': _bankAccountController.text,
          'ifscCode': _bankIfscController.text,
          'bankName': _bankNameController.text,
          'passbookImage': bankBase64,
        },
      };
      
      // CRITICAL CHANGE: Only set status to pending if user is NOT active
      if (captain?['status'] != 'active') {
          updateData['status'] = 'pending';
      } else {
          // If active, we don't change status, effectively keeping it active.
          // The new vehicle will be added to the array.
          // Note: Backend validation requires status='pending' to enforce checks, 
          // but we want to bypass full re-verification blocking.
          // However, we still want to save the new vehicle.
      }

      print("Sending request to backend... Payload size: Approx ${json.encode(updateData).length / 1024} KB");
      
      final result = await ApiService.updateCaptainStatus(captainId, updateData);
      
      print("Submission successful!");
      if (mounted) {
        await provider.updateCaptainData(result);
        Navigator.pop(context); // Go back to previous screen (Rental or Profile)
        // If we came from RentalManagement, we just pop.
        // If we came from 'Complete Registration' button in Profile (startStep 0), we might want to go to Home.
        if (widget.startStep == null || widget.startStep == 0) {
             Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
        }
      }
    } catch (e) {
      print("Submission Error: $e");
      if (mounted) _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Complete Profile', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildProgressIndicator(),
          Expanded(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: _buildStepContent())),
          _buildFooter(),
        ],
      ),
    );
  }

  List<int> _getSteps() {
    final captain = Provider.of<CaptainProvider>(context, listen: false).captain;
    final types = List<String>.from(captain?['captainTypes'] ?? []);
    
    List<int> steps = [0, 1, 2]; // Personal (0), Contacts (1), Legal (2)
    

    // Step 3: Service Type and Fare (ONLY for Pure Acting Driver and Rental Captains)
    if (types.contains('acting_driver') || types.contains('rental_only')) {
      steps.add(3);
    }

    // Step 4: Vehicle Details (For 'rental_only' OR 'acting_driver_self_vehicle')
    if (types.contains('acting_driver_self_vehicle') || types.contains('rental_only')) {
      steps.add(4);
    }
    
    steps.add(5); // Bank (5)
    return steps;
  }

  Widget _buildProgressIndicator() {
    final steps = _getSteps();
    final totalSteps = steps.length;
    final currentStepIndex = steps.indexOf(_currentStep);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Step ${currentStepIndex + 1} of $totalSteps', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
              Text('${((currentStepIndex + 1) / totalSteps * 100).toInt()}%', style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (currentStepIndex + 1) / totalSteps,
              minHeight: 8,
              backgroundColor: Colors.grey[200],
              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0: return _stepPersonal();
      case 1: return _stepContacts();
      case 2: return _stepDocuments();
      case 3: return _stepServiceType();
      case 4: return _stepVehicle();
      case 5: return _stepBank();
      default: return Container();
    }
  }

  Widget _stepServiceType() {
    final captain = Provider.of<CaptainProvider>(context, listen: false).captain;
    final types = List<String>.from(captain?['captainTypes'] ?? []);
    final bool isActingDriver = types.contains('acting_driver');
    final bool isRentalOnly = types.contains('rental_only');
    
    final List<Map<String, dynamic>> options = [
      {'label': 'Bike', 'value': 'Bike', 'icon': Icons.two_wheeler_rounded, 'desc': 'Two-Wheeler Expert'},
      {'label': 'Auto', 'value': 'Auto', 'icon': Icons.electric_rickshaw_rounded, 'desc': 'Rickshaw Specialist'},
      {'label': 'Car / Cab', 'value': 'Car', 'icon': Icons.local_taxi_rounded, 'desc': 'Professional Sedan/SUV'},
      {'label': 'Heavy', 'value': 'Truck', 'icon': Icons.local_shipping_rounded, 'desc': 'Heavy Vehicle Driver'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isRentalOnly ? 'Rental Pricing' : 'Service Category',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          isRentalOnly 
            ? 'Set your daily rental rates for your vehicles.'
            : 'Switch between vehicle categories to appear in different rider searches.',
          style: const TextStyle(color: Colors.grey, fontSize: 14),
        ),
        const SizedBox(height: 32),
        
        // Show service type selection ONLY for acting drivers
        if (isActingDriver) ...[
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.1,
            ),
            itemCount: options.length,
            itemBuilder: (context, index) {
              final option = options[index];
              final bool isSelected = _serviceType == option['value'];

              return GestureDetector(
                onTap: () => setState(() => _serviceType = option['value']),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary.withOpacity(0.05) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : Colors.grey.shade200,
                      width: isSelected ? 2 : 1,
                    ),
                    boxShadow: isSelected ? [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ] : [],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        option['icon'],
                        size: 40,
                        color: isSelected ? AppColors.primary : Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        option['label'],
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isSelected ? AppColors.primary : AppColors.textPrimary,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        option['desc'],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
        
        // Show fare section for both acting drivers and rental captains
        if ((isActingDriver && _serviceType.isNotEmpty) || isRentalOnly) ...[
          const SizedBox(height: 32),
          const Text('Fare Amount', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('How much do you charge for this service?', style: TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _fareController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Enter amount',
                    prefixText: '₹ ',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _fareUnit,
                      items: isRentalOnly 
                        ? const [DropdownMenuItem(value: 'day', child: Text('/ Day'))]
                        : const [
                            DropdownMenuItem(value: 'hr', child: Text('/ Hour')),
                            DropdownMenuItem(value: 'day', child: Text('/ Day')),
                          ],
                      onChanged: isRentalOnly ? null : (val) => setState(() => _fareUnit = val!),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 32),
        // Show info container for acting drivers (with service type) or rental captains
        if ((isActingDriver && _serviceType.isNotEmpty) || isRentalOnly)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.blue, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isRentalOnly 
                      ? 'Your rental fleet will be available for daily rentals at the rates you set.'
                      : 'You are currently set as a ${_serviceType.toUpperCase()} specialist. Riders will find you under this category.',
                    style: TextStyle(color: Colors.blue.shade900, fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _stepPersonal() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Personal Information', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 20),
      Center(child: _profilePicker()),
      const SizedBox(height: 24),
      _field('Full Name', Icons.person_outline, _nameController),
      const SizedBox(height: 16),
      _field('Set Password', Icons.lock_outline, _passwordController, isPassword: true),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(child: _field('Date of Birth', Icons.calendar_today, _dobController, hint: 'YYYY-MM-DD')),
        const SizedBox(width: 16),
        Expanded(child: _field('Blood Group', Icons.bloodtype_outlined, _bloodGroupController)),
      ]),
      const SizedBox(height: 16),
      const Text('Gender', style: TextStyle(fontWeight: FontWeight.bold)),
      Row(children: [
        _genderRadio('male', 'Male'),
        _genderRadio('female', 'Female'),
        _genderRadio('other', 'Other'),
      ]),
      const SizedBox(height: 16),
      _field('Current Address', Icons.home_outlined, _currentAddressController, maxLines: 2),
      const SizedBox(height: 16),
      _field('Permanent Address', Icons.location_city_outlined, _permanentAddressController, maxLines: 2),
    ]);
  }

  Widget _stepContacts() {
    final captain = Provider.of<CaptainProvider>(context, listen: false).captain;
    final types = List<String>.from(captain?['captainTypes'] ?? []);
    bool isDriver = types.contains('acting_driver') || types.contains('acting_driver_self_vehicle');

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Emergency & References', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 24),
      const Text('Emergency Contact', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
      const SizedBox(height: 12),
      _field('Contact Name', Icons.person, _emergencyNameController),
      const SizedBox(height: 12),
      _field('Phone Number', Icons.phone, _emergencyPhoneController, keyboardType: TextInputType.phone),
      const SizedBox(height: 12),
      _field('Relationship', Icons.group_outlined, _emergencyRelationController),
      if (isDriver) ...[
        const SizedBox(height: 32),
        const Text('Work References', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
        const SizedBox(height: 12),
        _field('Reference 1 Name', Icons.person_add_alt, _ref1NameController),
        const SizedBox(height: 12),
        _field('Reference 1 Phone', Icons.phone, _ref1PhoneController, keyboardType: TextInputType.phone),
        const Divider(height: 32),
        _field('Reference 2 Name', Icons.person_add_alt, _ref2NameController),
        const SizedBox(height: 12),
        _field('Reference 2 Phone', Icons.phone, _ref2PhoneController, keyboardType: TextInputType.phone),
      ],
    ]);
  }

  Widget _stepDocuments() {
    final captain = Provider.of<CaptainProvider>(context, listen: false).captain;
    final types = List<String>.from(captain?['captainTypes'] ?? []);
    bool isDriver = types.contains('acting_driver') || types.contains('acting_driver_self_vehicle');

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Legal Documents', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 24),
      if (isDriver) ...[
        _field('License Number', Icons.credit_card, _licenseNumberController),
        const SizedBox(height: 24),
        _upload('Driving License (Front)', _licenseImage, 'license', remoteUrl: _remoteLicense),
        const SizedBox(height: 16),
      ],
      _upload('Aadhar/ID Card', _idProofImage, 'id', remoteUrl: _remoteId),
      const SizedBox(height: 16),
      _upload('PAN Card', _panImage, 'pan', remoteUrl: _remotePan),
    ]);
  }

  Widget _buildVehicleImage(String? imageSource) {
    if (imageSource == null || imageSource.isEmpty || imageSource == '[IMAGE]') {
      return const Icon(Icons.directions_car, color: Colors.grey);
    }
    
    try {
      if (imageSource.startsWith('http')) {
        return Image.network(imageSource, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.broken_image, color: Colors.grey));
      }
      
      // Assume Base64
      final clean = imageSource.split(',').last.replaceAll('\n', '').trim();
      return Image.memory(
          base64Decode(clean), 
          fit: BoxFit.cover,
          errorBuilder: (_,__,___) => const Icon(Icons.broken_image, color: Colors.grey),
      );
    } catch (e) {
      print("Image render error: $e");
      return const Icon(Icons.error_outline, color: Colors.red);
    }
  }

  Widget _stepVehicle() {
    final captain = Provider.of<CaptainProvider>(context, listen: false).captain;
    final List<dynamic> existingVehicles = captain?['vehicles'] ?? [];

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      
      // 1. Existing Vehicles (Read Only)
      if (existingVehicles.isNotEmpty) ...[
         const Text('Registered Vehicles', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
         const SizedBox(height: 16),
         ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: existingVehicles.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final v = existingVehicles[index];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                     // Thumbnail of vehicle (if available)
                     Container(
                       width: 60, height: 60,
                       clipBehavior: Clip.antiAlias,
                       decoration: BoxDecoration(
                         color: Colors.grey.shade200,
                         borderRadius: BorderRadius.circular(8),
                       ),
                       child: _buildVehicleImage(v['vehicleFrontImage']),
                     ),
                     const SizedBox(width: 16),
                     Expanded(
                       child: Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           Text(v['model'] ?? 'Unknown Model', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                           Text(v['plateNumber'] ?? 'No Plate', style: const TextStyle(color: Colors.grey)),
                           const SizedBox(height: 4),
                           Container(
                             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                             decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                             child: Text(v['status'] ?? 'Active', style: const TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold)),
                           )
                         ],
                       ),
                     ),
                     IconButton(
                       onPressed: () {
                         setState(() {
                           // Remove from existing vehicles list in local provider state
                           Provider.of<CaptainProvider>(context, listen: false).captain!['vehicles'].removeAt(index);
                         });
                       },
                       icon: const Icon(Icons.delete_outline, color: Colors.red),
                     ),
                     const Icon(Icons.check_circle, color: Colors.green),
                  ],
                ),
              );
            },
         ),
         const SizedBox(height: 32),
         const Divider(),
         const SizedBox(height: 24),
      ],

      // 2. Add New Vehicle Form
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Add New Vehicle', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          TextButton.icon(
            onPressed: () => setState(() => _addedVehicles.add(VehicleData())),
            icon: const Icon(Icons.add_circle_outline),
            label: const Text('Add Another'),
          ),
        ],
      ),
      const Text('Register new vehicles to be added to your profile.', style: TextStyle(color: Colors.grey, fontSize: 12)),
      const SizedBox(height: 24),
      ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _addedVehicles.length,
        separatorBuilder: (context, index) => const Divider(height: 48),
        itemBuilder: (context, index) {
          final v = _addedVehicles[index];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(radius: 12, backgroundColor: AppColors.primary, child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontSize: 12))),
                  const SizedBox(width: 8),
                  Text('New Vehicle ${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  const Spacer(),
                  // Allow deleting ONLY new vehicles
                  if (_addedVehicles.length > 1)
                    IconButton(onPressed: () => setState(() => _addedVehicles.removeAt(index)), icon: const Icon(Icons.delete_outline, color: Colors.red)),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: v.type,
                items: const [
                  DropdownMenuItem(value: 'Bike', child: Text('Bike')),
                  DropdownMenuItem(value: 'Auto', child: Text('Auto')),
                  DropdownMenuItem(value: 'Car', child: Text('Car / Cab')),
                ],
                onChanged: (val) => setState(() => v.type = val),
                 decoration: InputDecoration(
                  labelText: 'Vehicle Type',
                  prefixIcon: const Icon(Icons.directions_car, color: AppColors.primary),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              _field('Vehicle Model', Icons.car_repair, v.model),
              const SizedBox(height: 12),
              _field('Plate Number', Icons.tag, v.plate),
              const SizedBox(height: 24),
              _activeVehicleUpload('Vehicle RC Copy', v.rc, 'rc', index),
              const SizedBox(height: 12),
              _activeVehicleUpload('Insurance Policy', v.insurance, 'insurance', index),
              const SizedBox(height: 12),
              _activeVehicleUpload('Permit Card', v.permit, 'permit', index),
              const SizedBox(height: 12),
              _activeVehicleUpload('Vehicle Front Photo', v.photo, 'vehicle', index),
            ],
          );
        },
      ),
    ]);
  }

  Widget _activeVehicleUpload(String label, File? file, String type, int index) {
    return GestureDetector(
      onTap: () {
        _activeVehicleIndex = index;
        _showImageSourceDialog(type);
      },
      child: _upload(label, file, type, bypassOnTap: true),
    );
  }

  Widget _stepBank() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Payout Settings', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 24),
      _field('Bank Name', Icons.account_balance, _bankNameController),
      const SizedBox(height: 12),
      _field('Account Holder', Icons.person, _bankHolderController),
      const SizedBox(height: 12),
      _field('Account Number', Icons.numbers, _bankAccountController),
      const SizedBox(height: 12),
      _field('IFSC Code', Icons.code, _bankIfscController),
      const SizedBox(height: 24),
      _upload('Bank Passbook/Cheque Photo', _passbookImage, 'passbook', remoteUrl: _remoteBank),
    ]);
  }

  Widget _profilePicker() {
    return GestureDetector(
      onTap: () => _showImageSourceDialog('profile'),
      child: CircleAvatar(
        radius: 60,
        backgroundColor: Colors.white,
        backgroundImage: _profileImage != null 
          ? FileImage(_profileImage!) 
          : (_remoteProfile != null && _remoteProfile != "[IMAGE]" ? NetworkImage(_remoteProfile!) : null) as ImageProvider?,
        child: (_profileImage == null && (_remoteProfile == null || _remoteProfile == "[IMAGE]")) 
          ? const Icon(Icons.add_a_photo, size: 40, color: AppColors.primary) 
          : null,
      ),
    );
  }

  Widget _genderRadio(String val, String label) {
    return Row(children: [
      Radio(value: val, groupValue: _gender, onChanged: (v) => setState(() => _gender = v.toString())),
      Text(label),
    ]);
  }

  Widget _field(String label, IconData icon, TextEditingController controller, {bool isPassword = false, TextInputType? keyboardType, int maxLines = 1, String? hint}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.primary),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _upload(String label, File? file, String type, {bool bypassOnTap = false, String? remoteUrl}) {
    bool isUploaded = file != null || (remoteUrl != null && remoteUrl.isNotEmpty);
    return GestureDetector(
      onTap: bypassOnTap ? null : () => _showImageSourceDialog(type),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade300)),
        child: Row(children: [
          Icon(isUploaded ? Icons.check_circle : Icons.upload_file, color: isUploaded ? Colors.green : Colors.grey),
          const SizedBox(width: 16),
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500))),
          if (isUploaded) const Icon(Icons.image, color: AppColors.primary),
        ]),
      ),
    );
  }

  Widget _buildFooter() {
    final steps = _getSteps();
    final currentStepIndex = steps.indexOf(_currentStep);
    final isLastStep = currentStepIndex == steps.length - 1;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: Row(children: [
        if (currentStepIndex > 0)
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                setState(() => _currentStep = steps[currentStepIndex - 1]);
              },
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Back'),
            ),
          ),
        if (currentStepIndex > 0) const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: _isLoading ? null : () {
              if (!isLastStep) {
                if (_validateStep()) {
                  setState(() => _currentStep = steps[currentStepIndex + 1]);
                }
              } else {
                _handleSubmit();
              }
            },
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: AppColors.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: _isLoading 
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
              : Text(isLastStep ? 'Submit Application' : 'Next Step'),
          ),
        ),
      ]),
    );
  }
}

class VehicleData {
  final TextEditingController model = TextEditingController();
  final TextEditingController plate = TextEditingController();
  String? type = 'Bike'; // Default to Bike
  File? rc;
  File? insurance;
  File? permit;
  File? photo;
  String? remoteRc;
  String? remoteInsurance;
  String? remotePermit;
  String? remotePhoto;
}
