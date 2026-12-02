
import 'dart:convert';
import 'package:http/http.dart' as http;

class ReservationService {
  static const String baseUrl = 'https://roomseek.vercel.app/api';

  // Create a reservation request
  static Future<Map<String, dynamic>> createReservation({
    required String roomId,
    required String idNum,
    required String date,
    required String fromTime,
    required String toTime,
    required String reason,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/reservations'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'roomId': roomId,
        'idNum': idNum,
        'date': date,
        'fromTime': fromTime,
        'toTime': toTime,
        'reason': reason,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(
      data['message'] ?? 'Failed to submit reservation.',
    );
  }

  // Get all reservations for a user
  static Future<List<Map<String, dynamic>>> getUserReservations({
    required String idNum,
  }) async {
    final response = await http.get(
      Uri.parse('$baseUrl/reservations/user/${Uri.encodeComponent(idNum)}'),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final reservations = data['reservations'] as List<dynamic>? ?? [];

      return reservations
          .map((reservation) => Map<String, dynamic>.from(reservation))
          .toList();
    }

    throw Exception(
      data['message'] ?? 'Failed to load your reservations.',
    );
  }
}
