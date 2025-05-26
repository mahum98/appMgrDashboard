import 'package:appmgr_dashboard/event_details_page.dart';
import 'package:appmgr_dashboard/sections/template.dart';
import 'package:appmgr_dashboard/theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EventsSection extends StatefulWidget {
  final TabController tabController;

  const EventsSection({required this.tabController, Key? key})
    : super(key: key);

  @override
  _EventsSectionState createState() => _EventsSectionState();
}

class _EventsSectionState extends State<EventsSection> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdminPageTemplate(
      title: 'Events Management',
      showSearch: false,
      content: SizedBox(
        height: MediaQuery.of(context).size.height - 150,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search events...',
                  prefixIcon: Icon(Icons.search, color: AppTheme.primaryColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                ),
                onChanged: (_) => _onSearch(),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.1),
                    spreadRadius: 1,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: TabBar(
                controller: widget.tabController,
                tabs: const [
                  Tab(text: 'Upcoming Events'),
                  Tab(text: 'Past Events'),
                ],
                labelColor: AppTheme.primaryColor,
                unselectedLabelColor: Colors.grey[600],
                indicatorColor: AppTheme.primaryColor,
                labelStyle: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: widget.tabController,
                children: [
                  _buildUpcomingEvents(context),
                  _buildPastEvents(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingEvents(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream:
          FirebaseFirestore.instance
              .collection('events')
              .where('happened', isEqualTo: false)
              .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError)
          return _buildErrorWidget(snapshot.error.toString());

        var events =
            snapshot.data!.docs
                .where((doc) => _filterEvent(doc, _searchController.text))
                .toList();

        if (events.isEmpty)
          return _buildEmptyWidget('No upcoming events found');

        return _buildEventTable(context, events);
      },
    );
  }

  Widget _buildPastEvents(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream:
          FirebaseFirestore.instance
              .collection('events')
              .where('happened', isEqualTo: true)
              .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError)
          return _buildErrorWidget(snapshot.error.toString());

        var events =
            snapshot.data!.docs
                .where((doc) => _filterEvent(doc, _searchController.text))
                .toList();

        if (events.isEmpty) return _buildEmptyWidget('No past events found');

        return _buildEventTable(context, events);
      },
    );
  }

  bool _filterEvent(DocumentSnapshot event, String searchText) {
    if (searchText.isEmpty) return true;
    final data = event.data() as Map<String, dynamic>;
    final lowerSearch = searchText.toLowerCase();
    return (data['eventName']?.toString().toLowerCase().contains(lowerSearch) ??
            false) ||
        (data['clubID']?.toString().toLowerCase().contains(lowerSearch) ??
            false);
  }

  void _onSearch() {
    setState(() {});
  }

  Widget _buildEventTable(
    BuildContext context,
    List<QueryDocumentSnapshot> events,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ), // Reduced margin
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical, // Only vertical scrolling
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth:
                MediaQuery.of(context).size.width -
                48, // Adjusted for new margin
          ),
          child: DataTable(
            columnSpacing: 16, // Reduced spacing for better fit
            dataRowHeight: 50, // Reduced row height to fit more rows
            headingRowHeight: 40, // Reduced header height
            horizontalMargin: 16, // Adjusted margin
            headingRowColor: MaterialStateProperty.all(
              AppTheme.primaryColor.withValues(alpha: 0.05),
            ),
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: Colors.grey[300]!)),
            ),
            columns: [
              DataColumn(
                label: Text(
                  'Event Name',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'Date',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'Club',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ],
            rows:
                events.map((event) {
                  final data = event.data() as Map<String, dynamic>;
                  final eventDate =
                      data['eventDate'] is Timestamp
                          ? DateFormat(
                            'yyyy-MM-dd',
                          ).format((data['eventDate'] as Timestamp).toDate())
                          : data['eventDate']?.toString() ?? 'N/A';
                  return DataRow(
                    onSelectChanged:
                        (_) => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => EventDetailsPage(
                                  eventData: data,
                                  eventId: event.id,
                                ),
                          ),
                        ),
                    cells: [
                      DataCell(
                        Text(
                          data['eventName'] ?? 'N/A',
                          style: TextStyle(color: Colors.grey[800]),
                        ),
                      ),
                      DataCell(
                        Text(
                          eventDate,
                          style: TextStyle(color: Colors.grey[800]),
                        ),
                      ),
                      DataCell(
                        FutureBuilder<DocumentSnapshot>(
                          future:
                              FirebaseFirestore.instance
                                  .collection('clubs')
                                  .doc(data['clubID'])
                                  .get(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              );
                            }
                            if (snapshot.hasError ||
                                !snapshot.hasData ||
                                !snapshot.data!.exists) {
                              return Text(data['clubID'] ?? 'N/A');
                            }
                            final clubData =
                                snapshot.data!.data() as Map<String, dynamic>;
                            return Text(
                              clubData['clubName'] ?? 'Unnamed Club',
                              style: TextStyle(color: Colors.grey[800]),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Center(
      child: Text(
        'Error: $error',
        style: const TextStyle(color: Colors.red, fontSize: 16),
      ),
    );
  }

  Widget _buildEmptyWidget(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.event_busy,
            size: 48,
            color: Theme.of(context).colorScheme.onSurface.withAlpha(77),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withAlpha(128),
            ),
          ),
        ],
      ),
    );
  }
}
