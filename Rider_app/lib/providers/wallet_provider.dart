
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/api_service.dart';

class WalletProvider with ChangeNotifier {
  double _balance = 0.0;
  List<Map<String, dynamic>> _transactions = [];
  bool _isLoading = false;

  double get balance => _balance;
  List<Map<String, dynamic>> get transactions => _transactions;
  bool get isLoading => _isLoading;

  WalletProvider() {
    _loadBalance();
    _loadTransactions();
  }

  // Load from local storage for persistence
  Future<void> _loadBalance() async {
    final prefs = await SharedPreferences.getInstance();
    _balance = prefs.getDouble('wallet_balance') ?? 1250.00; // Default if first time
    notifyListeners();
  }

  Future<void> _loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final String? transactionsJson = prefs.getString('wallet_transactions');
    if (transactionsJson != null) {
      _transactions = List<Map<String, dynamic>>.from(json.decode(transactionsJson));
    } else {
      // Default dummy for first time if no API
       _transactions = [
        {'title': 'Ride Payment', 'date': 'Today, 10:30 AM', 'amount': -150.00, 'type': 'ride'},
        {'title': 'Wallet Top-up', 'date': 'Yesterday', 'amount': 500.00, 'type': 'topup'},
      ];
    }
    notifyListeners();
  }

  Future<void> addMoney(double amount) async {
    _balance += amount;
    _addTransaction('Wallet Top-up', amount, 'topup');
    await _saveToPrefs();
    notifyListeners();
  }

  Future<void> makePayment(double amount, String title) async {
    if (_balance >= amount) {
      _balance -= amount;
      _addTransaction(title, -amount, 'payment');
      await _saveToPrefs();
      notifyListeners();
    }
  }

  void _addTransaction(String title, double amount, String type) {
    final now = DateTime.now();
    final dateStr = "${now.day} ${_getMonth(now.month)}, ${_formatTime(now)}";
    
    _transactions.insert(0, {
      'title': title,
      'date': dateStr,
      'amount': amount,
      'type': type,
    });
    
    // Keep last 20
    if (_transactions.length > 20) {
      _transactions.removeLast();
    }
  }

  String _getMonth(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final minute = dt.minute.toString().padLeft(2, '0');
    return "$hour:$minute $ampm";
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('wallet_balance', _balance);
    await prefs.setString('wallet_transactions', json.encode(_transactions));
  }

  // Placeholder for real API sync
  Future<void> fetchFromApi(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      // If ApiService has wallet methods, call them here
      // e.g. final data = await ApiService.getWallet(userId);
      // _balance = data['balance'];
      // _transactions = data['transactions'];
    } catch (e) {
      debugPrint("Error fetching wallet: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
