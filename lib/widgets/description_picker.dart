import 'package:flutter/material.dart';
import '../data/work_descriptions.dart';

class DescriptionPicker extends StatefulWidget {
  final Function(WorkDescription) onSelected;
  final String? initialCategory;

  const DescriptionPicker({
    super.key,
    required this.onSelected,
    this.initialCategory,
  });

  @override
  State<DescriptionPicker> createState() => _DescriptionPickerState();
}

class _DescriptionPickerState extends State<DescriptionPicker> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategory;
  List<WorkDescription> _filteredDescriptions = [];

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _updateFilteredList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _updateFilteredList() {
    final query = _searchController.text;
    if (query.isNotEmpty) {
      _filteredDescriptions = searchWorkDescriptions(query);
    } else if (_selectedCategory != null) {
      _filteredDescriptions = getWorkDescriptionsByCategory(_selectedCategory!);
    } else {
      _filteredDescriptions = commonWorkDescriptions;
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      if (value.isNotEmpty) {
        _selectedCategory = null;
      }
      _updateFilteredList();
    });
  }

  void _onCategorySelected(String? category) {
    setState(() {
      _selectedCategory = category;
      _searchController.clear();
      _updateFilteredList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Search field
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search descriptions...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            onChanged: _onSearchChanged,
          ),
        ),

        // Category chips
        SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _buildCategoryChip('All', null),
              ...workDescriptionCategories.map(
                (category) => _buildCategoryChip(category, category),
              ),
            ],
          ),
        ),

        const Divider(height: 1),

        // Description list
        Expanded(
          child: ListView.builder(
            itemCount: _filteredDescriptions.length,
            itemBuilder: (context, index) {
              final wd = _filteredDescriptions[index];
              return _buildDescriptionTile(wd);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryChip(String label, String? category) {
    final isSelected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => _onCategorySelected(category),
        selectedColor: Theme.of(context).colorScheme.primaryContainer,
        checkmarkColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Widget _buildDescriptionTile(WorkDescription wd) {
    return ListTile(
      title: Text(
        wd.title,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text(
            wd.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              wd.category,
              style: TextStyle(fontSize: 11, color: Colors.grey[700]),
            ),
          ),
        ],
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      onTap: () => widget.onSelected(wd),
    );
  }
}

Future<WorkDescription?> showDescriptionPicker(BuildContext context) {
  return showModalBottomSheet<WorkDescription>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) => DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Common Descriptions',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Picker content
          Expanded(
            child: DescriptionPicker(
              onSelected: (wd) => Navigator.pop(context, wd),
            ),
          ),
        ],
      ),
    ),
  );
}
