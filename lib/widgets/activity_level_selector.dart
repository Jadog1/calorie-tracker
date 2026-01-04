import 'package:flutter/material.dart';
import '../models/user_profile.dart';

class ActivityLevelSelector extends StatelessWidget {
  final ActivityLevel selectedLevel;
  final Function(ActivityLevel) onLevelChanged;

  const ActivityLevelSelector({
    super.key,
    required this.selectedLevel,
    required this.onLevelChanged,
  });

  String _getActivityLevelLabel(ActivityLevel level) {
    switch (level) {
      case ActivityLevel.sedentary:
        return 'Sedentary';
      case ActivityLevel.light:
        return 'Lightly Active';
      case ActivityLevel.moderate:
        return 'Moderately Active';
      case ActivityLevel.active:
        return 'Very Active';
      case ActivityLevel.veryActive:
        return 'Extremely Active';
    }
  }

  String _getActivityLevelDescription(ActivityLevel level) {
    switch (level) {
      case ActivityLevel.sedentary:
        return 'Little to no exercise';
      case ActivityLevel.light:
        return 'Exercise 1-3 times/week';
      case ActivityLevel.moderate:
        return 'Exercise 4-5 times/week';
      case ActivityLevel.active:
        return 'Daily exercise or intense exercise 3-4 times/week';
      case ActivityLevel.veryActive:
        return 'Intense exercise 6-7 times/week';
    }
  }

  IconData _getActivityLevelIcon(ActivityLevel level) {
    switch (level) {
      case ActivityLevel.sedentary:
        return Icons.airline_seat_recline_normal;
      case ActivityLevel.light:
        return Icons.directions_walk;
      case ActivityLevel.moderate:
        return Icons.directions_run;
      case ActivityLevel.active:
        return Icons.fitness_center;
      case ActivityLevel.veryActive:
        return Icons.sports_gymnastics;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Activity Level', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ...ActivityLevel.values.map((level) {
          final isSelected = selectedLevel == level;
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            elevation: isSelected ? 4 : 1,
            color: isSelected
                ? Theme.of(context).colorScheme.primaryContainer
                : null,
            child: InkWell(
              onTap: () => onLevelChanged(level),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(
                      _getActivityLevelIcon(level),
                      size: 32,
                      color: isSelected
                          ? Theme.of(context).colorScheme.onPrimaryContainer
                          : Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getActivityLevelLabel(level),
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isSelected
                                      ? Theme.of(
                                          context,
                                        ).colorScheme.onPrimaryContainer
                                      : null,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _getActivityLevelDescription(level),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: isSelected
                                      ? Theme.of(
                                          context,
                                        ).colorScheme.onPrimaryContainer
                                      : Theme.of(
                                          context,
                                        ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Icon(
                        Icons.check_circle,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
