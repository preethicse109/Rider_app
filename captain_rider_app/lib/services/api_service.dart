import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://192.168.58.248:5000/api'; // Desktop/Emulator localhost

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
  static Future<List<dynamic>> getPendingRides({double? lat, double? lon}) async {
    String query = '';
    if (lat != null && lon != null) {
      query = '?lat=$lat&lon=$lon&radius=5000';
    }
    final uri = Uri.parse('$baseUrl/rides$query');
    print("Fetching rides from: $uri"); // Debug log

    final response = await http.get(uri); 
    
    if (response.statusCode == 200) {
      return List<dynamic>.from(json.decode(response.body));
    } else {
      print("Failed to load rides: ${response.statusCode} - ${response.body}"); // Debug log
      throw Exception('Failed to load rides: ${response.body}');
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
  static Future<dynamic> updateRideStatusWithOTP(String rideId, String status, String otp) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/rides/$rideId'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'status': status,
        'otp': otp,
      }),
    );
    
    if (response.statusCode != 200) {
      throw Exception(json.decode(response.body)['message'] ?? 'Failed to update ride');
    }
    
    return json.decode(response.body);
  }
  static Future<dynamic> getCaptainProfile(String id) async {
    final response = await http.get(Uri.parse('$baseUrl/captains/$id'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load profile');
    }
  }

  static Future<List<dynamic>> getCaptainReviews(String captainId) async {
    final response = await http.get(Uri.parse('$baseUrl/rides/captain-reviews/$captainId'));
    if (response.statusCode == 200) {
      return List<dynamic>.from(json.decode(response.body));
    } else {
      throw Exception('Failed to load reviews');
    }
  }

  static Future<List<dynamic>> getCaptainRides(String captainId) async {
    final response = await http.get(Uri.parse('$baseUrl/rides/captain/$captainId'));
    if (response.statusCode == 200) {
      return List<dynamic>.from(json.decode(response.body));
    } else {
      throw Exception('Failed to load rides');
    }
  }
}
