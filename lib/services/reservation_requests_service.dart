// this is for the admin request block

import 'dart:convert';
import 'package:http/http.dart' as http;

class ReservationRequestsService {
  static const String baseUrl = 'https://roomseek.vercel.app/api';

  // Retrieve all reservation requests
  static Future<List<dynamic>> getReservations() async {
    final response = await http.get(Uri.parse('$baseUrl/reservations'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return data['reservations'] ?? [];
    }

    throw Exception('Failed to retrieve reservation requests.');
  }

  // Approve or reject a reservation
  static Future<void> updateReservationStatus({
    required String reservationId,
    required String status,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/reservations/$reservationId/status'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': status}),
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);

      throw Exception(
        data['message'] ?? 'Failed to update reservation status.',
      );
    }
  }
}
