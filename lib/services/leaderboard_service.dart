import 'dart:convert';
import 'package:http/http.dart' as http;

class LeaderboardService {
  static const String baseUrl = 'http://localhost:5000';

  static Future<Map<String, dynamic>> getLeaderboardData() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/analytics/leaderboard'),
      ).timeout(const Duration(seconds: 20)); // Increased timeout

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic>) {
          return data;
        }
        throw Exception('Expected Map but got ${data.runtimeType}');
      }
      throw Exception('Failed with status ${response.statusCode}: ${response.body}');
    } catch (e) {
      print("Leaderboard error: $e");
      rethrow;
    }
  }
}