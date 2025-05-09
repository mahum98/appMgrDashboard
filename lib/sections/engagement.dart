import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../services/analytics_service.dart';

class EngagementPage extends StatefulWidget {
  const EngagementPage({super.key});

  @override
  State<EngagementPage> createState() => _EngagementPageState();
}

class _EngagementPageState extends State<EngagementPage> {
  Map<String, dynamic> sentiment = {};
  List<Map<String, dynamic>> tagCloud = [];
  List<Map<String, dynamic>> dropoffEvents = [];
  Map<String, dynamic> retention = {};
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      // Load each report separately
      sentiment = await ReportService.getAdminSentimentReport();
      tagCloud = await ReportService.getFeedbackTagCloud();
      dropoffEvents = await ReportService.getDropoffEvents();
      retention = await ReportService.getRetentionStats();

      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        errorMessage = 'Failed to load reports: ${e.toString()}';
      });
      debugPrint('Error loading reports: $e');
    }
  }

  Widget _buildLoading() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(errorMessage!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: _loadReports, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _buildSentimentChart() {
    final dist = sentiment['sentiment_distribution'] ?? {};
    if (dist.isEmpty) return const SizedBox();

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Campus Sentiment Summary',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: [
                    PieChartSectionData(
                      value: (dist['positive'] ?? 0).toDouble(),
                      color: Colors.green,
                      title: 'Positive',
                    ),
                    PieChartSectionData(
                      value: (dist['neutral'] ?? 0).toDouble(),
                      color: Colors.grey,
                      title: 'Neutral',
                    ),
                    PieChartSectionData(
                      value: (dist['negative'] ?? 0).toDouble(),
                      color: Colors.red,
                      title: 'Negative',
                    ),
                  ],
                  centerSpaceRadius: 30,
                  sectionsSpace: 3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRetentionChart() {
    final single = retention['single_event_attendees'] ?? 0;
    final repeat = retention['repeat_event_attendees'] ?? 0;

    if (single == 0 && repeat == 0) return const SizedBox();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Retention (Single vs Repeat Attendees)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: [
                    PieChartSectionData(
                      value: single.toDouble(),
                      color: Colors.orange,
                      title: 'Single',
                    ),
                    PieChartSectionData(
                      value: repeat.toDouble(),
                      color: Colors.blue,
                      title: 'Repeat',
                    ),
                  ],
                  centerSpaceRadius: 30,
                  sectionsSpace: 3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropoffList() {
    if (dropoffEvents.isEmpty) return const SizedBox();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Low Turnout Events (< 50%)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            ...dropoffEvents.map(
              (e) => ListTile(
                title: Text(e['eventName'] ?? 'Unnamed'),
                subtitle: Text(
                  'Registered: ${e['registered'] ?? 0}, Attended: ${e['attended'] ?? 0}',
                ),
                trailing: Text(
                  '${(e['turnout_percentage'] ?? 0).toStringAsFixed(1)}%',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTagCloud() {
    if (tagCloud.isEmpty) return const SizedBox();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top Feedback Tags',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children:
                  tagCloud.map((tag) {
                    return Chip(
                      label: Text('${tag['word']} (${tag['count']})'),
                      backgroundColor: Colors.blue.shade100,
                    );
                  }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Analytics Reports')),
      body: RefreshIndicator(
        onRefresh: _loadReports,
        child:
            isLoading
                ? _buildLoading()
                : errorMessage != null
                ? _buildError()
                : ListView(
                  children: [
                    _buildSentimentChart(),
                    _buildRetentionChart(),
                    _buildDropoffList(),
                    _buildTagCloud(),
                  ],
                ),
      ),
    );
  }
}
