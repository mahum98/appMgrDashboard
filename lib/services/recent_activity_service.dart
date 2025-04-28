import 'package:cloud_firestore/cloud_firestore.dart';

class RecentActivityService {
  static final _firestore = FirebaseFirestore.instance;
  static final _activityCollection = _firestore.collection('recentActivity');

  /// Logs a new activity into the recentActivity collection.
  /// [action] - Description of what the manager did.
  /// [managerName] - Name of the manager performing the action.
  static Future<void> logActivity({
    required String action,
    required String managerName,
  }) async {
    try {
      await _activityCollection.add({
        'action': action,
        'managerName': managerName,
        'timestamp': FieldValue.serverTimestamp(),
      });
      print('Activity logged: $action by $managerName');
    } catch (e) {
      print('Failed to log activity: $e');
      rethrow;
    }
  }

  /// Fetches the latest [limit] activities (default 10) sorted by timestamp descending
  static Stream<List<Map<String, dynamic>>> getRecentActivities({int limit = 10}) {
    return _activityCollection
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
      final data = doc.data();
      return {
        'action': data['action'] ?? '',
        'managerName': data['managerName'] ?? '',
        'timestamp': (data['timestamp'] as Timestamp?)?.toDate(),
      };
    }).toList());
  }
}
