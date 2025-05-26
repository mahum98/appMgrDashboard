import 'dart:convert';

import 'package:appmgr_dashboard/services/club_service.dart';
import 'package:http/http.dart' as http;

class DashboardService {
  static const String baseUrl = //'http://192.168.18.129:5000';
      // 'https://event-prediction-unihub-fb067f672467.herokuapp.com';
      'https://uni-hub-backend-e111cbe71dfd.herokuapp.com/';
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/analytics/get-dashboard-stats'))
          .timeout(const Duration(seconds: 15)); // Increased timeout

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
      print("Dashboard stats error: $e");
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getAttendanceTrends() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/analytics/attendance-trends'))
          .timeout(const Duration(seconds: 15));

      print(
        'Attendance Trends Status: ${response.statusCode}, Body: ${response.body}',
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          return List<Map<String, dynamic>>.from(
            data.map((item) => item is Map<String, dynamic> ? item : {}),
          );
        }
        throw Exception('Expected List but got ${data.runtimeType}');
      }
      throw Exception('Failed with status ${response.statusCode}');
    } catch (e) {
      print('Attendance trends error: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getTopClubs() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/analytics/top-clubs'))
          .timeout(const Duration(seconds: 15));

      print('Top Clubs Status: ${response.statusCode}, Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          final clubs = List<Map<String, dynamic>>.from(
            data.map((item) => item is Map<String, dynamic> ? item : {}),
          );

          // Fetch club names asynchronously
          final updatedClubs = await Future.wait(
            clubs.map((club) async {
              try {
                final clubId = club['clubID']?.toString() ?? '';
                if (clubId.isNotEmpty) {
                  final clubName = await ClubService.getClubNameById(clubId);
                  return {
                    ...club,
                    'clubName': clubName,
                    'engagementScore': club['eventsHosted'] ?? 0,
                  };
                }
                return club;
              } catch (e) {
                print('Error fetching club name: $e');
                return club;
              }
            }),
          );

          print('Parsed Top Clubs: $updatedClubs');
          return updatedClubs;
        }
        throw Exception('Expected List but got ${data.runtimeType}');
      }
      throw Exception('Failed with status ${response.statusCode}');
    } catch (e) {
      print('Top clubs error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getHeatmapData() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/analytics/campus-activity-heatmap'))
          .timeout(const Duration(seconds: 15));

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
      print("Heatmap error: $e");
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getEngagementLeaderboard() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/analytics/leaderboard'))
          .timeout(
            const Duration(seconds: 20),
          ); // Longer timeout for leaderboard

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
