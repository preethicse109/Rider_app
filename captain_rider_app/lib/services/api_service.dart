import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://192.168.58.248:5000/api'; 
  static final http.Client _client = http.Client();

  // --- Auth API ---
  static Future<dynamic> login(String phone, String password) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/auth/captain/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'phone': phone, 'password': password}),
    );
    return json.decode(response.body);
  }

  static Future<dynamic> register(Map<String, dynamic> data) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/auth/captain/register'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );
    return json.decode(response.body);
  }

  static Future<dynamic> phoneLogin(String phone) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/auth/captain/phone-login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'phone': phone}),
    );
    return json.decode(response.body);
  }

  static Future<dynamic> verifyOtp(String phone, String otp, {List<String>? captainTypes}) async {
    final Map<String, dynamic> data = {
      'phone': phone,
      'otp': otp,
    };
    if (captainTypes != null) {
      data['captainTypes'] = captainTypes;
    }
    
    final response = await _client.post(
      Uri.parse('$baseUrl/auth/captain/verify-otp'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );
    return json.decode(response.body);
  }

  // --- Captain Specific API ---
  static Future<List<dynamic>> getPendingRides({double? lat, double? lon, String? vehicleType, String? serviceType}) async {
    String query = '';
    if (lat != null && lon != null) {
      query = '?lat=$lat&lon=$lon&radius=10000'; 
      if (vehicleType != null && vehicleType.isNotEmpty) {
        query += '&vehicleType=$vehicleType';
      }
      if (vehicleType == null && serviceType != null) {
          query += '&serviceType=$serviceType';
      } else if (serviceType != null) {
          query += '&serviceType=$serviceType';
      }
    }
    final uri = Uri.parse('$baseUrl/rides$query');

    final response = await _client.get(uri); 
    
    if (response.statusCode == 200) {
      return List<dynamic>.from(json.decode(response.body));
    } else {
      throw Exception('Failed to load rides: ${response.body}');
    }
  }

  static Future<dynamic> updateCaptainStatus(String id, Map<String, dynamic> data) async {
    try {
      final response = await _client.patch(
        Uri.parse('$baseUrl/captains/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(data),
      ).timeout(const Duration(seconds: 45));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return json.decode(response.body);
      } else {
        String errorMessage = 'Status ${response.statusCode}';
        try {
          final errorData = json.decode(response.body);
          errorMessage = errorData['message'] ?? errorMessage;
        } catch (_) {
          if (response.statusCode == 413) {
            errorMessage = "Image files are too large.";
          }
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      throw Exception('Network Error: $e');
    }
  }

  static Future<dynamic> acceptRide(String rideId, String captainId) async {
    final response = await _client.patch(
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
    final response = await _client.patch(
      Uri.parse('$baseUrl/rides/$rideId'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'status': status,
      }),
    );
    return json.decode(response.body);
  }
  static Future<dynamic> updateRideStatusWithOTP(String rideId, String status, String otp) async {
    final response = await _client.patch(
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
    final response = await _client.get(Uri.parse('$baseUrl/captains/$id'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load profile');
    }
  }

  static Future<List<dynamic>> getCaptainReviews(String captainId) async {
    final response = await _client.get(Uri.parse('$baseUrl/rides/captain-reviews/$captainId'));
    if (response.statusCode == 200) {
      return List<dynamic>.from(json.decode(response.body));
    } else {
      throw Exception('Failed to load reviews');
    }
  }

  static Future<List<dynamic>> getCaptainRides(String captainId) async {
    final response = await _client.get(Uri.parse('$baseUrl/rides/captain/$captainId'));
    if (response.statusCode == 200) {
      return List<dynamic>.from(json.decode(response.body));
    } else {
      throw Exception('Failed to load rides');
    }
  }

  // --- Booking API for Captain ---
  static Future<List<dynamic>> getCaptainBookings(String captainId) async {
    final response = await _client.get(Uri.parse('$baseUrl/bookings/captain/$captainId'));
    if (response.statusCode == 200) {
      return List<dynamic>.from(json.decode(response.body));
    } else {
      throw Exception('Failed to load bookings');
    }
  }

  static Future<dynamic> updateBookingStatus(String bookingId, String status) async {
    final response = await _client.patch(
      Uri.parse('$baseUrl/bookings/$bookingId/status'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'status': status}),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to update booking status');
    }
  }

  // --- Routing API (OSRM) ---
  static Future<List<dynamic>?> getRoute(double startLat, double startLon, double endLat, double endLon) async {
    final url = 'https://router.project-osrm.org/route/v1/driving/$startLon,$startLat;$endLon,$endLat?overview=full&geometries=geojson';
    try {
      final response = await _client.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['routes'] != null && (data['routes'] as List).isNotEmpty) {
          final coordinates = data['routes'][0]['geometry']['coordinates'] as List;
          return coordinates;
        }
      }
      return null;
    } catch (e) {
      print("Routing error: $e");
      return null;
    }
  }
}
