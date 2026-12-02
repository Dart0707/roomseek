
import 'dart:convert';
import 'package:http/http.dart' as http;

class ScheduleService {
  static const String baseUrl = 'https://roomseek.vercel.app/api';

  // Get all room schedules
  static Future<List<dynamic>> getSchedules() async {
    final response = await http.get(Uri.parse('$baseUrl/schedules'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['schedules'] ?? [];
    }

    throw Exception('Failed to load room schedules.');
  }

  // Get all rooms with their availability status
  static Future<List<dynamic>> getRoomAvailability({
    required String fromTime,
    required String toTime,
    required String date,
  }) async {
    final uri = Uri.parse('$baseUrl/rooms/availability').replace(
      queryParameters: {
        'fromTime': fromTime,
        'toTime': toTime,
        'date': date,
      },
    );

    final response = await http.get(uri);

    print('Availability URL: $uri');
    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['rooms'] ?? [];
    }

    throw Exception('Failed to retrieve room availability.');
  }
}
