import 'dart:convert';
import 'package:http/http.dart' as http;

class ReportService {
  static const String baseUrl = 'http://localhost:5000';


  static Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode != 200) {
      throw Exception('Request failed with status: ${response.statusCode}');
    }
    return json.decode(response.body) as Map<String, dynamic>;
  }


  static Future<Map<String, dynamic>> getAdminSentimentReport() async {
    try {
      final url = Uri.parse('$baseUrl/analytics/admin/sentiment-report');
      final res = await http.get(url).timeout(const Duration(seconds: 10));
      final decoded = await _handleResponse(res);
      return decoded;
    } catch (e) {
      throw Exception('Failed to get sentiment report: $e');
    }
  }

  static Future<Map<String, dynamic>> getClubSentimentReport(String clubId) async {
    try {
      final url = Uri.parse('$baseUrl/analytics/club/sentiment-report');
      final res = await http.post(url,
          body: json.encode({'clubID': clubId}),
          headers: {'Content-Type': 'application/json'}).timeout(const Duration(seconds: 10));
      final decoded = await _handleResponse(res);
      return decoded;
    } catch (e) {
      throw Exception('Failed to get club sentiment report: $e');
    }
  }


  static Future<Map<String, dynamic>> getRetentionStats() async {
    try {
      final url = Uri.parse('$baseUrl/analytics/retention-tracking');
      final res = await http.get(url).timeout(const Duration(seconds: 10));
      final decoded = await _handleResponse(res);
      return decoded;
    } catch (e) {
      throw Exception('Failed to get retention stats: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getFeedbackTagCloud() async {
    try {
      final url = Uri.parse('$baseUrl/analytics/feedback-tag-cloud');
      final res = await http.get(url).timeout(const Duration(seconds: 10));

      if (res.statusCode == 500) {
        final errorResponse = json.decode(res.body) as Map<String, dynamic>;
        throw Exception('Backend error: ${errorResponse['error']}');
      }

      if (res.statusCode != 200) {
        throw Exception('Request failed with status: ${res.statusCode}');
      }

      // Parse the response - should be a direct list of word-count objects
      final decoded = json.decode(res.body) as List;

      print('Tag cloud response (${decoded.length} items): ${decoded.take(3)}...');

      return decoded.cast<Map<String, dynamic>>();
    } catch (e) {
      print('Tag cloud error: $e');
      throw Exception('Failed to get tag cloud: ${e.toString()}');
    }
  }

  static Future<List<Map<String, dynamic>>> getDropoffEvents() async {
  try {
  final url = Uri.parse('$baseUrl/analytics/dropoff-events');
  final res = await http.get(url).timeout(const Duration(seconds: 10));
  final decoded = await _handleResponse(res);

  // Handle response format
  if (decoded.containsKey('events') && decoded['events'] is List) {
  return List<Map<String, dynamic>>.from(decoded['events'] as List);
  }
  if (decoded.containsKey('data') && decoded['data'] is List) {
  return List<Map<String, dynamic>>.from(decoded['data'] as List);
  }
  return [];
  } catch (e) {
  throw Exception('Failed to get dropoff events: $e');
  }
  }

  static Future<Map<String, dynamic>> getEngagementScores() async {
    try {
      final url = Uri.parse('$baseUrl/analytics/calculate-engagement-scores');
      final res = await http.get(url).timeout(const Duration(seconds: 10));
      final decoded = await _handleResponse(res);
      return decoded;
    } catch (e) {
      throw Exception('Failed to get engagement scores: $e');
    }
  }
}