import 'package:appmgr_dashboard/sections/template.dart';
import 'package:appmgr_dashboard/theme.dart';
import 'package:appmgr_dashboard/user_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ClubsSection extends StatelessWidget {
  final void Function(String) onShowSnackBar;

  const ClubsSection({required this.onShowSnackBar, Key? key})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AdminPageTemplate(
      title: 'Clubs Management',
      showSearch: true,
      actions: [
        ElevatedButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Create Club'),
          onPressed: () {},
        ),
      ],
      content: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('clubs').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError)
            return Text(
              'Error: ${snapshot.error}',
              style: const TextStyle(color: Colors.red),
            );
          final clubs = snapshot.data!.docs;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Name')),
                DataColumn(label: Text('Members')),
                DataColumn(label: Text('Description')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Actions')),
              ],
              rows: clubs.map((club) => _buildClubRow(context, club)).toList(),
            ),
          );
        },
      ),
    );
  }

  DataRow _buildClubRow(BuildContext context, DocumentSnapshot club) {
    final data = club.data() as Map<String, dynamic>;
    final status = data['status'] ?? 'pending';
    return DataRow(
      cells: [
        DataCell(Text(data['clubName'] ?? 'N/A')),
        DataCell(Text((data['memberCount'] ?? 0).toString())),
        DataCell(Text(data['description'] ?? 'N/A')),
        DataCell(Text(status)),
        DataCell(
          Row(
            children: [
              if (status == 'pending' ||
                  status == 'suspended' ||
                  status == 'deactivated')
                ElevatedButton(
                  onPressed: () => _activateClub(club.id),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child: const Text('  Activate  '),
                )
              else if (status == 'active' || status == 'closed')
                ElevatedButton(
                  onPressed: () => _deactivateClub(club.id),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text('Deactivate'),
                ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => _showClubMembersDialog(context, club.id),
                child: const Text('Members'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _activateClub(String clubId) async {
    try {
      await FirebaseFirestore.instance.collection('clubs').doc(clubId).update({
        'status': 'active',
      });
      onShowSnackBar('Club activated successfully');
    } catch (e) {
      onShowSnackBar('Error activating club: $e');
    }
  }

  Future<void> _deactivateClub(String clubId) async {
    try {
      await FirebaseFirestore.instance.collection('clubs').doc(clubId).update({
        'status': 'suspended',
      });
      onShowSnackBar('Club deactivated successfully');
    } catch (e) {
      onShowSnackBar('Error deactivating club: $e');
    }
  }

  void _showClubMembersDialog(BuildContext context, String clubId) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Club Members',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            content: FutureBuilder<QuerySnapshot>(
              future:
                  FirebaseFirestore.instance
                      .collection('clubs')
                      .doc(clubId)
                      .collection('clubMembers')
                      .get(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text(
                    'Error loading members',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium!.copyWith(color: Colors.red),
                  );
                }
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());
                final members = snapshot.data!.docs;
                if (members.isEmpty)
                  return Text(
                    'No members found',
                    style: Theme.of(context).textTheme.bodyMedium,
                  );
                return SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children:
                        members.map((member) {
                          final data = member.data() as Map<String, dynamic>;
                          final userId = member.id;
                          return FutureBuilder<DocumentSnapshot>(
                            future:
                                FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(userId)
                                    .get(),
                            builder: (context, userSnapshot) {
                              if (userSnapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return ListTile(
                                  title: Text(
                                    'Loading...',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium!
                                        .copyWith(color: Colors.black54),
                                  ),
                                );
                              }
                              if (userSnapshot.hasError ||
                                  !userSnapshot.hasData ||
                                  !userSnapshot.data!.exists) {
                                return ListTile(
                                  title: Text(
                                    'User not found (ID: $userId)',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium!
                                        .copyWith(color: Colors.red),
                                  ),
                                );
                              }
                              final userData =
                                  userSnapshot.data!.data()
                                      as Map<String, dynamic>;
                              final username =
                                  userData['username'] ?? 'Unnamed User';
                              final role = data['role'] ?? 'member';
                              return ListTile(
                                title: GestureDetector(
                                  onTap:
                                      () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (context) => UserInformationPage(
                                                userId: userId,
                                              ),
                                        ),
                                      ),
                                  child: Text(
                                    username,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium?.copyWith(
                                      color: AppTheme.primaryColor,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                                subtitle: Text(
                                  'Role: $role',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              );
                            },
                          );
                        }).toList(),
                  ),
                );
              },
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
