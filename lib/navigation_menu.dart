import 'package:flutter/material.dart';

class NavigationMenu extends StatelessWidget {
  final int selectedIndex;
  final String? managerName;
  final double sidebarWidth;
  final ValueChanged<int> onItemSelected;

  const NavigationMenu({
    required this.selectedIndex,
    this.managerName,
    required this.sidebarWidth,
    required this.onItemSelected,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final showLabels = sidebarWidth > 100; // Show labels if width > 100

    return Card(
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      elevation: 0,
      child: Column(
        children: [
          if (showLabels) ...[
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Theme.of(context).dividerTheme.color!,
                  ),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primary.withAlpha(51), // Use withAlpha
                    radius: 24,
                    child: Icon(
                      Icons.person,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          managerName ?? 'Admin',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Administrator',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildNavItem(
                  Icons.dashboard_outlined,
                  'Dashboard',
                  0,
                  context,
                  showLabels,
                ),
                _buildNavItem(
                  Icons.people_outline,
                  'Users',
                  1,
                  context,
                  showLabels,
                ),
                _buildNavItem(
                  Icons.stars_outlined,
                  'Leaderboard',
                  2,
                  context,
                  showLabels,
                ),
                /*_buildNavItem(
                  Icons.multiline_chart,
                  'Engagement',
                  3,
                  context,
                  showLabels,
                ),*/
                _buildNavItem(
                  Icons.calendar_today_outlined,
                  'Calendar',
                  3,
                  context,
                  showLabels,
                ),
                // _buildNavItem(Icons.inbox_outlined, 'Requests', 5, context, showLabels),
                _buildNavItem(
                  Icons.event_outlined,
                  'Events',
                  4,
                  context,
                  showLabels,
                ),
                _buildNavItem(
                  Icons.content_paste_sharp,
                  'Reports',
                  5,
                  context,
                  showLabels,
                ),
                _buildNavItem(
                  Icons.groups_outlined,
                  'Clubs',
                  6,
                  context,
                  showLabels,
                ),
                const Divider(height: 32),
                _buildNavItem(
                  Icons.settings_outlined,
                  'Settings',
                  7,
                  context,
                  showLabels,
                ), // Replaced "About" with "Settings"
                _buildNavItem(
                  Icons.help_outline,
                  'Help',
                  8,
                  context,
                  showLabels,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    IconData icon,
    String title,
    int index,
    BuildContext context,
    bool showLabels,
  ) {
    final isSelected = selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: InkWell(
        onTap: () => onItemSelected(index),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? Theme.of(context).colorScheme.primaryContainer
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color:
                    isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(
                          context,
                        ).colorScheme.onSurface.withAlpha(179), // Use withAlpha
                size: 22,
              ),
              if (showLabels) ...[
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color:
                          isSelected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.onSurface
                                  .withAlpha(204), // Use withAlpha
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
