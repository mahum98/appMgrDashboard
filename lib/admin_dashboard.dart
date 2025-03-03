import 'package:appmgr_dashboard/message.dart';
import 'package:appmgr_dashboard/reports_collection.dart';
import 'package:appmgr_dashboard/theme.dart';
import 'package:appmgr_dashboard/user.dart';
import 'package:appmgr_dashboard/user_page.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:appmgr_dashboard/event_details_page.dart';
import 'package:appmgr_dashboard/login_screen.dart';

// class AdminDashboard extends StatefulWidget {
//   const AdminDashboard({super.key});
//
//   @override
//   State<AdminDashboard> createState() => _AdminDashboardState();
// }
//
// class _AdminDashboardState extends State<AdminDashboard> with TickerProviderStateMixin {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   String? managerName;
//   int _selectedIndex = 0;
//   late TabController _tabController; // For Requests section
//   late TabController _eventsTabController; // For Events section
//
//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 3, vsync: this);
//     _eventsTabController = TabController(length: 2, vsync: this);
//     _loadManagerName();
//   }
//
//   @override
//   void dispose() {
//     _tabController.dispose();
//     _eventsTabController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _loadManagerName() async {
//     if (!mounted) return;
//     try {
//       final user = _auth.currentUser;
//       if (user != null) {
//         final managerDoc = await _firestore
//             .collection('appManagers')
//             .where('managerEmail', isEqualTo: user.email)
//             .limit(1)
//             .get();
//
//         if (managerDoc.docs.isNotEmpty && mounted) {
//           setState(() {
//             managerName = managerDoc.docs.first.data()['managerName'] as String?;
//           });
//         }
//       }
//     } catch (e) {
//       if (mounted) _showSnackBar('Error loading manager data: $e');
//     }
//   }

//   Future<void> _suspendUser(String userId, bool bool) async {
//     if (!mounted) return;
//     try {
//       await _firestore.collection('users').doc(userId).update({'isSuspended': true});
//       if (mounted) _showSnackBar('User suspended successfully');
//     } catch (e) {
//       if (mounted) _showSnackBar('Error suspending user: $e');
//     }
//   }
//
//   Future<void> _reactivateUser(String userId) async {
//     if (!mounted) return;
//     try {
//       await _firestore.collection('users').doc(userId).update({'isSuspended': false});
//       if (mounted) _showSnackBar('User reactivated successfully');
//     } catch (e) {
//       if (mounted) _showSnackBar('Error reactivating user: $e');
//     }
//   }
//
//   Future<void> _approveRequest(String requestId, String collection) async {
//     if (!mounted) return;
//     try {
//       await _firestore.collection(collection).doc(requestId).update({'status': 'activated'});
//       if (mounted) _showSnackBar('Request approved successfully');
//     } catch (e) {
//       if (mounted) _showSnackBar('Error approving request: $e');
//     }
//   }
//
//   Future<void> _approveClubCreationRequest(String requestId, String clubId) async {
//     if (!mounted) return;
//     try {
//       // Update the club's status in the clubs collection to 'activated'
//       await _firestore.collection('clubs').doc(clubId).update({'status': 'active'});
//
//       // Optionally, update or delete the request in clubCreationRequests
//       await _firestore.collection('clubCreationRequests').doc(requestId).update({'status': 'approved'});
//
//       if (mounted) _showSnackBar('Club creation request approved successfully');
//     } catch (e) {
//       if (mounted) _showSnackBar('Error approving club creation request: $e');
//     }
//   }
//
//   Future<void> _rejectClubCreationRequest(String requestId, String clubId) async {
//     if (!mounted) return;
//     try {
//       // Optionally, delete or update the request in clubCreationRequests
//       await _firestore.collection('clubCreationRequests').doc(requestId).update({'status': 'rejected'});
//
//       // You might want to delete or handle the club document differently (e.g., mark as inactive)
//       // For now, I'll leave it as-is, but you can add logic to remove or update the club if needed
//       if (mounted) _showSnackBar('Club creation request rejected successfully');
//     } catch (e) {
//       if (mounted) _showSnackBar('Error rejecting club creation request: $e');
//     }
//   }
//
//   Future<void> _issueWarning(String userId, String message) async {
//     if (!mounted) return;
//     try {
//       await _firestore.collection('notifications').add({
//         'notificationID': DateTime.now().millisecondsSinceEpoch.toString(),
//         'message': 'Warning: $message',
//         'senderID': _auth.currentUser?.uid ?? 'admin',
//         'receiverID': userId,
//         'timestamp': FieldValue.serverTimestamp(),
//         'type': 'warning',
//       });
//       if (mounted) _showSnackBar('Warning issued successfully');
//     } catch (e) {
//       if (mounted) _showSnackBar('Error issuing warning: $e');
//     }
//   }
//
//   Future<void> _activateClub(String clubId) async {
//     if (!mounted) return;
//     try {
//       await _firestore.collection('clubs').doc(clubId).update({'status': 'activated'});
//       if (mounted) _showSnackBar('Club activated successfully');
//     } catch (e) {
//       if (mounted) _showSnackBar('Error activating club: $e');
//     }
//   }
//
//   Future<void> _deactivateClub(String clubId) async {
//     if (!mounted) return;
//     try {
//       await _firestore.collection('clubs').doc(clubId).update({'status': 'deactivated'});
//       if (mounted) _showSnackBar('Club deactivated successfully');
//     } catch (e) {
//       if (mounted) _showSnackBar('Error deactivating club: $e');
//     }
//   }
//
//
//   Future<void> _resolveReport(String reportId, String status) async {
//     if (!mounted) return;
//     try {
//       await ReportsCollection().updateReport(
//         reportId: reportId,
//         status: status,
//         managerResponse: 'Report resolved by App Manager.',
//       );
//       if (mounted) _showSnackBar('Report resolved successfully');
//     } catch (e) {
//       if (mounted) _showSnackBar('Error resolving report: $e');
//     }
//   }
//
//   Future<void> _rejectReport(String reportId, String status) async {
//     if (!mounted) return;
//     try {
//       await ReportsCollection().updateReport(
//         reportId: reportId,
//         status: status,
//         managerResponse: 'Report rejected by App Manager.',
//       );
//       if (mounted) _showSnackBar('Report rejected successfully');
//     } catch (e) {
//       if (mounted) _showSnackBar('Error rejecting report: $e');
//     }
//   }
//   Future<void> _sendMessage(String userId, String message) async {
//     if (!mounted) return;
//     try {
//       final currentUserId = _auth.currentUser?.uid ?? 'admin';
//       final senderName = (await _firestore.collection('appManagers').doc(currentUserId).get()).data()?['managerName'] ?? 'Admin';
//
//       // Verify the sender is App Manager
//       final isAppManager = (await _firestore.collection('appManagers').doc(currentUserId).get()).exists;
//       if (!isAppManager) {
//         if (mounted) _showSnackBar('Only App Managers can send messages.');
//         return;
//       }
//
//       // Use auto-generated ids
//       final chatDocRef = _firestore.collection('chats').doc();
//       final chatId = chatDocRef.id;
//
//       // Check if the chat document exists for this participant pair using a single arrayContains
//       final existingChats = await _firestore
//           .collection('chats')
//           .where('participants', arrayContains: currentUserId)
//           .get();
//
//       DocumentReference finalChatDocRef = chatDocRef; // Default to new chat reference
//
//       // Look for an existing chat
//       bool chatExists = false;
//       for (var doc in existingChats.docs) {
//         final participants = (doc.data() as Map<String, dynamic>)['participants'] as List<dynamic>;
//         if (participants.contains(userId)) {
//           finalChatDocRef = _firestore.collection('chats').doc(doc.id);
//           chatExists = true;
//           break;
//         }
//       }
//
//       if (!chatExists) {
//         // Create a new chat
//         await chatDocRef.set({
//           'createdAt': FieldValue.serverTimestamp(),
//           'participants': [currentUserId, userId]..sort(),
//         });
//       }
//
//       final messageDocRef = finalChatDocRef.collection('messages').doc();
//       final textMessage = TextMessage(
//         msgId: messageDocRef.id,
//         senderId: currentUserId,
//         senderName: 'App Manager-$senderName',
//         text: message,
//         timestamp: DateTime.now(),
//       );
//
//       await messageDocRef.set(textMessage.toFirestore());
//
//       if (mounted) _showSnackBar('Message sent successfully');
//       _issueWarning(userId, 'Warning');
//     } catch (e) {
//       if (mounted) _showSnackBar('Error sending message: $e');
//     }
//   }
//   Future<void> _sendMessageToClubMembers(String clubId, String message) async {
//     if (!mounted) return;
//     try {
//       final membersSnapshot = await _firestore
//           .collection('clubs')
//           .doc(clubId)
//           .collection('clubMembers')
//           .get();
//
//       final senderName = (await _firestore.collection('appManagers').doc(_auth.currentUser?.uid).get()).data()?['managerName'] ?? 'Admin';
//       for (var memberDoc in membersSnapshot.docs) {
//         final userId = memberDoc.id;
//         final chatDocRef = _firestore.collection('chats').doc('user_$userId').collection('messages').doc();
//         await chatDocRef.set({
//           'senderID': _auth.currentUser?.uid ?? 'admin',
//           'senderName': senderName,
//           'text': message,
//           'timestamp': FieldValue.serverTimestamp(),
//         });
//       }
//       if (mounted) _showSnackBar('Messages sent to club members successfully');
//     } catch (e) {
//       if (mounted) _showSnackBar('Error sending messages: $e');
//     }
//   }
//
//   Future<void> _warnClubAdmins(String clubId, String warningMessage) async {
//     if (!mounted) return;
//     try {
//       final membersSnapshot = await _firestore
//           .collection('clubs')
//           .doc(clubId)
//           .collection('clubMembers')
//           .where('role', isEqualTo: 'admin')
//           .get();
//
//       for (var memberDoc in membersSnapshot.docs) {
//         final userId = memberDoc.id;
//         await _issueWarning(userId, warningMessage);
//       }
//       if (mounted) _showSnackBar('Warnings sent to club admins successfully');
//     } catch (e) {
//       if (mounted) _showSnackBar('Error sending warnings to club admins: $e');
//     }
//   }
//   void _showClubCreationDetailsDialog(BuildContext context, Map<String, dynamic> requestData, String requestId) {
//     if (!mounted) return;
//     final createdAt = requestData['createdAt'] is Timestamp
//         ? DateFormat('yyyy-MM-dd HH:mm').format((requestData['createdAt'] as Timestamp).toDate())
//         : requestData['createdAt']?.toString() ?? 'N/A';
//
//     showDialog(
//       context: context,
//       builder: (context) => Dialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         child: Container(
//           width: MediaQuery.of(context).size.width * 0.8,
//           padding: const EdgeInsets.all(20.0),
//           child: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   requestData['clubName'] ?? 'Club Creation Request',
//                   style: Theme.of(context).textTheme.headlineLarge,
//                 ),
//                 const SizedBox(height: 16),
//                 _buildDetailRow('Description', requestData['clubDescription'] ?? 'N/A'),
//                 _buildDetailRow('Purpose', requestData['clubPurpose'] ?? 'N/A'),
//                 FutureBuilder<DocumentSnapshot>(
//                   future: _firestore.collection('users').doc(requestData['clubCreatorId']).get(),
//                   builder: (context, snapshot) {
//                     if (snapshot.connectionState == ConnectionState.waiting) {
//                       return _buildDetailRow('Creator', 'Loading...');
//                     }
//                     if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
//                       return _buildDetailRow('Creator', '${requestData['clubCreatorId'] ?? 'N/A'} (Name not found)');
//                     }
//                     final userData = snapshot.data!.data() as Map<String, dynamic>;
//                     final creatorName = userData['username'] ?? 'Unnamed User';
//                     return _buildDetailRow('Creator', '$creatorName (ID: ${requestData['clubCreatorId']})');
//                   },
//                 ),
//                 _buildDetailRow('Club ID', requestData['clubID'] ?? 'N/A'),
//                 _buildDetailRow('Public', requestData['isPublic'] == true ? 'Yes' : 'No'),
//                 _buildDetailRow('Created At', createdAt),
//                 _buildDetailRow('Status', requestData['status'] ?? 'N/A'),
//                 const SizedBox(height: 20),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     ElevatedButton(
//                       onPressed: () => _showMessageToCreatorDialog(context, requestData['clubCreatorId']),
//                       style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentColor),
//                       child: Text(
//                         'Send Message',
//                         style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     TextButton(
//                       onPressed: () => Navigator.pop(context),
//                       child: Text(
//                         'Cancel',
//                         style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor),
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     ElevatedButton(
//                       onPressed: () {
//                         _approveClubCreationRequest(requestId, requestData['clubID']);
//                         Navigator.pop(context);
//                       },
//                       style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
//                       child: Text(
//                         'Approve',
//                         style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     ElevatedButton(
//                       onPressed: () {
//                         _rejectClubCreationRequest(requestId, requestData['clubID']);
//                         Navigator.pop(context);
//                       },
//                       style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//                       child: Text(
//                         'Reject',
//                         style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
// // New method to show message dialog for the club creator
//   void _showMessageToCreatorDialog(BuildContext context, String creatorId) {
//     if (!mounted) return;
//     final messageController = TextEditingController();
//
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text(
//           'Send Message to Creator',
//           style: Theme.of(context).textTheme.headlineMedium,
//         ),
//         content: TextField(
//           controller: messageController,
//           decoration: InputDecoration(
//             labelText: 'Message',
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             hintText: 'Enter your message here',
//             labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
//           ),
//           maxLines: 3,
//           style: Theme.of(context).textTheme.bodyMedium,
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text(
//               'Cancel',
//               style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor),
//             ),
//           ),
//           TextButton(
//             onPressed: () {
//               final message = messageController.text.trim();
//               if (message.isNotEmpty && mounted) {
//                 _sendMessage(creatorId, message);
//                 Navigator.pop(context);
//               } else if (mounted) {
//                 _showSnackBar('Message cannot be empty');
//               }
//             },
//             child: Text(
//               'Send',
//               style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _showSnackBar(String message) {
//     if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             message,
//             style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
//           ),
//           backgroundColor: AppTheme.primaryColor,
//           behavior: SnackBarBehavior.floating,
//           margin: const EdgeInsets.all(16),
//         ),
//       );
//     }
//   }
//
//   Future<void> _showConfirmationDialog({required String title, required String content, required VoidCallback onConfirm,}) async {
//     if (!mounted) return;
//     return showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text(title, style: Theme.of(context).textTheme.headlineMedium),
//         content: Text(content, style: Theme.of(context).textTheme.bodyMedium),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Cancel', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor)),
//           ),
//           TextButton(
//             onPressed: () {
//               onConfirm();
//               Navigator.pop(context);
//             },
//             child: Text('Confirm', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor)),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _showMessageDialog(BuildContext context, String userId) {
//     if (!mounted) return;
//     final messageController = TextEditingController();
//
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Send Message', style: Theme.of(context).textTheme.headlineMedium),
//         content: TextField(
//           controller: messageController,
//           decoration: InputDecoration(
//             labelText: 'Message',
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             hintText: 'Enter your message here',
//             labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
//           ),
//           maxLines: 3,
//           style: Theme.of(context).textTheme.bodyMedium,
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Cancel', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor)),
//           ),
//           TextButton(
//             onPressed: () {
//               final message = messageController.text.trim();
//               if (message.isNotEmpty && mounted) {
//                 _sendMessage(userId, message);
//                 Navigator.pop(context);
//               } else if (mounted) {
//                 _showSnackBar('Message cannot be empty');
//               }
//             },
//             child: Text('Send', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor)),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _showWarningDialog(BuildContext context, String clubId) {
//     if (!mounted) return;
//     final warningController = TextEditingController();
//
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Send Warning to Club Admins', style: Theme.of(context).textTheme.headlineMedium),
//         content: TextField(
//           controller: warningController,
//           decoration: InputDecoration(
//             labelText: 'Warning Message',
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             hintText: 'Enter your warning here',
//             labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
//           ),
//           maxLines: 3,
//           style: Theme.of(context).textTheme.bodyMedium,
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Cancel', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor)),
//           ),
//           TextButton(
//             onPressed: () {
//               final warning = warningController.text.trim();
//               if (warning.isNotEmpty && mounted) {
//                 _warnClubAdmins(clubId, warning);
//                 Navigator.pop(context);
//               } else if (mounted) {
//                 _showSnackBar('Warning cannot be empty');
//               }
//             },
//             child: Text('Send', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor)),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _showMessageToClubMembersDialog(BuildContext context, String clubId) {
//     if (!mounted) return;
//     final messageController = TextEditingController();
//
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Send Message to Club Members', style: Theme.of(context).textTheme.headlineMedium),
//         content: TextField(
//           controller: messageController,
//           decoration: InputDecoration(
//             labelText: 'Message',
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             hintText: 'Enter your message here',
//             labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
//           ),
//           maxLines: 3,
//           style: Theme.of(context).textTheme.bodyMedium,
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Cancel', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor)),
//           ),
//           TextButton(
//             onPressed: () {
//               final message = messageController.text.trim();
//               if (message.isNotEmpty && mounted) {
//                 _sendMessageToClubMembers(clubId, message);
//                 Navigator.pop(context);
//               } else if (mounted) {
//                 _showSnackBar('Message cannot be empty');
//               }
//             },
//             child: Text('Send', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor)),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _showClubMembersDialog(BuildContext context, String clubId) {
//     if (!mounted) return;
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Club Members', style: Theme.of(context).textTheme.headlineMedium),
//         content: FutureBuilder<QuerySnapshot>(
//           future: _firestore
//               .collection('clubs')
//               .doc(clubId)
//               .collection('clubMembers')
//               .get(),
//           builder: (context, snapshot) {
//             if (snapshot.hasError) {
//               return Text('Error loading members', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red));
//             }
//             if (!snapshot.hasData) {
//               return const Center(child: CircularProgressIndicator());
//             }
//
//             final members = snapshot.data!.docs;
//             if (members.isEmpty) {
//               return Text(
//                 'No members found',
//                 style: Theme.of(context).textTheme.bodyMedium,
//               );
//             }
//
//             return SingleChildScrollView(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: members.map((member) {
//                   final data = member.data() as Map<String, dynamic>;
//                   final userId = member.id;
//                   return FutureBuilder<DocumentSnapshot>(
//                     future: _firestore.collection('users').doc(userId).get(),
//                     builder: (context, userSnapshot) {
//                       if (userSnapshot.connectionState == ConnectionState.waiting) {
//                         return ListTile(
//                           title: Text('Loading...', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.black54)),
//                         );
//                       }
//                       if (userSnapshot.hasError || !userSnapshot.hasData || !userSnapshot.data!.exists) {
//                         return ListTile(
//                           title: Text('User not found (ID: $userId)', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red)),
//                         );
//                       }
//                       final userData = userSnapshot.data!.data() as Map<String, dynamic>;
//                       final username = userData['username'] ?? 'Unnamed User';
//                       final role = data['role'] ?? 'member';
//                       return ListTile(
//                         title: Text(username, style: Theme.of(context).textTheme.bodyMedium),
//                         subtitle: Text('Role: $role', style: Theme.of(context).textTheme.bodySmall),
//                       );
//                     },
//                   );
//                 }).toList(),
//               ),
//             );
//           },
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Close', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor)),
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (!mounted) return Container(); // Safety check for unmounted state
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('University Hub Admin - ${managerName ?? 'Loading...'}',
//             style: Theme.of(context).textTheme.headlineMedium?.copyWith(
//           color: Colors.white, // Explicitly set text color to white
//         ),
//         ),
//         backgroundColor: AppTheme.primaryColor,
//         foregroundColor: Colors.white,
//         elevation: 4,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.settings),
//             tooltip: 'Settings',
//             onPressed: () => _buildSettingsSection(),
//           ),
//           IconButton(
//             icon: const Icon(Icons.logout),
//             tooltip: 'Logout',
//             onPressed: () => _showConfirmationDialog(
//               title: 'Confirm Logout',
//               content: 'Are you sure you want to log out?',
//               onConfirm: () async {
//                 if (mounted) {
//                   await _auth.signOut();
//                   if (mounted) {
//                     Navigator.pushReplacement(
//                       context,
//                       MaterialPageRoute(builder: (context) => LoginScreen()),
//                     );
//                   }
//                 }
//               },
//             ),
//           ),
//
//
//     ],
//       ),
//       body: Row(
//         children: [
//           SizedBox(
//             width: MediaQuery.of(context).size.width > 600 ? 250 : 100,
//             child: _buildNavigationMenu(),
//           ),
//           Expanded(
//             child: _buildContent(_selectedIndex),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildNavigationMenu() {
//     return Container(
//       color: AppTheme.surfaceColor,
//       child: ListView(
//         children: [
//           _buildNavItem(Icons.home, 'Home', 0),
//           _buildNavItem(Icons.people, 'Users', 1),
//           _buildNavItem(Icons.calendar_today, 'Calendar', 2),
//           _buildNavItem(Icons.request_page, 'Requests', 3),
//           _buildNavItem(Icons.event, 'Events', 4),
//           _buildNavItem(Icons.report, 'Reports', 5),
//           _buildNavItem(Icons.group, 'Clubs', 6),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildNavItem(IconData icon, String title, int index) {
//     return ListTile(
//       leading: Icon(icon, color: AppTheme.primaryColor),
//       title: Text(
//         title,
//         style: Theme.of(context).textTheme.bodyMedium,
//       ),
//       selected: _selectedIndex == index,
//       selectedTileColor: AppTheme.primaryColor.withOpacity(0.1),
//       onTap: () {
//         if (mounted) {
//           setState(() {
//             _selectedIndex = index;
//           });
//         }
//       },
//     );
//   }
//
//   Widget _buildContent(int index) {
//     if (!mounted) return Container();
//     switch (index) {
//       case 0:
//         return _buildHomeSection();
//       case 1:
//         return _buildUsersSection();
//       case 2:
//         return _buildCalendarSection();
//       case 3:
//         return _buildRequestsSection();
//       case 4:
//         return _buildEventsSection();
//       case 5:
//         return _buildReportsSection();
//       case 6:
//         return _buildClubsSection();
//       default:
//         return const Center(child: Text('Select a section'));
//     }
//   }
//
//   Widget _buildHomeSection() {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Hello, ${managerName ?? 'App Manager'}',
//             style: Theme.of(context).textTheme.headlineLarge,
//           ),
//           const SizedBox(height: 20),
//           Text(
//             'Welcome to the University Hub Admin Panel',
//             style: Theme.of(context).textTheme.bodyLarge,
//           ),
//           const SizedBox(height: 10),
//           Text(
//             'Manage users, calendar, requests, events, and reports from the menu.',
//             style: Theme.of(context).textTheme.bodySmall,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildUsersSection() {
//     return StreamBuilder<QuerySnapshot>(
//       stream: _firestore.collection('users').snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.hasError) {
//           return Text(
//             'Error loading users',
//             style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red),
//           );
//         }
//         if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
//
//         final users = snapshot.data!.docs;
//         return SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           child: DataTable(
//             columns: [
//               DataColumn(
//                 label: Text(
//                   'User ID',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   'Username',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   'Email',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   'Status',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   'Reports',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   'Actions',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//             ],
//             rows: users.map((user) {
//               final data = user.data() as Map<String, dynamic>;
//               final userId = user.id;
//               final username = data['username'] ?? 'N/A';
//               final email = data['email'] ?? 'N/A';
//               final isSuspended = data['isSuspended'] ?? false;
//               final status = isSuspended ? 'Suspended' : 'Active';
//
//               return DataRow(
//                 cells: [
//                   DataCell(
//                     Text(
//                       userId,
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                   ),
//                   DataCell(
//                     Text(
//                       username,
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                   ),
//                   DataCell(
//                     Text(
//                       email,
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                   ),
//                   DataCell(
//                     Text(
//                       status,
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                   ),
//                   DataCell(
//                     FutureBuilder<QuerySnapshot>(
//                       future: ReportsCollection().getUserReportsAsStream(userId).first, // Fetch first batch of reports
//                       builder: (context, reportSnapshot) {
//                         if (!reportSnapshot.hasData) {
//                           return Text('Loading...', style: Theme.of(context).textTheme.bodyMedium);
//                         }
//                         final reports = reportSnapshot.data!.docs;
//                         final reportCount = reports.length;
//                         return Text(
//                           '$reportCount Report${reportCount == 1 ? '' : 's'}',
//                           style: Theme.of(context).textTheme.bodyMedium,
//                         );
//                       },
//                     ),
//                   ),
//                   DataCell(
//                     Row(
//                       children: [
//                         ElevatedButton(
//                           onPressed: () => _suspendUser(userId, !isSuspended),
//                           style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
//                           child: Text(
//                             isSuspended ? 'Reactivate' : 'Suspend',
//                             style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         ElevatedButton(
//                           onPressed: () => _viewUserDetails(userId),
//                           style: ElevatedButton.styleFrom(backgroundColor: AppTheme.secondaryColor),
//                           child: Text(
//                             'View Details',
//                             style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               );
//             }).toList(),
//           ),
//         );
//       },
//     );
//   }
//   Future<void> _viewUserDetails(String userId) async {
//     if (!mounted) return;
//     try {
//       final userDoc = await _firestore.collection('users').doc(userId).get();
//       if (!userDoc.exists) {
//         if (mounted) _showSnackBar('User not found');
//         return;
//       }
//
//       final userData = userDoc.data() as Map<String, dynamic>;
//       final username = userData['username'] ?? 'Unknown User';
//       final email = userData['email'] ?? 'No Email';
//       final isSuspended = userData['isSuspended'] ?? false;
//       final profilePicture = userData['profilePicture'] ?? '';
//
//       showDialog(
//         context: context,
//         builder: (context) => AlertDialog(
//           title: Text('User Details - $username', style: Theme.of(context).textTheme.headlineMedium),
//           content: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 CircleAvatar(
//                   radius: 50,
//                   backgroundImage: profilePicture.isNotEmpty ? AssetImage(profilePicture) : null,
//                   child: profilePicture.isEmpty ? Icon(Icons.person, size: 50) : null,
//                 ),
//                 SizedBox(height: 16),
//                 Text('User ID: $userId', style: Theme.of(context).textTheme.bodyMedium),
//                 Text('Username: $username', style: Theme.of(context).textTheme.bodyMedium),
//                 Text('Email: $email', style: Theme.of(context).textTheme.bodyMedium),
//                 Text('Status: ${isSuspended ? 'Suspended' : 'Active'}', style: Theme.of(context).textTheme.bodyMedium),
//                 SizedBox(height: 16),
//
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text('Close', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor)),
//             ),
//           ],
//         ),
//       );
//     } catch (e) {
//       if (mounted) _showSnackBar('Error viewing user details: $e');
//     }
//
//   }
//
//   Widget _buildCalendarSection() {
//     final calendarController = TextEditingController();
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Update Semester Calendar',
//             style: Theme.of(context).textTheme.headlineMedium,
//           ),
//           const SizedBox(height: 16),
//           TextField(
//             controller: calendarController,
//             decoration: InputDecoration(
//               labelText: 'Calendar Data (JSON format)',
//               border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//               hintText: 'e.g., {"eventDate": "2025-03-01", "eventName": "Midterms"}',
//               labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
//             ),
//             maxLines: 5,
//             style: Theme.of(context).textTheme.bodyMedium,
//           ),
//           const SizedBox(height: 16),
//           ElevatedButton(
//             onPressed: () async {
//               if (!mounted) return;
//               if (calendarController.text.isNotEmpty) {
//                 try {
//                   final calendarData = {
//                     'data': calendarController.text,
//                     'updatedBy': _auth.currentUser?.email,
//                     'timestamp': FieldValue.serverTimestamp(),
//                   };
//                   await _firestore.collection('UniversityCalendar').add(calendarData);
//                   if (mounted) {
//                     calendarController.clear();
//                     _showSnackBar('Calendar updated successfully');
//                   }
//                 } catch (e) {
//                   if (mounted) _showSnackBar('Error updating calendar: $e');
//                 }
//               }
//             },
//             child: Text('Upload Calendar', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white)),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildRequestsSection() {
//     return Column(
//       children: [
//         TabBar(
//           controller: _tabController,
//           tabs: const [
//             Tab(text: 'Club Requests'),
//             Tab(text: 'User Requests'),
//           ],
//           labelColor: AppTheme.primaryColor,
//           unselectedLabelColor: Colors.grey[600],
//           indicatorColor: AppTheme.primaryColor,
//         ),
//         SizedBox(
//           height: MediaQuery.of(context).size.height - 200,
//           child: TabBarView(
//             controller: _tabController,
//             children: [
//               _buildClubRequests(),
//               _buildUserRequests(),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildClubRequests() {
//     return StreamBuilder<QuerySnapshot>(
//       stream: _firestore.collection('clubCreationRequests').where('status', isEqualTo: 'pending').snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.hasError) {
//           return Text(
//             'Error loading club creation requests',
//             style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red),
//           );
//         }
//         if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
//
//         final requests = snapshot.data!.docs;
//         return SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           child: DataTable(
//             columns: [
//               DataColumn(
//                 label: Text(
//                   'Club Name',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   'Creator',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   'Actions',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//             ],
//             rows: requests.map((request) {
//               final data = request.data() as Map<String, dynamic>;
//               return DataRow(
//                 onSelectChanged: (_) {
//                   if (mounted) _showClubCreationDetailsDialog(context, data, request.id);
//                 },
//                 cells: [
//                   DataCell(
//                     Text(
//                       data['clubName'] ?? 'N/A',
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                   ),
//                   DataCell(
//                     FutureBuilder<DocumentSnapshot>(
//                       future: _firestore.collection('users').doc(data['clubCreatorId']).get(),
//                       builder: (context, snapshot) {
//                         if (snapshot.connectionState == ConnectionState.waiting) {
//                           return Text(
//                             'Loading...',
//                             style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.black54),
//                           );
//                         }
//                         if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
//                           return Text(
//                             data['clubCreatorId'] ?? 'N/A',
//                             style: Theme.of(context).textTheme.bodyMedium,
//                           );
//                         }
//                         final userData = snapshot.data!.data() as Map<String, dynamic>;
//                         final creatorName = userData['username'] ?? 'Unnamed User';
//                         return Text(
//                           creatorName,
//                           style: Theme.of(context).textTheme.bodyMedium,
//                         );
//                       },
//                     ),
//                   ),
//                   DataCell(
//                     Row(
//                       children: [
//                         ElevatedButton(
//                           onPressed: () => _approveClubCreationRequest(request.id, data['clubID']),
//                           style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
//                           child: Text(
//                             'Approve',
//                             style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         ElevatedButton(
//                           onPressed: () => _rejectClubCreationRequest(request.id, data['clubID']),
//                           style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//                           child: Text(
//                             'Reject',
//                             style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               );
//             }).toList(),
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildUserRequests() {
//     return StreamBuilder<QuerySnapshot>(
//       stream: _firestore.collection('Users').where('approved', isEqualTo: false).snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.hasError) {
//           return Text('Error loading user requests', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red));
//         }
//         if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
//
//         final requests = snapshot.data!.docs;
//         return SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           child: DataTable(
//             columns: [
//               DataColumn(
//                 label: Text(
//                   'Username',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   'Email',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   'Actions',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//             ],
//             rows: requests.map((request) {
//               final data = request.data() as Map<String, dynamic>;
//               return DataRow(cells: [
//                 DataCell(
//                   Text(
//                     data['username'] ?? 'N/A',
//                     style: Theme.of(context).textTheme.bodyMedium,
//                   ),
//                 ),
//                 DataCell(
//                   Text(
//                     data['email'] ?? 'N/A',
//                     style: Theme.of(context).textTheme.bodyMedium,
//                   ),
//                 ),
//                 DataCell(
//                   ElevatedButton(
//                     onPressed: () => _approveRequest(request.id, 'Users'),
//                     style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
//                     child: Text('Approve', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white)),
//                   ),
//                 ),
//               ]);
//             }).toList(),
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildEventsSection() {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Events Management',
//             style: Theme.of(context).textTheme.headlineMedium,
//           ),
//           const SizedBox(height: 16),
//           TabBar(
//             controller: _eventsTabController,
//             tabs: [
//               Tab(text: 'Upcoming Events', ),
//               Tab(text: 'Past Events',),
//             ],
//             labelColor: AppTheme.primaryColor,
//             unselectedLabelColor: Colors.grey[600],
//             indicatorColor: AppTheme.primaryColor,
//           ),
//           SizedBox(
//             height: MediaQuery.of(context).size.height - 200,
//             child: TabBarView(
//               controller: _eventsTabController,
//               children: [
//                 _buildUpcomingEvents(),
//                 _buildPastEvents(),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildUpcomingEvents() {
//     return StreamBuilder<QuerySnapshot>(
//       stream: _firestore.collection('events').where('happened', isEqualTo: false).snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.hasError) {
//           return Text(
//             'Error loading upcoming events: ${snapshot.error}',
//             style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red),
//           );
//         }
//         if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
//
//         final events = snapshot.data!.docs;
//         print('Upcoming events count: ${events.length}');
//         if (events.isEmpty) {
//           return Center(
//             child: Text(
//               'No upcoming events found',
//               style: Theme.of(context).textTheme.bodySmall,
//             ),
//           );
//         }
//
//         return SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           child: DataTable(
//             columns: [
//               DataColumn(
//                 label: Text(
//                   'Event Name',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   'Date',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   'Club',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//             ],
//             rows: events.map((event) {
//               final data = event.data() as Map<String, dynamic>;
//               final eventDate = data['eventDate'] is Timestamp
//                   ? DateFormat('yyyy-MM-dd').format((data['eventDate'] as Timestamp).toDate())
//                   : data['eventDate']?.toString() ?? 'N/A';
//               return DataRow(
//                 onSelectChanged: (_) {
//                   if (mounted) {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => EventDetailsPage(eventData: data, eventId: event.id),
//                       ),
//                     );
//                   }
//                 },
//                 cells: [
//                   DataCell(
//                     Text(
//                       data['eventName']?.toString() ?? 'N/A',
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                   ),
//                   DataCell(
//                     Text(
//                       eventDate,
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                   ),
//                   DataCell(
//                     FutureBuilder<DocumentSnapshot>(
//                       future: _firestore.collection('clubs').doc(data['clubID']).get(),
//                       builder: (context, snapshot) {
//                         if (snapshot.connectionState == ConnectionState.waiting) {
//                           return Text(
//                             'Loading...',
//                             style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.black54),
//                           );
//                         }
//                         if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
//                           return Text(
//                             data['clubID'] ?? 'N/A',
//                             style: Theme.of(context).textTheme.bodyMedium,
//                           );
//                         }
//                         final clubData = snapshot.data!.data() as Map<String, dynamic>;
//                         final clubName = clubData['clubName'] ?? 'Unnamed Club';
//                         return Text(
//                           clubName,
//                           style: Theme.of(context).textTheme.bodyMedium,
//                         );
//                       },
//                     ),
//                   ),
//                 ],
//               );
//             }).toList(),
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildPastEvents() {
//     return StreamBuilder<QuerySnapshot>(
//       stream: _firestore.collection('events').where('happened', isEqualTo: true).snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.hasError) {
//           return Text(
//             'Error loading past events: ${snapshot.error}',
//             style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red),
//           );
//         }
//         if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
//
//         final events = snapshot.data!.docs;
//         print('Past events count: ${events.length}');
//         if (events.isEmpty) {
//           return Center(
//             child: Text(
//               'No past events found',
//               style: Theme.of(context).textTheme.bodySmall,
//             ),
//           );
//         }
//
//         return SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           child: DataTable(
//             columns: [
//               DataColumn(
//                 label: Text(
//                   'Event Name',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   'Date',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   'Club',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//             ],
//             rows: events.map((event) {
//               final data = event.data() as Map<String, dynamic>;
//               final eventDate = data['eventDate'] is Timestamp
//                   ? DateFormat('yyyy-MM-dd').format((data['eventDate'] as Timestamp).toDate())
//                   : data['eventDate']?.toString() ?? 'N/A';
//               return DataRow(
//                 onSelectChanged: (_) {
//                   if (mounted) {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => EventDetailsPage(eventData: data, eventId: event.id),
//                       ),
//                     );
//                   }
//                 },
//                 cells: [
//                   DataCell(
//                     Text(
//                       data['eventName']?.toString() ?? 'N/A',
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                   ),
//                   DataCell(
//                     Text(
//                       eventDate,
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                   ),
//                   DataCell(
//                     FutureBuilder<DocumentSnapshot>(
//                       future: _firestore.collection('clubs').doc(data['clubID']).get(),
//                       builder: (context, snapshot) {
//                         if (snapshot.connectionState == ConnectionState.waiting) {
//                           return Text(
//                             'Loading...',
//                             style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.black54),
//                           );
//                         }
//                         if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
//                           return Text(
//                             data['clubID'] ?? 'N/A',
//                             style: Theme.of(context).textTheme.bodyMedium,
//                           );
//                         }
//                         final clubData = snapshot.data!.data() as Map<String, dynamic>;
//                         final clubName = clubData['clubName'] ?? 'Unnamed Club';
//                         return Text(
//                           clubName,
//                           style: Theme.of(context).textTheme.bodyMedium,
//                         );
//                       },
//                     ),
//                   ),
//                 ],
//               );
//             }).toList(),
//           ),
//         );
//       },
//     );
//   }
//
//   void _showEventDetailsDialog(Map<String, dynamic> eventData, String eventId) {
//     if (!mounted) return;
//     final eventDate = eventData['eventDate'] is Timestamp
//         ? DateFormat('yyyy-MM-dd').format((eventData['eventDate'] as Timestamp).toDate())
//         : eventData['eventDate']?.toString() ?? 'N/A';
//     final startTime = eventData['startTime'] is Timestamp
//         ? DateFormat('HH:mm').format((eventData['startTime'] as Timestamp).toDate())
//         : eventData['eventTime']?.toString() ?? 'N/A'; // Fallback to eventTime if startTime is missing
//     final endTime = eventData['endTime'] is Timestamp
//         ? DateFormat('HH:mm').format((eventData['endTime'] as Timestamp).toDate())
//         : eventData['eventTime']?.toString() ?? 'N/A'; // Fallback to eventTime if endTime is missing
//     final postedAt = eventData['postedAt'] is Timestamp
//         ? DateFormat('yyyy-MM-dd HH:mm').format((eventData['postedAt'] as Timestamp).toDate())
//         : eventData['postedAt']?.toString() ?? 'N/A';
//
//     showDialog(
//       context: context,
//       builder: (context) => Dialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         child: Container(
//           width: MediaQuery.of(context).size.width * 0.8,
//           padding: const EdgeInsets.all(20.0),
//           child: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   eventData['eventName'] ?? 'Event Details',
//                   style: Theme.of(context).textTheme.headlineLarge,
//                 ),
//                 const SizedBox(height: 16),
//                 if (eventData['eventImgUrl'] != null && eventData['eventImgUrl'].isNotEmpty)
//                   ClipRRect(
//                     borderRadius: BorderRadius.circular(8),
//                     child: Image.network(
//                       eventData['eventImgUrl'],
//                       height: 200,
//                       width: double.infinity,
//                       fit: BoxFit.cover,
//                       errorBuilder: (context, error, stackTrace) => Container(
//                         height: 200,
//                         color: AppTheme.surfaceColor,
//                         child: Center(
//                           child: Text(
//                             'Image unavailable',
//                             style: Theme.of(context).textTheme.bodySmall!.copyWith(color: Colors.grey),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 const SizedBox(height: 16),
//                 _buildDetailRow('Date', eventDate),
//                 _buildDetailRow('Start Time', startTime),
//                 _buildDetailRow('End Time', endTime),
//                 _buildDetailRow('Location', eventData['location'] ?? 'N/A'),
//                 _buildDetailRow('Type', eventData['eventType'] ?? 'N/A'),
//                 FutureBuilder<DocumentSnapshot>(
//                   future: _firestore.collection('clubs').doc(eventData['clubID']).get(),
//                   builder: (context, snapshot) {
//                     if (snapshot.connectionState == ConnectionState.waiting) {
//                       return _buildDetailRow('Club', 'Loading...');
//                     }
//                     if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
//                       return _buildDetailRow('Club', '${eventData['clubID'] ?? 'N/A'} (Name not found)');
//                     }
//                     final clubData = snapshot.data!.data() as Map<String, dynamic>;
//                     final clubName = clubData['clubName'] ?? 'Unnamed Club';
//                     return _buildDetailRow('Club', '$clubName (ID: ${eventData['clubID']})');
//                   },
//                 ),
//                 FutureBuilder<DocumentSnapshot>(
//                   future: _firestore.collection('users').doc(eventData['postedBy']).get(),
//                   builder: (context, snapshot) {
//                     if (snapshot.connectionState == ConnectionState.waiting) {
//                       return _buildDetailRow('Organizer', 'Loading...');
//                     }
//                     if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
//                       return _buildDetailRow('Organizer', '${eventData['postedBy'] ?? 'N/A'} (Name not found)');
//                     }
//                     final userData = snapshot.data!.data() as Map<String, dynamic>;
//                     final organizerName = userData['username'] ?? 'Unnamed User';
//                     return _buildDetailRow('Organizer', '$organizerName (ID: ${eventData['postedBy']})');
//                   },
//                 ),
//                 _buildDetailRow('Posted At', postedAt),
//                 _buildDetailRow('Public', eventData['isPublic'] == true ? 'Yes' : 'No'),
//                 _buildDetailRow('All Day', eventData['isAllDay'] == true ? 'Yes' : 'No'),
//                 _buildDetailRow('Registration Limit', eventData['registrationLimit']?.toString() ?? 'N/A'),
//                 _buildDetailRow('Link', eventData['link']?.isEmpty ?? true ? 'N/A' : eventData['link']),
//                 const Divider(height: 24, color: AppTheme.secondaryColor),
//                 Text(
//                   'Description',
//                   style: Theme.of(context).textTheme.headlineSmall,
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   eventData['description'] ?? 'No description',
//                   style: Theme.of(context).textTheme.bodyMedium,
//                 ),
//                 const SizedBox(height: 16),
//                 _buildDetailRow('Status', eventData['happened'] == true ? 'Occurred' : 'Upcoming'),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildReportsSection() {
//     return StreamBuilder<QuerySnapshot>(
//       stream: ReportsCollection().getAllReportsAsStream(),
//       builder: (context, snapshot) {
//         if (snapshot.hasError) {
//           return Text(
//             'Error loading reports',
//             style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red),
//           );
//         }
//         if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
//
//         final reports = snapshot.data!.docs;
//         return SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           child: DataTable(
//             columns: [
//                             DataColumn(
//                 label: Text(
//                   'Reporter Name',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   'Target Name',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   'Target Type',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   'Description',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   'Timestamp',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   'Status',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//               DataColumn(
//                 label: Text(
//                   'Actions',
//                   style: Theme.of(context).textTheme.headlineMedium,
//                 ),
//               ),
//             ],
//             rows: reports.map((report) {
//               final data = report.data() as Map<String, dynamic>;
//               final timestamp = (data['timestamp'] as Timestamp).toDate();
//               final status = data['status'] ?? 'pending';
//
//               return DataRow(
//                 cells: [
//                   DataCell(
//                     Text(
//                       data['reporterId'] ?? 'N/A',
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                   ),
//                   DataCell(
//                     Text(
//                       data['reporterName'] ?? 'N/A',
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                   ),
//                   DataCell(
//                     Text(
//                       data['targetName'] ?? 'N/A',
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                   ),
//                   DataCell(
//                     Text(
//                       data['targetType'] ?? 'N/A',
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                   ),
//                   DataCell(
//                     Text(
//                       data['description'] ?? 'N/A',
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                   ),
//                   DataCell(
//                     Text(
//                       DateFormat('yyyy-MM-dd HH:mm').format(timestamp),
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                   ),
//                   DataCell(
//                     Text(
//                       status,
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                   ),
//                   DataCell(
//                     Row(
//                       children: [
//                         ElevatedButton(
//                           onPressed: () => _resolveReport(report.id, 'resolved'),
//                           style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
//                           child: Text(
//                             'Resolve',
//                             style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         ElevatedButton(
//                           onPressed: () => _rejectReport(report.id, 'rejected'),
//                           style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//                           child: Text(
//                             'Reject',
//                             style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               );
//             }).toList(),
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildClubsSection() {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Clubs Management',
//             style: Theme.of(context).textTheme.headlineMedium,
//           ),
//           const SizedBox(height: 16),
//           StreamBuilder<QuerySnapshot>(
//             stream: _firestore.collection('clubs').snapshots(),
//             builder: (context, snapshot) {
//               if (snapshot.hasError) {
//                 return Text('Error loading clubs', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red));
//               }
//               if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
//
//               final clubs = snapshot.data!.docs;
//               return SingleChildScrollView(
//                 scrollDirection: Axis.horizontal,
//                 child: DataTable(
//                   columns: [
//                     DataColumn(
//                       label: Text(
//                         'Club Name',
//                         style: Theme.of(context).textTheme.headlineMedium,
//                       ),
//                     ),
//                     DataColumn(
//                       label: Text(
//                         'Members',
//                         style: Theme.of(context).textTheme.headlineMedium,
//                       ),
//                     ),
//                     DataColumn(
//                       label: Text(
//                         'Description',
//                         style: Theme.of(context).textTheme.headlineMedium,
//                       ),
//                     ),
//                     DataColumn(
//                       label: Text(
//                         'Status',
//                         style: Theme.of(context).textTheme.headlineMedium,
//                       ),
//                     ),
//                     DataColumn(
//                       label: Text(
//                         'Actions',
//                         style: Theme.of(context).textTheme.headlineMedium,
//                       ),
//                     ),
//                   ],
//                   rows: clubs.map((club) {
//                     final data = club.data() as Map<String, dynamic>;
//                     final status = data['status'] as String? ?? 'pending'; // Default to 'pending' if null
//                     return DataRow(cells: [
//                       DataCell(
//                         Text(
//                           data['clubName'] ?? 'N/A',
//                           style: Theme.of(context).textTheme.bodyMedium,
//                         ),
//                       ),
//                       DataCell(
//                         Text(
//                           (data['memberCount'] ?? 0).toString(),
//                           style: Theme.of(context).textTheme.bodyMedium,
//                         ),
//                       ),
//                       DataCell(
//                         Text(
//                           data['description'] ?? 'N/A',
//                           style: Theme.of(context).textTheme.bodyMedium,
//                         ),
//                       ),
//                       DataCell(
//                         Text(
//                           status,
//                           style: Theme.of(context).textTheme.bodyMedium,
//                         ),
//                       ),
//                       DataCell(
//                         Row(
//                           children: [
//                             if (status == 'pending')
//                               ElevatedButton(
//                                 onPressed: () => _activateClub(club.id),
//                                 style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
//                                 child: Text(
//                                   'Activate',
//                                   style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
//                                 ),
//                               )
//                             else if (status == 'active')
//                               ElevatedButton(
//                                 onPressed: () => _deactivateClub(club.id),
//                                 style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//                                 child: Text(
//                                   'Deactivate',
//                                   style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
//                                 ),
//                               ),
//                             if (status != 'deactivated') ...[
//                               const SizedBox(width: 8),
//                               ElevatedButton(
//                                 onPressed: () => _showClubMembersDialog(context, club.id),
//                                 style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentColor),
//                                 child: Text(
//                                   'View Members',
//                                   style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
//                                 ),
//                               ),
//                               const SizedBox(width: 8),
//                               ElevatedButton(
//                                 onPressed: () => _showWarningDialog(context, club.id),
//                                 style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
//                                 child: Text(
//                                   'Send Warning',
//                                   style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
//                                 ),
//                               ),
//                               const SizedBox(width: 8),
//                               ElevatedButton(
//                                 onPressed: () => _showMessageToClubMembersDialog(context, club.id),
//                                 style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentColor),
//                                 child: Text(
//                                   'Message Club Admin',
//                                   style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
//                                 ),
//                               ),
//                             ],
//                           ],
//                         ),
//                       ),
//                     ]);
//                   }).toList(),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildSettingsSection() {
//     final nameController = TextEditingController();
//     final emailController = TextEditingController();
//     final passwordController = TextEditingController();
//
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'App Manager Profile',
//             style: Theme.of(context).textTheme.headlineMedium,
//           ),
//           const SizedBox(height: 16),
//           StreamBuilder<DocumentSnapshot>(
//             stream: _firestore.collection('appManagers').doc(_auth.currentUser?.uid).snapshots(),
//             builder: (context, snapshot) {
//               if (snapshot.hasError) {
//                 return Text(
//                   'Error loading profile',
//                   style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red),
//                 );
//               }
//               if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
//
//               final manager = snapshot.data!.data() as Map<String, dynamic>?;
//               return Column(
//                 children: [
//                   CircleAvatar(
//                     radius: 50,
//                     backgroundColor: AppTheme.primaryColor,
//                     child: Icon(
//                       Icons.person,
//                       size: 50,
//                       color: Colors.white,
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   Text(
//                     manager?['managerName'] ?? 'No Name',
//                     style: Theme.of(context).textTheme.bodyLarge,
//                   ),
//                   Text(
//                     manager?['managerEmail'] ?? 'No Email',
//                     style: Theme.of(context).textTheme.bodySmall,
//                   ),
//                   const SizedBox(height: 20),
//                   Text(
//                     'Recent Activity',
//                     style: Theme.of(context).textTheme.headlineSmall,
//                   ),
//                   const SizedBox(height: 8),
//                   _buildActivityItem('Attended Event: Tennis Club', 'Jan 15, 2025'),
//                   _buildActivityItem('Completed Task: Drama Club', 'Feb 10, 2025'),
//                 ],
//               );
//             },
//           ),
//           const SizedBox(height: 20),
//           Text(
//             'All App Managers',
//             style: Theme.of(context).textTheme.headlineSmall,
//           ),
//           const SizedBox(height: 8),
//           StreamBuilder<QuerySnapshot>(
//             stream: _firestore.collection('appManagers').snapshots(),
//             builder: (context, snapshot) {
//               if (snapshot.hasError) {
//                 return Text(
//                   'Error loading app managers',
//                   style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red),
//                 );
//               }
//               if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
//
//               final managers = snapshot.data!.docs;
//               return SingleChildScrollView(
//                 child: Column(
//                   children: managers.map((managerDoc) {
//                     final data = managerDoc.data() as Map<String, dynamic>;
//                     final currentUserId = _auth.currentUser?.uid;
//                     if (managerDoc.id != currentUserId) {
//                       return Padding(
//                         padding: const EdgeInsets.symmetric(vertical: 4.0),
//                         child: Text(
//                           data['managerName'] ?? 'Unnamed Manager',
//                           style: Theme.of(context).textTheme.bodyMedium,
//                         ),
//                       );
//                     }
//                     return const SizedBox.shrink();
//                   }).toList(),
//                 ),
//               );
//             },
//           ),
//           const SizedBox(height: 20),
//           Text(
//             'Add New App Manager',
//             style: Theme.of(context).textTheme.headlineSmall,
//           ),
//           const SizedBox(height: 8),
//           TextField(
//             controller: nameController, // Use controller here
//             decoration: InputDecoration(
//               labelText: 'Name',
//               border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//               labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
//             ),
//             style: Theme.of(context).textTheme.bodyMedium,
//           ),
//           const SizedBox(height: 8),
//           TextField(
//             controller: emailController, // Use controller here
//             decoration: InputDecoration(
//               labelText: 'Email',
//               border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//               labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
//             ),
//             style: Theme.of(context).textTheme.bodyMedium,
//           ),
//           const SizedBox(height: 8),
//           TextField(
//             controller: passwordController, // Use controller here
//             decoration: InputDecoration(
//               labelText: 'Password',
//               border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//               labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
//             ),
//             obscureText: true,
//             style: Theme.of(context).textTheme.bodyMedium,
//           ),
//           const SizedBox(height: 16),
//           ElevatedButton(
//             onPressed: () async {
//               if (!mounted) return;
//               final name = nameController.text.trim();
//               final email = emailController.text.trim();
//               final password = passwordController.text.trim();
//               if (name.isNotEmpty && email.isNotEmpty && password.isNotEmpty) {
//                 try {
//                   final UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
//                     email: email,
//                     password: password,
//                   );
//                   await _firestore.collection('appManagers').doc(userCredential.user?.uid).set({
//                     'managerName': name,
//                     'managerEmail': email,
//                     'createdAt': FieldValue.serverTimestamp(),
//                   });
//                   if (mounted) _showSnackBar('App Manager added successfully');
//                   nameController.clear();
//                   emailController.clear();
//                   passwordController.clear(); // Clear fields after success
//                 } catch (e) {
//                   if (mounted) _showSnackBar('Error adding App Manager: $e');
//                 }
//               } else if (mounted) {
//                 _showSnackBar('Please fill in all fields');
//               }
//             },
//             child: Text(
//               'Add App Manager',
//               style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildActivityItem(String title, String date) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             title,
//             style: Theme.of(context).textTheme.bodyMedium,
//           ),
//           Text(
//             date,
//             style: Theme.of(context).textTheme.bodySmall,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildDetailRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             '$label: ',
//             style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
//           ),
//           Expanded(
//             child: Text(
//               value,
//               style: Theme.of(context).textTheme.bodyMedium,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

class AdminDashboard extends StatefulWidget {
  @override
  _AdminDashboardState createState() => _AdminDashboardState();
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
    _tabController = TabController(length: 2, vsync: this); // For Requests (Club, User)
    _eventsTabController = TabController(length: 2, vsync: this); // For Events (Upcoming, Past)
  }

  @override
  void dispose() {
    _tabController.dispose();
    _eventsTabController.dispose();
    super.dispose();
  }

  Future<void> _fetchManagerName() async {
    final user = _auth.currentUser;
    if (user != null) {
      final doc = await _firestore.collection('appManagers').doc(user.uid).get();
      if (doc.exists) {
        setState(() {
          managerName = doc['managerName'] as String?;
        });
      }
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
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

  void _buildSettingsSection() {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Settings', style: Theme.of(context).textTheme.headlineMedium),
        content: SingleChildScrollView(
          child: _buildSettingsSectionContent(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor)),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSectionContent() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'App Manager Profile',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          StreamBuilder<DocumentSnapshot>(
            stream: _firestore.collection('appManagers').doc(_auth.currentUser?.uid).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Text(
                  'Error loading profile',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red),
                );
              }
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

              final manager = snapshot.data!.data() as Map<String, dynamic>?;
              return Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: AppTheme.primaryColor,
                    child: Icon(
                      Icons.person,
                      size: 50,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    manager?['managerName'] ?? 'No Name',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  Text(
                    manager?['managerEmail'] ?? 'No Email',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Recent Activity',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  _buildActivityItem('Attended Event: Tennis Club', 'Jan 15, 2025'),
                  _buildActivityItem('Completed Task: Drama Club', 'Feb 10, 2025'),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          Text(
            'All App Managers',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          StreamBuilder<QuerySnapshot>(
            stream: _firestore.collection('appManagers').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Text(
                  'Error loading app managers',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red),
                );
              }
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

              final managers = snapshot.data!.docs;
              return SingleChildScrollView(
                child: Column(
                  children: managers.map((managerDoc) {
                    final data = managerDoc.data() as Map<String, dynamic>;
                    final currentUserId = _auth.currentUser?.uid;
                    if (managerDoc.id != currentUserId) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Text(
                          data['managerName'] ?? 'Unnamed Manager',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  }).toList(),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          Text(
            'Add New App Manager',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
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
              if (!mounted) return;
              final name = nameController.text.trim();
              final email = emailController.text.trim();
              final password = passwordController.text.trim();
              if (name.isNotEmpty && email.isNotEmpty && password.isNotEmpty) {
                try {
                  final UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
                    email: email,
                    password: password,
                  );
                  await _firestore.collection('appManagers').doc(userCredential.user?.uid).set({
                    'managerName': name,
                    'managerEmail': email,
                    'createdAt': FieldValue.serverTimestamp(),
                  });
                  if (mounted) _showSnackBar('App Manager added successfully');
                  nameController.clear();
                  emailController.clear();
                  passwordController.clear();
                } catch (e) {
                  if (mounted) _showSnackBar('Error adding App Manager: $e');
                }
              } else if (mounted) {
                _showSnackBar('Please fill in all fields');
              }
            },
            child: Text(
              'Add App Manager',
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(String activity, String date) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            activity,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            date,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!mounted) return Container(); // Safety check for unmounted state
    return Scaffold(
      appBar: AppBar(
        title: Text('University Hub Admin - ${managerName ?? 'Loading...'}',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: Colors.white, // Explicitly set text color to white
          ),
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () => _buildSettingsSection(),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => _showConfirmationDialog(
              title: 'Confirm Logout',
              content: 'Are you sure you want to log out?',
              onConfirm: () async {
                if (mounted) {
                  await _auth.signOut();
                  if (mounted) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => LoginScreen()),
                    );
                  }
                }
              },
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width > 600 ? 250 : 100,
            child: _buildNavigationMenu(),
          ),
          Expanded(
            child: _buildContent(_selectedIndex),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationMenu() {
    return Container(
      color: AppTheme.surfaceColor,
      child: ListView(
        children: [
          _buildNavItem(Icons.home, 'Home', 0),
          _buildNavItem(Icons.people, 'Users', 1),
          _buildNavItem(Icons.calendar_today, 'Calendar', 2),
          _buildNavItem(Icons.request_page, 'Requests', 3),
          _buildNavItem(Icons.event, 'Events', 4),
          _buildNavItem(Icons.report, 'Reports', 5),
          _buildNavItem(Icons.group, 'Clubs', 6),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String title, int index) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryColor),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      selected: _selectedIndex == index,
      selectedTileColor: AppTheme.primaryColor.withOpacity(0.1),
      onTap: () {
        if (mounted) {
          setState(() {
            _selectedIndex = index;
          });
        }
      },
    );
  }

  Widget _buildContent(int index) {
    if (!mounted) return Container();
    switch (index) {
      case 0:
        return _buildHomeSection();
      case 1:
        return _buildUsersSection();
      case 2:
        return _buildCalendarSection();
      case 3:
        return _buildRequestsSection();
      case 4:
        return _buildEventsSection();
      case 5:
        return _buildReportsSection();
      case 6:
        return _buildClubsSection();
      default:
        return const Center(child: Text('Select a section'));
    }
  }

  Widget _buildHomeSection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hello, ${managerName ?? 'App Manager'}',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 20),
          Text(
            'Welcome to the University Hub Admin Panel',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 10),
          Text(
            'Manage users, calendar, requests, events, and reports from the menu.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildUsersSection() {
    final userCollection = UserCollection(); // Use the new UserCollection
    return StreamBuilder<QuerySnapshot>(
      stream: userCollection.getAllUsers(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(
            'Error loading users',
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red),
          );
        }
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final users = snapshot.data!.docs;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(
                label: Text(
                  'User ID',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              DataColumn(
                label: Text(
                  'Username',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              DataColumn(
                label: Text(
                  'Email',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              DataColumn(
                label: Text(
                  'Status',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              DataColumn(
                label: Text(
                  'Reports',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              DataColumn(
                label: Text(
                  'Actions',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ],
            rows: users.map((userDoc) {
              final data = userDoc.data() as Map<String, dynamic>;
              final userId = userDoc.id;
              final username = data['username'] ?? 'N/A';
              final email = data['email'] ?? 'N/A';
              final isSuspended = data['isSuspended'] ?? false;
              final status = isSuspended ? 'Suspended' : 'Active';

              return DataRow(
                cells: [
                  DataCell(
                    Text(
                      userId,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  DataCell(
                    GestureDetector(
                      onTap: () {
                        if (mounted) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => UserInformationPage(userId: userId),
                            ),
                          );
                        }
                      },
                      child: Text(
                        username,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.primaryColor,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      email,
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
                    FutureBuilder<QuerySnapshot>(
                      future: ReportsCollection().getUserReportsAsStream(userId).first,
                      builder: (context, reportSnapshot) {
                        if (!reportSnapshot.hasData) {
                          return Text('Loading...', style: Theme.of(context).textTheme.bodyMedium);
                        }
                        final reports = reportSnapshot.data!.docs;
                        final reportCount = reports.length;
                        return Text(
                          '$reportCount Report${reportCount == 1 ? '' : 's'}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        );
                      },
                    ),
                  ),
                  DataCell(
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: () => _suspendUser(userId, !isSuspended),
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
                          child: Text(
                            isSuspended ? 'Reactivate' : 'Suspend',
                            style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () => _viewUserDetails(userId),
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.secondaryColor),
                          child: Text(
                            'View Details',
                            style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Future<void> _viewUserDetails(String userId) async {
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserInformationPage(userId: userId),
      ),
    );
  }

  Future<void> _suspendUser(String userId, bool suspend) async {
    if (!mounted) return;
    try {
      await UserCollection().updateSuspensionStatus(userId, suspend);

      final action = suspend ? 'suspended' : 'reactivated';
      if (mounted) _showSnackBar('User $action successfully');
    } catch (e) {
      if (mounted) _showSnackBar('Error ${suspend ? 'suspending' : 'reactivating'} user: $e');
    }
  }

  Widget _buildCalendarSection() {
    final calendarController = TextEditingController();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Update Semester Calendar',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: calendarController,
            decoration: InputDecoration(
              labelText: 'Calendar Data (JSON format)',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              hintText: 'e.g., {"eventDate": "2025-03-01", "eventName": "Midterms"}',
              labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
            ),
            maxLines: 5,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              if (!mounted) return;
              if (calendarController.text.isNotEmpty) {
                try {
                  final calendarData = {
                    'data': calendarController.text,
                    'updatedBy': _auth.currentUser?.email,
                    'timestamp': FieldValue.serverTimestamp(),
                  };
                  await _firestore.collection('UniversityCalendar').add(calendarData);
                  if (mounted) {
                    calendarController.clear();
                    _showSnackBar('Calendar updated successfully');
                  }
                } catch (e) {
                  if (mounted) _showSnackBar('Error updating calendar: $e');
                }
              }
            },
            child: Text('Upload Calendar', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestsSection() {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Club Requests'),
            Tab(text: 'User Requests'),
          ],
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: Colors.grey[600],
          indicatorColor: AppTheme.primaryColor,
        ),
        SizedBox(
          height: MediaQuery.of(context).size.height - 200,
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildClubRequests(),
              _buildUserRequests(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildClubRequests() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('clubCreationRequests').where('status', isEqualTo: 'pending').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(
            'Error loading club creation requests',
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red),
          );
        }
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final requests = snapshot.data!.docs;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(
                label: Text(
                  'Club Name',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              DataColumn(
                label: Text(
                  'Creator',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              DataColumn(
                label: Text(
                  'Actions',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ],
            rows: requests.map((request) {
              final data = request.data() as Map<String, dynamic>;
              return DataRow(
                onSelectChanged: (_) {
                  if (mounted) _showClubCreationDetailsDialog(context, data, request.id);
                },
                cells: [
                  DataCell(
                    Text(
                      data['clubName'] ?? 'N/A',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  DataCell(
                    FutureBuilder<DocumentSnapshot>(
                      future: _firestore.collection('users').doc(data['clubCreatorId']).get(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return Text(
                            'Loading...',
                            style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.black54),
                          );
                        }
                        if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
                          return Text(
                            data['clubCreatorId'] ?? 'N/A',
                            style: Theme.of(context).textTheme.bodyMedium,
                          );
                        }
                        final userData = snapshot.data!.data() as Map<String, dynamic>;
                        final creatorName = userData['username'] ?? 'Unnamed User';
                        return GestureDetector(
                          onTap: () {
                            if (mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => UserInformationPage(userId: data['clubCreatorId']),
                                ),
                              );
                            }
                          },
                          child: Text(
                            creatorName,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.primaryColor,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  DataCell(
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: () => _approveClubCreationRequest(request.id, data['clubID']),
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
                          child: Text(
                            'Approve',
                            style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () => _rejectClubCreationRequest(request.id, data['clubID']),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                          child: Text(
                            'Reject',
                            style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildUserRequests() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('users').where('approved', isEqualTo: false).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text('Error loading user requests', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red));
        }
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final requests = snapshot.data!.docs;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(
                label: Text(
                  'Username',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              DataColumn(
                label: Text(
                  'Email',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              DataColumn(
                label: Text(
                  'Actions',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ],
            rows: requests.map((request) {
              final data = request.data() as Map<String, dynamic>;
              return DataRow(cells: [
                DataCell(
                  GestureDetector(
                    onTap: () {
                      if (mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => UserInformationPage(userId: request.id),
                          ),
                        );
                      }
                    },
                    child: Text(
                      data['username'] ?? 'N/A',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.primaryColor,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    data['email'] ?? 'N/A',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                DataCell(
                  ElevatedButton(
                    onPressed: () => _approveRequest(request.id, 'users'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
                    child: Text('Approve', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white)),
                  ),
                ),
              ]);
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildEventsSection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Events Management',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          TabBar(
            controller: _eventsTabController,
            tabs: [
              Tab(text: 'Upcoming Events'),
              Tab(text: 'Past Events'),
            ],
            labelColor: AppTheme.primaryColor,
            unselectedLabelColor: Colors.grey[600],
            indicatorColor: AppTheme.primaryColor,
          ),
          SizedBox(
            height: MediaQuery.of(context).size.height - 200,
            child: TabBarView(
              controller: _eventsTabController,
              children: [
                _buildUpcomingEvents(),
                _buildPastEvents(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingEvents() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('events').where('happened', isEqualTo: false).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(
            'Error loading upcoming events: ${snapshot.error}',
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red),
          );
        }
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final events = snapshot.data!.docs;
        print('Upcoming events count: ${events.length}');
        if (events.isEmpty) {
          return Center(
            child: Text(
              'No upcoming events found',
              style: Theme.of(context).textTheme.bodySmall,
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
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              DataColumn(
                label: Text(
                  'Date',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              DataColumn(
                label: Text(
                  'Club',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ],
            rows: events.map((event) {
              final data = event.data() as Map<String, dynamic>;
              final eventDate = data['eventDate'] is Timestamp
                  ? DateFormat('yyyy-MM-dd').format((data['eventDate'] as Timestamp).toDate())
                  : data['eventDate']?.toString() ?? 'N/A';
              return DataRow(
                onSelectChanged: (_) {
                  if (mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EventDetailsPage(eventData: data, eventId: event.id),
                      ),
                    );
                  }
                },
                cells: [
                  DataCell(
                    Text(
                      data['eventName']?.toString() ?? 'N/A',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  DataCell(
                    Text(
                      eventDate,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  DataCell(
                    FutureBuilder<DocumentSnapshot>(
                      future: _firestore.collection('clubs').doc(data['clubID']).get(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return Text(
                            'Loading...',
                            style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.black54),
                          );
                        }
                        if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
                          return Text(
                            data['clubID'] ?? 'N/A',
                            style: Theme.of(context).textTheme.bodyMedium,
                          );
                        }
                        final clubData = snapshot.data!.data() as Map<String, dynamic>;
                        final clubName = clubData['clubName'] ?? 'Unnamed Club';
                        return Text(
                          clubName,
                          style: Theme.of(context).textTheme.bodyMedium,
                        );
                      },
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildPastEvents() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('events').where('happened', isEqualTo: true).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(
            'Error loading past events: ${snapshot.error}',
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red),
          );
        }
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final events = snapshot.data!.docs;
        print('Past events count: ${events.length}');
        if (events.isEmpty) {
          return Center(
            child: Text(
              'No past events found',
              style: Theme.of(context).textTheme.bodySmall,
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
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              DataColumn(
                label: Text(
                  'Date',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              DataColumn(
                label: Text(
                  'Club',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ],
            rows: events.map((event) {
              final data = event.data() as Map<String, dynamic>;
              final eventDate = data['eventDate'] is Timestamp
                  ? DateFormat('yyyy-MM-dd').format((data['eventDate'] as Timestamp).toDate())
                  : data['eventDate']?.toString() ?? 'N/A';
              return DataRow(
                onSelectChanged: (_) {
                  if (mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EventDetailsPage(eventData: data, eventId: event.id),
                      ),
                    );
                  }
                },
                cells: [
                  DataCell(
                    Text(
                      data['eventName']?.toString() ?? 'N/A',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  DataCell(
                    Text(
                      eventDate,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  DataCell(
                    FutureBuilder<DocumentSnapshot>(
                      future: _firestore.collection('clubs').doc(data['clubID']).get(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return Text(
                            'Loading...',
                            style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.black54),
                          );
                        }
                        if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
                          return Text(
                            data['clubID'] ?? 'N/A',
                            style: Theme.of(context).textTheme.bodyMedium,
                          );
                        }
                        final clubData = snapshot.data!.data() as Map<String, dynamic>;
                        final clubName = clubData['clubName'] ?? 'Unnamed Club';
                        return Text(
                          clubName,
                          style: Theme.of(context).textTheme.bodyMedium,
                        );
                      },
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _showEventDetailsDialog(Map<String, dynamic> eventData, String eventId) {
    if (!mounted) return;
    final eventDate = eventData['eventDate'] is Timestamp
        ? DateFormat('yyyy-MM-dd').format((eventData['eventDate'] as Timestamp).toDate())
        : eventData['eventDate']?.toString() ?? 'N/A';
    final startTime = eventData['startTime'] is Timestamp
        ? DateFormat('HH:mm').format((eventData['startTime'] as Timestamp).toDate())
        : eventData['eventTime']?.toString() ?? 'N/A'; // Fallback to eventTime if startTime is missing
    final endTime = eventData['endTime'] is Timestamp
        ? DateFormat('HH:mm').format((eventData['endTime'] as Timestamp).toDate())
        : eventData['eventTime']?.toString() ?? 'N/A'; // Fallback to eventTime if endTime is missing
    final postedAt = eventData['postedAt'] is Timestamp
        ? DateFormat('yyyy-MM-dd HH:mm').format((eventData['postedAt'] as Timestamp).toDate())
        : eventData['postedAt']?.toString() ?? 'N/A';

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.8,
          padding: const EdgeInsets.all(20.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  eventData['eventName'] ?? 'Event Details',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 16),
                if (eventData['eventImgUrl'] != null && eventData['eventImgUrl'].isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      eventData['eventImgUrl'],
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 200,
                        color: AppTheme.surfaceColor,
                        child: Center(
                          child: Text(
                            'Image unavailable',
                            style: Theme.of(context).textTheme.bodySmall!.copyWith(color: Colors.grey),
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                _buildDetailRow('Date', eventDate),
                _buildDetailRow('Start Time', startTime),
                _buildDetailRow('End Time', endTime),
                _buildDetailRow('Location', eventData['location'] ?? 'N/A'),
                _buildDetailRow('Type', eventData['eventType'] ?? 'N/A'),
                FutureBuilder<DocumentSnapshot>(
                  future: _firestore.collection('clubs').doc(eventData['clubID']).get(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return _buildDetailRow('Club', 'Loading...');
                    }
                    if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
                      return _buildDetailRow('Club', '${eventData['clubID'] ?? 'N/A'} (Name not found)');
                    }
                    final clubData = snapshot.data!.data() as Map<String, dynamic>;
                    final clubName = clubData['clubName'] ?? 'Unnamed Club';
                    return _buildDetailRow('Club', '$clubName (ID: ${eventData['clubID']})');
                  },
                ),
                FutureBuilder<DocumentSnapshot>(
                  future: _firestore.collection('users').doc(eventData['postedBy']).get(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return _buildDetailRow('Organizer', 'Loading...');
                    }
                    if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
                      return _buildDetailRow('Organizer', '${eventData['postedBy'] ?? 'N/A'} (Name not found)');
                    }
                    final userData = snapshot.data!.data() as Map<String, dynamic>;
                    final organizerName = userData['username'] ?? 'Unnamed User';
                    return GestureDetector(
                      onTap: () {
                        if (mounted) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => UserInformationPage(userId: eventData['postedBy']),
                            ),
                          );
                        }
                      },
                      child: _buildDetailRow(
                        'Organizer',
                        '$organizerName (ID: ${eventData['postedBy']})',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.primaryColor,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    );
                  },
                ),
                _buildDetailRow('Posted At', postedAt),
                _buildDetailRow('Public', eventData['isPublic'] == true ? 'Yes' : 'No'),
                _buildDetailRow('All Day', eventData['isAllDay'] == true ? 'Yes' : 'No'),
                _buildDetailRow('Registration Limit', eventData['registrationLimit']?.toString() ?? 'N/A'),
                _buildDetailRow('Link', eventData['link']?.isEmpty ?? true ? 'N/A' : eventData['link']),
                const Divider(height: 24, color: AppTheme.secondaryColor),
                Text(
                  'Description',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  eventData['description'] ?? 'No description',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                _buildDetailRow('Status', eventData['happened'] == true ? 'Occurred' : 'Upcoming'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {TextStyle? style}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label:',
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(
            value,
            style: style ?? Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildReportsSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: ReportsCollection().getAllReportsAsStream(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(
            'Error loading reports',
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red),
          );
        }
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final reports = snapshot.data!.docs;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(
                label: Text(
                  'Reporter Name',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              DataColumn(
                label: Text(
                  'Target Name',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              DataColumn(
                label: Text(
                  'Target Type',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              DataColumn(
                label: Text(
                  'Description',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              DataColumn(
                label: Text(
                  'Timestamp',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              DataColumn(
                label: Text(
                  'Status',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              DataColumn(
                label: Text(
                  'Actions',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ],
            rows: reports.map((report) {
              final data = report.data() as Map<String, dynamic>;
              final timestamp = (data['timestamp'] as Timestamp).toDate();
              final status = data['status'] ?? 'pending';

              return DataRow(
                cells: [
                  DataCell(
                    GestureDetector(
                      onTap: () {
                        if (mounted) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => UserInformationPage(userId: data['reporterId']),
                            ),
                          );
                        }
                      },
                      child: Text(
                        data['reporterName'] ?? 'N/A',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.primaryColor,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      data['targetName'] ?? 'N/A',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  DataCell(
                    Text(
                      data['targetType'] ?? 'N/A',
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
                      DateFormat('yyyy-MM-dd HH:mm').format(timestamp),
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
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: () => _resolveReport(report.id, 'resolved'),
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
                          child: Text(
                            'Resolve',
                            style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () => _rejectReport(report.id, 'rejected'),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                          child: Text(
                            'Reject',
                            style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildClubsSection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Clubs Management',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          StreamBuilder<QuerySnapshot>(
            stream: _firestore.collection('clubs').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Text('Error loading clubs', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red));
              }
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

              final clubs = snapshot.data!.docs;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [
                    DataColumn(
                      label: Text(
                        'Club Name',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Members',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Description',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Status',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Actions',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                  ],
                  rows: clubs.map((club) {
                    final data = club.data() as Map<String, dynamic>;
                    final status = data['status'] as String? ?? 'pending'; // Default to 'pending' if null
                    return DataRow(cells: [
                      DataCell(
                        Text(
                          data['clubName'] ?? 'N/A',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      DataCell(
                        Text(
                          (data['memberCount'] ?? 0).toString(),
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
                        Row(
                          children: [
                            if (status == 'pending')
                              ElevatedButton(
                                onPressed: () => _activateClub(club.id),
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                child: Text(
                                  'Activate',
                                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
                                ),
                              )
                            else if (status == 'active')
                              ElevatedButton(
                                onPressed: () => _deactivateClub(club.id),
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                child: Text(
                                  'Deactivate',
                                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
                                ),
                              ),
                            if (status != 'deactivated') ...[
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () => _showClubMembersDialog(context, club.id),
                                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentColor),
                                child: Text(
                                  'View Members',
                                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () => _showWarningDialog(context, club.id),
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                                child: Text(
                                  'Send Warning',
                                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () => _showMessageToClubMembersDialog(context, club.id),
                                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentColor),
                                child: Text(
                                  'Message Club Admin',
                                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ]);
                  }).toList(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showClubMembersDialog(BuildContext context, String clubId) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Club Members', style: Theme.of(context).textTheme.headlineMedium),
        content: FutureBuilder<QuerySnapshot>(
          future: _firestore
              .collection('clubs')
              .doc(clubId)
              .collection('clubMembers')
              .get(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text('Error loading members', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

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
                children: members.map((member) {
                  final data = member.data() as Map<String, dynamic>;
                  final userId = member.id;
                  return FutureBuilder<DocumentSnapshot>(
                    future: _firestore.collection('users').doc(userId).get(),
                    builder: (context, userSnapshot) {
                      if (userSnapshot.connectionState == ConnectionState.waiting) {
                        return ListTile(
                          title: Text('Loading...', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.black54)),
                        );
                      }
                      if (userSnapshot.hasError || !userSnapshot.hasData || !userSnapshot.data!.exists) {
                        return ListTile(
                          title: Text('User not found (ID: $userId)', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red)),
                        );
                      }
                      final userData = userSnapshot.data!.data() as Map<String, dynamic>;
                      final username = userData['username'] ?? 'Unnamed User';
                      final role = data['role'] ?? 'member';
                      return ListTile(
                        title: GestureDetector(
                          onTap: () {
                            if (mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => UserInformationPage(userId: userId),
                                ),
                              );
                            }
                          },
                          child: Text(
                            username,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.primaryColor,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                        subtitle: Text('Role: $role', style: Theme.of(context).textTheme.bodySmall),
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
            child: Text('Close', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor)),
          ),
        ],
      ),
    );
  }

  Future<void> _approveClubCreationRequest(String requestId, String clubId) async {
    if (!mounted) return;
    try {
      await _firestore.collection('clubCreationRequests').doc(requestId).update({'status': 'approved'});
      await _firestore.collection('clubs').doc(clubId).update({'status': 'active'});
      if (mounted) _showSnackBar('Club creation request approved');
    } catch (e) {
      if (mounted) _showSnackBar('Error approving club creation request: $e');
    }
  }

  Future<void> _rejectClubCreationRequest(String requestId, String clubId) async {
    if (!mounted) return;
    try {
      await _firestore.collection('clubCreationRequests').doc(requestId).update({'status': 'rejected'});
      await _firestore.collection('clubs').doc(clubId).delete(); // Optionally delete the club document
      if (mounted) _showSnackBar('Club creation request rejected');
    } catch (e) {
      if (mounted) _showSnackBar('Error rejecting club creation request: $e');
    }
  }

  Future<void> _approveRequest(String userId, String collection) async {
    if (!mounted) return;
    try {
      await _firestore.collection(collection).doc(userId).update({'approved': true});
      if (mounted) _showSnackBar('Request approved successfully');
    } catch (e) {
      if (mounted) _showSnackBar('Error approving request: $e');
    }
  }

  Future<void> _resolveReport(String reportId, String status) async {
    if (!mounted) return;
    try {
      await ReportsCollection().updateReport(
        reportId: reportId,
        status: status,
        managerResponse: 'Report ${status == 'resolved' ? 'resolved' : 'rejected'} by App Manager.',
      );
      if (mounted) _showSnackBar('Report $status successfully');
    } catch (e) {
      if (mounted) _showSnackBar('Error $status report: $e');
    }
  }

  Future<void> _rejectReport(String reportId, String status) async {
    if (!mounted) return;
    try {
      await ReportsCollection().updateReport(
        reportId: reportId,
        status: status,
        managerResponse: 'Report rejected by App Manager.',
      );
      if (mounted) _showSnackBar('Report rejected successfully');
    } catch (e) {
      if (mounted) _showSnackBar('Error rejecting report: $e');
    }
  }

  Future<void> _activateClub(String clubId) async {
    if (!mounted) return;
    try {
      await _firestore.collection('clubs').doc(clubId).update({'status': 'active'});
      if (mounted) _showSnackBar('Club activated successfully');
    } catch (e) {
      if (mounted) _showSnackBar('Error activating club: $e');
    }
  }

  Future<void> _deactivateClub(String clubId) async {
    if (!mounted) return;
    try {
      await _firestore.collection('clubs').doc(clubId).update({'status': 'deactivated'});
      if (mounted) _showSnackBar('Club deactivated successfully');
    } catch (e) {
      if (mounted) _showSnackBar('Error deactivating club: $e');
    }
  }

  void _showClubCreationDetailsDialog(BuildContext context, Map<String, dynamic> requestData, String requestId) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Club Creation Details', style: Theme.of(context).textTheme.headlineMedium),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Club Name: ${requestData['clubName'] ?? 'N/A'}',
                  style: Theme.of(context).textTheme.bodyMedium),
              Text('Creator ID: ${requestData['clubCreatorId'] ?? 'N/A'}',
                  style: Theme.of(context).textTheme.bodyMedium),
              Text('Description: ${requestData['description'] ?? 'N/A'}',
                  style: Theme.of(context).textTheme.bodyMedium),
              Text('Status: ${requestData['status'] ?? 'N/A'}',
                  style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor)),
          ),
        ],
      ),
    );
  }

  void _showWarningDialog(BuildContext context, String clubId) {
    if (!mounted) return;
    final warningController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Send Warning to Club', style: Theme.of(context).textTheme.headlineMedium),
        content: TextField(
          controller: warningController,
          decoration: InputDecoration(
            labelText: 'Warning Message',
            border: OutlineInputBorder(),
            labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
          ),
          maxLines: 3,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              if (warningController.text.isNotEmpty) {
                try {
                  final clubDoc = await _firestore.collection('clubs').doc(clubId).get();
                  if (clubDoc.exists) {
                    final adminId = (clubDoc.data() as Map<String, dynamic>)['adminId'];
                    await _firestore.collection('notifications').add({
                      'senderId': _auth.currentUser?.uid,
                      'receiverId': adminId,
                      'type': 'warning',
                      'message': warningController.text.trim(),
                      'timestamp': FieldValue.serverTimestamp(),
                      'isRead': false,
                    });
                    if (mounted) {
                      _showSnackBar('Warning sent successfully');
                      Navigator.pop(context);
                      warningController.clear();
                    }
                  }
                } catch (e) {
                  if (mounted) _showSnackBar('Error sending warning: $e');
                }
              } else if (mounted) {
                _showSnackBar('Warning message cannot be empty');
              }
            },
            child: Text('Send', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor)),
          ),
        ],
      ),
    );
  }

  void _showMessageToClubMembersDialog(BuildContext context, String clubId) {
    if (!mounted) return;
    final messageController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Message Club Admin', style: Theme.of(context).textTheme.headlineMedium),
        content: TextField(
          controller: messageController,
          decoration: InputDecoration(
            labelText: 'Message',
            border: OutlineInputBorder(),
            labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey[600]),
          ),
          maxLines: 3,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              if (messageController.text.isNotEmpty) {
                try {
                  final clubDoc = await _firestore.collection('clubs').doc(clubId).get();
                  if (clubDoc.exists) {
                    final adminId = (clubDoc.data() as Map<String, dynamic>)['adminId'];
                    await _firestore.collection('appManagerMessages').add({
                      'senderId': _auth.currentUser?.uid,
                      'senderName': managerName ?? 'App Manager',
                      'receiverId': adminId,
                      'text': messageController.text.trim(),
                      'timestamp': FieldValue.serverTimestamp(),
                    });
                    if (mounted) {
                      _showSnackBar('Message sent successfully');
                      Navigator.pop(context);
                      messageController.clear();
                    }
                  }
                } catch (e) {
                  if (mounted) _showSnackBar('Error sending message: $e');
                }
              } else if (mounted) {
                _showSnackBar('Message cannot be empty');
              }
            },
            child: Text('Send', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppTheme.primaryColor)),
          ),
        ],
      ),
    );
  }
}

