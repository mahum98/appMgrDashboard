import 'package:cloud_firestore/cloud_firestore.dart';

class User {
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

  User({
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
  factory User.fromFirestore(Map<String, dynamic> data, String userId) {
    return User(
      userId: userId,
      username: data['username'] ?? 'Unknown User',
      email: data['email'],
      isSuspended: data['isSuspended'] ?? false,
      profilePicture: data['profilePicture'],
      department: data['department'],
      clubs: data['clubs'] is List ? List<dynamic>.from(data['clubs']) : null,
      friendCount: data['friendCount'] as int?,
      about: data['about'],
      interests: data['interests'] is List ? List<dynamic>.from(
          data['interests']) : null,
      registeredEvents: data['registeredEvents'] is List ? List<dynamic>.from(
          data['registeredEvents']) : null,
    );
  }

  /// Fetches user data from Firestore
  static Future<User> fetchUser(String userId) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(
          userId).get();
      if (!doc.exists) {
        throw Exception('User not found');
      }
      return User.fromFirestore(doc.data() as Map<String, dynamic>, userId);
    } catch (e) {
      throw Exception('Error fetching user: $e');
    }
  }
}
  class UserCollection {
  final CollectionReference usersCollection =
  FirebaseFirestore.instance.collection('users');

  /// Fetches a user by ID
  Future<User> getUser(String userId) async {
  try {
  final doc = await usersCollection.doc(userId).get();
  if (!doc.exists) {
  throw Exception('User not found');
  }
  return User.fromFirestore(doc.data() as Map<String, dynamic>, userId);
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
  final userDoc = await usersCollection.doc(userId).get();
  if (!userDoc.exists) {
  return [];
  }
  final data = userDoc.data() as Map<String, dynamic>?;
  return data?['registeredEvents'] is List
  ? List<String>.from(data!['registeredEvents'])
      : [];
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
  }