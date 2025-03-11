import 'package:appmgr_dashboard/reports_collection.dart';
import 'package:appmgr_dashboard/theme.dart';
import 'package:appmgr_dashboard/user.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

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
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(color: Colors.white),
        ),
        backgroundColor: AppTheme.primaryColor,
        elevation: 4,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildUserDetails(),
            const SizedBox(height: 20),
            _buildRegisteredEvents(),
            const SizedBox(height: 20),
            _buildUserReports(),
            const SizedBox(height: 20),
            _buildAdminMessages(),
            const SizedBox(height: 20),
            // _buildUserRequests(),
          ],
        ),
      ),
    );
  }

  Widget _buildUserDetails() {
    return FutureBuilder<StudentUser>(
      future: userCollection.getUser(widget.userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return Text(
            'Error loading user details: ${snapshot.error}',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium!.copyWith(color: Colors.red),
          );
        }

        final user = snapshot.data!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 50,
                backgroundImage:
                    user.profilePicture != null &&
                            user.profilePicture!.isNotEmpty
                        ? AssetImage(user.profilePicture!)
                        : null,
                backgroundColor: AppTheme.primaryColor,
                child:
                    user.profilePicture == null || user.profilePicture!.isEmpty
                        ? Icon(Icons.person, size: 50, color: Colors.white)
                        : null,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'User ID: ${user.userId}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              'Username: ${user.username}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              'Email: ${user.email ?? 'N/A'}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              'Status: ${user.isSuspended ? 'Suspended' : 'Active'}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              'Department: ${user.department ?? 'N/A'}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              'Friends: ${user.friendCount ?? 0}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              'Clubs: ${user.clubs?.length ?? 0}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              'Interests: ${user.interests?.join(', ') ?? 'N/A'}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              'About: ${user.about ?? 'N/A'}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        );
      },
    );
  }

  Widget _buildRegisteredEvents() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Registered Events',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        StreamBuilder<List<String>>(
          stream: _convertToStream(
            userCollection.getRegisteredEventIDs(widget.userId),
          ),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text(
                'Error loading events: ${snapshot.error}',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium!.copyWith(color: Colors.red),
              );
            }
            if (!snapshot.hasData)
              return const Center(child: CircularProgressIndicator());

            final eventIds = snapshot.data!;
            if (eventIds.isEmpty) {
              return Text(
                'No registered events found.',
                style: Theme.of(context).textTheme.bodyMedium,
              );
            }

            return StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance
                      .collection('events')
                      .where(FieldPath.documentId, whereIn: eventIds)
                      .snapshots(),
              builder: (context, eventSnapshot) {
                if (eventSnapshot.hasError) {
                  return Text(
                    'Error loading event details: ${eventSnapshot.error}',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium!.copyWith(color: Colors.red),
                  );
                }
                if (!eventSnapshot.hasData)
                  return const Center(child: CircularProgressIndicator());

                final events = eventSnapshot.data!.docs;
                if (events.isEmpty) {
                  return Text(
                    'No registered events found.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  );
                }

                // Build DataRows directly, handling asynchronous data with a placeholder
                List<DataRow> rows = [];
                for (var event in events) {
                  final data = event.data() as Map<String, dynamic>;
                  final eventDate =
                      data['eventDate'] is Timestamp
                          ? DateFormat(
                            'yyyy-MM-dd',
                          ).format((data['eventDate'] as Timestamp).toDate())
                          : data['eventDate']?.toString() ?? 'N/A';
                  final eventName = data['eventName'] ?? 'N/A';

                  rows.add(
                    DataRow(
                      cells: [
                        DataCell(
                          Text(
                            eventName,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        DataCell(
                          Text(
                            eventDate,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        // Use FutureBuilder to asynchronously fetch club name, but wrap it in a DataCell
                        DataCell(
                          FutureBuilder<DocumentSnapshot>(
                            future:
                                FirebaseFirestore.instance
                                    .collection('clubs')
                                    .doc(data['clubID'])
                                    .get(),
                            builder: (context, clubSnapshot) {
                              String clubName = 'Loading...';
                              if (clubSnapshot.connectionState ==
                                  ConnectionState.done) {
                                if (clubSnapshot.hasError ||
                                    !clubSnapshot.hasData ||
                                    !clubSnapshot.data!.exists) {
                                  clubName = data['clubID'] ?? 'N/A';
                                } else {
                                  final clubData =
                                      clubSnapshot.data!.data()
                                          as Map<String, dynamic>;
                                  clubName =
                                      clubData['clubName'] ?? 'Unnamed Club';
                                }
                              }
                              return Text(
                                clubName,
                                style: Theme.of(context).textTheme.bodyMedium,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: [
                      DataColumn(
                        label: Text(
                          'Event Name',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Date',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Club',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                    ],
                    rows: rows, // Now a List<DataRow>
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  // Helper method to convert Future to Stream for registered events
  Stream<List<String>> _convertToStream(Future<List<String>> future) async* {
    yield await future;
  }

  Widget _buildUserReports() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Submitted Reports',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        StreamBuilder<QuerySnapshot>(
          stream: reportsCollection.getUserReportsAsStream(widget.userId),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              print(snapshot.error);
              return Text(
                'Error loading reports',

                style: Theme.of(
                  context,
                ).textTheme.bodyMedium!.copyWith(color: Colors.red),
              );
            }
            if (!snapshot.hasData)
              return const Center(child: CircularProgressIndicator());

            final reports = snapshot.data!.docs;
            if (reports.isEmpty) {
              return Text(
                'No reports submitted.',
                style: Theme.of(context).textTheme.bodyMedium,
              );
            }

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [
                  DataColumn(
                    label: Text(
                      'Target',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Description',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Status',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Submitted',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ],
                rows:
                    reports.map((report) {
                      final data = report.data() as Map<String, dynamic>;
                      final timestamp =
                          (data['timestamp'] as Timestamp).toDate();
                      final status = data['status'] ?? 'pending';

                      return DataRow(
                        cells: [
                          DataCell(
                            Text(
                              '${data['targetName']} (${data['targetType']})',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          DataCell(
                            Text(
                              data['description'] ?? 'N/A',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          DataCell(
                            Text(
                              status,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          DataCell(
                            Text(
                              DateFormat('yyyy-MM-dd HH:mm').format(timestamp),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      );
                    }).toList(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildAdminMessages() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Messages from App Managers',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        SingleChildScrollView(
          child: StreamBuilder<QuerySnapshot>(
            stream:
                FirebaseFirestore.instance
                    .collection('chats')
                    .where(
                      'participants',
                      isEqualTo: [
                        FirebaseAuth.instance.currentUser?.uid ?? 'admin',
                        widget.userId,
                      ],
                    )
                    .orderBy('timestamp', descending: true)
                    .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                print('${snapshot.error}');
                return Text(
                  'Error loading messages',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium!.copyWith(color: Colors.red),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final messages = snapshot.data!.docs;
              if (messages.isEmpty) {
                return Text(
                  'No messages from App Managers.',
                  style: Theme.of(context).textTheme.bodyMedium,
                );
              }

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [
                    DataColumn(
                      label: Text(
                        'Sender',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Message',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Timestamp',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                  ],
                  rows:
                      messages.map((message) {
                        final data = message.data() as Map<String, dynamic>;
                        final timestamp =
                            (data['timestamp'] as Timestamp).toDate();

                        return DataRow(
                          cells: [
                            DataCell(
                              Text(
                                data['senderName'] ?? 'N/A',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            DataCell(
                              Text(
                                data['text'] ?? 'N/A',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            DataCell(
                              Text(
                                DateFormat(
                                  'yyyy-MM-dd HH:mm',
                                ).format(timestamp),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // Widget _buildUserRequests() {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Text('User Requests', style: Theme.of(context).textTheme.headlineSmall),
  //       StreamBuilder<QuerySnapshot>(
  //         stream: FirebaseFirestore.instance
  //             .collection('userRequests')
  //             .where('userId', isEqualTo: widget.userId)
  //             .orderBy('timestamp', descending: true)
  //             .snapshots(),
  //         builder: (context, snapshot) {
  //           if (snapshot.hasError) {
  //             return Text('Error loading requests: ${snapshot.error}',
  //                 style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red));
  //           }
  //           if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
  //
  //           final requests = snapshot.data!.docs;
  //           if (requests.isEmpty) {
  //             return Text('No requests found.',
  //                 style: Theme.of(context).textTheme.bodyMedium);
  //           }
  //
  //           return SingleChildScrollView(
  //             scrollDirection: Axis.horizontal,
  //             child: DataTable(
  //               columns: [
  //                 DataColumn(label: Text('Request Type', style: Theme.of(context).textTheme.headlineSmall)),
  //                 DataColumn(label: Text('Description', style: Theme.of(context).textTheme.headlineSmall)),
  //                 DataColumn(label: Text('Status', style: Theme.of(context).textTheme.headlineSmall)),
  //                 DataColumn(label: Text('Submitted', style: Theme.of(context).textTheme.headlineSmall)),
  //               ],
  //               rows: requests.map((request) {
  //                 final data = request.data() as Map<String, dynamic>;
  //                 final timestamp = (data['timestamp'] as Timestamp).toDate();
  //                 final status = data['status'] ?? 'pending';
  //
  //                 return DataRow(cells: [
  //                   DataCell(Text(data['requestType'] ?? 'N/A',
  //                       style: Theme.of(context).textTheme.bodyMedium)),
  //                   DataCell(Text(data['description'] ?? 'N/A',
  //                       style: Theme.of(context).textTheme.bodyMedium)),
  //                   DataCell(Text(status, style: Theme.of(context).textTheme.bodyMedium)),
  //                   DataCell(Text(DateFormat('yyyy-MM-dd HH:mm').format(timestamp),
  //                       style: Theme.of(context).textTheme.bodyMedium)),
  //                 ]);
  //               }).toList(),
  //             ),
  //           );
  //         },
  //       ),
  //     ],
  //   );
  // }
}
