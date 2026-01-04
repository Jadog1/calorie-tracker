import 'package:flutter/material.dart';
import '../models/habits_analysis.dart';

class AnalysisCard extends StatelessWidget {
  final HabitsAnalysis analysis;

  const AnalysisCard({super.key, required this.analysis});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Summary section
        _buildSection(
          context,
          title: 'Summary',
          icon: Icons.summarize,
          iconColor: Colors.blue,
          child: Text(
            analysis.summary,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        const SizedBox(height: 16),

        // Positive habits section
        if (analysis.positiveHabits.isNotEmpty) ...[
          _buildListSection(
            context,
            title: 'Positive Habits',
            icon: Icons.thumb_up,
            iconColor: Colors.green,
            items: analysis.positiveHabits,
            itemIcon: Icons.check_circle_outline,
            itemIconColor: Colors.green,
          ),
          const SizedBox(height: 16),
        ],

        // Insights section
        if (analysis.insights.isNotEmpty) ...[
          _buildListSection(
            context,
            title: 'Key Insights',
            icon: Icons.lightbulb_outline,
            iconColor: Colors.amber,
            items: analysis.insights,
            itemIcon: Icons.arrow_right,
            itemIconColor: Colors.amber[700],
          ),
          const SizedBox(height: 16),
        ],

        // Areas to improve section
        if (analysis.areasToImprove.isNotEmpty) ...[
          _buildListSection(
            context,
            title: 'Areas to Improve',
            icon: Icons.trending_up,
            iconColor: Colors.orange,
            items: analysis.areasToImprove,
            itemIcon: Icons.flag_outlined,
            itemIconColor: Colors.orange,
          ),
          const SizedBox(height: 16),
        ],

        // Suggestions section
        if (analysis.suggestions.isNotEmpty) ...[
          _buildListSection(
            context,
            title: 'Suggestions',
            icon: Icons.recommend,
            iconColor: Colors.purple,
            items: analysis.suggestions,
            itemIcon: Icons.tips_and_updates_outlined,
            itemIconColor: Colors.purple,
          ),
        ],
      ],
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color iconColor,
    required Widget child,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildListSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<String> items,
    required IconData itemIcon,
    required Color? itemIconColor,
  }) {
    return Card(
      elevation: 2,
      child: ExpansionTile(
        initiallyExpanded: true,
        leading: Icon(icon, color: iconColor, size: 24),
        title: Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: items.map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(itemIcon, size: 20, color: itemIconColor),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
