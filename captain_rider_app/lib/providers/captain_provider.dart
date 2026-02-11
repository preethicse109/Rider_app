
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class CaptainProvider with ChangeNotifier {
  Map<String, dynamic>? _captain;
  String? _token;

  Map<String, dynamic>? get captain => _captain;
  String? get token => _token;

  bool get isAuthenticated => _token != null;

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
    await prefs.setString('captain', json.encode(captain));
    await prefs.setString('token', token);
    
    _captain = captain;
    _token = token;
    notifyListeners();
  }

  Future<void> updateCaptainData(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('captain', json.encode(data));
    _captain = data;
    notifyListeners();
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
