import 'dart:convert';

import 'package:http/http.dart' as http;

class DashboardService {
  static const String _baseUrl = '';
  // 'https://event-prediction-unihub-fb067f672467.herokuapp.com';

  Future<Map<String, dynamic>> getDashboardStats() async {
    final response = await http
        .get(Uri.parse('$_baseUrl/get-dashboard-stats'))
        .timeout(Duration(seconds: 10));
    print('Status: ${response.statusCode}, Body: ${response.body}');
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      print(response.statusCode);
      throw Exception('Failed to fetch dashboard stats');
    }
  }

  Future<List<Map<String, dynamic>>> getAttendanceTrends() async {
    final response = await http.get(Uri.parse('$_baseUrl/attendance-trends'));
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    } else {
      throw Exception('Failed to fetch attendance trends');
    }
  }

  Future<List<Map<String, dynamic>>> getTopClubs() async {
    final response = await http.get(Uri.parse('$_baseUrl/top-clubs'));
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    } else {
      throw Exception('Failed to fetch top clubs');
    }
  }

  // (Optional) For future expansion:
  Future<Map<String, dynamic>> getHeatmapData() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/campus-activity-heatmap'),
    );
    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(response.body));
    } else {
      throw Exception('Failed to fetch heatmap data');
    }
  }

  Future<Map<String, dynamic>> getEngagementLeaderboard() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/calculate-engagement-scores'),
    );
    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(response.body));
    } else {
      throw Exception('Failed to fetch engagement leaderboard');
    }
  }
}
