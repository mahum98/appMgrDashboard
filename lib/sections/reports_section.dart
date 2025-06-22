import 'package:appmgr_dashboard/reports_collection.dart';
import 'package:appmgr_dashboard/sections/template.dart';
import 'package:appmgr_dashboard/theme.dart'; // Add this import for AppTheme
import 'package:appmgr_dashboard/user.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReportsSection extends StatefulWidget {
  final void Function(String) onShowSnackBar;

  const ReportsSection({required this.onShowSnackBar, super.key});

  @override
  State<ReportsSection> createState() => _ReportsSectionState();
}

class _ReportsSectionState extends State<ReportsSection> {
  final TextEditingController _searchController = TextEditingController();
  final UserCollection userCollection = UserCollection();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdminPageTemplate(
      title: 'Reports Management',
      showSearch: false,
      searchController: _searchController,
      onSearch: _onSearch,
      content: SizedBox(
        height: MediaQuery.of(context).size.height - 150,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search reports...',
                  prefixIcon: Icon(Icons.search, color: AppTheme.primaryColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                ),
                onChanged: (_) => _onSearch(),
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _getReportsStream(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                    );
                  }
                  final reports =
                      snapshot.data!.docs
                          .where(
                            (doc) => _filterReport(doc, _searchController.text),
                          )
                          .toList();
                  if (reports.isEmpty) {
                    return _buildEmptyWidget('No reports found');
                  }
                  return SingleChildScrollView(
                    child: _buildReportTable(context, reports),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Stream<QuerySnapshot> _getReportsStream() {
    return ReportsCollection().getAllReportsAsStream();
  }

  bool _filterReport(DocumentSnapshot report, String searchText) {
    if (searchText.isEmpty) return true;
    final data = report.data() as Map<String, dynamic>;
    final lowerSearch = searchText.toLowerCase();
    return (data['reporterName']?.toString().toLowerCase().contains(
              lowerSearch,
            ) ??
            false) ||
        (data['targetName']?.toString().toLowerCase().contains(lowerSearch) ??
            false) ||
        (data['targetType']?.toString().toLowerCase().contains(lowerSearch) ??
            false) ||
        (data['description']?.toString().toLowerCase().contains(lowerSearch) ??
            false);
  }

  void _onSearch() {
    setState(() {});
  }

  Widget _buildReportTable(
    BuildContext context,
    List<QueryDocumentSnapshot> reports,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ), // Reduced margin
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical, // Only vertical scrolling
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth:
                MediaQuery.of(context).size.width -
                48, // Adjusted for new margin
          ),
          child: DataTable(
            columnSpacing: 16, // Reduced spacing for better fit
            dataRowHeight: 50, // Reduced row height to fit more rows
            headingRowHeight: 40, // Reduced header height
            horizontalMargin: 16, // Adjusted margin
            headingRowColor: MaterialStateProperty.all(
              AppTheme.primaryColor.withValues(alpha: 0.05),
            ),
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: Colors.grey[300]!)),
            ),
            columns: [
              DataColumn(
                label: Text(
                  'Reporter',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'Target',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'Type',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'Description',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'Date',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'Status',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'Actions',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ],
            rows:
                reports
                    .map((report) => _buildReportRow(context, report))
                    .toList(),
          ),
        ),
      ),
    );
  }

  DataRow _buildReportRow(BuildContext context, DocumentSnapshot report) {
    final data = report.data() as Map<String, dynamic>;
    final timestamp = (data['timestamp'] as Timestamp).toDate();
    final status = data['status'] ?? 'pending';
    final reportId = report.id;
    final reporterId = data['reporterId'] ?? 'unknown_reporter';
    bool showActions = status == 'pending';

    return DataRow(
      cells: [
        DataCell(
          Text(
            data['reporterName'] ?? 'N/A',
            style: TextStyle(color: Colors.grey[800]),
          ),
        ),
        DataCell(
          Text(
            data['targetName'] ?? 'N/A',
            style: TextStyle(color: Colors.grey[800]),
          ),
        ),
        DataCell(
          Text(
            data['targetType'] ?? 'N/A',
            style: TextStyle(color: Colors.grey[800]),
          ),
        ),
        DataCell(
          Text(
            data['description'] ?? 'N/A',
            style: TextStyle(color: Colors.grey[800]),
          ),
        ),
        DataCell(
          Text(
            DateFormat('MMM d, yyyy').format(timestamp),
            style: TextStyle(color: Colors.grey[800]),
          ),
        ),
        DataCell(Text(status, style: TextStyle(color: Colors.grey[800]))),
        DataCell(
          showActions
              ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    onPressed: () => _resolveReport(reportId, reporterId),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    child: const Text('Resolve'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => _rejectReport(reportId, reporterId),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    child: const Text('Reject'),
                  ),
                ],
              )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildEmptyWidget(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.report_off,
            size: 48,
            color: Theme.of(context).colorScheme.onSurface.withAlpha(77),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withAlpha(128),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _resolveReport(String reportId, String reporterId) async {
    try {
      await ReportsCollection().updateReport(
        reportId: reportId,
        status: 'resolved',
        managerResponse: 'Report resolved by App Manager.',
      );
      await userCollection.notifyUser(
        reporterId,
        'report_response',
        'Your report has been resolved.',
        widget.onShowSnackBar,
        {},
      );
      widget.onShowSnackBar('Report resolved successfully');
      setState(() {});
    } catch (e) {
      widget.onShowSnackBar('Error resolving report: $e');
    }
  }

  Future<void> _rejectReport(String reportId, String reporterId) async {
    try {
      await ReportsCollection().updateReport(
        reportId: reportId,
        status: 'rejected',
        managerResponse: 'Report rejected by App Manager.',
      );
      await userCollection.notifyUser(
        reporterId,
        'report_response',
        'Your report has been rejected.',
        widget.onShowSnackBar,
        {},
      );
      widget.onShowSnackBar('Report rejected successfully');
      setState(() {});
    } catch (e) {
      widget.onShowSnackBar('Error rejecting report: $e');
    }
  }
}
