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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineLarge,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              if (actions != null || showSearch)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showSearch)
                      Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: SizedBox(
                          width: 300,
                          height: 40,
                          child: TextField(
                            controller: searchController,
                            decoration: InputDecoration(
                              hintText: 'Search...',
                              prefixIcon: const Icon(Icons.search),
                              filled: true,
                              fillColor: Theme.of(context).colorScheme.surface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                            ),
                            onChanged: (value) => onSearch?.call(),
                          ),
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
