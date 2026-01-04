import 'package:flutter/material.dart';

class PreferenceChips extends StatelessWidget {
  final List<String> availableOptions;
  final List<String> selectedOptions;
  final Function(List<String>) onSelectionChanged;
  final String label;

  const PreferenceChips({
    super.key,
    required this.availableOptions,
    required this.selectedOptions,
    required this.onSelectionChanged,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: availableOptions.map((option) {
            final isSelected = selectedOptions.contains(option);
            return FilterChip(
              label: Text(option),
              selected: isSelected,
              onSelected: (selected) {
                final updatedSelection = List<String>.from(selectedOptions);
                if (selected) {
                  updatedSelection.add(option);
                } else {
                  updatedSelection.remove(option);
                }
                onSelectionChanged(updatedSelection);
              },
              selectedColor: Theme.of(context).colorScheme.primaryContainer,
              checkmarkColor: Theme.of(context).colorScheme.onPrimaryContainer,
            );
          }).toList(),
        ),
      ],
    );
  }
}

class CustomChipsInput extends StatefulWidget {
  final List<String> items;
  final Function(List<String>) onItemsChanged;
  final String label;
  final String hintText;

  const CustomChipsInput({
    super.key,
    required this.items,
    required this.onItemsChanged,
    required this.label,
    required this.hintText,
  });

  @override
  State<CustomChipsInput> createState() => _CustomChipsInputState();
}

class _CustomChipsInputState extends State<CustomChipsInput> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addItem() {
    final text = _controller.text.trim();
    if (text.isNotEmpty && !widget.items.contains(text)) {
      final updatedItems = List<String>.from(widget.items)..add(text);
      widget.onItemsChanged(updatedItems);
      _controller.clear();
    }
  }

  void _removeItem(String item) {
    final updatedItems = List<String>.from(widget.items)..remove(item);
    widget.onItemsChanged(updatedItems);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: widget.hintText,
            suffixIcon: IconButton(
              icon: const Icon(Icons.add),
              onPressed: _addItem,
            ),
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (_) => _addItem(),
        ),
        const SizedBox(height: 8),
        if (widget.items.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.items.map((item) {
              return Chip(
                label: Text(item),
                onDeleted: () => _removeItem(item),
                deleteIcon: const Icon(Icons.close, size: 18),
              );
            }).toList(),
          ),
      ],
    );
  }
}
