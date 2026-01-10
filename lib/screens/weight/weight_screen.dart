import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/weight_provider.dart';
import '../../widgets/weight_trend_card.dart';
import '../../widgets/add_weight_dialog.dart';
import 'weight_history_screen.dart';

class WeightScreen extends StatefulWidget {
  const WeightScreen({super.key});

  @override
  State<WeightScreen> createState() => _WeightScreenState();
}

class _WeightScreenState extends State<WeightScreen> {
  @override
  void initState() {
    super.initState();
    // Load recent weight entries
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WeightProvider>().loadWeightHistory(limit: 5);
    });
  }

  Future<void> _showAddWeightDialog() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => const AddWeightDialog(),
    );

    if (result != null && mounted) {
      try {
        await context.read<WeightProvider>().addWeight(
          weight: result['weight'] as double,
          date: result['date'] as DateTime,
          notes: result['notes'] as String?,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Weight added successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error adding weight: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weight Tracking'),
        actions: [
          Consumer<WeightProvider>(
            builder: (context, weightProvider, child) {
              return TextButton(
                onPressed: () {
                  final newUnit = weightProvider.unit == WeightUnit.kg
                      ? WeightUnit.lbs
                      : WeightUnit.kg;
                  weightProvider.setUnit(newUnit);
                },
                child: Text(
                  weightProvider.unit.name.toUpperCase(),
                  style: const TextStyle(color: Colors.white),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const WeightHistoryScreen(),
                ),
              );
            },
            tooltip: 'View full history',
          ),
        ],
      ),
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
                    onPressed: () => weightProvider.loadWeightHistory(limit: 5),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final recentEntries = weightProvider.weightHistory;
          final latestWeight = weightProvider.latestWeight;
          final weightChange = weightProvider.getWeightChange(daysAgo: 7);

          return RefreshIndicator(
            onRefresh: () => weightProvider.loadWeightHistory(limit: 5),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Weight trend card
                WeightTrendCard(
                  currentWeight: latestWeight,
                  weightChange: weightChange,
                  daysAgo: 7,
                ),
                const SizedBox(height: 24),

                // Recent entries header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Entries',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (recentEntries.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const WeightHistoryScreen(),
                            ),
                          );
                        },
                        child: const Text('View All'),
                      ),
                  ],
                ),
                const SizedBox(height: 12),

                // Recent entries list
                if (recentEntries.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        children: [
                          Icon(
                            Icons.monitor_weight_outlined,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No weight entries yet',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap the + button to add your first entry',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...recentEntries.map(
                    (entry) => _buildWeightEntryCard(context, entry),
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'weight_screen_fab',
        onPressed: _showAddWeightDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Weight'),
      ),
    );
  }

  Widget _buildWeightEntryCard(BuildContext context, entry) {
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
        title: Consumer<WeightProvider>(
          builder: (context, weightProvider, child) {
            return Text(
              weightProvider.formatWeight(entry.weight),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            );
          },
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(DateFormat('MMM dd, yyyy').format(entry.date)),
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
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const WeightHistoryScreen(),
            ),
          );
        },
      ),
    );
  }
}
