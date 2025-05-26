import 'dart:convert';

import 'package:http/http.dart' as http;

class LeaderboardService {
  static const String baseUrl = //'http://192.168.18.129:5000';
      // 'https://event-prediction-unihub-fb067f672467.herokuapp.com';
      'https://uni-hub-backend-e111cbe71dfd.herokuapp.com/';
  static Future<Map<String, dynamic>> getLeaderboardData() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/analytics/leaderboard'))
          .timeout(const Duration(seconds: 60)); // Increased timeout

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic>) {
          return data;
        }
        throw Exception('Expected Map but got ${data.runtimeType}');
      }
      throw Exception(
        'Failed with status ${response.statusCode}: ${response.body}',
      );
    } catch (e) {
      print("Leaderboard error: $e");
      rethrow;
    }
  }
}
