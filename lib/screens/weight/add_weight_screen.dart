import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import 'package:provider/provider.dart';
import '../../models/weight_entry.dart';
import '../../services/weight_service.dart';
import '../../providers/weight_provider.dart';

class AddWeightScreen extends StatefulWidget {
  final WeightEntry? existingEntry;

  const AddWeightScreen({super.key, this.existingEntry});

  @override
  State<AddWeightScreen> createState() => _AddWeightScreenState();
}

class _AddWeightScreenState extends State<AddWeightScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();
  final WeightService _weightService = WeightService();
  final String userId = FirebaseAuth.instance.currentUser!.uid;

  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    if (widget.existingEntry != null) {
      final entry = widget.existingEntry!;
      _notesController.text = entry.notes ?? '';
      _selectedDate = entry.date;

      // Convert to display unit if needed
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final weightProvider = context.read<WeightProvider>();
        final displayWeight = weightProvider.baseToDisplay(entry.weight);
        _weightController.text = displayWeight.toStringAsFixed(1);
      });
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveWeight() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final inputWeight = double.parse(_weightController.text.trim());
      final weightProvider = context.read<WeightProvider>();
      final weightInKg = weightProvider.displayToBase(inputWeight);

      final entry = WeightEntry(
        id: widget.existingEntry?.id ?? const Uuid().v4(),
        userId: userId,
        weight: weightInKg,
        date: _selectedDate,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      if (widget.existingEntry != null) {
        await _weightService.updateWeight(entry);
      } else {
        await _weightService.addWeight(entry);
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existingEntry != null ? 'Weight updated' : 'Weight logged',
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving weight: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existingEntry != null ? 'Edit Weight' : 'Log Weight',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Weight field
            Consumer<WeightProvider>(
              builder: (context, weightProvider, child) {
                final unitLabel = weightProvider.unit.name;
                final isLbs = weightProvider.unit == WeightUnit.lbs;
                final minWeight = isLbs ? 45.0 : 20.0;
                final maxWeight = isLbs ? 660.0 : 300.0;

                return TextFormField(
                  controller: _weightController,
                  decoration: InputDecoration(
                    labelText: 'Weight ($unitLabel)',
                    hintText: isLbs ? 'e.g., 155.0' : 'e.g., 70.5',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.monitor_weight),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your weight';
                    }
                    final weight = double.tryParse(value.trim());
                    if (weight == null || weight <= 0) {
                      return 'Please enter a valid weight';
                    }
                    if (weight < minWeight || weight > maxWeight) {
                      return 'Please enter a reasonable weight ($minWeight-$maxWeight $unitLabel)';
                    }
                    return null;
                  },
                );
              },
            ),
            const SizedBox(height: 16),

            // Date picker
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Date'),
                subtitle: Text(
                  '${_selectedDate.month}/${_selectedDate.day}/${_selectedDate.year}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: _selectDate,
              ),
            ),
            const SizedBox(height: 16),

            // Notes field
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'e.g., Before breakfast, after workout',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.note),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            // Save button
            FilledButton(
              onPressed: _isLoading ? null : _saveWeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        widget.existingEntry != null
                            ? 'Update Weight'
                            : 'Log Weight',
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
