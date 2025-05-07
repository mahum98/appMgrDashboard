import 'package:cloud_firestore/cloud_firestore.dart';

class ClubService {
  static Future<String> getClubNameById(String clubId) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('clubs').doc(clubId).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return data['clubName'] ?? 'Unknown';
      }
      return 'Unknown';
    } catch (e) {
      print('Error fetching club name for $clubId: $e');
      return 'Unknown';
    }
  }
}