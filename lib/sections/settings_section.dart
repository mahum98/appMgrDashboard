import 'package:appmgr_dashboard/services/recent_activity_service.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme.dart';

class SettingsPage extends StatefulWidget {
  final void Function(String) onShowSnackBar;

  const SettingsPage({required this.onShowSnackBar, super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmNewPasswordController = TextEditingController();

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmNewPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

                Text('App Manager Profile', style: Theme.of(context).textTheme.headlineMedium),

            const SizedBox(height: 16),
            StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance.collection('appManagers').doc(FirebaseAuth.instance.currentUser?.uid).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text('Error loading profile', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red));
                }
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final manager = snapshot.data!.data() as Map<String, dynamic>?;
                return Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppTheme.primaryColor,
                      child: const Icon(Icons.person, size: 50, color: Colors.white),
                    ),
                    const SizedBox(height: 10),
                    Text(manager?['managerName'] ?? 'No Name', style: Theme.of(context).textTheme.bodyLarge),
                    Text(manager?['managerEmail'] ?? 'No Email', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 20),
                    Text('Recent Activity', style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    _buildRecentActivityList(),
                    // _buildActivityItem('Completed Task: Drama Club', 'Feb 10, 2025', context),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            Text('All App Managers', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('appManagers').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text('Error loading app managers', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red));
                }
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final managers = snapshot.data!.docs;
                return SingleChildScrollView(
                  child: Column(
                    children: managers.map((managerDoc) {
                      final data = managerDoc.data() as Map<String, dynamic>;
                      final currentUserId = FirebaseAuth.instance.currentUser?.uid;
                      if (managerDoc.id != currentUserId) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Text(data['managerName'] ?? 'Unnamed Manager', style: Theme.of(context).textTheme.bodyMedium),
                        );
                      }
                      return const SizedBox.shrink();
                    }).toList(),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _showAddAppManagerDialog(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: Text('Add New App Manager', style: Theme.of(context).textTheme.bodyMedium),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _showChangePasswordDialog(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: Text('Change Password', style: Theme.of(context).textTheme.bodyMedium),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddAppManagerDialog(BuildContext context) {
    final TextEditingController _nameController = TextEditingController();
    final TextEditingController _emailController = TextEditingController();
    final TextEditingController _passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add New App Manager', style: Theme.of(context).textTheme.headlineMedium),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
                ),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
                ),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
                ),
                obscureText: true,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              final name = _nameController.text.trim();
              final email = _emailController.text.trim();
              final password = _passwordController.text.trim();
              if (name.isNotEmpty && email.isNotEmpty && password.isNotEmpty) {
                try {
                  final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);
                  await FirebaseFirestore.instance.collection('appManagers').doc(userCredential.user?.uid).set({
                    'managerName': name,
                    'managerEmail': email,
                    'createdAt': FieldValue.serverTimestamp(),
                  });
                  widget.onShowSnackBar('App Manager added successfully');
                  Navigator.pop(context);
                  _nameController.clear();
                  _emailController.clear();
                  _passwordController.clear();
                } catch (e) {
                  widget.onShowSnackBar('Error adding App Manager: $e');
                }
              } else {
                widget.onShowSnackBar('Please fill in all fields');
              }
            },
            child: Text('Add', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor)),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Change Password', style: Theme.of(context).textTheme.headlineMedium),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _currentPasswordController,
                decoration: InputDecoration(
                  labelText: 'Current Password',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
                ),
                obscureText: true,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _newPasswordController,
                decoration: InputDecoration(
                  labelText: 'New Password',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
                ),
                obscureText: true,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _confirmNewPasswordController,
                decoration: InputDecoration(
                  labelText: 'Confirm New Password',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
                ),
                obscureText: true,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => _changePasswordInDialog(context),
            child: Text('Change', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor)),
          ),
        ],
      ),
    );
  }

  Future<void> _changePasswordInDialog(BuildContext context) async {
    final currentPassword = _currentPasswordController.text.trim();
    final newPassword = _newPasswordController.text.trim();
    final confirmNewPassword = _confirmNewPasswordController.text.trim();

    if (currentPassword.isEmpty || newPassword.isEmpty || confirmNewPassword.isEmpty) {
      widget.onShowSnackBar('Please fill in all password fields');
      return;
    }

    if (newPassword != confirmNewPassword) {
      widget.onShowSnackBar('New passwords do not match');
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        widget.onShowSnackBar('No user is currently signed in');
        return;
      }

      // Re-authenticate the user with their current password
      final email = (await FirebaseFirestore.instance.collection('appManagers').doc(user.uid).get()).data()?['managerEmail'];
      if (email == null) {
        widget.onShowSnackBar('User email not found');
        return;
      }

      final credential = EmailAuthProvider.credential(email: email, password: currentPassword);
      await user.reauthenticateWithCredential(credential);

      // Update the password
      await user.updatePassword(newPassword);
      widget.onShowSnackBar('Password changed successfully');
      Navigator.pop(context); // Close the dialog
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmNewPasswordController.clear();
    } catch (e) {
      widget.onShowSnackBar('Error changing password: $e');
    }
  }

  Widget _buildRecentActivityList() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: RecentActivityService.getRecentActivities(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('Error loading activities.');
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final activities = snapshot.data!;
        if (activities.isEmpty) {
          return const Text('No recent activities yet.');
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: activities.length,
          itemBuilder: (context, index) {
            final activity = activities[index];
            final action = activity['action'];
            final managerName = activity['managerName'];
            final timestamp = activity['timestamp'] as DateTime?;
            final formattedDate = timestamp != null
                ? '${timestamp.day}/${timestamp.month}/${timestamp.year} ${timestamp.hour}:${timestamp.minute}'
                : 'Unknown Date';

            return ListTile(
              leading: const Icon(Icons.history),
              title: Text(action),
              subtitle: Text('By $managerName\n$formattedDate'),
              isThreeLine: true,
            );
          },
        );
      },
    );
  }
}