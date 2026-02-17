import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://192.168.58.72:5000/api'; // Desktop/Emulator localhost

  // For Android Emulator, use 'http://10.0.2.2:5000/api'
  // static const String baseUrl = 'http://10.0.2.2:5000/api';

  // --- Auth API ---
  static Future<dynamic> riderPhoneLogin(String phone) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/rider/phone-login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'phone': phone}),
    );
    return json.decode(response.body);
  }

  static Future<dynamic> riderVerifyOtp(String phone, String otp) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/rider/verify-otp'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'phone': phone, 'otp': otp}),
    );
    return json.decode(response.body);
  }

  static Future<dynamic> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/rider/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'email': email, 'password': password}),
    );
    return json.decode(response.body);
  }

  static Future<dynamic> register(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/rider/register'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );
    return json.decode(response.body);
  }

  // --- Rider API ---
  static Future<List<dynamic>> getRiders() async {
    final response = await http.get(Uri.parse('$baseUrl/riders'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load riders');
    }
  }

  static Future<dynamic> createRider(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/riders'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );
    return json.decode(response.body);
  }

  static Future<List<dynamic>> getRiderRides(String riderId) async {
    final response = await http.get(Uri.parse('$baseUrl/rides/rider/$riderId'));
    return json.decode(response.body);
  }

  // --- Captain Specific API ---
  static Future<List<dynamic>> getCaptains() async {
    final response = await http.get(Uri.parse('$baseUrl/captains'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load captains');
    }
  }

  // --- Ride API ---
  static Future<dynamic> requestRide(Map<String, dynamic> rideData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/rides'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(rideData),
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
       return json.decode(response.body);
    } else {
       throw Exception('Failed to request ride: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> getRide(String rideId) async {
    final response = await http.get(Uri.parse('$baseUrl/rides/$rideId'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load ride');
    }
  }
  static Future<dynamic> updateRide(String rideId, Map<String, dynamic> data) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/rides/$rideId'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );
    return json.decode(response.body);
  }

  static Future<dynamic> deleteRide(String rideId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/rides/$rideId'),
    ).timeout(const Duration(seconds: 10));
    
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(response.body);
    } else {
      throw Exception(json.decode(response.body)['message'] ?? 'Failed to delete activity');
    }
  }

  static Future<dynamic> clearRiderHistory(String riderId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/rides/rider/$riderId/clear'),
    ).timeout(const Duration(seconds: 10));
    
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(response.body);
    } else {
      throw Exception(json.decode(response.body)['message'] ?? 'Failed to clear history');
    }
  }

  // --- Search Nearby Captains ---
  static Future<dynamic> getNearbyCaptains({
    required double latitude,
    required double longitude,
    double radius = 10000,
    String? vehicleType,
    String? serviceType,
  }) async {
    String url = '$baseUrl/captains/nearby/search?latitude=$latitude&longitude=$longitude&radius=$radius';
    if (vehicleType != null && vehicleType.isNotEmpty) {
      url += '&vehicleType=$vehicleType';
    }
    if (serviceType != null && serviceType.isNotEmpty) {
      url += '&serviceType=$serviceType';
    }
    
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load nearby captains');
    }
  }

  // --- Booking API ---
  static Future<dynamic> createBooking(Map<String, dynamic> bookingData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/bookings'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(bookingData),
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to create booking: ${response.body}');
    }
  }

  static Future<List<dynamic>> getRiderBookings(String riderId) async {
    final response = await http.get(Uri.parse('$baseUrl/bookings/rider/$riderId'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load bookings');
    }
  }

  static Future<dynamic> updateBookingStatus(String bookingId, String status) async {
    final response = await http.patch(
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

  // --- Fare Estimate API ---
  static Future<dynamic> getFareEstimate(String distance, String duration) async {
    final response = await http.get(
      Uri.parse('$baseUrl/rides/estimate?distance=$distance&duration=$duration'),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load fare estimate');
    }
  }

  // --- Routing API (OSRM) ---
  static Future<List<dynamic>?> getRoute(double startLat, double startLon, double endLat, double endLon) async {
    final url = 'https://router.project-osrm.org/route/v1/driving/$startLon,$startLat;$endLon,$endLat?overview=full&geometries=geojson';
    try {
      final response = await http.get(Uri.parse(url));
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
