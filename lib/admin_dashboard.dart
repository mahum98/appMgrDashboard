import 'dart:async';

import 'package:appmgr_dashboard/sections/engagement.dart';
import 'package:appmgr_dashboard/sections/leaderboard.dart';
import 'package:appmgr_dashboard/sections/settings_section.dart';
import 'package:appmgr_dashboard/theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'auth/login_screen.dart';
import 'navigation_menu.dart';
import 'sections/calendar_section.dart';
import 'sections/clubs_section.dart';
import 'sections/events_section.dart';
import 'sections/home_section.dart';
import 'sections/reports_section.dart';
import 'sections/requests_section.dart';
import 'sections/users_section.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with TickerProviderStateMixin {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  String? _managerName;
  int _selectedIndex = 0;
  late TabController _tabController;
  late TabController _eventsTabController;
  int _unreadNotificationsCount = 0;
  StreamSubscription? _notificationSubscription;

  @override
  void initState() {
    super.initState();
    _fetchManagerName();
    _tabController = TabController(length: 2, vsync: this);
    _eventsTabController = TabController(length: 2, vsync: this);
    _listenToNotifications();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _eventsTabController.dispose();
    _notificationSubscription?.cancel();
    super.dispose();
  }

  Future<void> _fetchManagerName() async {
    if (_managerName == null) {
      await _fetchManagerNameAsync();
    }
  }

  Future<void> _fetchManagerNameAsync() async {
    final user = _auth.currentUser;
    if (user != null && mounted) {
      final doc =
          await _firestore.collection('appManagers').doc(user.uid).get();
      if (doc.exists) {
        setState(() {
          _managerName = doc['managerName'] as String?;
        });
      }
    }
  }

  void _listenToNotifications() {
    final user = _auth.currentUser;
    if (user != null && _notificationSubscription == null) {
      _notificationSubscription = _firestore
          .collection('notifications')
          .where('receiverId', isEqualTo: user.uid)
          .where('isRead', isEqualTo: false)
          .snapshots()
          .listen((snapshot) {
            if (mounted) {
              setState(() {
                _unreadNotificationsCount = snapshot.docs.length;
              });
            }
          });
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message, style: Theme.of(context).textTheme.bodyMedium),
          backgroundColor: AppTheme.primaryColor.withOpacity(0.9),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  void _showConfirmationDialog({
    required String title,
    required String content,
    required VoidCallback onConfirm,
  }) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            content: Text(
              content,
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
                  Navigator.pop(context);
                  onConfirm();
                },
                child: Text(
                  'Confirm',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 4,
          ),
    );
  }

  void _showNotificationsDialog() {
    final user = _auth.currentUser;
    if (user == null || !mounted) return;

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Notifications',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            content: SizedBox(
              width: double.maxFinite,
              height: 400,
              child: StreamBuilder<QuerySnapshot>(
                stream:
                    _firestore
                        .collection('notifications')
                        .where('receiverId', isEqualTo: user.uid)
                        .orderBy('timestamp', descending: true)
                        .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error loading notifications',
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium!.copyWith(color: Colors.red),
                      ),
                    );
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Text(
                        'No notifications available',
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium!.copyWith(color: Colors.grey),
                      ),
                    );
                  }

                  final notifications = snapshot.data!.docs;
                  return ListView.builder(
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final notification =
                          notifications[index].data() as Map<String, dynamic>;
                      final notificationId = notifications[index].id;
                      final isRead = notification['isRead'] ?? false;
                      final timestamp =
                          notification['timestamp'] is String
                              ? DateFormat(
                                'MMM d, yyyy, h:mm a',
                              ).parse(notification['timestamp'])
                              : (notification['timestamp'] as Timestamp?)
                                  ?.toDate();
                      final formattedTime =
                          timestamp != null
                              ? DateFormat('MMM d, h:mm a').format(timestamp)
                              : 'Unknown time';

                      return Card(
                        elevation: isRead ? 0 : 2,
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ListTile(
                          leading: Icon(
                            notification['type'] == 'join_request'
                                ? Icons.group_add
                                : Icons.message,
                            color: isRead ? Colors.grey : AppTheme.primaryColor,
                          ),
                          title: Text(
                            notification['message'] ?? 'No message',
                            style: TextStyle(
                              fontWeight:
                                  isRead ? FontWeight.normal : FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            formattedTime,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          trailing:
                              !isRead
                                  ? IconButton(
                                    icon: const Icon(
                                      Icons.check,
                                      color: Colors.green,
                                    ),
                                    onPressed: () async {
                                      await _firestore
                                          .collection('notifications')
                                          .doc(notificationId)
                                          .update({'isRead': true});
                                    },
                                  )
                                  : null,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Close',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 4,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Row(children: [_buildSidebar(), _buildMainContent()]),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        'University Hub Admin - ${_managerName ?? 'Loading...'}',
        style: Theme.of(
          context,
        ).textTheme.headlineMedium?.copyWith(color: Colors.white),
      ),
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.primaryColor,
              AppTheme.primaryColor.withValues(alpha: 0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      actions: [
        Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined, size: 24),
              tooltip: 'Notifications',
              onPressed: _showNotificationsDialog,
            ),
            if (_unreadNotificationsCount > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Text(
                    '$_unreadNotificationsCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.logout_outlined, size: 24),
          tooltip: 'Logout',
          onPressed:
              () => _showConfirmationDialog(
                title: 'Confirm Logout',
                content: 'Are you sure you want to log out?',
                onConfirm: () async {
                  await _auth.signOut();
                  if (mounted) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => LoginScreen()),
                    );
                  }
                },
              ),
        ),
      ],
    );
  }

  Widget _buildSidebar() {
    final screenWidth = MediaQuery.of(context).size.width;
    final sidebarWidth =
        screenWidth > 1200 ? 250.0 : (screenWidth > 800 ? 200.0 : 70.0);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: sidebarWidth,
      child: NavigationMenu(
        selectedIndex: _selectedIndex,
        managerName: _managerName,
        sidebarWidth: sidebarWidth,
        onItemSelected: (index) {
          if (mounted) {
            setState(() => _selectedIndex = index);
          }
        },
      ),
    );
  }

  Widget _buildMainContent() {
    return Expanded(
      child: Container(
        color: Theme.of(context).colorScheme.surface.withAlpha(128),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: Theme.of(context).dividerTheme.color!,
                width: 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: _buildContent(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (_selectedIndex) {
      case 0:
        return HomeSection(managerName: _managerName);
      case 1:
        return UsersSection(onShowSnackBar: _showSnackBar);
      case 2:
        return LeaderboardPage();
      case 3:
        return EngagementPage();
      case 4:
        return CalendarSection(onShowSnackBar: _showSnackBar);
      case 5:
        return RequestsSection(
          tabController: _tabController,
          onShowSnackBar: _showSnackBar,
        );
      case 6:
        return EventsSection(tabController: _eventsTabController);
      case 7:
        return ReportsSection(onShowSnackBar: _showSnackBar);
      case 8:
        return ClubsSection(onShowSnackBar: _showSnackBar);
      case 9:
        return SettingsPage(onShowSnackBar: _showSnackBar);
      case 10:
        return const HelpSection();
      default:
        return const Center(
          child: Text(
            'Select a section from the menu',
            style: TextStyle(fontSize: 16),
          ),
        );
    }
  }
}

class HelpSection extends StatelessWidget {
  const HelpSection({super.key});

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Help & Support',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Frequently Asked Questions',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              _buildFAQItem(
                context,
                question: 'How do I upload a semester calendar?',
                answer:
                    'Go to the Calendar section, enter the semester name, and upload an Excel file with the required format (Name, Date, End Date, Type, etc.).',
              ),
              _buildFAQItem(
                context,
                question: 'How can I approve join requests?',
                answer:
                    'Navigate to the Requests section, select the pending tab, and approve or reject requests from there.',
              ),
              const SizedBox(height: 32),
              Text(
                'Contact Support',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              _buildContactItem(
                context,
                icon: Icons.email,
                title: 'Email Support',
                subtitle: 'unihub.support@example.com',
                onTap: () => _launchUrl('mailto:unihub.support@example.com'),
              ),
              _buildContactItem(
                context,
                icon: Icons.phone,
                title: 'Phone Support',
                subtitle: '+92 123 456 7890',
                onTap: () => _launchUrl('tel:+921234567890'),
              ),
              const SizedBox(height: 32),
              Text(
                'Documentation',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              _buildContactItem(
                context,
                icon: Icons.description,
                title: 'Admin Guide',
                subtitle: 'Learn more about managing UniHub',
                onTap:
                    () => _launchUrl(
                      'https://docs.example.com/unihub-admin-guide',
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFAQItem(
    BuildContext context, {
    required String question,
    required String answer,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(
            question,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                answer,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
          collapsedBackgroundColor: Colors.grey[50],
          backgroundColor: Colors.white,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),
    );
  }

  Widget _buildContactItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.primaryColor, size: 24),
        title: Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }
}
