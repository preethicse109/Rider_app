import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://192.168.137.1:5000/api'; // Desktop/Emulator localhost

  // --- Auth API ---
  static Future<dynamic> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/captain/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'email': email, 'password': password}),
    );
    return json.decode(response.body);
  }

  static Future<dynamic> register(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/captain/register'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );
    return json.decode(response.body);
  }

  static Future<dynamic> phoneLogin(String phone) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/captain/phone-login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'phone': phone}),
    );
    return json.decode(response.body);
  }

  // --- Captain Specific API ---
  static Future<List<dynamic>> getPendingRides() async {
    final response = await http.get(Uri.parse('$baseUrl/rides')); 
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load rides');
    }
  }

  static Future<dynamic> updateCaptainStatus(String id, Map<String, dynamic> data) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/captains/$id'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );
    return json.decode(response.body);
  }

  static Future<dynamic> acceptRide(String rideId, String captainId) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/rides/$rideId'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'captain': captainId,
        'status': 'accepted',
      }),
    );
    return json.decode(response.body);
  }

  static Future<dynamic> updateRideStatus(String rideId, String status) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/rides/$rideId'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'status': status,
      }),
    );
    return json.decode(response.body);
  }
}
