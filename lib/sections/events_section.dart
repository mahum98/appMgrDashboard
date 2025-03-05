import 'package:appmgr_dashboard/sections/template.dart';
import 'package:appmgr_dashboard/theme.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:appmgr_dashboard/event_details_page.dart';
import 'package:appmgr_dashboard/user_page.dart';

class EventsSection extends StatelessWidget {
  final TabController tabController;

  const EventsSection({required this.tabController, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AdminPageTemplate(
      title: 'Events Management',
      showSearch: true,
      actions: [
        ElevatedButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Create Event'),
          onPressed: () {},
        ),
      ],
      content: Column(
        children: [
          TabBar(
            controller: tabController,
            tabs: const [Tab(text: 'Upcoming Events'), Tab(text: 'Past Events')],
            labelColor: AppTheme.primaryColor,
            unselectedLabelColor: Colors.grey[600],
            indicatorColor: AppTheme.primaryColor,
          ),
          SizedBox(
            height: MediaQuery.of(context).size.height - 200,
            child: TabBarView(
              controller: tabController,
              children: [_buildUpcomingEvents(context), _buildPastEvents(context)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingEvents(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('events').where('happened', isEqualTo: false).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text('Error loading upcoming events: ${snapshot.error}',
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red));
        }
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final events = snapshot.data!.docs;
        if (events.isEmpty) {
          return Center(child: Text('No upcoming events found', style: Theme.of(context).textTheme.bodySmall));
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(label: Text('Event Name', style: Theme.of(context).textTheme.headlineMedium)),
              DataColumn(label: Text('Date', style: Theme.of(context).textTheme.headlineMedium)),
              DataColumn(label: Text('Club', style: Theme.of(context).textTheme.headlineMedium)),
            ],
            rows: events.map((event) {
              final data = event.data() as Map<String, dynamic>;
              final eventDate = data['eventDate'] is Timestamp
                  ? DateFormat('yyyy-MM-dd').format((data['eventDate'] as Timestamp).toDate())
                  : data['eventDate']?.toString() ?? 'N/A';
              return DataRow(
                onSelectChanged: (_) => Navigator.push(context, MaterialPageRoute(builder: (context) => EventDetailsPage(eventData: data, eventId: event.id))),
                cells: [
                  DataCell(Text(data['eventName']?.toString() ?? 'N/A', style: Theme.of(context).textTheme.bodyMedium)),
                  DataCell(Text(eventDate, style: Theme.of(context).textTheme.bodyMedium)),
                  DataCell(
                    FutureBuilder<DocumentSnapshot>(
                      future: FirebaseFirestore.instance.collection('clubs').doc(data['clubID']).get(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return Text('Loading...', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.black54));
                        }
                        if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
                          return Text(data['clubID'] ?? 'N/A', style: Theme.of(context).textTheme.bodyMedium);
                        }
                        final clubData = snapshot.data!.data() as Map<String, dynamic>;
                        final clubName = clubData['clubName'] ?? 'Unnamed Club';
                        return Text(clubName, style: Theme.of(context).textTheme.bodyMedium);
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

  Widget _buildPastEvents(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('events').where('happened', isEqualTo: true).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text('Error loading past events: ${snapshot.error}',
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red));
        }
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final events = snapshot.data!.docs;
        if (events.isEmpty) {
          return Center(child: Text('No past events found', style: Theme.of(context).textTheme.bodySmall));
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(label: Text('Event Name', style: Theme.of(context).textTheme.headlineMedium)),
              DataColumn(label: Text('Date', style: Theme.of(context).textTheme.headlineMedium)),
              DataColumn(label: Text('Club', style: Theme.of(context).textTheme.headlineMedium)),
            ],
            rows: events.map((event) {
              final data = event.data() as Map<String, dynamic>;
              final eventDate = data['eventDate'] is Timestamp
                  ? DateFormat('yyyy-MM-dd').format((data['eventDate'] as Timestamp).toDate())
                  : data['eventDate']?.toString() ?? 'N/A';
              return DataRow(
                onSelectChanged: (_) => Navigator.push(context, MaterialPageRoute(builder: (context) => EventDetailsPage(eventData: data, eventId: event.id))),
                cells: [
                  DataCell(Text(data['eventName']?.toString() ?? 'N/A', style: Theme.of(context).textTheme.bodyMedium)),
                  DataCell(Text(eventDate, style: Theme.of(context).textTheme.bodyMedium)),
                  DataCell(
                    FutureBuilder<DocumentSnapshot>(
                      future: FirebaseFirestore.instance.collection('clubs').doc(data['clubID']).get(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return Text('Loading...', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.black54));
                        }
                        if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
                          return Text(data['clubID'] ?? 'N/A', style: Theme.of(context).textTheme.bodyMedium);
                        }
                        final clubData = snapshot.data!.data() as Map<String, dynamic>;
                        final clubName = clubData['clubName'] ?? 'Unnamed Club';
                        return Text(clubName, style: Theme.of(context).textTheme.bodyMedium);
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
}