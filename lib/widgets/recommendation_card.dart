import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/meal_recommendation.dart';
import '../services/saved_meal_service.dart';

class RecommendationCard extends StatelessWidget {
  final MealRecommendation recommendation;

  const RecommendationCard({super.key, required this.recommendation});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with meal type badge
            Row(
              children: [
                Expanded(
                  child: Text(
                    recommendation.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(
                  label: Text(
                    recommendation.mealType.toUpperCase(),
                    style: const TextStyle(fontSize: 11),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: _getMealTypeColor(recommendation.mealType),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Calorie info
            Row(
              children: [
                const Icon(
                  Icons.local_fire_department,
                  size: 20,
                  color: Colors.orange,
                ),
                const SizedBox(width: 4),
                Text(
                  '${recommendation.estimatedCalories} cal',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Description
            Text(
              recommendation.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),

            // Ingredients section
            Text(
              'Ingredients:',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: recommendation.ingredients.map((ingredient) {
                return Chip(
                  label: Text(
                    ingredient,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 0,
                  ),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primaryContainer,
                  labelStyle: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),

            // Action button - note to user they can add manually
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () {
                  _showAddMealDialog(context);
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add to Log'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getMealTypeColor(String mealType) {
    switch (mealType.toLowerCase()) {
      case 'breakfast':
        return Colors.amber[200]!;
      case 'lunch':
        return Colors.green[200]!;
      case 'dinner':
        return Colors.blue[200]!;
      case 'snack':
        return Colors.purple[200]!;
      default:
        return Colors.grey[300]!;
    }
  }

  void _showAddMealDialog(BuildContext context) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You must be logged in to save meals')),
        );
      }
      return;
    }

    final savedMealService = SavedMealService();

    // Check if already saved
    final isAlreadySaved = await savedMealService.isMealSaved(
      userId,
      recommendation.name,
    );

    if (!context.mounted) return;

    if (isAlreadySaved) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Already Saved'),
          content: Text(
            '"${recommendation.name}" is already in your saved meals. '
            'You can find it in your meal log when adding a meal.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save Meal'),
        content: Text(
          'Save "${recommendation.name}" (${recommendation.estimatedCalories} cal) '
          'for quick access when logging meals?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              try {
                await savedMealService.saveMeal(
                  userId,
                  recommendation,
                  isAiGenerated: true,
                );

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('"${recommendation.name}" saved!'),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  Navigator.of(context).pop();
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to save meal: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
