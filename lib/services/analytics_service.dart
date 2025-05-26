import 'dart:convert';

import 'package:http/http.dart' as http;

class ReportService {
  static const String baseUrl = //'http://192.168.18.129:5000';
      // 'https://event-prediction-unihub-fb067f672467.herokuapp.com';
      'https://uni-hub-backend-e111cbe71dfd.herokuapp.com/';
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

  static Future<Map<String, dynamic>> getClubSentimentReport(
    String clubId,
  ) async {
    try {
      final url = Uri.parse('$baseUrl/analytics/club/sentiment-report');
      final res = await http
          .post(
            url,
            body: json.encode({'clubID': clubId}),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));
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
        final err = json.decode(res.body) as Map<String, dynamic>;
        throw Exception('Backend error: ${err['error']}');
      }
      if (res.statusCode != 200) {
        throw Exception('Request failed with status: ${res.statusCode}');
      }

      // Decode the whole response as a Map
      final Map<String, dynamic> decoded =
          json.decode(res.body) as Map<String, dynamic>;

      // Extract the "tags" list
      final List<dynamic> rawTags = decoded['tags'] ?? [];
      final tags = rawTags.whereType<Map<String, dynamic>>().toList(
        growable: false,
      );

      print('Tag cloud response (${tags.length} tags)');

      return tags;
    } catch (e) {
      print('Tag cloud error: $e');
      throw Exception('Failed to get tag cloud: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getDropoffEvents() async {
    try {
      final url = Uri.parse('$baseUrl/analytics/dropoff-events');
      final res = await http.get(url).timeout(const Duration(seconds: 10));

      if (res.statusCode == 500) {
        final err = json.decode(res.body) as Map<String, dynamic>;
        throw Exception('Backend error: ${err['error']}');
      }
      if (res.statusCode != 200) {
        throw Exception('Request failed with status: ${res.statusCode}');
      }

      // Decode raw JSON
      final decoded = json.decode(res.body);

      // Case 1: backend returns a plain list: [{…}, {…}]
      if (decoded is List) {
        return decoded.whereType<Map<String, dynamic>>().toList(
          growable: false,
        );
      }

      // Case 2: wrapped in an object (e.g. {"data": […]} or {"events": […]})
      if (decoded is Map<String, dynamic>) {
        if (decoded['events'] is List) {
          return List<Map<String, dynamic>>.from(decoded['events']);
        }
        if (decoded['data'] is List) {
          return List<Map<String, dynamic>>.from(decoded['data']);
        }
      }

      // Fallback: empty list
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

  static Future<List<Map<String, dynamic>>> getHighEngagementEvents() async {
    try {
      final url = Uri.parse('$baseUrl/analytics/high-engagement-events');
      final res = await http.get(url).timeout(const Duration(seconds: 10));

      if (res.statusCode == 500) {
        final err = json.decode(res.body) as Map<String, dynamic>;
        throw Exception('Backend error: ${err['error']}');
      }
      if (res.statusCode != 200) {
        throw Exception('Request failed with status: ${res.statusCode}');
      }

      final decoded = json.decode(res.body);
      if (decoded is Map<String, dynamic> && decoded['events'] is List) {
        return List<Map<String, dynamic>>.from(decoded['events']);
      }
      return [];
    } catch (e) {
      throw Exception('Failed to get high engagement events: $e');
    }
  }
}
