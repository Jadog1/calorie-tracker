import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/weight_provider.dart';

class AddWeightDialog extends StatefulWidget {
  final double? initialWeight;
  final DateTime? initialDate;
  final String? initialNotes;

  const AddWeightDialog({
    super.key,
    this.initialWeight,
    this.initialDate,
    this.initialNotes,
  });

  @override
  State<AddWeightDialog> createState() => _AddWeightDialogState();
}

class _AddWeightDialogState extends State<AddWeightDialog> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime.now();

    // Convert to display unit if needed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final weightProvider = context.read<WeightProvider>();
      if (widget.initialWeight != null) {
        final displayWeight = weightProvider.baseToDisplay(
          widget.initialWeight!,
        );
        _weightController.text = displayWeight.toStringAsFixed(1);
      }
    });

    if (widget.initialNotes != null) {
      _notesController.text = widget.initialNotes!;
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final inputWeight = double.parse(_weightController.text);
      final notes = _notesController.text.trim();

      // Convert back to base unit (kg) before returning
      final weightProvider = context.read<WeightProvider>();
      final weightInKg = weightProvider.displayToBase(inputWeight);

      Navigator.of(context).pop({
        'weight': weightInKg,
        'date': _selectedDate,
        'notes': notes.isEmpty ? null : notes,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialWeight != null ? 'Edit Weight' : 'Add Weight'),
      content: Form(
        key: _formKey,
        child: Consumer<WeightProvider>(
          builder: (context, weightProvider, child) {
            final isLbs = weightProvider.unit == WeightUnit.lbs;
            final unitLabel = weightProvider.unit.name;
            final minWeight = isLbs ? 45.0 : 20.0;
            final maxWeight = isLbs ? 660.0 : 300.0;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _weightController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d+\.?\d{0,1}'),
                    ),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Weight ($unitLabel)',
                    hintText: isLbs ? '155.0' : '70.5',
                    border: const OutlineInputBorder(),
                    suffixText: unitLabel,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your weight';
                    }
                    final weight = double.tryParse(value);
                    if (weight == null) {
                      return 'Please enter a valid number';
                    }
                    if (weight < minWeight || weight > maxWeight) {
                      return 'Please enter a reasonable weight ($minWeight-$maxWeight $unitLabel)';
                    }
                    return null;
                  },
                  autofocus: true,
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () => _selectDate(context),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      DateFormat('MMM dd, yyyy').format(_selectedDate),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    hintText: 'Add any notes...',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  maxLength: 200,
                ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
