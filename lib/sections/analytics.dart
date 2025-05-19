import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class AnalyticsDashboard extends StatefulWidget {
  const AnalyticsDashboard({super.key});

  @override
  State<AnalyticsDashboard> createState() => _AnalyticsDashboardState();
}

class _AnalyticsDashboardState extends State<AnalyticsDashboard> {
  final FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  List<Map<String, dynamic>> _analyticsData = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchAnalyticsData();
  }

  Future<void> _fetchAnalyticsData() async {
    try {
      final callable = FirebaseFunctions.instance.httpsCallable(
        'getAnalyticsData',
      );
      final response = await callable.call();
      print('Cloud Function Response: ${response.data}'); // Debug
      final data = response.data['result'] as List<dynamic>;
      _analyticsData =
          data.map((item) => Map<String, dynamic>.from(item)).toList();
      print('Parsed Data: $_analyticsData'); // Debug
      setState(() => _isLoading = false);
    } catch (e, stackTrace) {
      print('Error: $e\nStackTrace: $stackTrace'); // Debug
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to fetch data: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Analytics Dashboard')),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _errorMessage != null
              ? Center(child: Text(_errorMessage!))
              : _analyticsData.isEmpty
              ? const Center(child: Text('No analytics data'))
              : SingleChildScrollView(
                child: Column(
                  children: [
                    _buildMetricCard(
                      'Active Users',
                      _analyticsData.last['activeUsers'].toString(),
                    ),
                    _buildMetricCard(
                      'Sessions',
                      _analyticsData.last['sessions'].toString(),
                    ),
                    _buildUsageTrendChart(),
                  ],
                ),
              ),
    );
  }

  Widget _buildMetricCard(String title, String value) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineMedium),
          ],
        ),
      ),
    );
  }

  Widget _buildUsageTrendChart() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Usage Trends', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots:
                          _analyticsData.asMap().entries.map((entry) {
                            final index = entry.key;
                            final data = entry.value;
                            return FlSpot(
                              index.toDouble(),
                              data['activeUsers'].toDouble(),
                            );
                          }).toList(),
                      isCurved: true,
                      color: Colors.blue,
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
