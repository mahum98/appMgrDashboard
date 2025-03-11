import 'package:appmgr_dashboard/reports_collection.dart';
import 'package:appmgr_dashboard/theme.dart';
import 'package:appmgr_dashboard/user.dart';
import 'package:appmgr_dashboard/user_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class UsersSection extends StatefulWidget {
  final void Function(String) onShowSnackBar;

  const UsersSection({required this.onShowSnackBar, super.key});

  @override
  State<UsersSection> createState() => _UsersSectionState();
}

class _UsersSectionState extends State<UsersSection> {
  final UserCollection userCollection = UserCollection();
  String _selectedFilter = 'All Users';
  final TextEditingController _searchController = TextEditingController();

  void _showMessageDialog(BuildContext context, String userId) {
    final messageController = TextEditingController();

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Send Message',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            content: TextField(
              controller: messageController,
              decoration: InputDecoration(
                labelText: 'Message',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                hintText: 'Enter your message here',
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
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
              TextButton(
                onPressed: () async {
                  final message = messageController.text.trim();
                  if (message.isNotEmpty) {
                    await userCollection.sendMessage(
                      userId,
                      message,
                      widget.onShowSnackBar,
                    );
                    Navigator.pop(context);
                  } else {
                    widget.onShowSnackBar('Message cannot be empty');
                  }
                },
                child: Text(
                  'Send',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  Stream<QuerySnapshot> _getFilteredUsersStream() {
    var query = userCollection.getAllUsers();

    // Apply filters based on selected category
    switch (_selectedFilter) {
      case 'Active':
        // Only add filter if the field exists; otherwise handle in local filtering
        return query;
      case 'Suspended':
        // Only add filter if the field exists; otherwise handle in local filtering
        return query;
      case 'All Users':
      default:
        return query;
    }
  }

  List<QueryDocumentSnapshot> _filterUsersLocally(
    List<QueryDocumentSnapshot> users,
  ) {
    var filteredUsers = users;

    // Apply status filter locally
    switch (_selectedFilter) {
      case 'Active':
        filteredUsers =
            filteredUsers.where((userDoc) {
              final data = userDoc.data() as Map<String, dynamic>;
              final isSuspended = data['isSuspended'] as bool? ?? false;
              return !isSuspended;
            }).toList();
        break;
      case 'Suspended':
        filteredUsers =
            filteredUsers.where((userDoc) {
              final data = userDoc.data() as Map<String, dynamic>;
              final isSuspended = data['isSuspended'] as bool? ?? false;
              return isSuspended;
            }).toList();
        break;
      /*    case 'With Reports':
      // Already filtered in Firestore query, but adding local fallback
        filteredUsers = filteredUsers.where((userDoc) {
          final data = userDoc.data() as Map<String, dynamic>;
          final reportCount = data['reportCount'] as int? ?? 0;
          return reportCount > 0;
        }).toList();
        break;*/
      case 'All Users':
      default:
        break;
    }

    // Apply search filter
    if (_searchController.text.isNotEmpty) {
      final searchTerm = _searchController.text.toLowerCase();
      filteredUsers =
          filteredUsers.where((userDoc) {
            final data = userDoc.data() as Map<String, dynamic>;
            final username = (data['username'] as String?)?.toLowerCase() ?? '';
            final email = (data['email'] as String?)?.toLowerCase() ?? '';
            return username.contains(searchTerm) || email.contains(searchTerm);
          }).toList();
    }

    return filteredUsers;
  }

  Future<void> _viewUserDetails(BuildContext context, String userId) async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserInformationPage(userId: userId),
      ),
    );
  }

  Future<void> _suspendUser(
    BuildContext context,
    String userId,
    bool suspend,
  ) async {
    try {
      await userCollection.updateSuspensionStatus(userId, suspend);
      final action = suspend ? 'suspended' : 'reactivated';
      widget.onShowSnackBar('User $action successfully');
    } catch (e) {
      widget.onShowSnackBar(
        'Error ${suspend ? 'suspending' : 'reactivating'} user: $e',
      );
    }
  }

  Widget _buildSearchField() {
    return Container(
      width: 300,
      height: 40,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
      child: TextField(
        controller: _searchController,
        decoration: const InputDecoration(
          hintText: 'Search users...',
          prefixIcon: Icon(Icons.search),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        onChanged: (value) {
          setState(() {}); // Trigger rebuild to apply search filter
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'User Management',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              Row(
                children: [
                  _buildSearchField(),
                  /*const SizedBox(width: 16),
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.add),
                    label: const Text('Add User'),
                  ),*/
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('All Users'),
              selected: _selectedFilter == 'All Users',
              onSelected: (selected) {
                if (selected) setState(() => _selectedFilter = 'All Users');
              },
            ),
            ChoiceChip(
              label: const Text('Active'),
              selected: _selectedFilter == 'Active',
              onSelected: (selected) {
                if (selected) setState(() => _selectedFilter = 'Active');
              },
            ),
            ChoiceChip(
              label: const Text('Suspended'),
              selected: _selectedFilter == 'Suspended',
              onSelected: (selected) {
                if (selected) setState(() => _selectedFilter = 'Suspended');
              },
            ),
            /*ChoiceChip(
              label: const Text('With Reports'),
              selected: _selectedFilter == 'With Reports',
              onSelected: (selected) {
                if (selected) setState(() => _selectedFilter = 'With Reports');
              },
            ),*/
          ],
        ),
        const SizedBox(height: 20),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _getFilteredUsersStream(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Error loading users: ${snapshot.error.toString()}',
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final allUsers = snapshot.data!.docs;
              final filteredUsers = _filterUsersLocally(allUsers);

              if (filteredUsers.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.person_off,
                        size: 48,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withAlpha(77),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No users found',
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
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: Theme.of(context).dividerTheme.color!,
                  ),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    child: DataTable(
                      columnSpacing: 32,
                      horizontalMargin: 24,
                      headingRowHeight: 56,
                      dataRowHeight: 72,
                      showCheckboxColumn: true,
                      columns: const [
                        DataColumn(label: Text('User ID')),
                        DataColumn(label: Text('Username')),
                        DataColumn(label: Text('Email')),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Reports')),
                        DataColumn(label: Text('Actions')),
                      ],
                      rows:
                          filteredUsers.map((userDoc) {
                            final data = userDoc.data() as Map<String, dynamic>;
                            final userId = userDoc.id;
                            final username = data['username'] ?? 'N/A';
                            final email = data['email'] ?? 'N/A';
                            final isSuspended =
                                data['isSuspended'] as bool? ?? false;
                            final status = isSuspended ? 'Suspended' : 'Active';
                            return DataRow(
                              cells: [
                                DataCell(
                                  Text(
                                    '${userId.substring(0, 8)}...',
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                                DataCell(
                                  GestureDetector(
                                    onTap:
                                        () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (context) =>
                                                    UserInformationPage(
                                                      userId: userId,
                                                    ),
                                          ),
                                        ),
                                    child: Text(
                                      username,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium?.copyWith(
                                        color:
                                            Theme.of(
                                              context,
                                            ).colorScheme.primary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    email,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                                DataCell(
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          isSuspended
                                              ? Colors.red.withAlpha(25)
                                              : Colors.green.withAlpha(25),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Text(
                                      status,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall?.copyWith(
                                        color:
                                            isSuspended
                                                ? Colors.red
                                                : Colors.green,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  FutureBuilder<QuerySnapshot>(
                                    future:
                                        ReportsCollection()
                                            .getUserReportsAsStream(userId)
                                            .first,
                                    builder: (context, reportSnapshot) {
                                      if (!reportSnapshot.hasData) {
                                        return const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        );
                                      }
                                      final reports = reportSnapshot.data!.docs;
                                      final reportCount = reports.length;
                                      return reportCount > 0
                                          ? Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.error.withAlpha(25),
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                            child: Text(
                                              '$reportCount Report${reportCount == 1 ? '' : 's'}',
                                              style: Theme.of(
                                                context,
                                              ).textTheme.bodySmall?.copyWith(
                                                color:
                                                    Theme.of(
                                                      context,
                                                    ).colorScheme.error,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          )
                                          : Text(
                                            'None',
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodyMedium?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurface
                                                  .withAlpha(128),
                                            ),
                                          );
                                    },
                                  ),
                                ),
                                DataCell(
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: Icon(
                                          isSuspended
                                              ? Icons.check_circle_outline
                                              : Icons.block,
                                          color:
                                              isSuspended
                                                  ? Colors.green
                                                  : Colors.red,
                                        ),
                                        tooltip:
                                            isSuspended
                                                ? 'Reactivate'
                                                : 'Suspend',
                                        onPressed:
                                            () => _suspendUser(
                                              context,
                                              userId,
                                              !isSuspended,
                                            ),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          Icons.visibility_outlined,
                                          color:
                                              Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                        ),
                                        tooltip: 'View Details',
                                        onPressed:
                                            () => _viewUserDetails(
                                              context,
                                              userId,
                                            ),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          Icons.message_outlined,
                                          color:
                                              Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                        ),
                                        tooltip: 'Send Message',
                                        onPressed:
                                            () => _showMessageDialog(
                                              context,
                                              userId,
                                            ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.more_vert),
                                        onPressed: () {},
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
