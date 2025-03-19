import 'package:appmgr_dashboard/reports_collection.dart';
import 'package:appmgr_dashboard/theme.dart';
import 'package:appmgr_dashboard/user.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

class UserInformationPage extends StatefulWidget {
  final String userId;

  const UserInformationPage({required this.userId, Key? key}) : super(key: key);

  @override
  _UserInformationPageState createState() => _UserInformationPageState();
}

class _UserInformationPageState extends State<UserInformationPage> {
  final ReportsCollection reportsCollection = ReportsCollection();
  final UserCollection userCollection = UserCollection();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'User Information',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppTheme.primaryColor,
        elevation: 4,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildUserDetails(),
              const SizedBox(height: 24),
              _buildRegisteredEvents(),
              const SizedBox(height: 24),
              _buildUserReports(),
              const SizedBox(height: 24),
              _buildAdminMessages(),
              const SizedBox(height: 24),
              _buildUserRequests(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserDetails() {
    return FutureBuilder<StudentUser>(
      future: userCollection.getUser(widget.userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildShimmerProfileCard();
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return _buildErrorCard(
            'Error loading user details: ${snapshot.error}',
          );
        }

        final user = snapshot.data!;
        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 60,
                    backgroundImage:
                        user.profilePicture != null &&
                                user.profilePicture!.isNotEmpty
                            ? NetworkImage(
                              user.profilePicture!,
                            ) // Changed to NetworkImage for Cloudinary
                            : null,
                    backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                    child:
                        user.profilePicture == null ||
                                user.profilePicture!.isEmpty
                            ? const Icon(
                              Icons.person,
                              size: 60,
                              color: AppTheme.primaryColor,
                            )
                            : null,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  user.username,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                _buildDetailRow(
                  icon: Icons.badge,
                  label: 'User ID',
                  value: user.userId,
                ),
                _buildDetailRow(
                  icon: Icons.email,
                  label: 'Email',
                  value: user.email ?? 'N/A',
                ),
                _buildDetailRow(
                  icon: Icons.info,
                  label: 'Status',
                  value: user.isSuspended ? 'Suspended' : 'Active',
                  valueColor: user.isSuspended ? Colors.red : Colors.green,
                ),
                _buildDetailRow(
                  icon: Icons.school,
                  label: 'Department',
                  value: user.department ?? 'N/A',
                ),
                _buildDetailRow(
                  icon: Icons.group,
                  label: 'Friends',
                  value: '${user.friendCount ?? 0}',
                ),
                _buildDetailRow(
                  icon: Icons.event,
                  label: 'Clubs',
                  value: '${user.clubs?.length ?? 0}',
                ),
                _buildDetailRow(
                  icon: Icons.star,
                  label: 'Interests',
                  value: user.interests?.join(', ') ?? 'N/A',
                ),
                _buildDetailRow(
                  icon: Icons.description,
                  label: 'About',
                  value: user.about ?? 'N/A',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppTheme.primaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$label:',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 16,
                    color: valueColor ?? Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisteredEvents() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Registered Events',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        StreamBuilder<List<String>>(
          stream: _convertToStream(
            userCollection.getRegisteredEventIDs(widget.userId),
          ),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _buildErrorCard('Error loading events: ${snapshot.error}');
            }
            if (!snapshot.hasData) {
              return _buildShimmerList();
            }

            final eventIds = snapshot.data!;
            if (eventIds.isEmpty) {
              return _buildEmptyState('No registered events found.');
            }

            return StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance
                      .collection('events')
                      .where(FieldPath.documentId, whereIn: eventIds)
                      .snapshots(),
              builder: (context, eventSnapshot) {
                if (eventSnapshot.hasError) {
                  return _buildErrorCard(
                    'Error loading event details: ${eventSnapshot.error}',
                  );
                }
                if (!eventSnapshot.hasData) {
                  return _buildShimmerList();
                }

                final events = eventSnapshot.data!.docs;
                if (events.isEmpty) {
                  return _buildEmptyState('No registered events found.');
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: events.length,
                  itemBuilder: (context, index) {
                    final event = events[index];
                    final data = event.data() as Map<String, dynamic>;
                    final eventDate =
                        data['eventDate'] is Timestamp
                            ? DateFormat(
                              'yyyy-MM-dd',
                            ).format((data['eventDate'] as Timestamp).toDate())
                            : data['eventDate']?.toString() ?? 'N/A';
                    final eventName = data['eventName'] ?? 'N/A';

                    return FutureBuilder<DocumentSnapshot>(
                      future:
                          FirebaseFirestore.instance
                              .collection('clubs')
                              .doc(data['clubID'])
                              .get(),
                      builder: (context, clubSnapshot) {
                        String clubName = 'N/A';
                        if (clubSnapshot.connectionState ==
                                ConnectionState.done &&
                            clubSnapshot.hasData &&
                            clubSnapshot.data!.exists) {
                          final clubData =
                              clubSnapshot.data!.data() as Map<String, dynamic>;
                          clubName = clubData['clubName'] ?? 'Unnamed Club';
                        }

                        return Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            leading: const Icon(
                              Icons.event,
                              color: AppTheme.primaryColor,
                              size: 40,
                            ),
                            title: Text(
                              eventName,
                              style: Theme.of(
                                context,
                              ).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  'Date: $eventDate',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: Colors.grey.shade700),
                                ),
                                Text(
                                  'Club: $clubName',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: Colors.grey.shade700),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            );
          },
        ),
      ],
    );
  }

  Stream<List<String>> _convertToStream(Future<List<String>> future) async* {
    yield await future;
  }

  Widget _buildUserReports() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Submitted Reports',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot>(
          stream: reportsCollection.getUserReportsAsStream(widget.userId),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _buildErrorCard(
                'Error loading reports: ${snapshot.error}',
              );
            }
            if (!snapshot.hasData) {
              return _buildShimmerList();
            }

            final reports = snapshot.data!.docs;
            if (reports.isEmpty) {
              return _buildEmptyState('No reports submitted.');
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: reports.length,
              itemBuilder: (context, index) {
                final report = reports[index];
                final data = report.data() as Map<String, dynamic>;
                final timestamp = (data['timestamp'] as Timestamp).toDate();
                final status = data['status'] ?? 'pending';

                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: Icon(
                      Icons.report,
                      color:
                          status == 'resolved'
                              ? Colors.green
                              : status == 'rejected'
                              ? Colors.redAccent
                              : Colors.orange,
                      size: 40,
                    ),
                    title: Text(
                      '${data['targetName']} (${data['targetType']})',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          'Description: ${data['description'] ?? 'N/A'}',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.grey.shade700),
                        ),
                        Text(
                          'Status: $status',
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(
                            color:
                                status == 'resolved'
                                    ? Colors.green
                                    : status == 'rejected'
                                    ? Colors.redAccent
                                    : Colors.orange,
                          ),
                        ),
                        Text(
                          'Submitted: ${DateFormat('MMM d, yyyy, h:mm a').format(timestamp)}',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Future<String?> getChatDocId(String adminId, String userId) async {
    final querySnapshot =
        await FirebaseFirestore.instance
            .collection('chats')
            .where('participants', arrayContains: adminId)
            .get();

    for (var doc in querySnapshot.docs) {
      final data = doc.data();
      final participants = List<String>.from(data['participants'] ?? []);
      if (participants.contains(userId)) {
        return doc.id;
      }
    }
    return null;
  }

  Widget _buildAdminMessages() {
    final adminId = FirebaseAuth.instance.currentUser?.uid ?? 'admin';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Messages from App Managers',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        FutureBuilder<String?>(
          future: getChatDocId(adminId, widget.userId),
          builder: (context, chatIdSnapshot) {
            if (chatIdSnapshot.connectionState == ConnectionState.waiting) {
              return _buildShimmerList();
            }
            if (chatIdSnapshot.hasError || !chatIdSnapshot.hasData) {
              return _buildEmptyState('No messages from App Manager');
            }

            final chatDocId = chatIdSnapshot.data!;
            return StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance
                      .collection('chats')
                      .doc(chatDocId)
                      .collection('messages')
                      .orderBy('timestamp', descending: true)
                      .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _buildErrorCard(
                    'Error loading messages: ${snapshot.error}',
                  );
                }
                if (!snapshot.hasData) {
                  return _buildShimmerList();
                }

                final messages = snapshot.data!.docs;
                if (messages.isEmpty) {
                  return _buildEmptyState('No messages from App Managers.');
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final data = message.data() as Map<String, dynamic>;
                    final timestamp = (data['timestamp'] as Timestamp).toDate();

                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: const Icon(
                          Icons.message,
                          color: AppTheme.primaryColor,
                          size: 40,
                        ),
                        title: Text(
                          data['senderName'] ?? 'N/A',
                          style: Theme.of(
                            context,
                          ).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              'Message: ${data['text'] ?? 'N/A'}',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: Colors.grey.shade700),
                            ),
                            Text(
                              'Sent: ${DateFormat('MMM d, yyyy, h:mm a').format(timestamp)}',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: Colors.grey.shade700),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildUserRequests() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'User Requests',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot>(
          stream:
              FirebaseFirestore.instance
                  .collection('clubCreationRequests')
                  .where('clubCreatorId', isEqualTo: widget.userId)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              print(snapshot.error);
              return _buildErrorCard(
                'Error loading requests: ${snapshot.error}',
              );
            }
            if (!snapshot.hasData) {
              return _buildShimmerList();
            }

            final requests = snapshot.data!.docs;
            if (requests.isEmpty) {
              return _buildEmptyState('No requests found.');
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: requests.length,
              itemBuilder: (context, index) {
                final request = requests[index];
                final data = request.data() as Map<String, dynamic>;
                final timestamp = (data['createdAt'] as Timestamp).toDate();
                final status = data['status'] ?? 'pending';

                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: Icon(
                      Icons.request_page,
                      color:
                          status == 'approved'
                              ? Colors.green
                              : status == 'rejected'
                              ? Colors.redAccent
                              : Colors.orange,
                      size: 40,
                    ),
                    title: Text(
                      data['requestType'] ?? 'Club Creation Request',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          'Club Name: ${data['clubName'] ?? 'N/A'}',
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Purpose: ${data['clubPurpose'] ?? 'N/A'}',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.grey.shade700),
                        ),
                        Text(
                          'Status: $status',
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(
                            color:
                                status == 'approved'
                                    ? Colors.green
                                    : status == 'rejected'
                                    ? Colors.redAccent
                                    : Colors.orange,
                          ),
                        ),
                        Text(
                          'Submitted: ${DateFormat('MMM d, yyyy, h:mm a').format(timestamp)}',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildShimmerProfileCard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                height: 24,
                color: Colors.white,
              ),
              const SizedBox(height: 12),
              ...List.generate(
                5,
                (_) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: Container(
                    width: double.infinity,
                    height: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerList() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 3,
        itemBuilder: (context, index) {
          return Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Container(width: 40, height: 40, color: Colors.white),
              title: Container(
                width: double.infinity,
                height: 16,
                color: Colors.white,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Container(width: 150, height: 12, color: Colors.white),
                  const SizedBox(height: 4),
                  Container(width: 100, height: 12, color: Colors.white),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.grey, size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard(String message) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
