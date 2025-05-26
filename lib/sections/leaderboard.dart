import 'package:appmgr_dashboard/services/leaderboard_service.dart';
import 'package:appmgr_dashboard/theme.dart';
import 'package:appmgr_dashboard/user.dart';
import 'package:appmgr_dashboard/user_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class LeaderboardPage extends StatefulWidget {
  // final bool loaded;
  const LeaderboardPage({super.key /*, required this.loaded*/});

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  List<dynamic> topClubs = [];
  List<dynamic> topStudents = [];
  List<dynamic> topEvents = [];
  Map<String, String> _nameCache = {};
  Map<String, String> _avatarCache = {};
  bool _loading = true;
  String? _errorMessage;
  bool _sortByScore = true;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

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
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _progressController,
        curve: Curves.easeInOutCubic,
      ),
    );
    /*!widget.loaded ?*/
    _fetchLeaderboard() /*: null*/;
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _progressController.dispose();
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
      _progressController.forward();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = 'Failed to load leaderboard: $e';
      });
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
      baseColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
      highlightColor: Theme.of(
        context,
      ).colorScheme.onSurface.withValues(alpha: 0.2),
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Container(
            height: 200,
            margin: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          Container(
            height: 200,
            margin: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          Container(
            height: 150,
            margin: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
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
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 28,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Unable to load leaderboard',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _errorMessage ?? 'Failed to load leaderboard data.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _fetchLeaderboard,
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<dynamic> data, bool isClub) {
    if (data.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'No entries in $title',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      );
    }

    // Calculate min and max scores
    final scores =
        data.map((item) => (item['engagementScore'] ?? 0).toDouble()).toList();
    final minScore =
        scores.isNotEmpty ? scores.reduce((a, b) => a < b ? a : b) : 0.0;
    final maxScore =
        scores.isNotEmpty ? scores.reduce((a, b) => a > b ? a : b) : 100.0;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isClub ? Icons.groups_rounded : Icons.person_rounded,
                    color: Theme.of(context).colorScheme.onPrimary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...data.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final id = isClub ? item['clubID'] : item['userID'];
              final score = (item['engagementScore'] ?? 0).toDouble();
              final rank = index + 1;
              // Calculate progress relative to the range of scores
              final progress =
                  maxScore != minScore
                      ? (score - minScore) / (maxScore - minScore)
                      : 1.0; // If all scores are the same, show full progress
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
                                            backgroundColor:
                                                Theme.of(
                                                  context,
                                                ).colorScheme.primary,
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                              ),
                            ),
                    child: Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      elevation: rank <= 3 ? 8 : 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      color: Theme.of(context).colorScheme.surface,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundImage: NetworkImage(avatar),
                                  radius: 24,
                                  backgroundColor:
                                      Theme.of(
                                        context,
                                      ).colorScheme.surfaceVariant,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            backgroundColor:
                                                AppTheme.secondaryColor,
                                            radius: 14,
                                            child: Text(
                                              '$rank',
                                              style: Theme.of(
                                                context,
                                              ).textTheme.labelSmall?.copyWith(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              name,
                                              style: Theme.of(
                                                context,
                                              ).textTheme.bodyLarge?.copyWith(
                                                fontWeight: FontWeight.bold,
                                                color:
                                                    Theme.of(
                                                      context,
                                                    ).colorScheme.onSurface,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Tooltip(
                                        message:
                                            isClub
                                                ? 'Score = (Attendees × 2) + (Feedback ? 5 : 0) per event\nEvents Hosted: ${item['eventsHosted']}'
                                                : 'Score = (Likes × 1) + (Registrations × 2) + (Attendance × 3) + (Feedbacks × 4)\nMetrics: ${item['metrics']}',
                                        child: Text(
                                          'Score: $score',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface
                                                .withValues(alpha: 0.8),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  children: [
                                    Icon(
                                      Icons.star_rounded,
                                      color: Colors.amber,
                                      size: 20,
                                    ),
                                    Text(
                                      score.toInt().toString(),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color:
                                            Theme.of(
                                              context,
                                            ).colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            AnimatedBuilder(
                              animation: _progressAnimation,
                              builder: (context, child) {
                                return LinearProgressIndicator(
                                  value: progress * _progressAnimation.value,
                                  minHeight: 6,
                                  backgroundColor:
                                      Theme.of(
                                        context,
                                      ).colorScheme.surfaceContainerHighest,
                                  color: AppTheme.secondaryColor,
                                  borderRadius: BorderRadius.circular(6),
                                );
                              },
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
      ),
    );
  }

  Widget _buildEventsSection() {
    if (topEvents.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'No recent high-engagement events',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      );
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.event_rounded,
                    color: Theme.of(context).colorScheme.onPrimary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Top Recent Events',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 150,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: topEvents.length,
                itemBuilder: (context, index) {
                  final event = topEvents[index];
                  final score = (event['engagementScore'] ?? 0).toDouble();
                  return Container(
                    width: 220,
                    margin: const EdgeInsets.only(right: 12),
                    child: Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event['eventName'] ?? 'Unnamed Event',
                              style: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              event['clubName'] ?? 'Unknown Club',
                              style: Theme.of(
                                context,
                              ).textTheme.bodySmall?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withValues(alpha: 0.8),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Tooltip(
                              message:
                                  'Score = (Attendees × 2) + (Feedbacks × 3)\nAttendees: ${event['attendees']}\nFeedbacks: ${event['feedbacks']}',
                              child: Text(
                                'Score: ${score.toInt()}',
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface
                                      .withValues(alpha: 0.8),
                                ),
                              ),
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                Icon(
                                  Icons.people_rounded,
                                  size: 16,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${event['attendees']}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodySmall?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Icon(
                                  Icons.comment_rounded,
                                  size: 16,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${event['feedbacks']}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodySmall?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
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
    super.build(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Leaderboard',
          /* style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),*/
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              _sortByScore ? Icons.sort_by_alpha : Icons.score,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
            onPressed: () {
              setState(() {
                _sortByScore = !_sortByScore;
                _sortData();
              });
            },
            tooltip: _sortByScore ? 'Sort by Name' : 'Sort by Score',
          ),
          IconButton(
            icon: Icon(
              Icons.refresh,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
            onPressed: _fetchLeaderboard,
            tooltip: 'Refresh Leaderboard',
          ),
        ],
      ),
      body:
          _loading
              ? _buildLoading()
              : _errorMessage != null
              ? _buildError()
              : RefreshIndicator(
                onRefresh: _fetchLeaderboard,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildSection('🏆 Top Clubs', topClubs, true),
                      _buildSection('🥇 Top Students', topStudents, false),
                      _buildEventsSection(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
    );
  }
}
