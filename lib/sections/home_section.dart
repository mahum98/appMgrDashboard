import 'package:appmgr_dashboard/sections/campus_activity_heatmap.dart';
import 'package:appmgr_dashboard/services/analytics_service.dart'; // Assuming ReportService is here
import 'package:appmgr_dashboard/services/dashboard_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HomeSection extends StatefulWidget {
  final String? managerName;
  //final bool loaded;
  const HomeSection({this.managerName, /*required this.loaded,*/ super.key});

  @override
  State<HomeSection> createState() => _HomeSectionState();
}

class _HomeSectionState extends State<HomeSection> {
  String timePeriod = 'week';
  late Map<String, dynamic> dashboardData;
  late List<Map<String, dynamic>> stats;
  late List<Map<String, dynamic>> topClubs;
  late List<Map<String, dynamic>> attendanceTrends;
  late List<Map<String, dynamic>> topEvents;
  late List<Map<String, dynamic>> lowPerformanceEvents;
  late Map<String, dynamic> sentiment;
  late List<Map<String, dynamic>> tagCloud;
  late Map<String, dynamic> heatmapData;

  bool isLoading = true;
  String? errorMessage;

  final DashboardService dashboardService = DashboardService();
  final ReportService reportService = ReportService();

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      // Fetch dashboard data
      final statsData = await dashboardService.getDashboardStats();
      final topClubsData = await dashboardService.getTopClubs();
      final attendanceData = await dashboardService.getAttendanceTrends();

      // Fetch engagement data from ReportService
      sentiment = await ReportService.getAdminSentimentReport();
      tagCloud = await ReportService.getFeedbackTagCloud();
      topEvents = await ReportService.getHighEngagementEvents();
      lowPerformanceEvents = await ReportService.getDropoffEvents();

      if (!mounted) return;
      setState(() {
        stats = [
          {
            'icon': Icons.people_rounded,
            'label': 'Total Users',
            'value': statsData['totalUsers'] ?? 0,
          },
          {
            'icon': Icons.star_rounded,
            'label': 'Active Clubs',
            'value': statsData['activeClubs'] ?? 0,
          },
          {
            'icon': Icons.calendar_today_rounded,
            'label': 'Active Events',
            'value': statsData['activeEvents'] ?? 0,
          },
          {
            'icon': Icons.report_rounded,
            'label': 'Pending Reports',
            'value': statsData['pendingRequests'] ?? 0,
          },
        ];

        topClubs =
            (topClubsData as List<dynamic>?)?.map((club) {
              final data = club as Map<String, dynamic>? ?? {};
              return {
                'clubID': data['clubID']?.toString() ?? '',
                'engagementScore':
                    (data['engagementScore'] is num
                        ? data['engagementScore']
                        : 0),
                'clubName': data['clubName']?.toString() ?? 'Unknown',
              };
            }).toList() ??
            [];

        attendanceTrends =
            (attendanceData as List<dynamic>?)?.map((data) {
              return {
                'attended': data['attended'] ?? 0,
                'eventIndex': data['eventIndex'] ?? 0,
                'date': data['date'],
              };
            }).toList() ??
            [];

        isLoading = false;
      });

      // Fetch club names for top clubs
      await _getClubNames();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        errorMessage = 'Failed to load dashboard data: $e';
      });
    }
  }

  Future<void> _getClubNames() async {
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

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : errorMessage != null
              ? Center(child: Text(errorMessage!))
              : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatsCards(),
                    const SizedBox(height: 24),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildAttendanceTrendChart()),
                        const SizedBox(width: 16),
                        Expanded(child: _buildFeedbackInsights()),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildTopEventsSection()),
                        const SizedBox(width: 16),
                        Expanded(child: _buildLowPerformanceSection()),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildTopClubsChart()),
                        const SizedBox(width: 16),
                        Expanded(child: CampusActivityHeatmap()),
                      ],
                    ),
                  ],
                ),
              ),
    );
  }

  int _getCrossAxisCount() {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) return 4;
    if (width > 800) return 2;
    return 1;
  }

  Widget _buildStatsCards() {
    return GridView.count(
      crossAxisCount: _getCrossAxisCount(),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: MediaQuery.of(context).size.width > 800 ? 2 : 3,
      children:
          stats.map((stat) {
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    stat['value']?.toString() ?? 'N/A',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6B48FF),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    icon: Icon(stat['icon']),

                    onPressed: null,
                    label: Text(
                      stat['label'] ?? 'Unknown',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
    );
  }

  Widget _buildAttendanceTrendChart() {
    if (attendanceTrends.isEmpty) {
      return _buildEmptyState('No attendance data available.');
    }

    attendanceTrends.sort((a, b) {
      final dateA =
          DateTime.tryParse(a['date']?.toString() ?? '') ??
          DateTime.now().subtract(Duration(days: a['eventIndex'] * 7));
      final dateB =
          DateTime.tryParse(b['date']?.toString() ?? '') ??
          DateTime.now().subtract(Duration(days: b['eventIndex'] * 7));
      return dateA.compareTo(dateB);
    });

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

    final sortedKeys = aggregatedData.keys.toList();
    final spots =
        sortedKeys.asMap().entries.map((entry) {
          final index = entry.key;
          final key = entry.value;
          return FlSpot(index.toDouble(), aggregatedData[key]!);
        }).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Attendance Trends',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              DropdownButton<String>(
                value: timePeriod,
                items: [
                  const DropdownMenuItem(value: 'week', child: Text('By Week')),
                  const DropdownMenuItem(
                    value: 'month',
                    child: Text('By Month'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => timePeriod = value);
                  }
                },
                style: Theme.of(context).textTheme.bodySmall,
                underline: const SizedBox(),
                icon: const Icon(Icons.arrow_drop_down),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 250,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: sortedKeys.length * 100.0,
                child: LineChart(
                  LineChartData(
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: const Color(0xFF6B48FF),
                        barWidth: 4,
                      ),
                    ],
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index >= 0 && index < sortedKeys.length) {
                              return Text(
                                sortedKeys[index],
                                style: const TextStyle(fontSize: 12),
                              );
                            }
                            return const Text('');
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          getTitlesWidget: (value, meta) {
                            return Text(
                              value.toInt().toString(),
                              style: const TextStyle(fontSize: 12),
                            );
                          },
                        ),
                      ),
                      topTitles: const AxisTitles(),
                      rightTitles: const AxisTitles(),
                    ),
                    borderData: FlBorderData(show: false),
                    gridData: FlGridData(show: true),
                    lineTouchData: LineTouchData(
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipColor: (spot) => Colors.black87,
                        getTooltipItems: (touchedSpots) {
                          return touchedSpots.map((spot) {
                            final index = spot.x.toInt();
                            return LineTooltipItem(
                              '${sortedKeys[index]}: ${spot.y.toInt()}',
                              const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          }).toList();
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackInsights() {
    final dist = sentiment['sentiment_distribution'] ?? {};
    if (dist.isEmpty) {
      return _buildEmptyState('No feedback data available.');
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Feedback Insights',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 250,
            child: PieChart(
              PieChartData(
                sections: [
                  PieChartSectionData(
                    value: (dist['positive'] ?? 0).toDouble(),
                    color: const Color(0xFFA78BFA),
                    title: 'Positive',
                    radius: 50,
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  PieChartSectionData(
                    value: (dist['neutral'] ?? 0).toDouble(),
                    color: Colors.grey[400]!,
                    title: 'Neutral',
                    radius: 50,
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  PieChartSectionData(
                    value: (dist['negative'] ?? 0).toDouble(),
                    color: const Color(0xFF6B48FF),
                    title: 'Negative',
                    radius: 50,
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
                centerSpaceRadius: 40,
                sectionsSpace: 2,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem('Positive', const Color(0xFFA78BFA)),
              const SizedBox(width: 16),
              _buildLegendItem('Neutral', Colors.grey[400]!),
              const SizedBox(width: 16),
              _buildLegendItem('Negative', const Color(0xFF6B48FF)),
            ],
          ),
          if (tagCloud.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Top Feedback Tags',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  tagCloud.take(5).map((tag) {
                    return Chip(
                      label: Text('${tag['word']} (${tag['count']})'),
                      backgroundColor: const Color(0xFF6B48FF).withOpacity(0.1),
                      labelStyle: const TextStyle(color: Color(0xFF6B48FF)),
                    );
                  }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _buildTopEventsSection() {
    return Container(
      padding: const EdgeInsets.all(12),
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
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.trending_up_rounded,
                  color: Theme.of(context).colorScheme.onPrimary,
                  size: 18,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Top Events',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: (MediaQuery.of(context).size.width - 48) / 2 - 8,
              ),
              child: DataTable(
                columnSpacing: 6,
                dataRowHeight: 40,
                headingRowHeight: 36,
                horizontalMargin: 8,
                headingRowColor: MaterialStateProperty.all(
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                ),
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.1),
                    ),
                  ),
                ),
                columns: [
                  DataColumn(
                    label: Text(
                      'Event',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Attendance',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Turnout',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
                rows:
                    topEvents.take(3).map((event) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Text(
                              event['eventName'] ?? 'Unnamed Event',
                              style: TextStyle(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withValues(alpha: 0.8),
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DataCell(
                            Text(
                              '${event['attended']}/${event['registered']}',
                              style: TextStyle(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withValues(alpha: 0.8),
                                fontSize: 12,
                              ),
                            ),
                          ),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${(event['turnout_percentage'] ?? 0).toStringAsFixed(0)}%',
                                style: Theme.of(
                                  context,
                                ).textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color:
                                      Theme.of(context).colorScheme.onPrimary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLowPerformanceSection() {
    return Container(
      padding: const EdgeInsets.all(12),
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
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.error,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.trending_down_rounded,
                  color: Theme.of(context).colorScheme.onError,
                  size: 18,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Low Performance',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: (MediaQuery.of(context).size.width - 48) / 2 - 8,
              ),
              child: DataTable(
                columnSpacing: 6,
                dataRowHeight: 40,
                headingRowHeight: 36,
                horizontalMargin: 8,
                headingRowColor: MaterialStateProperty.all(
                  Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
                ),
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.1),
                    ),
                  ),
                ),
                columns: [
                  DataColumn(
                    label: Text(
                      'Event',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Attendance',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Turnout',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
                rows:
                    lowPerformanceEvents.take(3).map((event) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Text(
                              event['eventName'] ?? 'Unnamed Event',
                              style: TextStyle(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withValues(alpha: 0.8),
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DataCell(
                            Text(
                              '${event['attended']}/${event['registered']}',
                              style: TextStyle(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withValues(alpha: 0.8),
                                fontSize: 12,
                              ),
                            ),
                          ),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.error,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${(event['turnout_percentage'] ?? 0).toStringAsFixed(0)}%',
                                style: Theme.of(
                                  context,
                                ).textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.onError,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopClubsChart() {
    if (topClubs.isEmpty) {
      return _buildEmptyState('No club data available.');
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Top 5 Clubs by Engagement',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Tooltip(
                message:
                    'Engagement score is calculated based on the number of events hosted and attendees.', // Replace with actual formula if provided
                child: const Icon(
                  Icons.info_outline,
                  size: 20,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 250,
            child: BarChart(
              BarChartData(
                barGroups:
                    topClubs.asMap().entries.map((entry) {
                      final index = entry.key;
                      final club = entry.value;
                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY:
                                (club['engagementScore'] as num?)?.toDouble() ??
                                0.0,
                            color: const Color(0xFF6B48FF),
                            width: 16,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      );
                    }).toList(),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < topClubs.length) {
                          return Text(
                            topClubs[index]['clubName'] ?? 'Unknown',
                            style: const TextStyle(fontSize: 12),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: const TextStyle(fontSize: 12),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(show: true),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (group) => Colors.black87,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        '${topClubs[group.x]['clubName'] ?? 'Unknown'}: ${rod.toY.toInt()}',
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      height: 250,
      alignment: Alignment.center,
      child: Text(
        message,
        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
      ),
    );
  }
}
