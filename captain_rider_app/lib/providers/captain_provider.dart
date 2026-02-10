import 'package:flutter/material.dart';

class CaptainModel {
  String name;
  String email;
  String phone;
  String vehicleType;
  String vehicleModel;
  String plateNumber;
  String vehicleColor;
  bool isVerified;

  CaptainModel({
    this.name = 'Captain Arun Kumar',
    this.email = 'arun.kumar@example.com',
    this.phone = '+91 98765 43210',
    this.vehicleType = 'Car',
    this.vehicleModel = 'Maruti Suzuki Swift',
    this.plateNumber = 'KA 01 MG 1234',
    this.vehicleColor = 'Midnight Blue',
    this.isVerified = false,
  });
}

class CaptainProvider with ChangeNotifier {
  CaptainModel _captain = CaptainModel();

  CaptainModel get captain => _captain;

  void updateCaptain(CaptainModel newCaptain) {
    _captain = newCaptain;
    notifyListeners();
  }

  void setVerification(bool status) {
    _captain.isVerified = status;
    notifyListeners();
  }
}
