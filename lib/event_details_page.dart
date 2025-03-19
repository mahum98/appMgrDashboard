import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EventDetailsPage extends StatelessWidget {
  final Map<String, dynamic> eventData;
  final String eventId;

  const EventDetailsPage({
    super.key,
    required this.eventData,
    required this.eventId,
  });

  @override
  Widget build(BuildContext context) {
    final eventDate =
        eventData['eventDate'] is Timestamp
            ? DateFormat(
              'MMM d, yyyy',
            ).format((eventData['eventDate'] as Timestamp).toDate())
            : eventData['eventDate']?.toString() ?? 'N/A';
    final startTime =
        eventData['startTime'] is Timestamp
            ? DateFormat(
              'h:mm a',
            ).format((eventData['startTime'] as Timestamp).toDate())
            : eventData['startTime']?.toString() ?? 'N/A';
    final endTime =
        eventData['endTime'] is Timestamp
            ? DateFormat(
              'h:mm a',
            ).format((eventData['endTime'] as Timestamp).toDate())
            : eventData['endTime']?.toString() ?? 'N/A';
    final postedAt =
        eventData['postedAt'] is Timestamp
            ? DateFormat(
              'MMM d, yyyy, h:mm a',
            ).format((eventData['postedAt'] as Timestamp).toDate())
            : eventData['postedAt']?.toString() ?? 'N/A';

    return Scaffold(
      appBar: AppBar(
        title: Text(eventData['eventName'] ?? 'Event Details'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (eventData['eventImgUrl'] != null &&
                eventData['eventImgUrl'].isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  eventData['eventImgUrl'],
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (context, error, stackTrace) => Container(
                        height: 250,
                        color: Colors.grey[300],
                        child: const Center(
                          child: Text(
                            'Image unavailable',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              eventData['eventName'] ?? 'Unnamed Event',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.purple,
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Date', eventDate),
            _buildDetailRow('Start Time', startTime),
            _buildDetailRow('End Time', endTime),
            _buildDetailRow('Location', eventData['location'] ?? 'N/A'),
            _buildDetailRow('Type', eventData['eventType'] ?? 'N/A'),
            // Club Name and ID
            FutureBuilder<DocumentSnapshot>(
              future:
                  FirebaseFirestore.instance
                      .collection('clubs')
                      .doc(eventData['clubID'])
                      .get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _buildDetailRow('Club', 'Loading...');
                }
                if (snapshot.hasError ||
                    !snapshot.hasData ||
                    !snapshot.data!.exists) {
                  return _buildDetailRow(
                    'Club',
                    '${eventData['clubID'] ?? 'N/A'} (Name not found)',
                  );
                }
                final clubData = snapshot.data!.data() as Map<String, dynamic>;
                final clubName = clubData['clubName'] ?? 'Unnamed Club';
                return _buildDetailRow(
                  'Club',
                  '$clubName (ID: ${eventData['clubID']})',
                );
              },
            ),
            // Organizer Name and ID
            FutureBuilder<DocumentSnapshot>(
              future:
                  FirebaseFirestore.instance
                      .collection('users')
                      .doc(eventData['postedBy'])
                      .get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _buildDetailRow('Organizer', 'Loading...');
                }
                if (snapshot.hasError ||
                    !snapshot.hasData ||
                    !snapshot.data!.exists) {
                  return _buildDetailRow(
                    'Organizer',
                    '${eventData['postedBy'] ?? 'N/A'} (Name not found)',
                  );
                }
                final userData = snapshot.data!.data() as Map<String, dynamic>;
                final organizerName = userData['username'] ?? 'Unnamed User';
                return _buildDetailRow(
                  'Organizer',
                  '$organizerName (ID: ${eventData['postedBy']})',
                );
              },
            ),
            _buildDetailRow('Posted At', postedAt),
            _buildDetailRow(
              'Public',
              eventData['isPublic'] == true ? 'Yes' : 'No',
            ),
            _buildDetailRow(
              'All Day',
              eventData['isAllDay'] == true ? 'Yes' : 'No',
            ),
            _buildDetailRow(
              'Registration Limit',
              eventData['registrationLimit']?.toString() ?? 'N/A',
            ),
            _buildDetailRow(
              'Link',
              eventData['link']?.isEmpty ?? true ? 'N/A' : eventData['link'],
            ),
            const Divider(height: 24),
            const Text(
              'Description',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              eventData['description'] ?? 'No description',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}
