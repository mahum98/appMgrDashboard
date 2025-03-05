// Reusable Page Template
import 'package:flutter/material.dart';

class AdminPageTemplate extends StatelessWidget {
  final String title;
  final Widget content;
  final List<Widget>? actions;
  final bool showSearch;
  final VoidCallback? onSearch;
  final TextEditingController? searchController;

  const AdminPageTemplate({
    required this.title,
    required this.content,
    this.actions,
    this.showSearch = false,
    this.onSearch,
  this.searchController,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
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
                    title,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                ],
              ),
              if (actions != null || showSearch)
                Row(
                  children: [
                    if (showSearch)
                      Container(
                        width: 300,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: TextField(
                          controller: searchController, // Use the passed controller
                          decoration: const InputDecoration(
                            hintText: 'Search...',
                            prefixIcon: Icon(Icons.search),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          ),
                          onChanged: (value) => onSearch?.call(), // Trigger search on change
                        ),
                      ),
                    if (actions != null) ...actions!,
                  ],
                ),
            ],
          ),
          const SizedBox(height: 24),
          content,
        ],
      ),
    );
  }
}
