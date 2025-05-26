import 'package:appmgr_dashboard/services/dashboard_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import 'campus_activity_heatmap.dart';

class HomeSection extends StatefulWidget {
  final String? managerName;
  //final bool loaded;
  const HomeSection({this.managerName, /*required this.loaded,*/ super.key});

  @override
  _HomeSectionState createState() => _HomeSectionState();
}

class _HomeSectionState extends State<HomeSection>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  bool isLoading = true;
  bool isRefreshing = false;

  int totalUsers = 0;
  int activeClubs = 0;
  int activeEvents = 0;
  int pendingReports = 0;

  List<Map<String, dynamic>> attendanceTrends = [];
  List<Map<String, dynamic>> topClubs = [];
  final DashboardService dashboardService = DashboardService();

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _chartController;
  late Animation<double> _chartAnimation;
  String? errorMessage;
  String timePeriod = 'week'; // Toggle between 'month' and 'week'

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
    _chartController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _chartAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _chartController, curve: Curves.easeInOutCubic),
    );
    /*!widget.loaded ?*/
    _fetchAllData() /* : null*/;
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _chartController.dispose();
    super.dispose();
  }

  Future<void> _fetchAllData() async {
    setState(() {
      isLoading = true;
      isRefreshing = true;
      errorMessage = null;
    });
    try {
      await fetchDashboardData();
      await getClubNames();
      if (!mounted) return;
      setState(() => isLoading = false);
      _fadeController.forward();
      _chartController.forward();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        errorMessage = 'Failed to load dashboard data: $e';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            errorMessage ?? 'Failed to load dashboard data.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onError,
            ),
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          action: SnackBarAction(
            label: 'Retry',
            textColor: Theme.of(context).colorScheme.onError,
            onPressed: _fetchAllData,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => isRefreshing = false);
    }
  }

  Future<void> fetchDashboardData() async {
    final statsData = await dashboardService.getDashboardStats();
    final attendanceData = await dashboardService.getAttendanceTrends();
    final topClubsData = await dashboardService.getTopClubs();

    if (!mounted) return;
    setState(() {
      totalUsers = statsData['totalUsers'] ?? 0;
      activeEvents = statsData['activeEvents'] ?? 0;
      activeClubs = statsData['activeClubs'] ?? 0;
      pendingReports = statsData['pendingRequests'] ?? 0;

      attendanceTrends =
          (attendanceData as List<dynamic>?)?.asMap().entries.map((entry) {
            final data = entry.value as Map<String, dynamic>? ?? {};
            return {'attended': data['attended'] ?? 0, 'eventIndex': entry.key};
          }).toList() ??
          [];

      topClubs =
          (topClubsData as List<dynamic>?)?.map((club) {
            final data = club as Map<String, dynamic>? ?? {};
            return {
              'clubID': data['clubID']?.toString() ?? '',
              'engagementScore':
                  (data['eventsHosted'] is num ? data['eventsHosted'] : 0),
              'eventsHosted':
                  (data['eventsHosted'] is num ? data['eventsHosted'] : 0),
              'clubName': data['clubName']?.toString() ?? 'Unknown',
            };
          }).toList() ??
          [];
    });
  }

  Future<void> getClubNames() async {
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
      } else {
        club['clubName'] = 'Invalid ID';
      }
    }
    if (mounted) setState(() {});
  }

  Widget _buildLoading() {
    return Shimmer.fromColors(
      baseColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
      highlightColor: Theme.of(
        context,
      ).colorScheme.onSurface.withValues(alpha: 0.2),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: List.generate(
                4,
                (index) => Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 100,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              height: 280,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              height: 240,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ],
        ),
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
              'Unable to load dashboard',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              errorMessage ?? 'Failed to load dashboard data.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _fetchAllData,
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

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Theme(
      data: Theme.of(context),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Dashboard',
            /*style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),*/
          ),
          elevation: 0,
          actions: [
            IconButton(
              icon: Icon(
                Icons.refresh,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.7),
                size: 20,
              ),
              onPressed: isRefreshing ? null : _fetchAllData,
              tooltip: 'Refresh Data',
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: _fetchAllData,
          child:
              isLoading
                  ? _buildLoading()
                  : errorMessage != null
                  ? _buildError()
                  : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader(),
                          const SizedBox(height: 12),
                          _buildStatsCards(),
                          const SizedBox(height: 12),
                          _buildTopClubsChart(),
                          const SizedBox(height: 12),
                          _buildAttendanceTrendChart(),
                          const SizedBox(height: 12),
                          const CampusActivityHeatmap(),
                          const SizedBox(height: 20),
                          // Add the new widget here
                        ],
                      ),
                    ),
                  ),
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
              'Welcome back, ${widget.managerName ?? 'App Manager'}',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
        ElevatedButton.icon(
          icon:
              isRefreshing
                  ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  )
                  : const Icon(Icons.refresh, size: 18),
          label: const Text('Refresh'),
          onPressed:
              isRefreshing
                  ? null
                  : () async {
                    setState(() => isRefreshing = true);
                    await _fetchAllData();
                    setState(() => isRefreshing = false);
                  },
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            elevation: 0,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsCards() {
    final stats = [
      {
        'title': 'Total Users',
        'value': totalUsers.toString(),
        'icon': Icons.people_rounded,
        'color': Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
        'change': '+${(totalUsers * 0.05).toInt()}', // Placeholder
      },
      {
        'title': 'Active Events',
        'value': activeEvents.toString(),
        'icon': Icons.event_rounded,
        'color': Theme.of(context).colorScheme.secondary.withValues(alpha: 0.6),
        'change': '+${(activeEvents * 0.1).toInt()}',
      },
      {
        'title': 'Pending Reports',
        'value': pendingReports.toString(),
        'icon': Icons.inbox_rounded,
        'color': Theme.of(context).colorScheme.error.withValues(alpha: 0.5),
        'change': '+${(pendingReports * 0.08).toInt()}',
      },
      {
        'title': 'Active Clubs',
        'value': activeClubs.toString(),
        'icon': Icons.groups_rounded,
        'color': Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.6),
        'change': '+${(activeClubs * 0.12).toInt()}',
      },
    ];

    return FadeTransition(
      opacity: _fadeAnimation,
      child: GridView.count(
        crossAxisCount: _getCrossAxisCount(context),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.2,
        children:
            stats.map((stat) {
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: stat['color'] as Color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          stat['icon'] as IconData,
                          color: Theme.of(context).colorScheme.onPrimary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          stat['value'] as String,
                          style: Theme.of(
                            context,
                          ).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      stat['title'] as String,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.onPrimary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        stat['change'] as String,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
      ),
    );
  }

  int _getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) return 4;
    if (width > 800) return 2;
    return 2;
  }

  Widget _buildTopClubsChart() {
    if (topClubs.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'No club data available.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.6),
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
                    Icons.star_rounded,
                    color: Theme.of(context).colorScheme.onPrimary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Top 5 Clubs by Engagement',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 280,
              child: AnimatedBuilder(
                animation: _chartAnimation,
                builder: (context, child) {
                  return BarChart(
                    BarChartData(
                      barGroups: List.generate(
                        topClubs.length.clamp(0, 5),
                        (i) => BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY:
                                  ((topClubs[i]['engagementScore'] as num?)
                                          ?.toDouble() ??
                                      0.0) *
                                  _chartAnimation.value,
                              gradient: LinearGradient(
                                colors: [
                                  Theme.of(context).colorScheme.primary,
                                  Theme.of(context).colorScheme.secondary,
                                ],
                              ),
                              width: barWidth,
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
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurface,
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
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.8),
                                    ),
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
                            'Engagement Score',
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 1,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                value.toInt().toString(),
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface
                                      .withValues(alpha: 0.8),
                                ),
                              );
                            },
                            reservedSize: 30,
                          ),
                        ),
                        topTitles: const AxisTitles(),
                        rightTitles: const AxisTitles(),
                      ),
                      barTouchData: BarTouchData(
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            return BarTooltipItem(
                              '${topClubs[group.x]['clubName'] ?? 'Unknown'}: ${rod.toY.toInt()}',
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ) ??
                                  const TextStyle(color: Colors.white),
                            );
                          },
                        ),
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawHorizontalLine: true,
                        drawVerticalLine: false,
                        horizontalInterval: 1,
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
                          .clamp(5.0, double.infinity),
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

  Widget _buildAttendanceTrendChart() {
    if (attendanceTrends.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'No attendance data available.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      );
    }

    // Sort attendanceTrends by date
    attendanceTrends.sort((a, b) {
      final dateA =
          DateTime.tryParse(a['date']?.toString() ?? '') ??
          DateTime.now().subtract(Duration(days: a['eventIndex'] * 7));
      final dateB =
          DateTime.tryParse(b['date']?.toString() ?? '') ??
          DateTime.now().subtract(Duration(days: b['eventIndex'] * 7));
      return dateA.compareTo(dateB);
    });

    // Aggregate data by month or week
    Map<String, double> aggregatedData = {};
    final DateFormat formatter =
        timePeriod == 'month' ? DateFormat('MMM yyyy') : DateFormat('MMM d');
    for (var trend in attendanceTrends) {
      final date =
          DateTime.tryParse(trend['date']?.toString() ?? '') ??
          DateTime.now().subtract(Duration(days: trend['eventIndex'] * 7));
      final key = formatter.format(date);
      final attended = (trend['attended'] as num?)?.toDouble() ?? 0.0;
      aggregatedData[key] = (aggregatedData[key] ?? 0.0) + attended;
    }

    // Create a sorted list of keys
    final sortedKeys = aggregatedData.keys.toList();

    // Create spots using sorted keys
    final spots =
        sortedKeys.asMap().entries.map((entry) {
          final index = entry.key;
          final key = entry.value;
          return FlSpot(
            index.toDouble(),
            aggregatedData[key]! * _chartAnimation.value,
          );
        }).toList();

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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                        Icons.trending_up_rounded,
                        color: Theme.of(context).colorScheme.onPrimary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Attendance Trend (Recent Events)',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                DropdownButton<String>(
                  value: timePeriod,
                  items: [
                    DropdownMenuItem(value: 'week', child: Text('By Week')),
                    DropdownMenuItem(value: 'month', child: Text('By Month')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => timePeriod = value);
                    }
                  },
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  underline: SizedBox(),
                  icon: Icon(
                    Icons.arrow_drop_down,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 240,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width:
                      sortedKeys.length *
                      60.0, // Adjust width based on data points
                  child: AnimatedBuilder(
                    animation: _chartAnimation,
                    builder: (context, child) {
                      return LineChart(
                        LineChartData(
                          titlesData: FlTitlesData(
                            bottomTitles: AxisTitles(
                              axisNameWidget: Text(
                                timePeriod == 'month' ? 'Months' : 'Weeks',
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: 1,
                                getTitlesWidget: (value, meta) {
                                  final index = value.toInt();
                                  if (index < aggregatedData.keys.length) {
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        aggregatedData.keys.elementAt(index),
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                              .withValues(alpha: 0.8),
                                          fontSize: 10,
                                        ),
                                        textAlign: TextAlign.center,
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
                                'Attendees',
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval:
                                    aggregatedData.values.isNotEmpty
                                        ? aggregatedData.values.reduce(
                                              (a, b) => a > b ? a : b,
                                            ) /
                                            5
                                        : 10,
                                getTitlesWidget: (value, meta) {
                                  return Text(
                                    value.toInt().toString(),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.8),
                                    ),
                                  );
                                },
                                reservedSize: 30,
                              ),
                            ),
                            topTitles: const AxisTitles(),
                            rightTitles: const AxisTitles(),
                          ),
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval:
                                aggregatedData.values.isNotEmpty
                                    ? aggregatedData.values.reduce(
                                          (a, b) => a > b ? a : b,
                                        ) /
                                        5
                                    : 10,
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
                                    Theme.of(context).colorScheme.primary
                                        .withValues(alpha: 0.2),
                                    Colors.transparent,
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                              dotData: FlDotData(
                                show: true,
                                checkToShowDot: (spot, _) => spot.y != 0,
                              ),
                            ),
                          ],
                          lineTouchData: LineTouchData(
                            touchTooltipData: LineTouchTooltipData(
                              getTooltipItems: (touchedSpots) {
                                return touchedSpots.map((spot) {
                                  final index = spot.x.toInt();
                                  return LineTooltipItem(
                                    '${aggregatedData.keys.elementAt(index)}: ${spot.y.toInt()}',
                                    Theme.of(
                                          context,
                                        ).textTheme.bodySmall?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ) ??
                                        const TextStyle(color: Colors.white),
                                  );
                                }).toList();
                              },
                            ),
                          ),
                          minX: 0,
                          maxX: (aggregatedData.length - 1).toDouble(),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
