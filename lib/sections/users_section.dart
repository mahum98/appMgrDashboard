import 'package:appmgr_dashboard/reports_collection.dart';
import 'package:appmgr_dashboard/sections/reports_section.dart';
import 'package:appmgr_dashboard/sections/template.dart';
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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
    switch (_selectedFilter) {
      case 'Active':
      case 'Suspended':
      case 'All Users':
      default:
        return query;
    }
  }

  List<QueryDocumentSnapshot> _filterUsersLocally(
    List<QueryDocumentSnapshot> users,
  ) {
    var filteredUsers = users;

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
      case 'All Users':
      default:
        break;
    }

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
        builder:
            (context) => UserInformationPage(
              userId: userId,
              onShowSnackBar: (message) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(message),
                    duration: const Duration(seconds: 3),
                  ),
                );
              },
            ),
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
      setState(() {});
    } catch (e) {
      widget.onShowSnackBar(
        'Error ${suspend ? 'suspending' : 'reactivating'} user: $e',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminPageTemplate(
      title: 'User Management',
      showSearch: false,
      searchController: _searchController,
      onSearch: () => setState(() {}),
      content: SizedBox(
        height:
            MediaQuery.of(context).size.height - 150, // Added height constraint
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search and filter section
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 16.0,
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search users...',
                        prefixIcon: Icon(
                          Icons.search,
                          color: AppTheme.primaryColor,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.grey[200],
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          FilterChip(
                            label: const Text('All Users'),
                            selected: _selectedFilter == 'All Users',
                            onSelected: (selected) {
                              if (selected)
                                setState(() => _selectedFilter = 'All Users');
                            },
                            backgroundColor: Colors.grey[100],
                            selectedColor: AppTheme.primaryColor.withValues(
                              alpha: 0.2,
                            ),
                            checkmarkColor: AppTheme.primaryColor,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            label: const Text('Active'),
                            selected: _selectedFilter == 'Active',
                            onSelected: (selected) {
                              if (selected)
                                setState(() => _selectedFilter = 'Active');
                            },
                            backgroundColor: Colors.grey[100],
                            selectedColor: Colors.green.withValues(alpha: 0.2),
                            checkmarkColor: Colors.green,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            label: const Text('Suspended'),
                            selected: _selectedFilter == 'Suspended',
                            onSelected: (selected) {
                              if (selected)
                                setState(() => _selectedFilter = 'Suspended');
                            },
                            backgroundColor: Colors.grey[100],
                            selectedColor: Colors.red.withValues(alpha: 0.2),
                            checkmarkColor: Colors.red,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _getFilteredUsersStream(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Card(
                        margin: const EdgeInsets.all(24),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: Colors.red,
                                size: 48,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Error: ${snapshot.error}',
                                style: const TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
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
                      child: Card(
                        margin: const EdgeInsets.all(24),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.person_off,
                                color: Colors.grey,
                                size: 48,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'No users found',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Try adjusting your search or filters',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                  return _buildUserTable(context, filteredUsers);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserTable(
    BuildContext context,
    List<QueryDocumentSnapshot> users,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: 8.0,
      ), // Reduced padding
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(8.0), // Reduced inner padding
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  left: 8.0,
                  right: 8.0,
                  bottom: 8.0,
                ),
                child: Row(
                  children: [
                    Text(
                      'Users (${users.length})',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical, // Only vertical scrolling
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth:
                          MediaQuery.of(context).size.width -
                          48, // Adjusted for new padding
                    ),
                    child: DataTable(
                      columnSpacing: 16, // Reduced spacing for better fit
                      dataRowHeight: 50, // Reduced row height to fit more rows
                      headingRowHeight: 40, // Reduced header height
                      horizontalMargin: 16, // Adjusted margin
                      headingRowColor: MaterialStateProperty.all(
                        AppTheme.primaryColor.withValues(alpha: 0.05),
                      ),
                      dividerThickness: 1,
                      showCheckboxColumn: false,
                      columns: const [
                        DataColumn(
                          label: Text('User ID'),
                          tooltip: 'Unique identifier for the user',
                        ),
                        DataColumn(
                          label: Text('Username'),
                          tooltip: 'Username of the user',
                        ),
                        DataColumn(
                          label: Text('Email'),
                          tooltip: 'Email address of the user',
                        ),
                        DataColumn(
                          label: Text('Status'),
                          tooltip: 'Current account status',
                        ),
                        DataColumn(
                          label: Text('Reports'),
                          tooltip: 'Number of reports against this user',
                        ),
                      ],
                      rows:
                          users
                              .map((userDoc) => _buildUserRow(context, userDoc))
                              .toList(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  DataRow _buildUserRow(BuildContext context, DocumentSnapshot userDoc) {
    final data = userDoc.data() as Map<String, dynamic>;
    final userId = userDoc.id;
    final username = data['username'] ?? 'N/A';
    final email = data['email'] ?? 'N/A';
    final isSuspended = data['isSuspended'] as bool? ?? false;
    final status = isSuspended ? 'Suspended' : 'Active';

    return DataRow(
      cells: [
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    username.isNotEmpty ? username[0].toUpperCase() : '?',
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${userId.substring(0, 6)}...',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        DataCell(
          InkWell(
            onTap: () => _viewUserDetails(context, userId),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    username,
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.info_outline,
                    color: AppTheme.primaryColor,
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ),
        DataCell(Text(email)),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color:
                  isSuspended
                      ? Colors.red.withAlpha(30)
                      : Colors.green.withAlpha(30),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color:
                    isSuspended
                        ? Colors.red.withAlpha(100)
                        : Colors.green.withAlpha(100),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isSuspended ? Icons.block : Icons.check_circle,
                  color: isSuspended ? Colors.red : Colors.green,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  status,
                  style: TextStyle(
                    color: isSuspended ? Colors.red : Colors.green,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
        DataCell(
          FutureBuilder<QuerySnapshot>(
            future: ReportsCollection().getUserReportsAsStream(userId).first,
            builder: (context, reportSnapshot) {
              if (!reportSnapshot.hasData) {
                return const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                );
              }
              final reports = reportSnapshot.data!.docs;
              final reportCount = reports.length;
              return reportCount > 0
                  ? GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) =>
                                  ReportsSection(onShowSnackBar: _showSnackBar),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.error.withAlpha(30),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Theme.of(
                            context,
                          ).colorScheme.error.withAlpha(100),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.flag,
                            color: Theme.of(context).colorScheme.error,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$reportCount',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  : const Text('None');
            },
          ),
        ),
        // DataCell(
        //   Row(
        //     mainAxisSize: MainAxisSize.min,
        //     children: [
        //       ElevatedButton.icon(
        //         onPressed: () => _suspendUser(context, userId, !isSuspended),
        //         icon: Icon(
        //           isSuspended ? Icons.check_circle : Icons.block,
        //           size: 16,
        //         ),
        //         label: Text(isSuspended ? 'Reactivate' : 'Suspend'),
        //         style: ElevatedButton.styleFrom(
        //           backgroundColor: isSuspended ? Colors.green : Colors.red,
        //           foregroundColor: Colors.white,
        //           padding: const EdgeInsets.symmetric(
        //             horizontal: 12,
        //             vertical: 10,
        //           ),
        //           shape: RoundedRectangleBorder(
        //             borderRadius: BorderRadius.circular(8),
        //           ),
        //         ),
        //       ),
        //       const SizedBox(width: 8),
        //       OutlinedButton.icon(
        //         onPressed: () => _showMessageDialog(context, userId),
        //         icon: const Icon(Icons.message, size: 16),
        //         label: const Text('Message'),
        //         style: OutlinedButton.styleFrom(
        //           padding: const EdgeInsets.symmetric(
        //             horizontal: 12,
        //             vertical: 10,
        //           ),
        //           shape: RoundedRectangleBorder(
        //             borderRadius: BorderRadius.circular(8),
        //           ),
        //         ),
        //       ),
        //     ],
        //   ),
        // ),
      ],
    );
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message, style: Theme.of(context).textTheme.bodyMedium),
          backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.9),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }
}
