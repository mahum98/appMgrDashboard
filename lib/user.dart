import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class StudentUser {
  final String userId;
  final String username;
  final String? email;
  final bool isSuspended;
  final String? profilePicture;
  final String? department;
  final List<dynamic>? clubs; // Clubs the user is part of
  final int? friendCount;
  final String? about;
  final List<dynamic>? interests;
  final List<dynamic>? registeredEvents; // Events the user has registered for

  StudentUser({
    required this.userId,
    required this.username,
    this.email,
    this.isSuspended = false,
    this.profilePicture,
    this.department,
    this.clubs,
    this.friendCount,
    this.about,
    this.interests,
    this.registeredEvents,
  });

  /// Converts a User instance to a Firestore-compatible map
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'username': username,
      'email': email,
      'isSuspended': isSuspended,
      'profilePicture': profilePicture,
      'department': department,
      'clubs': clubs,
      'friendCount': friendCount,
      'about': about,
      'interests': interests,
      'registeredEvents': registeredEvents,
    };
  }

  /// Creates a User instance from Firestore data
  factory StudentUser.fromFirestore(Map<String, dynamic> data, String userId) {
    return StudentUser(
      userId: userId,
      username: data['username'] ?? 'Unknown User',
      email: data['email'],
      isSuspended: data['isSuspended'] ?? false,
      profilePicture: data['profilePicture'],
      department: data['department'],
      clubs: data['clubs'] is List ? List<dynamic>.from(data['clubs']) : null,
      friendCount: data['friendCount'] as int?,
      about: data['about'],
      interests:
          data['interests'] is List
              ? List<dynamic>.from(data['interests'])
              : null,
      registeredEvents:
          data['registeredEvents'] is List
              ? List<dynamic>.from(data['registeredEvents'])
              : null,
    );
  }

  /// Fetches user data from Firestore
  static Future<StudentUser> fetchUser(String userId) async {
    try {
      final doc =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(userId)
              .get();
      if (!doc.exists) {
        throw Exception('User not found');
      }
      return StudentUser.fromFirestore(
        doc.data() as Map<String, dynamic>,
        userId,
      );
    } catch (e) {
      throw Exception('Error fetching user: $e');
    }
  }
}

class UserCollection {
  final CollectionReference usersCollection = FirebaseFirestore.instance
      .collection('users');

  /// Fetches a user by ID
  Future<StudentUser> getUser(String userId) async {
    try {
      final doc = await usersCollection.doc(userId).get();
      if (!doc.exists) {
        throw Exception('User not found');
      }
      return StudentUser.fromFirestore(
        doc.data() as Map<String, dynamic>,
        userId,
      );
    } catch (e) {
      throw Exception('Error fetching user: $e');
    }
  }

  /// Fetches all users (for admin view)
  Stream<QuerySnapshot> getAllUsers() {
    return usersCollection.snapshots();
  }

  /// Updates user suspension status
  Future<void> updateSuspensionStatus(String userId, bool isSuspended) async {
    try {
      await usersCollection.doc(userId).update({'isSuspended': isSuspended});
    } catch (e) {
      throw Exception('Error updating suspension status: $e');
    }
  }

  /// Fetches registered event IDs for a user
  Future<List<String>> getRegisteredEventIDs(String userId) async {
    try {
      final userDoc =
          await usersCollection.doc(userId).collection('calendar').get();
      if (userDoc.docs.isEmpty) {
        return [];
      }
      return userDoc.docs.map((doc) => doc.id).toList();
    } catch (e) {
      throw Exception('Error fetching registered events: $e');
    }
  }

  /// Fetches username for a user ID
  Future<String> getUsername(String userId) async {
    final userDoc = await usersCollection.doc(userId).get();
    final data = userDoc.data() as Map<String, dynamic>?;
    return data?['username'] ?? 'Unknown User';
  }

  /// Sends a message to a user
  Future<void> sendMessage(
    String userId,
    String message,
    void Function(String) onShowSnackBar,
  ) async {
    try {
      final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? 'admin';
      final firestore = FirebaseFirestore.instance;

      // Fetch App Manager data once
      final managerDoc =
          await firestore.collection('appManagers').doc(currentUserId).get();
      if (!managerDoc.exists) {
        onShowSnackBar('Only App Managers can send messages.');
        return;
      }
      final senderName = managerDoc.data()?['managerName'] ?? 'Admin';

      // Directly query for a chat with both participants
      final existingChat =
          await firestore
              .collection('chats')
              .where(
                'participants',
                whereIn: [
                  [currentUserId, userId],
                  [userId, currentUserId],
                ],
              )
              .limit(1)
              .get();
      DocumentReference chatDocRef;
      if (existingChat.docs.isEmpty) {
        // Create new chat if none exists
        chatDocRef = firestore.collection('chats').doc();
        await chatDocRef.set({
          'createdAt': FieldValue.serverTimestamp(),
          'participants': [currentUserId, userId],
        });
      } else {
        chatDocRef = existingChat.docs.first.reference;
      }

      // Store the message
      final messageDocRef = chatDocRef.collection('messages').doc();
      await messageDocRef.set({
        //'msgId': messageDocRef.id,
        'senderId': currentUserId,
        'senderName': 'App Manager-$senderName',
        'text': message,
        'timestamp': FieldValue.serverTimestamp(),
      });

      onShowSnackBar('Message sent successfully');
      await notifyUser(
        userId,
        'text_message',
        'You have a new message from App Manager',
        onShowSnackBar,
        {'chatId': chatDocRef.id},
      ).catchError((e) => print('Notification failed: $e'));
    } catch (e) {
      print(e);
      onShowSnackBar('Failed to send message. Please try again.');
    }
  }

  /// Notifies a user by storing a notification in Firestore
  Future<void> notifyUser(
    String receiverId,
    String type,
    String message,
    void Function(String) onShowSnackBar,
    Map<String, dynamic>? payload,
  ) async {
    try {
      final firestore = FirebaseFirestore.instance;
      final senderId = FirebaseAuth.instance.currentUser?.uid ?? 'admin';

      await firestore.collection('notifications').add({
        'senderId': senderId,
        'receiverId': receiverId,
        'type': type,
        'message': message,
        'timestamp': DateFormat('MMM d, yyyy, h:mm a').format(DateTime.now()),
        'isRead': false,
        'payload':
            type == 'club_rejection' ? {'reason': payload!['reason']} : {},
      });
    } catch (e) {
      onShowSnackBar('Error sending notification: $e');
    }
  }
}
