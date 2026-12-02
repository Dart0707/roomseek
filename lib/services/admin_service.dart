import 'dart:convert';
import 'package:http/http.dart' as http;

class AdminService {
  static const String baseUrl = 'https://roomseek.vercel.app/api';

  // ADD SCHEDULE
  static Future<Map<String, dynamic>> addSchedule({
    required String roomId,
    required String day,
    required String fromTime,
    required String toTime,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/schedules'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'roomId': roomId,
        'day': day,
        'fromTime': fromTime,
        'toTime': toTime,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201 || response.statusCode == 200) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(data['message'] ?? 'Failed to add schedule.');
  }

  // GET ALL ROOMS
  static Future<List<dynamic>> getRooms() async {
    final response = await http.get(Uri.parse('$baseUrl/rooms'));

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data['rooms'] ?? [];
    }

    throw Exception(data['message'] ?? 'Failed to retrieve rooms.');
  }

  // UPDATE SCHEDULE
  static Future<void> updateSchedule({
    required String schedId,
    required String roomId,
    required String day,
    required String fromTime,
    required String toTime,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/schedules/$schedId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'roomId': roomId,
        'day': day,
        'fromTime': fromTime,
        'toTime': toTime,
      }),
    );

    final dynamic data;
    try {
      data = jsonDecode(response.body);
    } on FormatException {
      throw Exception(
        'The schedule update API returned a non-JSON response '
        '(HTTP ${response.statusCode}). Restart the API server and verify '
        'that the app is using the correct host and port.',
      );
    }

    if (response.statusCode != 200) {
      final message = data is Map ? data['message'] : null;
      throw Exception(
        message ?? 'Failed to update schedule (HTTP ${response.statusCode}).',
      );
    }
  }

  // DELETE SCHEDULE
  static Future<void> deleteSchedule({required String schedId}) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/schedules/$schedId'),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data['message'] ?? 'Failed to delete schedule.');
    }
  }
}
