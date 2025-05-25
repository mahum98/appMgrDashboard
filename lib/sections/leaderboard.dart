import 'package:appmgr_dashboard/services/leaderboard_service.dart';
import 'package:appmgr_dashboard/user.dart';
import 'package:appmgr_dashboard/user_page.dart';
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
  Map<String, String> _avatarCache = {};
  bool _loading = true;
  bool _hasError = false;
  bool _sortByScore = true;
  late Future<Map<String, dynamic>> _leaderboardFuture;

  @override
  void initState() {
    super.initState();
    _leaderboardFuture = fetchLeaderboard(); // Cache the future
  }

  Future<Map<String, dynamic>> fetchLeaderboard() async {
    try {
      final data = await LeaderboardService.getLeaderboardData().timeout(
        const Duration(seconds: 60),
      );
      final payload = data['data'] as Map<String, dynamic>;
      topClubs = payload['topClubs'] ?? [];
      topStudents = payload['topStudents'] ?? [];
      _sortData();
      return payload;
    } catch (e) {
      throw Exception('Failed to fetch leaderboard: $e');
    }
  }

  void _sortData() {
    if (_sortByScore) {
      topClubs.sort(
        (a, b) =>
            (b['engagementScore'] ?? 0).compareTo(a['engagementScore'] ?? 0),
      );
      topStudents.sort(
        (a, b) =>
            (b['engagementScore'] ?? 0).compareTo(a['engagementScore'] ?? 0),
      );
    } else {
      topClubs.sort(
        (a, b) => (_nameCache[a['clubID']] ?? '').compareTo(
          _nameCache[b['clubID']] ?? '',
        ),
      );
      topStudents.sort(
        (a, b) => (_nameCache[a['userID']] ?? '').compareTo(
          _nameCache[b['userID']] ?? '',
        ),
      );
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

  Future<String> _getAvatarUrl(String id, bool isClub) async {
    if (_avatarCache.containsKey(id)) return _avatarCache[id]!;
    try {
      String avatar;
      if (isClub) {
        final doc =
            await FirebaseFirestore.instance.collection('clubs').doc(id).get();
        avatar =
            doc.data()?['profilePicture'] ?? 'assets/profile_avatar/av1.png';
      } else {
        final user = await StudentUser.fetchUser(id);
        avatar = user.profilePicture ?? 'assets/profile_avatar/av1.png';
      }
      _avatarCache[id] = avatar;
      return avatar;
    } catch (_) {
      return 'assets/profile_avatar/av1.png';
    }
  }

  double _getMaxScore(List<dynamic> data) {
    if (data.isEmpty) return 100; // Default max if no data
    return data
        .map((e) => (e['engagementScore'] ?? 0).toDouble())
        .reduce((a, b) => a > b ? a : b);
  }

  double _getAverageScore(List<dynamic> data) {
    if (data.isEmpty) return 0.0; // Return 0.0 for empty data
    final totalScore = data.fold(
      0.0,
      (sum, item) => sum + (item['engagementScore'] ?? 0).toDouble(),
    );
    return totalScore / data.length;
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

    final averageScore = _getAverageScore(data); // Use max score as benchmark

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          ...data.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final id = isClub ? item['clubID'] : item['userID'];
            final score = (item['engagementScore'] ?? 0).toDouble();
            final rank = index + 1;
            final progress =
                averageScore != 0
                    ? (score / averageScore).clamp(0.0, 1.0)
                    : 0.0;
            return FutureBuilder<List<String>>(
              future: Future.wait([
                _getDisplayName(id, isClub),
                _getAvatarUrl(id, isClub),
              ]),
              builder: (context, snapshot) {
                final name =
                    snapshot.data?[0] ?? (isClub ? 'Club $id' : 'User $id');
                final avatar =
                    snapshot.data?[1] ?? 'assets/profile_avatar/av1.png';
                return GestureDetector(
                  onTap:
                      isClub
                          ? null
                          : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => UserInformationPage(
                                    userId: id,
                                    onShowSnackBar: (message) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(message),
                                          duration: const Duration(seconds: 3),
                                        ),
                                      );
                                    },
                                  ),
                            ),
                          ),
                  child: Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    elevation: rank == 1 ? 8 : 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              backgroundImage: NetworkImage(avatar),
                              radius: 24,
                            ),
                            title: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: getRankColor(rank),
                                  radius: 14,
                                  child: Text(
                                    '$rank',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    name,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Tooltip(
                                message:
                                    isClub
                                        ? 'Score = (Attendees × 2) + (Feedback ? 5 : 0) per event'
                                        : 'Score = (Likes × 1) + (Registrations × 2) + (Attendance × 3) + (Feedbacks × 4)',
                                child: Text(
                                  isClub
                                      ? 'Score: $score - Events & activity'
                                      : 'Score: $score - Participation',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.star, color: Colors.amber),
                                Text(
                                  '$score',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: Colors.grey.shade200,
                            color: getRankColor(rank),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  Color getRankColor(int rank) {
    switch (rank) {
      case 1:
        return const Color(0xFFFFD700); // Gold
      case 2:
        return const Color(0xFFC0C0C0); // Silver
      case 3:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return Colors.deepPurple;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchLeaderboard,
            tooltip: 'Refresh Leaderboard',
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _leaderboardFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading the leaderboard...'),
                ],
              ),
            );
          } else if (snapshot.hasError) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 80),
                Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    'Failed to load leaderboard',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _leaderboardFuture = fetchLeaderboard();
                      });
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ),
              ],
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _leaderboardFuture = fetchLeaderboard();
              });
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 16),
                _buildSection('🏆 Top Clubs', topClubs, true),
                _buildSection('🥇 Top Students', topStudents, false),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }
}
