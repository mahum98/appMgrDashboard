import 'package:appmgr_dashboard/sections/template.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CalendarSection extends StatelessWidget {
  final void Function(String) onShowSnackBar;

  const CalendarSection({required this.onShowSnackBar, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final calendarController = TextEditingController();
    return AdminPageTemplate(
      title: 'Calendar Management',
      actions: [
        ElevatedButton.icon(
          icon: const Icon(Icons.upload),
          label: const Text('Upload Calendar'),
          onPressed: () async {
            if (calendarController.text.isNotEmpty) {
              try {
                final calendarData = {
                  'data': calendarController.text,
                  'updatedBy': FirebaseAuth.instance.currentUser?.email,
                  'timestamp': FieldValue.serverTimestamp(),
                };
                await FirebaseFirestore.instance.collection('UniversityCalendar').add(calendarData);
                calendarController.clear();
                onShowSnackBar('Calendar updated successfully');
              } catch (e) {
                onShowSnackBar('Error updating calendar: $e');
              }
            }
          },
        ),
      ],
      content: Column(
        children: [
          TextField(
            controller: calendarController,
            decoration: InputDecoration(
              labelText: 'Calendar Data (JSON format)',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              hintText: 'e.g., {"eventDate": "2025-03-01", "eventName": "Midterms"}',
            ),
            maxLines: 5,
          ),
          const SizedBox(height: 16),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('UniversityCalendar').snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const CircularProgressIndicator();
              if (snapshot.hasError) return Text('Error: ${snapshot.error}');
              final entries = snapshot.data!.docs;
              return ListView.builder(
                shrinkWrap: true,
                itemCount: entries.length,
                itemBuilder: (context, index) {
                  final data = entries[index].data() as Map<String, dynamic>;
                  return ListTile(
                    title: Text(data['data'] ?? 'No data'),
                    subtitle: Text('Updated by: ${data['updatedBy']}'),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}