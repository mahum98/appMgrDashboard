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
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading engagements...'),
        ],
      ),
    );
  }

  Widget _buildError() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 80),
        Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
        const SizedBox(height: 16),
        Center(
          child: Text(
            'Failed to load engagements.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: ElevatedButton.icon(
            onPressed: _loadReports,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ),
      ],
    );
  }

  Widget _buildSentimentChart() {
    final dist = sentiment['sentiment_distribution'] ?? {};
    if (dist.isEmpty) return const SizedBox();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.mood, color: Colors.green),
                SizedBox(width: 8),
                Text(
                  'Campus Sentiment Summary',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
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
                  centerSpaceRadius: 40,
                  sectionsSpace: 4,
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
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.repeat, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  'Retention Summary',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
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
                  centerSpaceRadius: 40,
                  sectionsSpace: 4,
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
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.warning, color: Colors.deepOrange),
                SizedBox(width: 8),
                Text(
                  'Low Turnout Events (< 50%)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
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
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.tag, color: Colors.purple),
                SizedBox(width: 8),
                Text(
                  'Top Feedback Tags',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children:
                  tagCloud.map((tag) {
                    return Chip(
                      label: Text('${tag['word']} (${tag['count']})'),
                      backgroundColor: Colors.purple.shade50,
                      labelStyle: const TextStyle(color: Colors.black87),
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
      appBar: AppBar(
        title: const Text('Analytics Reports'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReports,
            tooltip: 'Refresh Engagements',
          ),
        ],
      ),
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
