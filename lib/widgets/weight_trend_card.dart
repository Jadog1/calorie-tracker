import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/weight_entry.dart';
import '../providers/weight_provider.dart';

class WeightTrendCard extends StatelessWidget {
  final WeightEntry? currentWeight;
  final double? weightChange;
  final int daysAgo;

  const WeightTrendCard({
    super.key,
    required this.currentWeight,
    this.weightChange,
    this.daysAgo = 7,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<WeightProvider>(
      builder: (context, weightProvider, child) {
        final displayWeight = currentWeight != null
            ? weightProvider.baseToDisplay(currentWeight!.weight)
            : null;
        final unitLabel = weightProvider.unit.name;

        return Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current Weight',
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                if (currentWeight != null) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        displayWeight!.toStringAsFixed(1),
                        style: Theme.of(context).textTheme.headlineLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 4),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Text(
                          unitLabel,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (weightChange != null)
                    _buildTrendIndicator(context, weightChange!, unitLabel),
                ] else
                  Text(
                    'No weight data',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: Colors.grey),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTrendIndicator(
    BuildContext context,
    double change,
    String unit,
  ) {
    final isPositive = change > 0;
    final isNeutral = change.abs() < 0.1; // Comparison in display units

    IconData icon;
    Color color;
    String text;

    if (isNeutral) {
      icon = Icons.trending_flat;
      color = Colors.grey;
      text = 'Stable';
    } else if (isPositive) {
      icon = Icons.trending_up;
      color = Colors.orange;
      text = '+${change.toStringAsFixed(1)} $unit';
    } else {
      icon = Icons.trending_down;
      color = Colors.green;
      text = '${change.toStringAsFixed(1)} $unit';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 4),
          Text(
            'from $daysAgo days ago',
            style: TextStyle(color: color, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
