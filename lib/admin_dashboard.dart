import 'package:appmgr_dashboard/auth/login_screen.dart';
import 'package:appmgr_dashboard/sections/settings_section.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'navigation_menu.dart';
import 'sections/home_section.dart';
import 'sections/users_section.dart';
import 'sections/calendar_section.dart';
import 'sections/requests_section.dart';
import 'sections/events_section.dart';
import 'sections/reports_section.dart';
import 'sections/clubs_section.dart';
import 'package:appmgr_dashboard/theme.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> with TickerProviderStateMixin {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  String? managerName;
  int _selectedIndex = 0;
  late TabController _tabController;
  late TabController _eventsTabController;

  @override
  void initState() {
    super.initState();
    _fetchManagerName();
    _tabController = TabController(length: 2, vsync: this);
    _eventsTabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _eventsTabController.dispose();
    super.dispose();
  }

  Future<void> _fetchManagerName() async {
    await _fetchManagerNameAsync();
  }

  Future<void> _fetchManagerNameAsync() async {
    final user = _auth.currentUser;
    if (user != null) {
      final doc = await _firestore.collection('appManagers').doc(user.uid).get();
      if (doc.exists && mounted) {
        setState(() {
          managerName = doc['managerName'] as String?;
        });
      }
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void _showConfirmationDialog({required String title, required String content, required VoidCallback onConfirm}) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: Theme.of(context).textTheme.headlineMedium),
        content: Text(content, style: Theme.of(context).textTheme.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            child: Text('Confirm', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Row(
        children: [
          _buildSidebar(),
          _buildMainContent(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        'University Hub Admin - ${managerName ?? 'Loading...'}',
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white),
      ),
      backgroundColor: AppTheme.primaryColor,
      foregroundColor: Colors.white,
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          tooltip: 'Notifications',
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          tooltip: 'Settings',
          onPressed: () => SettingsDialog.show(context, _auth, _firestore, _showSnackBar),
        ),
        IconButton(
          icon: const Icon(Icons.logout_outlined),
          tooltip: 'Logout',
          onPressed: () => _showConfirmationDialog(
            title: 'Confirm Logout',
            content: 'Are you sure you want to log out?',
            onConfirm: () async {
              await _auth.signOut();
              if (mounted) {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginScreen()));
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSidebar() {
    final screenWidth = MediaQuery.of(context).size.width;
    final sidebarWidth = screenWidth > 1200 ? 250.0 : (screenWidth > 800 ? 200.0 : 70.0);

    return SizedBox(
      width: sidebarWidth,
      child: NavigationMenu(
        selectedIndex: _selectedIndex,
        managerName: managerName,
        sidebarWidth: sidebarWidth,
        onItemSelected: (index) {
          if (mounted) setState(() => _selectedIndex = index);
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
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Theme.of(context).dividerTheme.color!, width: 1),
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
        return HomeSection(managerName: managerName);
      case 1:
        return UsersSection(onShowSnackBar: _showSnackBar); // No change needed here, as _showSnackBar matches
      case 2:
        return CalendarSection(onShowSnackBar: _showSnackBar); // No change needed here
      case 3:
        return RequestsSection(tabController: _tabController, onShowSnackBar: _showSnackBar); // No change needed here
      case 4:
        return EventsSection(tabController: _eventsTabController);
      case 5:
        return ReportsSection(onShowSnackBar: _showSnackBar); // No change needed here
      case 6:
        return ClubsSection(onShowSnackBar: _showSnackBar); // No change needed here
      default:
        return const Center(child: Text('Select a section from the menu'));
    }
  }
}