import 'package:appmgr_dashboard/reports_collection.dart'; // Import UserCollection for notifications
import 'package:appmgr_dashboard/sections/template.dart';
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
  final UserCollection userCollection =
      UserCollection(); // Instance for notifications

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdminPageTemplate(
      title: 'Reports Management',
      showSearch: true,
      searchController: _searchController, // Pass the search controller
      onSearch: _onSearch, // Handle search logic
      content: StreamBuilder<QuerySnapshot>(
        stream: _getReportsStream(), // Use filtered stream based on search
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError)
            return Text(
              'Error: ${snapshot.error}',
              style: const TextStyle(color: Colors.red),
            );
          final reports =
              snapshot.data!.docs
                  .where((doc) => _filterReport(doc, _searchController.text))
                  .toList();
          if (reports.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.report_off,
                    size: 48,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withAlpha(77),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No reports found',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withAlpha(128),
                    ),
                  ),
                ],
              ),
            );
          }
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Reporter')),
                DataColumn(label: Text('Target')),
                DataColumn(label: Text('Type')),
                DataColumn(label: Text('Description')),
                DataColumn(label: Text('Date')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Actions')),
              ],
              rows:
                  reports
                      .map((report) => _buildReportRow(context, report))
                      .toList(),
            ),
          );
        },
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

  DataRow _buildReportRow(BuildContext context, DocumentSnapshot report) {
    final data = report.data() as Map<String, dynamic>;
    final timestamp = (data['timestamp'] as Timestamp).toDate();
    final status = data['status'] ?? 'pending';
    final reportId = report.id;
    final reporterId =
        data['reporterId'] ??
        'unknown_reporter'; // Assuming reporterId exists in your report data

    // Only show actions if status is 'pending'
    bool showActions = status == 'pending';

    return DataRow(
      cells: [
        DataCell(Text(data['reporterName'] ?? 'N/A')),
        DataCell(Text(data['targetName'] ?? 'N/A')),
        DataCell(Text(data['targetType'] ?? 'N/A')),
        DataCell(Text(data['description'] ?? 'N/A')),
        DataCell(Text(DateFormat('MMM d, yyyy').format(timestamp))),
        DataCell(Text(status)),
        DataCell(
          showActions
              ? Row(
                children: [
                  ElevatedButton(
                    onPressed: () => _resolveReport(reportId, reporterId),
                    child: const Text('Resolve'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => _rejectReport(reportId, reporterId),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    child: const Text('Reject'),
                  ),
                ],
              )
              : const SizedBox.shrink(), // Hide actions if not pending
        ),
      ],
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
      );
      widget.onShowSnackBar('Report resolved successfully');
      setState(() {}); // Refresh the UI to hide buttons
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
      );
      widget.onShowSnackBar('Report rejected successfully');
      setState(() {}); // Refresh the UI to hide buttons
    } catch (e) {
      widget.onShowSnackBar('Error rejecting report: $e');
    }
  }
}
