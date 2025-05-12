import 'package:appmgr_dashboard/sections/template.dart';
import 'package:appmgr_dashboard/theme.dart';
import 'package:appmgr_dashboard/user.dart';
import 'package:appmgr_dashboard/user_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RequestsSection extends StatelessWidget {
  final TabController tabController;
  final void Function(String) onShowSnackBar;
  final UserCollection userCollection = UserCollection();

  RequestsSection({
    required this.tabController,
    required this.onShowSnackBar,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AdminPageTemplate(
      title: 'Requests Management',
      showSearch: false,
      onSearch: () {},
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TabBar(
            controller: tabController,
            tabs: const [
              Tab(text: 'Club Requests'),
              Tab(text: 'User Requests'),
            ],
            labelColor: AppTheme.primaryColor,
            unselectedLabelColor: Colors.grey[600],
            indicatorColor: AppTheme.primaryColor,
            labelStyle: Theme.of(context).textTheme.bodyLarge,
            unselectedLabelStyle: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: MediaQuery.of(context).size.height - 250,
            child: TabBarView(
              controller: tabController,
              children: [
                _buildClubRequests(context),
                _buildUserRequests(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClubRequests(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream:
          FirebaseFirestore.instance
              .collection('clubCreationRequests')
              .where('status', isEqualTo: 'pending')
              .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium!.copyWith(color: Colors.red),
            ),
          );
        }
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final requests = snapshot.data!.docs;
        if (requests.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.group_off,
                  size: 48,
                  color: Theme.of(context).colorScheme.onSurface.withAlpha(77),
                ),
                const SizedBox(height: 16),
                Text(
                  'No pending club requests',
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
        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Theme.of(context).dividerTheme.color!),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 32,
              horizontalMargin: 24,
              headingRowHeight: 56,
              dataRowHeight: 72,
              columns: [
                DataColumn(
                  label: Text(
                    'Club Name',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                DataColumn(
                  label: Text(
                    'Creator',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                DataColumn(
                  label: Text(
                    'Date Submitted',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                DataColumn(
                  label: Text(
                    'Actions',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ],
              rows:
                  requests.map((request) {
                    final data = request.data() as Map<String, dynamic>;
                    final submissionDate =
                        data['timestamp'] is Timestamp
                            ? DateFormat(
                              'MMM d, yyyy',
                            ).format((data['timestamp'] as Timestamp).toDate())
                            : 'N/A';
                    final clubId =
                        data['clubId'] as String? ?? 'unknown_club_id';
                    final creatorId =
                        data['clubCreatorId'] as String? ??
                        'unknown_creator_id';

                    // Log the values for debugging
                    print(
                      'Club ID: $clubId, Creator ID: $creatorId, Request ID: ${request.id}',
                    );

                    return DataRow(
                      onSelectChanged:
                          (_) => _showClubCreationDetailsDialog(
                            context,
                            data,
                            request.id,
                          ),
                      cells: [
                        DataCell(
                          Text(
                            data['clubName'] ?? 'N/A',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        DataCell(
                          FutureBuilder<DocumentSnapshot>(
                            future:
                                FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(creatorId)
                                    .get(),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                );
                              }
                              if (snapshot.hasError ||
                                  !snapshot.hasData ||
                                  !snapshot.data!.exists) {
                                return Text(
                                  creatorId,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                );
                              }
                              final userData =
                                  snapshot.data!.data() as Map<String, dynamic>;
                              final creatorName =
                                  userData['username'] ?? 'Unnamed User';
                              return GestureDetector(
                                onTap:
                                    () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) => UserInformationPage(
                                              userId: creatorId,
                                              onShowSnackBar: (message) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(message),
                                                    duration: const Duration(
                                                      seconds: 3,
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                      ),
                                    ),
                                child: Text(
                                  creatorName,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodyMedium?.copyWith(
                                    color: AppTheme.primaryColor,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        DataCell(
                          Text(
                            submissionDate,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ElevatedButton(
                                onPressed:
                                    () => _approveClubCreationRequest(
                                      request.id,
                                      clubId,
                                    ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryColor,
                                  minimumSize: const Size(100, 36),
                                ),
                                child: const Text('Approve'),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed:
                                    () => _showRejectReasonDialog(
                                      context,
                                      request.id ?? 'unknown_request_id',
                                      clubId,
                                      creatorId,
                                    ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  minimumSize: const Size(100, 36),
                                ),
                                child: const Text('Reject'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }).toList(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildUserRequests(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream:
          FirebaseFirestore.instance
              .collection('users')
              .where('approved', isEqualTo: false)
              .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium!.copyWith(color: Colors.red),
            ),
          );
        }
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final requests = snapshot.data!.docs;
        if (requests.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.person_off,
                  size: 48,
                  color: Theme.of(context).colorScheme.onSurface.withAlpha(77),
                ),
                const SizedBox(height: 16),
                Text(
                  'No pending user requests',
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
        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Theme.of(context).dividerTheme.color!),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 32,
              horizontalMargin: 24,
              headingRowHeight: 56,
              dataRowHeight: 72,
              columns: [
                DataColumn(
                  label: Text(
                    'Username',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                DataColumn(
                  label: Text(
                    'Email',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                DataColumn(
                  label: Text(
                    'Signup Date',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                DataColumn(
                  label: Text(
                    'Actions',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ],
              rows:
                  requests.map((request) {
                    final data = request.data() as Map<String, dynamic>;
                    final signupDate =
                        data['createdAt'] is Timestamp
                            ? DateFormat(
                              'MMM d, yyyy',
                            ).format((data['createdAt'] as Timestamp).toDate())
                            : 'N/A';
                    return DataRow(
                      cells: [
                        DataCell(
                          GestureDetector(
                            onTap:
                                () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => UserInformationPage(
                                          userId: request.id,
                                          onShowSnackBar: (message) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(message),
                                                duration: const Duration(
                                                  seconds: 3,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                  ),
                                ),
                            child: Text(
                              data['username'] ?? 'N/A',
                              style: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.primaryColor,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            data['email'] ?? 'N/A',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        DataCell(
                          Text(
                            signupDate,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ElevatedButton(
                                onPressed:
                                    () => _approveRequest(request.id, 'users'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryColor,
                                  minimumSize: const Size(100, 36),
                                ),
                                child: const Text('Approve'),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                onPressed: () => _rejectUserRequest(request.id),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red,
                                  side: const BorderSide(color: Colors.red),
                                  minimumSize: const Size(100, 36),
                                ),
                                child: const Text('Reject'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }).toList(),
            ),
          ),
        );
      },
    );
  }

  Future<void> _approveClubCreationRequest(
    String requestId,
    String clubId,
  ) async {
    try {
      await FirebaseFirestore.instance
          .collection('clubCreationRequests')
          .doc(requestId)
          .update({'status': 'approved'});
      await FirebaseFirestore.instance.collection('clubs').doc(clubId).update({
        'status': 'active',
      });
      onShowSnackBar('Club request approved successfully');
    } catch (e) {
      onShowSnackBar('Error approving club request: $e');
    }
  }

  Future<void> _rejectClubCreationRequest(
    String requestId,
    String clubId,
    String reason,
    String creatorId,
  ) async {
    try {
      await FirebaseFirestore.instance
          .collection('clubCreationRequests')
          .doc(requestId)
          .update({'status': 'rejected', 'rejectionReason': reason});
      if (clubId != 'unknown_club_id') {
        await FirebaseFirestore.instance
            .collection('clubs')
            .doc(clubId)
            .delete();
      }
      _sendRejectionMessage(creatorId, reason);
    } catch (e) {
      onShowSnackBar('Error rejecting club request: $e');
    }
  }

  Future<void> _sendRejectionMessage(String creatorId, String reason) async {
    userCollection.sendMessage(
      creatorId,
      'Your club creation request was rejected. Reason: $reason',
      onShowSnackBar,
    );
    _sendRejectionNotification(creatorId);
  }

  Future<void> _sendRejectionNotification(String creatorId) async {
    await userCollection.notifyUser(
      creatorId,
      'club_rejection',
      'Club Creation request has been rejected',
      onShowSnackBar,
      {},
    );
  }

  void _showRejectReasonDialog(
    BuildContext context,
    String requestId,
    String clubId,
    String creatorId,
  ) {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Provide Rejection Reason',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            content: TextField(
              controller: reasonController,
              decoration: InputDecoration(
                labelText: 'Reason for Rejection',
                border: OutlineInputBorder(),
                labelStyle: Theme.of(
                  context,
                ).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
              ),
              maxLines: 3,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium!.copyWith(color: Colors.grey),
                ),
              ),
              TextButton(
                onPressed: () {
                  if (reasonController.text.isNotEmpty) {
                    _rejectClubCreationRequest(
                      requestId,
                      clubId,
                      reasonController.text.trim(),
                      creatorId,
                    );
                    Navigator.pop(context);
                  } else {
                    onShowSnackBar('Please provide a rejection reason');
                  }
                },
                child: Text(
                  'Reject',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium!.copyWith(color: Colors.red),
                ),
              ),
            ],
          ),
    );
  }

  Future<void> _approveRequest(String id, String collection) async {
    try {
      await FirebaseFirestore.instance.collection(collection).doc(id).update({
        'approved': true,
      });
      onShowSnackBar('Request approved successfully');
    } catch (e) {
      onShowSnackBar('Error approving request: $e');
    }
  }

  Future<void> _rejectUserRequest(String userId) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).delete();
      onShowSnackBar('User request rejected successfully');
    } catch (e) {
      onShowSnackBar('Error rejecting user request: $e');
    }
  }

  void _showClubCreationDetailsDialog(
    BuildContext context,
    Map<String, dynamic> data,
    String requestId,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Club Creation Details',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Club Name: ${data['clubName'] ?? 'N/A'}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Text(
                    'Creator ID: ${data['clubCreatorId'] ?? 'N/A'}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Text(
                    'Description: ${data['description'] ?? 'N/A'}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Text(
                    'Status: ${data['status'] ?? 'N/A'}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (data['rejectionReason'] != null &&
                      data['status'] == 'rejected')
                    Text(
                      'Rejection Reason: ${data['rejectionReason']}',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium!.copyWith(color: Colors.red),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Close',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ],
          ),
    );
  }
}
