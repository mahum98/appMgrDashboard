import 'dart:convert';
import 'package:appmgr_dashboard/services/dashboard_service.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;

class HomeSection extends StatefulWidget {
  final String? managerName;
  const HomeSection({this.managerName, super.key});

  @override
  _HomeSectionState createState() => _HomeSectionState();
}

class _HomeSectionState extends State<HomeSection> {
  bool isLoading = true;

  int totalUsers = 0;
  int activeClubs = 0;
  int activeEvents = 0;
  int pendingReports = 0;

  List<Map<String, dynamic>> attendanceTrends = [];
  List<Map<String, dynamic>> topClubs = [];
  DashboardService dashboardService = DashboardService();

  @override
  void initState() {
    super.initState();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    setState(() => isLoading = true);
    try {
      final statsData = await dashboardService.getDashboardStats();
      totalUsers = statsData['totalUsers'];
      activeEvents = statsData['activeEvents'];
      activeClubs = statsData['activeClubs'];
      pendingReports = statsData['pendingRequests'];

      attendanceTrends = await dashboardService.getAttendanceTrends();
      topClubs = await dashboardService.getTopClubs();

      setState(() => isLoading = false);
    } catch (e) {
      print('Error fetching dashboard: $e');
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading dashboard: $e'), backgroundColor: Colors.red),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 32),
          isLoading ? const Center(child: CircularProgressIndicator()) : _buildDashboardContent(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Dashboard', style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 8),
          Text('Welcome back, ${widget.managerName ?? 'App Manager'}', style: Theme.of(context).textTheme.bodyLarge),
        ]),
        OutlinedButton.icon(
          icon: const Icon(Icons.refresh),
          label: const Text('Refresh'),
          onPressed: fetchDashboardData,
        ),
      ],
    );
  }

  Widget _buildDashboardContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatsCards(),
        const SizedBox(height: 32),
        _buildAttendanceTrendChart(),
        const SizedBox(height: 32),
        _buildTopClubsChart(),
      ],
    );
  }

  Widget _buildStatsCards() {
    return GridView.count(
      crossAxisCount: MediaQuery.of(context).size.width > 1200
          ? 4
          : (MediaQuery.of(context).size.width > 800 ? 3 : 2),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildStatsCard(title: 'Total Users', value: totalUsers.toString(), icon: Icons.people),
        _buildStatsCard(title: 'Active Events', value: activeEvents.toString(), icon: Icons.event),
        _buildStatsCard(title: 'Pending Reports', value: pendingReports.toString(), icon: Icons.inbox),
        _buildStatsCard(title: 'Active Clubs', value: activeClubs.toString(), icon: Icons.groups),
      ],
    );
  }

  Widget _buildStatsCard({required String title, required String value, required IconData icon}) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(title, style: Theme.of(context).textTheme.bodyMedium),
              Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
            ]),
            const Spacer(),
            Text(value, style: Theme.of(context).textTheme.headlineMedium),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceTrendChart() {
    if (attendanceTrends.isEmpty) {
      return const Text('No attendance data available.');
    }

    final spots = attendanceTrends.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), (entry.value['attended'] as int).toDouble());
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Attendance Trend (Recent Events)', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(LineChartData(
                titlesData: FlTitlesData(show: false),
                gridData: FlGridData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: Colors.blue,
                    barWidth: 3,
                    belowBarData: BarAreaData(show: false),
                  ),
                ],
              )),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopClubsChart() {
    if (topClubs.isEmpty) {
      return const Text('No club data available.');
    }

    final bars = topClubs.asMap().entries.map((entry) {
      return BarChartGroupData(
        x: entry.key,
        barRods: [
          BarChartRodData(toY: (entry.value['eventsHosted'] as int).toDouble(), color: Colors.green, width: 20),
        ],
      );
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Top 5 Clubs by Events', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(BarChartData(
                barGroups: bars,
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      if (value.toInt() >= 0 && value.toInt() < topClubs.length) {
                        return Text(topClubs[value.toInt()]['clubID'], style: const TextStyle(fontSize: 10));
                      }
                      return const Text('');
                    },
                  )),
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(show: false),
              )),
            ),
          ],
        ),
      ),
    );
  }
}
