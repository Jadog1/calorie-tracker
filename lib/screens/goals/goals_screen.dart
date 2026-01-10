import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/goal.dart';
import '../../services/goal_service.dart';
import '../../widgets/goal_progress.dart';
import '../../providers/weight_provider.dart';
import 'package:provider/provider.dart';
import 'edit_goal_screen.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final GoalService _goalService = GoalService();
  final String _userId = FirebaseAuth.instance.currentUser!.uid;

  Goal? _activeGoal;
  List<Goal> _goalHistory = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final activeGoal = await _goalService.getActiveGoal(_userId);
      final history = await _goalService.getGoalHistory(_userId);

      setState(() {
        _activeGoal = activeGoal;
        _goalHistory = history;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading goals: $e')));
      }
    }
  }

  Future<void> _navigateToEditGoal([Goal? goal]) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => EditGoalScreen(goal: goal)),
    );

    // Reload goals if a goal was created/edited
    if (result == true) {
      _loadGoals();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Goals'),
        actions: [
          if (_activeGoal != null)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _navigateToEditGoal(_activeGoal),
              tooltip: 'Edit Goal',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(onRefresh: _loadGoals, child: _buildBody()),
      floatingActionButton: _activeGoal == null
          ? FloatingActionButton.extended(
              heroTag: 'goals_fab',
              onPressed: () => _navigateToEditGoal(),
              icon: const Icon(Icons.add),
              label: const Text('Create Goal'),
            )
          : null,
    );
  }

  Widget _buildBody() {
    if (_activeGoal == null && _goalHistory.isEmpty) {
      return _buildEmptyState();
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_activeGoal != null) ...[
            _buildActiveGoalSection(),
            const SizedBox(height: 24),
          ],
          if (_goalHistory.isNotEmpty) _buildGoalHistorySection(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.flag, size: 100, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No Goals Yet',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'Create a goal to start tracking your progress',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _navigateToEditGoal(),
              icon: const Icon(Icons.add),
              label: const Text('Create Your First Goal'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveGoalSection() {
    final goal = _activeGoal!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Active Goal',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            TextButton.icon(
              onPressed: () => _navigateToEditGoal(),
              icon: const Icon(Icons.add),
              label: const Text('New Goal'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GoalProgress(goal: goal, userId: _userId),
        const SizedBox(height: 16),
        _buildGoalDetailsCard(goal),
      ],
    );
  }

  Widget _buildGoalDetailsCard(Goal goal) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Goal Details',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              'Daily Calorie Target',
              '${goal.dailyCalorieTarget} cal',
              Icons.restaurant,
            ),
            if (goal.targetWeight != null)
              Consumer<WeightProvider>(
                builder: (context, weightProvider, child) {
                  return _buildDetailRow(
                    'Target Weight',
                    weightProvider.formatWeight(goal.targetWeight!),
                    Icons.monitor_weight,
                  );
                },
              ),
            _buildDetailRow(
              'Start Date',
              _formatDate(goal.startDate),
              Icons.calendar_today,
            ),
            if (goal.targetDate != null)
              _buildDetailRow(
                'Target Date',
                _formatDate(goal.targetDate!),
                Icons.event,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalHistorySection() {
    // Filter out the active goal from history if it exists
    final historyItems = _activeGoal != null
        ? _goalHistory.where((g) => g.id != _activeGoal!.id).toList()
        : _goalHistory;

    if (historyItems.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Goal History',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ...historyItems.map((goal) => _buildHistoryCard(goal)),
      ],
    );
  }

  Widget _buildHistoryCard(Goal goal) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: ListTile(
        leading: Icon(
          _getGoalIcon(goal.goalType),
          color: _getGoalColor(goal.goalType),
        ),
        title: Text(_getGoalTypeName(goal.goalType)),
        subtitle: Text(
          '${_formatDate(goal.startDate)} - ${goal.targetDate != null ? _formatDate(goal.targetDate!) : 'No end date'}\n${goal.dailyCalorieTarget} cal/day',
        ),
        trailing: goal.isActive
            ? const Chip(
                label: Text('Active'),
                backgroundColor: Colors.green,
                labelStyle: TextStyle(color: Colors.white),
              )
            : null,
        onTap: () {
          _showGoalDetailsDialog(goal);
        },
      ),
    );
  }

  void _showGoalDetailsDialog(Goal goal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_getGoalTypeName(goal.goalType)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDialogDetailRow('Start Date', _formatDate(goal.startDate)),
            if (goal.targetDate != null)
              _buildDialogDetailRow(
                'Target Date',
                _formatDate(goal.targetDate!),
              ),
            _buildDialogDetailRow(
              'Daily Calories',
              '${goal.dailyCalorieTarget} cal',
            ),
            if (goal.targetWeight != null)
              Consumer<WeightProvider>(
                builder: (context, weightProvider, child) {
                  return _buildDialogDetailRow(
                    'Target Weight',
                    weightProvider.formatWeight(goal.targetWeight!),
                  );
                },
              ),
            _buildDialogDetailRow(
              'Status',
              goal.isActive ? 'Active' : 'Inactive',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  IconData _getGoalIcon(GoalType type) {
    switch (type) {
      case GoalType.weightLoss:
        return Icons.trending_down;
      case GoalType.weightGain:
        return Icons.trending_up;
      case GoalType.maintenance:
        return Icons.trending_flat;
    }
  }

  Color _getGoalColor(GoalType type) {
    switch (type) {
      case GoalType.weightLoss:
        return Colors.blue;
      case GoalType.weightGain:
        return Colors.green;
      case GoalType.maintenance:
        return Colors.orange;
    }
  }

  String _getGoalTypeName(GoalType type) {
    switch (type) {
      case GoalType.weightLoss:
        return 'Weight Loss';
      case GoalType.weightGain:
        return 'Weight Gain';
      case GoalType.maintenance:
        return 'Weight Maintenance';
    }
  }
}
