import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../theme.dart';

class SettingsDialog {
  static void show(BuildContext context, FirebaseAuth auth, FirebaseFirestore firestore, Function(String) showSnackBar) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Settings', style: Theme.of(context).textTheme.headlineMedium),
        content: SingleChildScrollView(child: _buildSettingsSectionContent(context, auth, firestore, showSnackBar)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor)),
          ),
        ],
      ),
    );
  }

  static Widget _buildSettingsSectionContent(BuildContext context, FirebaseAuth auth, FirebaseFirestore firestore, Function(String) showSnackBar) {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('App Manager Profile', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          StreamBuilder<DocumentSnapshot>(
            stream: firestore.collection('appManagers').doc(auth.currentUser?.uid).snapshots(),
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
                  _buildActivityItem('Attended Event: Tennis Club', 'Jan 15, 2025', context),
                  _buildActivityItem('Completed Task: Drama Club', 'Feb 10, 2025', context),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          Text('All App Managers', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          StreamBuilder<QuerySnapshot>(
            stream: firestore.collection('appManagers').snapshots(),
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
                    final currentUserId = auth.currentUser?.uid;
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
          Text('Add New App Manager', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          TextField(
            controller: nameController,
            decoration: InputDecoration(
              labelText: 'Name',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
            ),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: emailController,
            decoration: InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
            ),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: passwordController,
            decoration: InputDecoration(
              labelText: 'Password',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
            ),
            obscureText: true,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              final email = emailController.text.trim();
              final password = passwordController.text.trim();
              if (name.isNotEmpty && email.isNotEmpty && password.isNotEmpty) {
                try {
                  final userCredential = await auth.createUserWithEmailAndPassword(email: email, password: password);
                  await firestore.collection('appManagers').doc(userCredential.user?.uid).set({
                    'managerName': name,
                    'managerEmail': email,
                    'createdAt': FieldValue.serverTimestamp(),
                  });
                  showSnackBar('App Manager added successfully');
                  nameController.clear();
                  emailController.clear();
                  passwordController.clear();
                } catch (e) {
                  showSnackBar('Error adding App Manager: $e');
                }
              } else {
                showSnackBar('Please fill in all fields');
              }
            },
            child: Text('Add App Manager', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  static Widget _buildActivityItem(String activity, String date, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(activity, style: Theme.of(context).textTheme.bodyMedium),
          Text(date, style: Theme.of(context).textTheme.bodySmall!.copyWith(color: Colors.grey)),
        ],
      ),
    );
  }
}