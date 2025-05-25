import 'package:appmgr_dashboard/sections/template.dart';
import 'package:appmgr_dashboard/theme.dart';
import 'package:appmgr_dashboard/user_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ClubsSection extends StatefulWidget {
  final void Function(String) onShowSnackBar;

  const ClubsSection({required this.onShowSnackBar, Key? key})
    : super(key: key);

  @override
  State<ClubsSection> createState() => _ClubsSectionState();
}

class _ClubsSectionState extends State<ClubsSection> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdminPageTemplate(
      title: 'Clubs Management',
      showSearch: false,
      searchController: _searchController,
      onSearch: _onSearch,
      content: SizedBox(
        height: MediaQuery.of(context).size.height - 200,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search clubs...',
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
                stream:
                    FirebaseFirestore.instance.collection('clubs').snapshots(),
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
                  final clubs =
                      snapshot.data!.docs
                          .where(
                            (doc) => _filterClub(doc, _searchController.text),
                          )
                          .toList();
                  if (clubs.isEmpty) {
                    return _buildEmptyWidget('No clubs found');
                  }
                  return _buildClubTable(context, clubs);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _filterClub(DocumentSnapshot club, String searchText) {
    if (searchText.isEmpty) return true;
    final data = club.data() as Map<String, dynamic>;
    final lowerSearch = searchText.toLowerCase();
    return (data['clubName']?.toString().toLowerCase().contains(lowerSearch) ??
            false) ||
        (data['description']?.toString().toLowerCase().contains(lowerSearch) ??
            false) ||
        (data['status']?.toString().toLowerCase().contains(lowerSearch) ??
            false);
  }

  void _onSearch() {
    setState(() {});
  }

  Widget _buildClubTable(
    BuildContext context,
    List<QueryDocumentSnapshot> clubs,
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
            headingRowColor: WidgetStateProperty.all(
              AppTheme.primaryColor.withValues(alpha: 0.05),
            ),
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: Colors.grey[300]!)),
            ),
            columns: [
              DataColumn(
                label: Text(
                  'Name',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'Members',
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
            rows: clubs.map((club) => _buildClubRow(context, club)).toList(),
          ),
        ),
      ),
    );
  }

  DataRow _buildClubRow(BuildContext context, DocumentSnapshot club) {
    final data = club.data() as Map<String, dynamic>;
    final status = data['status'] ?? 'pending';
    return DataRow(
      cells: [
        DataCell(
          Text(
            data['clubName'] ?? 'N/A',
            style: TextStyle(color: Colors.grey[800]),
          ),
        ),
        DataCell(
          Text(
            (data['memberCount'] ?? 0).toString(),
            style: TextStyle(color: Colors.grey[800]),
          ),
        ),
        DataCell(
          Text(
            data['description'] ?? 'N/A',
            style: TextStyle(color: Colors.grey[800]),
          ),
        ),
        DataCell(Text(status, style: TextStyle(color: Colors.grey[800]))),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (status == 'pending' ||
                  status == 'suspended' ||
                  status == 'deactivated')
                ElevatedButton(
                  onPressed: () => _activateClub(club.id),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  child: const Text('Activate'),
                )
              else if (status == 'active' || status == 'closed')
                ElevatedButton(
                  onPressed: () => _deactivateClub(club.id),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  child: const Text('Deactivate'),
                ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => _showClubMembersDialog(context, club.id),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                child: const Text('Members'),
              ),
            ],
          ),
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
            Icons.group_off,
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

  Future<void> _activateClub(String clubId) async {
    try {
      await FirebaseFirestore.instance.collection('clubs').doc(clubId).update({
        'status': 'active',
      });
      widget.onShowSnackBar('Club activated successfully');
      setState(() {});
    } catch (e) {
      widget.onShowSnackBar('Error activating club: $e');
    }
  }

  Future<void> _deactivateClub(String clubId) async {
    try {
      await FirebaseFirestore.instance.collection('clubs').doc(clubId).update({
        'status': 'suspended',
      });
      widget.onShowSnackBar('Club deactivated successfully');
      setState(() {});
    } catch (e) {
      widget.onShowSnackBar('Error deactivating club: $e');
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
                if (members.isEmpty) {
                  return Text(
                    'No members found',
                    style: Theme.of(context).textTheme.bodyMedium,
                  );
                }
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
