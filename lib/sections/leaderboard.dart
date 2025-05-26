import 'package:appmgr_dashboard/services/leaderboard_service.dart';
import 'package:appmgr_dashboard/user.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({super.key});

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage>
    with TickerProviderStateMixin {
  List<dynamic> topClubs = [];
  List<dynamic> topStudents = [];
  List<dynamic> topEvents = [];
  Map<String, String> _nameCache = {};
  Map<String, String> _avatarCache = {};
  bool _loading = true;
  String? _errorMessage;
  String _sortBy = 'score';
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _fetchLeaderboard();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _fetchLeaderboard() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final data = await LeaderboardService.getLeaderboardData().timeout(
        const Duration(seconds: 60),
      );
      if (!mounted) return;
      setState(() {
        topClubs = data['data']['topClubs'] ?? [];
        topStudents = data['data']['topStudents'] ?? [];
        topEvents = data['data']['topEvents'] ?? [];
        _loading = false;
      });
      _sortData();
      _fadeController.forward();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = 'Failed to load leaderboard: $e';
      });
    }
  }

  void _sortData() {
    if (_sortBy == 'score') {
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
        name = doc.data()?['clubName'] ?? 'Club $id';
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
        avatar = doc.data()?['imageUrl'] ?? 'assets/profile_avatar/av1.png';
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

  Widget _buildLoading() {
    return Shimmer.fromColors(
      baseColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
      highlightColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.2),
      child: Column(
        children: [
          for (var i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                height: 180,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 28,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              'Unable to load leaderboard',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              _errorMessage ?? 'Unknown error',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _fetchLeaderboard,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
            ),
          ],
        ),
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
        return Theme.of(context).colorScheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
        actions: [
          DropdownButton<String>(
            value: _sortBy,
            items: [
              DropdownMenuItem(value: 'score', child: Text('Sort by Score')),
              DropdownMenuItem(value: 'name', child: Text('Sort by Name')),
            ],
            onChanged: (value) {
              setState(() {
                _sortBy = value!;
                _sortData();
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchLeaderboard,
          ),
        ],
      ),
      body:
          _loading
              ? _buildLoading()
              : _errorMessage != null
              ? _buildError()
              : FadeTransition(
                opacity: _fadeAnimation,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Clubs Section
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          'Top Clubs',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      SizedBox(
                        height: 180,
                        child: Row(
                          children: List.generate(
                            topClubs.length > 3 ? 3 : topClubs.length,
                            (index) => Expanded(
                              child: ClubCard(
                                club: topClubs[index],
                                rank: index + 1,
                                getRankColor: getRankColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Top Students Section
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          'Top Students',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      SizedBox(
                        height: 180,
                        child: Row(
                          children: List.generate(
                            topStudents.length > 3 ? 3 : topStudents.length,
                            (index) => Expanded(
                              child: StudentCard(
                                student: topStudents[index],
                                rank: index + 1,
                                getRankColor: getRankColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Top Events Section
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          'Top Events',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      SizedBox(
                        height: 160,
                        child: Row(
                          children: List.generate(
                            topEvents.length > 3 ? 3 : topEvents.length,
                            (index) => Expanded(
                              child: EventCard(
                                event: topEvents[index],
                                rank: index + 1,
                                getRankColor: getRankColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
    );
  }
}

// ClubCard Widget
class ClubCard extends StatelessWidget {
  final dynamic club;
  final int rank;
  final Color Function(int) getRankColor;

  const ClubCard({
    super.key,
    required this.club,
    required this.rank,
    required this.getRankColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
        border: Border.all(color: getRankColor(rank), width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: getRankColor(rank),
              child: Text(
                '$rank',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            CircleAvatar(
              radius: 30,
              backgroundImage: NetworkImage(club['clubImage'] ?? ''),
              backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
            ),
            const SizedBox(height: 8),
            Text(
              club['clubName'] ?? 'Unknown Club',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              'Score: ${club['engagementScore'] ?? 0}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

// StudentCard Widget
class StudentCard extends StatelessWidget {
  final dynamic student;
  final int rank;
  final Color Function(int) getRankColor;

  const StudentCard({
    super.key,
    required this.student,
    required this.rank,
    required this.getRankColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
        border: Border.all(color: getRankColor(rank), width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: getRankColor(rank),
              child: Text(
                '$rank',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            CircleAvatar(
              radius: 30,
              backgroundImage: NetworkImage(student['avatar'] ?? ''),
              backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
            ),
            const SizedBox(height: 8),
            Text(
              student['name'] ?? 'Unknown Student',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              'Score: ${student['engagementScore'] ?? 0}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

// EventCard Widget
class EventCard extends StatelessWidget {
  final dynamic event;
  final int rank;
  final Color Function(int) getRankColor;

  const EventCard({
    super.key,
    required this.event,
    required this.rank,
    required this.getRankColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: Theme.of(context).colorScheme.primary,
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event,
              size: 40,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Text(
              event['eventName'] ?? 'Unnamed Event',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              'Club: ${event['clubName'] ?? 'Unknown'}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Score: ${event['engagementScore'] ?? 0}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
