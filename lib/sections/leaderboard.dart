import 'package:appmgr_dashboard/services/leaderboard_service.dart';
import 'package:appmgr_dashboard/user.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({super.key});

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  List<dynamic> topClubs = [];
  List<dynamic> topStudents = [];
  Map<String, String> _nameCache = {}; // Cache for usernames and club names

  @override
  void initState() {
    super.initState();
    fetchLeaderboard();
  }
  Future<void> fetchLeaderboard() async {
    try {
      final data = await LeaderboardService.getLeaderboardData()
          .timeout(const Duration(seconds: 15)); // optional but smart

      if (!mounted) return; // 🧱 make sure the widget is still in the tree

      if (data is Map<String, dynamic>) {
        setState(() {
          topClubs = data['topClubs'] ?? [];
          topStudents = data['topStudents'] ?? [];
        });
      }
    } catch (e) {
      if (!mounted) return; // 💀 the widget might've been popped
      debugPrint('Error loading leaderboard: $e');
    }
  }

  // 🔄 Fetch name (student or club) and cache
  Future<String> _getDisplayName(String id, bool isClub) async {
    if (_nameCache.containsKey(id)) return _nameCache[id]!;

    try {
      String name;
      if (isClub) {
        final doc = await FirebaseFirestore.instance.collection('clubs').doc(id).get();
        final data = doc.data() ?? {};
        name = data['clubName'] ?? 'Club $id';
      } else {
        final user = await StudentUser.fetchUser(id);
        name = user.username;
      }
      _nameCache[id] = name;
      return name;
    } catch (_) {
      return isClub ? 'Club $id' : 'User $id';
    }
  }

  // 🧱 Build each leaderboard card (students/clubs)
  Widget _buildLeaderboardCard(String title, List<dynamic> data, bool isClub) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ...data.map((entry) {
              final id = isClub ? entry['clubID'] : entry['userID'];
              final score = entry['engagementScore'];
              return FutureBuilder<String>(
                future: _getDisplayName(id, isClub),
                builder: (context, snapshot) {
                  final name = snapshot.data ?? (isClub ? 'Club $id' : 'User $id');
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isClub ? Colors.indigo : Colors.deepOrange,
                      child: Text(
                        score.toString(),
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                    title: Text(name),
                    subtitle: Text('Engagement Score: $score'),
                  );
                },
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leaderboard')),
      body: RefreshIndicator(
        onRefresh: fetchLeaderboard,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              _buildLeaderboardCard('🏆 Top Clubs', topClubs, true),
              _buildLeaderboardCard('🥇 Top Students', topStudents, false),
            ],
          ),
        ),
      ),
    );
  }
}
