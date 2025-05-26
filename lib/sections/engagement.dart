import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../services/analytics_service.dart';

class EngagementPage extends StatefulWidget {
  // final bool loaded;
  const EngagementPage({/*required this.loaded,*/ super.key});

  @override
  State<EngagementPage> createState() => _EngagementPageState();
}

class _EngagementPageState extends State<EngagementPage>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  Map<String, dynamic> sentiment = {};
  List<Map<String, dynamic>> tagCloud = [];
  List<Map<String, dynamic>> dropoffEvents = [];
  List<Map<String, dynamic>> highEngagementEvents = [];
  Map<String, dynamic> retention = {};
  bool isLoading = true;
  String? errorMessage;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _pieController;
  late Animation<double> _pieAnimation;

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
    _pieController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _pieAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pieController, curve: Curves.easeInOutCubic),
    );
    /*!widget.loaded ?*/
    _loadReports() /*: null*/;
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pieController.dispose();
    super.dispose();
  }

  Future<void> _loadReports() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      sentiment = await ReportService.getAdminSentimentReport();
      tagCloud = await ReportService.getFeedbackTagCloud();
      dropoffEvents = await ReportService.getDropoffEvents();
      highEngagementEvents = await ReportService.getHighEngagementEvents();
      retention = await ReportService.getRetentionStats();

      sentiment =
          sentiment.isEmpty
              ? {
                'sentiment_distribution': {
                  'positive': 60,
                  'neutral': 30,
                  'negative': 10,
                },
              }
              : sentiment;
      tagCloud =
          tagCloud.isEmpty
              ? [
                {'word': 'Engaging', 'count': 25},
                {'word': 'Fun', 'count': 20},
                {'word': 'Informative', 'count': 15},
                {'word': 'Interactive', 'count': 10},
                {'word': 'Helpful', 'count': 8},
                {'word': 'Creative', 'count': 6},
              ]
              : tagCloud;
      dropoffEvents =
          dropoffEvents.isEmpty
              ? [
                {
                  'eventName': 'Tech Talk',
                  'registered': 100,
                  'attended': 40,
                  'turnout_percentage': 40.0,
                },
                {
                  'eventName': 'Art Workshop',
                  'registered': 80,
                  'attended': 30,
                  'turnout_percentage': 37.5,
                },
              ]
              : dropoffEvents;
      highEngagementEvents =
          highEngagementEvents.isEmpty
              ? [
                {
                  'eventName': 'Product Launch',
                  'registered': 120,
                  'attended': 115,
                  'turnout_percentage': 95.8,
                },
                {
                  'eventName': 'Community Meetup',
                  'registered': 85,
                  'attended': 82,
                  'turnout_percentage': 96.5,
                },
              ]
              : highEngagementEvents;
      retention =
          retention.isEmpty
              ? {'single_event_attendees': 150, 'repeat_event_attendees': 50}
              : retention;

      if (!mounted) return;
      setState(() {
        isLoading = false;
      });

      _fadeController.forward();
      _pieController.forward();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        errorMessage = 'Failed to load reports: $e';
      });
    }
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
              height: 250,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              height: 200,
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
              'Unable to load analytics',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              errorMessage ?? 'Failed to load engagement data.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadReports,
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

  Widget _buildMetricsRow() {
    final metrics = [
      {
        'title': 'Total Events',
        'value': '${highEngagementEvents.length + dropoffEvents.length}',
        'change':
            (retention.isNotEmpty &&
                    (retention['single_event_attendees'] +
                            retention['repeat_event_attendees']) !=
                        0)
                ? '+${((retention['repeat_event_attendees'] / (retention['single_event_attendees'] + retention['repeat_event_attendees'])) * 100).toStringAsFixed(0)}%'
                : '+0%',
        'icon': Icons.event_rounded,
        'color': Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
      },
      {
        'title': 'Avg. Attendance',
        'value': _calculateAvgAttendance(),
        'change': '+5%', // Placeholder; replace with real data if available
        'icon': Icons.people_rounded,
        'color': Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
      },
      {
        'title': 'Feedback Received',
        'value':
            '${tagCloud.fold(0, (sum, tag) => sum + (tag['count'] as int))}',
        'change': '+10%', // Placeholder; replace with real data if available
        'icon': Icons.comment_rounded,
        'color': Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
      },
      {
        'title': 'Satisfaction',
        'value': _calculateSatisfaction(),
        'change': '+0.2', // Placeholder; replace with real data if available
        'icon': Icons.star_rounded,
        'color': Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
      },
    ];

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Column(
        children:
            metrics.map((metric) {
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 6),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: metric['color'] as Color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          metric['icon'] as IconData,
                          color: Theme.of(context).colorScheme.onPrimary,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          metric['value'] as String,
                          style: Theme.of(
                            context,
                          ).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      metric['title'] as String,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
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
                        metric['change'] as String,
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

  // Helper method to calculate average attendance
  String _calculateAvgAttendance() {
    final allEvents = [...highEngagementEvents, ...dropoffEvents];
    if (allEvents.isEmpty) return '0%';
    final totalTurnout = allEvents.fold<double>(
      0,
      (sum, event) => sum + (event['turnout_percentage'] ?? 0),
    );
    return '${(totalTurnout / allEvents.length).toStringAsFixed(0)}%';
  }

  // Helper method to calculate satisfaction score
  String _calculateSatisfaction() {
    final dist = sentiment['sentiment_distribution'] ?? {};
    if (dist.isEmpty) return '0/5';
    final total = dist.values.reduce((a, b) => a + b);
    if (total == 0) return '0/5';
    final score =
        ((dist['positive'] ?? 0) * 5 +
            (dist['neutral'] ?? 0) * 3 +
            (dist['negative'] ?? 0) * 1) /
        total;
    return '${score.toStringAsFixed(1)}/5';
  }

  Widget _buildSentimentAndFeedback() {
    final dist = sentiment['sentiment_distribution'] ?? {};
    if (dist.isEmpty || tagCloud.isEmpty) return const SizedBox();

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
                    Icons.psychology_rounded,
                    color: Theme.of(context).colorScheme.onPrimary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Feedback Insights',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sentiment',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 250,
                        child: AnimatedBuilder(
                          animation: _pieAnimation,
                          builder: (context, child) {
                            return PieChart(
                              PieChartData(
                                sections: [
                                  PieChartSectionData(
                                    value:
                                        (dist['positive'] ?? 0).toDouble() *
                                        _pieAnimation.value,
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    title: '',
                                    radius: 70,
                                    badgeWidget:
                                        _pieAnimation.value > 0.5
                                            ? Text(
                                              '${((dist['positive'] ?? 0) / dist.values.reduce((a, b) => a + b) * 100).toStringAsFixed(0)}%',
                                              style: TextStyle(
                                                color:
                                                    Theme.of(
                                                      context,
                                                    ).colorScheme.onPrimary,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            )
                                            : null,
                                  ),
                                  PieChartSectionData(
                                    value:
                                        (dist['neutral'] ?? 0).toDouble() *
                                        _pieAnimation.value,
                                    color:
                                        Theme.of(context).colorScheme.secondary,
                                    title: '',
                                    radius: 70,
                                    badgeWidget:
                                        _pieAnimation.value > 0.5
                                            ? Text(
                                              '${((dist['neutral'] ?? 0) / dist.values.reduce((a, b) => a + b) * 100).toStringAsFixed(0)}%',
                                              style: TextStyle(
                                                color:
                                                    Theme.of(
                                                      context,
                                                    ).colorScheme.onSecondary,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            )
                                            : null,
                                  ),
                                  PieChartSectionData(
                                    value:
                                        (dist['negative'] ?? 0).toDouble() *
                                        _pieAnimation.value,
                                    color: Theme.of(context).colorScheme.error,
                                    title: '',
                                    radius: 70,
                                    badgeWidget:
                                        _pieAnimation.value > 0.5
                                            ? Text(
                                              '${((dist['negative'] ?? 0) / dist.values.reduce((a, b) => a + b) * 100).toStringAsFixed(0)}%',
                                              style: TextStyle(
                                                color:
                                                    Theme.of(
                                                      context,
                                                    ).colorScheme.onError,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            )
                                            : null,
                                  ),
                                ],
                                centerSpaceRadius: 60,
                                sectionsSpace: 4,
                                borderData: FlBorderData(show: false),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Top Feedback Tags',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children:
                            tagCloud.take(5).map((tag) {
                              final count = (tag['count'] ?? 1).toDouble();
                              final colors = [
                                Theme.of(context).colorScheme.primary,
                                Theme.of(context).colorScheme.secondary,
                                Theme.of(context).colorScheme.tertiary,
                                Theme.of(context).colorScheme.primaryContainer,
                                Theme.of(
                                  context,
                                ).colorScheme.secondaryContainer,
                              ];
                              final colorIndex =
                                  tagCloud.indexOf(tag) % colors.length;
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: colors[colorIndex],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${tag['word']} (${count.toInt()})',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color:
                                        Theme.of(context).colorScheme.onPrimary,
                                  ),
                                ),
                              );
                            }).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventsComparison() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          //      color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Event Performance',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildHighEngagementSection()),
                const SizedBox(width: 12),
                Expanded(child: _buildLowPerformanceSection()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHighEngagementSection() {
    if (highEngagementEvents.isEmpty) return const SizedBox();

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
                    highEngagementEvents.take(3).map((event) {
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
    if (dropoffEvents.isEmpty) return const SizedBox();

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
                    dropoffEvents.take(3).map((event) {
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

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Theme(
      data: Theme.of(context),
      child: Scaffold(
        // backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
        appBar: AppBar(
          title: Text('Analytics Dashboard'),
          // backgroundColor: Theme.of(context).colorScheme.surface,
          // foregroundColor: Theme.of(context).colorScheme.onSurface,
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
              onPressed: _loadReports,
              tooltip: 'Refresh Data',
            ),
            // IconButton(
            //   icon: Icon(
            //     Icons.download,
            //     color: Theme.of(context).colorScheme.onSurface.withValues(alpha:0.7),
            //     size: 20,
            //   ),
            //   onPressed: () {
            //     ScaffoldMessenger.of(context).showSnackBar(
            //       SnackBar(
            //         content: const Text('Exporting analytics report...'),
            //         backgroundColor: Theme.of(context).colorScheme.primary,
            //         behavior: SnackBarBehavior.floating,
            //         shape: RoundedRectangleBorder(
            //           borderRadius: BorderRadius.circular(8),
            //         ),
            //       ),
            //     );
            //   },
            //   tooltip: 'Export Report',
            // ),
          ],
        ),
        body:
            isLoading
                ? _buildLoading()
                : errorMessage != null
                ? _buildError()
                : SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: _buildSentimentAndFeedback(),
                          ),
                          const SizedBox(width: 12),
                          Expanded(flex: 1, child: _buildMetricsRow()),
                        ],
                      ),
                      _buildEventsComparison(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
      ),
    );
  }
}
