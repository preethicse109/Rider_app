
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class CaptainProvider with ChangeNotifier {
  Map<String, dynamic>? _captain;
  String? _token;

  Map<String, dynamic>? get captain => _captain;
  String? get token => _token;

  bool get isAuthenticated => _token != null;
  
  String? get primaryVehicleType {
    // 1. If explicitly set serviceType (Acting Driver Mode), use that
    if (_captain != null && _captain!['serviceType'] != null) {
       final sType = _captain!['serviceType'];
       return sType == 'Cab' ? 'Car' : sType;
    }

    // 2. Fallback to Vehicle Fleet logic
    if (_captain == null || _captain!['vehicles'] == null) return null;
    final List vehicles = _captain!['vehicles'];
    if (vehicles.isEmpty) return null;
    
    // Find primary vehicle
    final primaryVehicle = vehicles.firstWhere(
      (v) => v['isPrimary'] == true,
      orElse: () => vehicles.first,
    );
    
    final type = primaryVehicle['type'];
    return type == 'Cab' ? 'Car' : type;
  }

  CaptainProvider() {
    _loadSession();
  }

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCaptain = prefs.getString('captain');
    final savedToken = prefs.getString('token');

    if (savedCaptain != null && savedToken != null) {
      _captain = json.decode(savedCaptain);
      _token = savedToken;
      notifyListeners();
    }
  }

  Future<void> saveSession(Map<String, dynamic> captain, String token) async {
    final prefs = await SharedPreferences.getInstance();
    // Strip large base64 images to prevent SharedPreferences size issues (TransactionTooLargeException)
    final Map<String, dynamic> cleanCaptain = _stripImages(captain);
    await prefs.setString('captain', json.encode(cleanCaptain));
    await prefs.setString('token', token);
    await prefs.setBool('has_device_registered', true);
    
    _captain = captain;
    _token = token;
    notifyListeners();
    notifyListeners();
  }

  Future<bool> hasDeviceRegistered() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('has_device_registered') ?? false;
  }

  Future<void> updateCaptainData(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> cleanCaptain = _stripImages(data);
    await prefs.setString('captain', json.encode(cleanCaptain));
    _captain = data;
    notifyListeners();
  }

  // Optimistic update to make UI feel instant
  void optimisticUpdate(Map<String, dynamic> partialData) {
    if (_captain != null) {
      _captain = {..._captain!, ...partialData};
      notifyListeners();
    }
  }

  void emitUpdate() {
    notifyListeners();
  }

  Map<String, dynamic> _stripImages(Map<String, dynamic> data) {
    final Map<String, dynamic> clone = Map<String, dynamic>.from(data);
    
    // Helper to check if string is a large base64
    bool isBase64(dynamic v) => v is String && v.startsWith('data:image');

    clone.forEach((key, value) {
      if (isBase64(value)) {
        clone[key] = "[IMAGE]"; // Placeholder
      } else if (value is Map<String, dynamic>) {
        clone[key] = _stripImages(value);
      } else if (value is List) {
         clone[key] = value.map((e) => e is Map<String, dynamic> ? _stripImages(e) : e).toList();
      }
    });
    return clone;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('captain');
    await prefs.remove('token');
    
    _captain = null;
    _token = null;
    notifyListeners();
  }
}
