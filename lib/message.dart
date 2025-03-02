import 'package:appmgr_dashboard/theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class TextMessage {
  final String msgId;
  final String senderId;
  final String? senderName; // For one-to-one chats, can be null for group chats
  final String text;
  final DateTime timestamp;

  TextMessage({
    required this.msgId,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.timestamp,
  });

  /// Converts a TextMessage instance to a Firestore-compatible map
  Map<String, dynamic> toFirestore() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  /// Creates a TextMessage instance from Firestore data
  factory TextMessage.fromFirestore(Map<String, dynamic> data, String msgId) {
    return TextMessage(
      msgId: msgId,
      senderId: data['senderId'] ?? '',
      senderName: data['senderName'] ?? '',
      text: data['text'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
    );
  }

  /// Sends a new message to a specific chat room
  static Future<void> sendMessage({
    required String chatId,
    required String senderId,
    String? senderName,
    required String text,
    required BuildContext context, // For mounted checks and snackbars
  }) async {
    final _firestore = FirebaseFirestore.instance;
    final _auth = FirebaseAuth.instance;
    if (!context.mounted) return;

    try {
      final currentUserId = _auth.currentUser?.uid ?? 'admin';
      final actualSenderName = senderName ??
          (await _firestore.collection('appManagers').doc(currentUserId).get()).data()?['managerName'] ?? 'Admin';

      // Ensure the chat exists (or create it if needed)
      final chatDocRef = _firestore.collection('chats').doc(chatId);
      final chatDoc = await chatDocRef.get();

      if (!chatDoc.exists) {
        final participants = [currentUserId, senderId]..sort(); // Sort for consistency
        await chatDocRef.set({
          'createdAt': FieldValue.serverTimestamp(),
          'participants': participants, // Array of participant IDs (App Manager and user, sorted)
        });
      }

      // Send the message
      final messageDocRef = chatDocRef.collection('messages').doc();
      final message = TextMessage(
        msgId: messageDocRef.id,
        senderId: senderId,
        senderName: actualSenderName,
        text: text,
        timestamp: DateTime.now(),
      );

      await messageDocRef.set(message.toFirestore());

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Message sent successfully',
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
            ),
            backgroundColor: AppTheme.primaryColor,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error sending message: $e',
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    }
  }
}

class ChatCollection {
  final CollectionReference chatCollection = FirebaseFirestore.instance.collection('chats');

  /// Creates a new chat room with an auto-generated ID
  Future<String> createChat(List<String> participants) async {
    try {
      final docRef = await chatCollection.add({
        'createdAt': FieldValue.serverTimestamp(),
        'participants': participants..sort(), // Sort for consistency
      });
      return docRef.id;
    } catch (e) {
      throw Exception("Failed to create chat room: $e");
    }
  }

  /// Fetches chat rooms for a specific participant
  Stream<QuerySnapshot<Object?>> getChatsAsStream(String userId) {
    return chatCollection
        .where('participants', arrayContains: userId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Fetches messages from a specific chat room
  Stream<List<TextMessage>> getMessages(String chatId) {
    return chatCollection
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => TextMessage.fromFirestore(doc.data(), doc.id))
        .toList());
  }
}