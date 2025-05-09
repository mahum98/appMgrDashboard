import 'package:appmgr_dashboard/services/leaderboard_service.dart';
import 'package:appmgr_dashboard/user.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({super.key});

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  List<dynamic> topClubs = [];
  List<dynamic> topStudents = [];
  Map<String, String> _nameCache = {};
  bool _loading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    fetchLeaderboard();
  }

  Future<void> fetchLeaderboard() async {
    setState(() {
      _loading = true;
      _hasError = false;
    });
    try {
      final data = await LeaderboardService.getLeaderboardData().timeout(
        const Duration(seconds: 60),
      );
      if (!mounted) return;

      final payload = data['data'] as Map<String, dynamic>;
      setState(() {
        topClubs = payload['topClubs'] ?? [];
        topStudents = payload['topStudents'] ?? [];
      });
    } catch (e) {
      if (!mounted) return;
      debugPrint('Error loading leaderboard: $e');
      setState(() {
        _hasError = true;
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Future<String> _getDisplayName(String id, bool isClub) async {
    if (_nameCache.containsKey(id)) return _nameCache[id]!;
    try {
      String name;
      if (isClub) {
        final doc =
            await FirebaseFirestore.instance.collection('clubs').doc(id).get();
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

  Widget _buildSection(String title, List<dynamic> data, bool isClub) {
    if (data.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Text(
          'No entries in $title',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      );
    }
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: data.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final entry = data[index];
                final id = isClub ? entry['clubID'] : entry['userID'];
                final score = entry['engagementScore'];
                final rank = index + 1;
                return FutureBuilder<String>(
                  future: _getDisplayName(id, isClub),
                  builder: (context, snapshot) {
                    final name =
                        snapshot.data ?? (isClub ? 'Club $id' : 'User $id');
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(
                          '$rank',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      title: Text(name),
                      subtitle: Text(
                        isClub
                            ? 'Hosted ${entry['eventsHosted']} events'
                            : 'Score details below',
                      ),
                      trailing: Chip(label: Text('$score'), elevation: 2),
                    );
                  },
                );
              },
            ),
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
        child:
            _loading
                ? const Center(child: CircularProgressIndicator())
                : _hasError
                ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 80),
                    Center(
                      child: Text(
                        'Failed to load leaderboard.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: ElevatedButton(
                        onPressed: fetchLeaderboard,
                        child: const Text('Retry'),
                      ),
                    ),
                  ],
                )
                : ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    _buildSection('🏆 Top Clubs', topClubs, true),
                    _buildSection('🥇 Top Students', topStudents, false),
                  ],
                ),
      ),
    );
  }
}
