import 'package:flutter/material.dart';

class HomeSection extends StatelessWidget {
  final String? managerName;

  const HomeSection({this.managerName, super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dashboard',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Welcome back, ${managerName ?? 'App Manager'}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh'),
                onPressed: () {
                 // setState(() => {});
                },
              ),
            ],
          ),
          const SizedBox(height: 32),
          GridView.count(
            crossAxisCount:
                MediaQuery.of(context).size.width > 1200
                    ? 4
                    : (MediaQuery.of(context).size.width > 800 ? 3 : 2),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.5,
            children: [
              _buildStatsCard(
                context: context, // Pass context explicitly
                title: 'Total Users',
                value: '2,845',
                icon: Icons.people,
                change: '+12%',
                isPositive: true,
              ),
              _buildStatsCard(
                context: context,
                title: 'Active Events',
                value: '24',
                icon: Icons.event,
                change: '+3',
                isPositive: true,
              ),
              _buildStatsCard(
                context: context,
                title: 'Pending Requests',
                value: '18',
                icon: Icons.inbox,
                change: '-5',
                isPositive: false,
              ),
              _buildStatsCard(
                context: context,
                title: 'Active Clubs',
                value: '42',
                icon: Icons.groups,
                change: '+2',
                isPositive: true,
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            'Recent Activity',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          _buildRecentActivityList(context),
        ],
      ),
    );
  }

  Widget _buildStatsCard({
    required BuildContext context, // Add BuildContext parameter
    required String title,
    required String value,
    required IconData icon,
    required String change,
    required bool isPositive,
  }) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: Theme.of(context).textTheme.bodyMedium),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withAlpha(25), // Use withAlpha
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    size: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(value, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 14,
                  color: isPositive ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 4),
                Text(
                  change,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isPositive ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'from last month',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivityList(BuildContext context) {
    final List<Map<String, dynamic>> activities = [
      {
        'title': 'New user registered',
        'description': 'Sarah Johnson created a new account',
        'time': '10 minutes ago',
        'icon': Icons.person_add,
        'iconColor': Colors.green,
      },
      {
        'title': 'Event approved',
        'description': 'CS Club Hackathon was approved',
        'time': '1 hour ago',
        'icon': Icons.event_available,
        'iconColor': Colors.blue,
      },
      {
        'title': 'User reported',
        'description': 'A report was filed against user @john_doe',
        'time': '3 hours ago',
        'icon': Icons.report_problem,
        'iconColor': Colors.orange,
      },
      {
        'title': 'Club request pending',
        'description': 'New club "Photography Society" awaiting approval',
        'time': '5 hours ago',
        'icon': Icons.groups,
        'iconColor': Theme.of(context).colorScheme.primary,
      },
    ];

    return ListView.separated(
      itemCount: activities.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      separatorBuilder: (context, index) => const Divider(),
      itemBuilder: (context, index) {
        final activity = activities[index];
        return ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (activity['iconColor'] as Color).withAlpha(
                25,
              ), // Use withAlpha
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              activity['icon'] as IconData,
              color: activity['iconColor'] as Color,
            ),
          ),
          title: Text(
            activity['title'] as String,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            activity['description'] as String,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          trailing: Text(
            activity['time'] as String,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withAlpha(128), // Use withAlpha
            ),
          ),
        );
      },
    );
  }
}
