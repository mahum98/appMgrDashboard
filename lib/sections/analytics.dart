import 'package:cloud_functions/cloud_functions.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AnalyticsDashboard extends StatefulWidget {
  const AnalyticsDashboard({super.key});

  @override
  State<AnalyticsDashboard> createState() => _AnalyticsDashboardState();
}

class _AnalyticsDashboardState extends State<AnalyticsDashboard> {
  List<Map<String, dynamic>> _analyticsData = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _selectedMetric = 'activeUsers';

  @override
  void initState() {
    super.initState();
    _fetchAnalyticsData();
  }

  Future<void> _fetchAnalyticsData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final callable = FirebaseFunctions.instance.httpsCallable(
        'getAnalyticsData',
        options: HttpsCallableOptions(timeout: const Duration(seconds: 30)),
      );

      final response = await callable.call({
        'propertyId': 'properties/460801973',
      });

      final data = response.data['result'] as List<dynamic>;
      if (data.isEmpty) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'No data returned from Google Analytics';
        });
        return;
      }

      _analyticsData =
          data.map((item) => Map<String, dynamic>.from(item)).toList();
      setState(() {
        _isLoading = false;
      });
    } catch (e, stackTrace) {
      print('Error fetching analytics data: $e\nStackTrace: $stackTrace');
      setState(() {
        _isLoading = false;
        _errorMessage = _parseErrorMessage(e);
      });
    }
  }

  String _parseErrorMessage(dynamic error) {
    if (error.toString().contains('PERMISSION_DENIED')) {
      return 'Permission denied: Check service account permissions in Google Analytics and Firebase.';
    }
    return 'Failed to fetch data: $error';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchAnalyticsData,
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _errorMessage != null
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _fetchAnalyticsData,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
              : _analyticsData.isEmpty
              ? const Center(child: Text('No analytics data available'))
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummarySection(),
                    const SizedBox(height: 16),
                    _buildMetricSelector(),
                    const SizedBox(height: 16),
                    _buildUsageTrendChart(),
                  ],
                ),
              ),
    );
  }

  Widget _buildSummarySection() {
    final latestData = _analyticsData.last;
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        _buildMetricCard(
          'Active Users',
          latestData['activeUsers']?.toString() ?? 'N/A',
        ),
        _buildMetricCard(
          'Sessions',
          latestData['sessions']?.toString() ?? 'N/A',
        ),
        _buildMetricCard(
          'Avg Session Duration',
          latestData['avgSessionDuration']?.toStringAsFixed(2) ?? 'N/A',
          subtitle: 'seconds',
        ),
        _buildMetricCard(
          'Bounce Rate',
          latestData['bounceRate']?.toStringAsFixed(2) ?? 'N/A',
          subtitle: '%',
        ),
      ],
    );
  }

  Widget _buildMetricCard(String title, String value, {String? subtitle}) {
    return Card(
      elevation: 4,
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: Colors.blue),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMetricSelector() {
    return DropdownButton<String>(
      value: _selectedMetric,
      onChanged: (value) {
        if (value != null) {
          setState(() => _selectedMetric = value);
        }
      },
      items: [
        DropdownMenuItem(
          value: 'activeUsers',
          child: const Text('Active Users'),
        ),
        DropdownMenuItem(value: 'sessions', child: const Text('Sessions')),
        DropdownMenuItem(
          value: 'avgSessionDuration',
          child: const Text('Avg Session Duration'),
        ),
        DropdownMenuItem(value: 'bounceRate', child: const Text('Bounce Rate')),
      ],
    );
  }

  Widget _buildUsageTrendChart() {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Usage Trends - ${_selectedMetric.replaceAll(RegExp(r'([A-Z])'), ' \$1').trim()}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(
                    show: true,
                    drawVerticalLine: false,
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget:
                            (value, meta) => Text(
                              value.toInt().toString(),
                              style: const TextStyle(fontSize: 12),
                            ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < _analyticsData.length) {
                            final date = DateTime.parse(
                              _analyticsData[index]['date'],
                            );
                            return Text(
                              DateFormat('MM/dd').format(date),
                              style: const TextStyle(fontSize: 12),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots:
                          _analyticsData.asMap().entries.map((entry) {
                            final index = entry.key;
                            final data = entry.value;
                            return FlSpot(
                              index.toDouble(),
                              (data[_selectedMetric] ?? 0).toDouble(),
                            );
                          }).toList(),
                      isCurved: true,
                      color: Colors.blueAccent,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.blueAccent.withValues(alpha: 0.1),
                      ),
                    ),
                  ],
                  minY: 0,
                  extraLinesData: ExtraLinesData(
                    horizontalLines: [
                      HorizontalLine(
                        y: _calculateAverage(_selectedMetric),
                        color: Colors.redAccent,
                        strokeWidth: 2,
                        dashArray: [5, 5],
                        label: HorizontalLineLabel(
                          show: true,
                          alignment: Alignment.topRight,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 12,
                          ),
                          labelResolver:
                              (line) => 'Avg: ${line.y.toStringAsFixed(0)}',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _calculateAverage(String metric) {
    if (_analyticsData.isEmpty) return 0;
    final sum = _analyticsData.fold<double>(
      0,
      (sum, item) => sum + (item[metric]?.toDouble() ?? 0),
    );
    return sum / _analyticsData.length;
  }
}
