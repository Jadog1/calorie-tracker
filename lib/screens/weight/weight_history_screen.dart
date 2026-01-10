import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/weight_provider.dart';
import '../../models/weight_entry.dart';
import '../../widgets/add_weight_dialog.dart';

class WeightHistoryScreen extends StatefulWidget {
  const WeightHistoryScreen({super.key});

  @override
  State<WeightHistoryScreen> createState() => _WeightHistoryScreenState();
}

class _WeightHistoryScreenState extends State<WeightHistoryScreen> {
  @override
  void initState() {
    super.initState();
    // Load all weight entries
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WeightProvider>().loadWeightHistory();
    });
  }

  Future<void> _showEditWeightDialog(WeightEntry entry) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AddWeightDialog(
        initialWeight: entry.weight,
        initialDate: entry.date,
        initialNotes: entry.notes,
      ),
    );

    if (result != null && mounted) {
      try {
        final updatedEntry = entry.copyWith(
          weight: result['weight'] as double,
          date: result['date'] as DateTime,
          notes: result['notes'] as String?,
        );

        await context.read<WeightProvider>().updateWeight(updatedEntry);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Weight updated successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error updating weight: $e')));
        }
      }
    }
  }

  Future<void> _confirmDelete(WeightEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Weight Entry'),
        content: Consumer<WeightProvider>(
          builder: (context, weightProvider, child) {
            return Text(
              'Are you sure you want to delete this weight entry (${weightProvider.formatWeight(entry.weight)})?',
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await context.read<WeightProvider>().deleteWeight(entry.id);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Weight deleted successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error deleting weight: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weight History')),
      body: Consumer<WeightProvider>(
        builder: (context, weightProvider, child) {
          if (weightProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (weightProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${weightProvider.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => weightProvider.loadWeightHistory(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final entries = weightProvider.weightHistory;

          if (entries.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.monitor_weight_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No weight entries yet',
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => weightProvider.loadWeightHistory(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                final previousEntry = index < entries.length - 1
                    ? entries[index + 1]
                    : null;

                return Consumer<WeightProvider>(
                  builder: (context, weightProvider, child) {
                    final weightDiffInKg = previousEntry != null
                        ? entry.weight - previousEntry.weight
                        : null;
                    final weightDiff = weightDiffInKg != null
                        ? weightProvider.baseToDisplay(weightDiffInKg)
                        : null;

                    return _buildWeightEntryCard(context, entry, weightDiff);
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildWeightEntryCard(
    BuildContext context,
    WeightEntry entry,
    double? weightDiff,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            Icons.monitor_weight,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
        ),
        title: Row(
          children: [
            Consumer<WeightProvider>(
              builder: (context, weightProvider, child) {
                return Text(
                  weightProvider.formatWeight(entry.weight),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                );
              },
            ),
            if (weightDiff != null) ...[
              const SizedBox(width: 8),
              _buildWeightDiffChip(weightDiff),
            ],
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(DateFormat('EEEE, MMM dd, yyyy').format(entry.date)),
            if (entry.notes != null && entry.notes!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  entry.notes!,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            if (value == 'edit') {
              _showEditWeightDialog(entry);
            } else if (value == 'delete') {
              _confirmDelete(entry);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 20),
                  SizedBox(width: 8),
                  Text('Edit'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 20, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Delete', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightDiffChip(double diff) {
    final isPositive = diff > 0;
    final isNeutral = diff.abs() < 0.1;

    if (isNeutral) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isPositive
            ? Colors.orange.withValues(alpha: 0.1)
            : Colors.green.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPositive ? Icons.arrow_upward : Icons.arrow_downward,
            size: 12,
            color: isPositive ? Colors.orange : Colors.green,
          ),
          const SizedBox(width: 2),
          Text(
            '${diff.abs().toStringAsFixed(1)}',
            style: TextStyle(
              color: isPositive ? Colors.orange : Colors.green,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
