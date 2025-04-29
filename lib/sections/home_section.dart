import 'package:appmgr_dashboard/services/dashboard_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class HomeSection extends StatefulWidget {
  final String? managerName;
  const HomeSection({this.managerName, super.key});

  @override
  _HomeSectionState createState() => _HomeSectionState();
}

class _HomeSectionState extends State<HomeSection> {
  bool isLoading = true;
  bool isRefreshing = false;

  int totalUsers = 0;
  int activeClubs = 0;
  int activeEvents = 0;
  int pendingReports = 0;

  List<Map<String, dynamic>> attendanceTrends = [];
  List<Map<String, dynamic>> topClubs = [];
  final DashboardService dashboardService = DashboardService();

  @override
  void initState() {
    super.initState();
    _fetchAllData();
  }

  Future<void> _fetchAllData() async {
    setState(() => isLoading = true);
    try {
      await fetchDashboardData();
      await getClubNames();
      setState(() => isLoading = false);
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Failed to load dashboard data. Please try again.',
            ),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: _fetchAllData,
            ),
          ),
        );
      }
    }
  }

  Future<void> fetchDashboardData() async {
    try {
      final statsData = await dashboardService.getDashboardStats();
      final attendanceData = await dashboardService.getAttendanceTrends();
      final topClubsData = await dashboardService.getTopClubs();

      debugPrint('Top Clubs Data: $topClubsData');

      if (mounted) {
        setState(() {
          totalUsers = statsData['totalUsers'] ?? 0;
          activeEvents = statsData['activeEvents'] ?? 0;
          activeClubs = statsData['activeClubs'] ?? 0;
          pendingReports = statsData['pendingRequests'] ?? 0;

          attendanceTrends =
              (attendanceData as List<dynamic>?)?.asMap().entries.map((entry) {
                final data = entry.value as Map<String, dynamic>? ?? {};
                return {
                  'attended': data['attended'] ?? 0,
                  'eventIndex': entry.key,
                };
              }).toList() ??
              [];

          topClubs =
              (topClubsData as List<dynamic>?)?.map((club) {
                final data = club as Map<String, dynamic>? ?? {};
                return {
                  'clubID': data['clubID']?.toString() ?? '',
                  'engagementScore':
                      (data['eventsHosted'] is num
                          ? data['eventsHosted']
                          : 0), // Use eventsHosted
                  'eventsHosted':
                      (data['eventsHosted'] is num ? data['eventsHosted'] : 0),
                  'clubName': data['clubName']?.toString() ?? 'Unknown',
                };
              }).toList() ??
              [];

          debugPrint('Parsed Top Clubs: $topClubs');
        });
      }
    } catch (e) {
      debugPrint('Error fetching dashboard data: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Failed to load dashboard data. Please try again.',
            ),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: _fetchAllData,
            ),
          ),
        );
      }
    }
  }

  Future<void> getClubNames() async {
    try {
      for (var club in topClubs) {
        if (club['clubID']?.isNotEmpty ?? false) {
          final doc =
              await FirebaseFirestore.instance
                  .collection('clubs')
                  .doc(club['clubID'])
                  .get();
          club['clubName'] =
              doc.exists
                  ? doc.data()!['clubName']?.toString() ?? 'Unnamed'
                  : 'Unknown';
          debugPrint(
            'Fetched club name for ${club['clubID']}: ${club['clubName']}',
          );
        } else {
          club['clubName'] = 'Invalid ID';
          debugPrint('Invalid clubID for club: $club');
        }
      }
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint('Error fetching club names: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _fetchAllData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            isLoading
                ? const Center(child: CircularProgressIndicator(strokeWidth: 3))
                : _buildDashboardContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dashboard',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Welcome back, ${widget.managerName ?? 'App Manager'}',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        FilledButton.icon(
          icon:
              isRefreshing
                  ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                  : const Icon(Icons.refresh),
          label: const Text('Refresh'),
          onPressed: () async {
            setState(() => isRefreshing = true);
            await _fetchAllData();
            setState(() => isRefreshing = false);
          },
        ),
      ],
    );
  }

  Widget _buildDashboardContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatsCards(),
        const SizedBox(height: 24),
        _buildAttendanceTrendChart(),
        const SizedBox(height: 24),
        _buildTopClubsChart(),
      ],
    );
  }

  Widget _buildStatsCards() {
    return GridView.count(
      crossAxisCount: _getCrossAxisCount(context),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.6,
      children: [
        _buildStatsCard(
          title: 'Total Users',
          value: totalUsers.toString(),
          icon: Icons.people,
          gradient: LinearGradient(
            colors: [Colors.blue.shade300, Colors.blue.shade600],
          ),
        ),
        _buildStatsCard(
          title: 'Active Events',
          value: activeEvents.toString(),
          icon: Icons.event,
          gradient: LinearGradient(
            colors: [Colors.green.shade300, Colors.green.shade600],
          ),
        ),
        _buildStatsCard(
          title: 'Pending Reports',
          value: pendingReports.toString(),
          icon: Icons.inbox,
          gradient: LinearGradient(
            colors: [Colors.orange.shade300, Colors.orange.shade600],
          ),
        ),
        _buildStatsCard(
          title: 'Active Clubs',
          value: activeClubs.toString(),
          icon: Icons.groups,
          gradient: LinearGradient(
            colors: [Colors.purple.shade300, Colors.purple.shade600],
          ),
        ),
      ],
    );
  }

  int _getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) return 4;
    if (width > 800) return 2;
    return 2;
  }

  Widget _buildStatsCard({
    required String title,
    required String value,
    required IconData icon,
    required LinearGradient gradient,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  icon,
                  size: 24,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ],
            ),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceTrendChart() {
    if (attendanceTrends.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'No attendance data available.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    final spots =
        attendanceTrends.asMap().entries.map((entry) {
          final attended = (entry.value['attended'] as num?)?.toDouble() ?? 0.0;
          return FlSpot(entry.key.toDouble(), attended);
        }).toList();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Attendance Trend (Recent Events)',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 240,
              child: LineChart(
                LineChartData(
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            'Event ${value.toInt() + 1}',
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 10,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 10,
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: Theme.of(context).colorScheme.primary,
                      barWidth: 3,
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0.2),
                            Colors.transparent,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      dotData: FlDotData(show: true),
                    ),
                  ],
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          return LineTooltipItem(
                            'Event ${spot.x.toInt() + 1}: ${spot.y.toInt()}',
                            const TextStyle(color: Colors.white),
                          );
                        }).toList();
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopClubsChart() {
    if (topClubs.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'No club data available.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    final double barWidth =
        MediaQuery.of(context).size.width < 600
            ? 12.0
            : MediaQuery.of(context).size.width < 1200
            ? 18.0
            : 24.0;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top 5 Clubs by Engagement',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 280,
              child: BarChart(
                BarChartData(
                  barGroups: List.generate(
                    topClubs.length,
                    (i) => BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY:
                              (topClubs[i]['engagementScore'] as num?)
                                  ?.toDouble() ??
                              0.0,
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.primary,
                              Theme.of(context).colorScheme.secondary,
                            ],
                          ),
                          width: barWidth, // Responsive width
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                      showingTooltipIndicators: [0],
                    ),
                  ),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      axisNameWidget: Text(
                        'Clubs',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() < topClubs.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                topClubs[value.toInt()]['clubName'] ??
                                    'Unknown',
                                style: Theme.of(context).textTheme.bodySmall,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }
                          return const Text('');
                        },
                        reservedSize: 40,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      axisNameWidget: Text(
                        'Score',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1, // Adjust interval for smaller values
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: Theme.of(context).textTheme.bodySmall,
                          );
                        },
                        reservedSize: 30,
                      ),
                    ),
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                  ),
                  /*barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          '${topClubs[group.x]['clubName'] ?? 'Unknown'}: ${rod.toY.toInt()}',
                          const TextStyle(color: Colors.white),
                        );
                      },
                    ),
                  ),*/
                  gridData: FlGridData(
                    show: true,
                    drawHorizontalLine: true,
                    drawVerticalLine: false,
                    horizontalInterval: 1, // Adjust for smaller values
                  ),
                  borderData: FlBorderData(show: false),
                  maxY: (topClubs
                              .map(
                                (e) =>
                                    (e['engagementScore'] as num?)
                                        ?.toDouble() ??
                                    0,
                              )
                              .reduce((a, b) => a > b ? a : b) *
                          1.2)
                      .ceilToDouble()
                      .clamp(5.0, double.infinity), // Adjusted min height
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
