import 'dart:convert';
import 'package:http/http.dart' as http;

class DashboardService {
  static const String baseUrl = 'http://localhost:5000/api';

  // Get all reservations for a user
  static Future<List<Map<String, dynamic>>> getUserReservations({
    required String authToken,
  }) async {
    final response = await http.get(
      Uri.parse('$baseUrl/dashboard/reservations'),
      headers: {'Authorization': 'Bearer $authToken'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final reservations = data['reservations'];
      if (reservations is List) {
        return reservations.map<Map<String, dynamic>>((reservation) {
          if (reservation is Map<String, dynamic>) {
            return reservation;
          }

          throw const FormatException('Invalid reservation item.');
        }).toList();
      }

      throw const FormatException('Invalid reservations response.');
    }

    throw Exception('Failed to load room reservations.');
  }
}