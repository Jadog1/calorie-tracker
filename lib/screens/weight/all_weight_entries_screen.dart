import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../models/weight_entry.dart';
import '../../services/weight_service.dart';
import '../../providers/weight_provider.dart';
import 'add_weight_screen.dart';

class AllWeightEntriesScreen extends StatefulWidget {
  const AllWeightEntriesScreen({super.key});

  @override
  State<AllWeightEntriesScreen> createState() => _AllWeightEntriesScreenState();
}

class _AllWeightEntriesScreenState extends State<AllWeightEntriesScreen> {
  final WeightService _weightService = WeightService();
  List<WeightEntry> _weightEntries = [];
  bool _isLoading = true;
  DateTime _selectedStartDate = DateTime.now().subtract(
    const Duration(days: 90),
  );
  DateTime _selectedEndDate = DateTime.now();
  bool _showChart = true;

  @override
  void initState() {
    super.initState();
    _loadWeightEntries();
  }

  Future<void> _loadWeightEntries() async {
    setState(() => _isLoading = true);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final entries = await _weightService.getWeightHistory(user.uid);

      setState(() {
        _weightEntries = entries;
        // Sort by date descending (most recent first)
        _weightEntries.sort((a, b) => b.date.compareTo(a.date));
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading weight entries: $e')),
        );
      }
    }
  }

  Future<void> _deleteWeightEntry(WeightEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Weight Entry'),
        content: Consumer<WeightProvider>(
          builder: (context, weightProvider, child) {
            return Text(
              'Are you sure you want to delete the weight entry of '
              '${weightProvider.formatWeight(entry.weight)} from '
              '${DateFormat('MMM d, yyyy').format(entry.date)}?',
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _weightService.deleteWeight(
          FirebaseAuth.instance.currentUser!.uid,
          entry.id,
        );
        _loadWeightEntries();
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Weight entry deleted')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error deleting entry: $e')));
        }
      }
    }
  }

  Future<void> _editWeightEntry(WeightEntry entry) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddWeightScreen(existingEntry: entry),
      ),
    );

    if (result == true) {
      _loadWeightEntries();
    }
  }

  Future<void> _showDateRangePicker() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(
        start: _selectedStartDate,
        end: _selectedEndDate,
      ),
    );

    if (picked != null) {
      setState(() {
        _selectedStartDate = picked.start;
        _selectedEndDate = picked.end;
      });
      _loadWeightEntries();
    }
  }

  @override
  Widget build(BuildContext context) {
    final stats = _calculateStats();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weight History'),
        actions: [
          IconButton(
            icon: Icon(_showChart ? Icons.list : Icons.show_chart),
            onPressed: () {
              setState(() => _showChart = !_showChart);
            },
            tooltip: _showChart ? 'Show List' : 'Show Chart',
          ),
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: _showDateRangePicker,
            tooltip: 'Date Range',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadWeightEntries,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          // Statistics card
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Statistics',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${DateFormat('MMM d').format(_selectedStartDate)} - ${DateFormat('MMM d').format(_selectedEndDate)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Consumer<WeightProvider>(
                        builder: (context, weightProvider, child) {
                          return _buildStatItem(
                            'Current',
                            stats['current'] != null
                                ? weightProvider.formatWeight(stats['current']!)
                                : '-',
                            Colors.blue,
                          );
                        },
                      ),
                      Consumer<WeightProvider>(
                        builder: (context, weightProvider, child) {
                          final change = stats['change'];
                          final displayChange = change != null
                              ? weightProvider.baseToDisplay(change)
                              : null;
                          final unit = weightProvider.unit.name;

                          return _buildStatItem(
                            'Change',
                            displayChange != null
                                ? '${displayChange >= 0 ? '+' : ''}${displayChange.toStringAsFixed(1)} $unit'
                                : '-',
                            displayChange != null && displayChange < 0
                                ? Colors.green
                                : Colors.red,
                          );
                        },
                      ),
                      Consumer<WeightProvider>(
                        builder: (context, weightProvider, child) {
                          return _buildStatItem(
                            'Average',
                            stats['average'] != null
                                ? weightProvider.formatWeight(stats['average']!)
                                : '-',
                            Colors.purple,
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Chart or List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _weightEntries.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.monitor_weight_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No weight entries found',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try adjusting your date range',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  )
                : _showChart
                ? _buildChart()
                : _buildList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'all_weight_fab',
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddWeightScreen()),
          );
          if (result == true) {
            _loadWeightEntries();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildChart() {
    if (_weightEntries.length < 2) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.show_chart,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Need at least 2 entries to show chart',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      );
    }

    // Sort entries by date ascending for chart
    final sortedEntries = List<WeightEntry>.from(_weightEntries)
      ..sort((a, b) => a.date.compareTo(b.date));

    final spots = sortedEntries.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.weight);
    }).toList();

    final minWeight = sortedEntries
        .map((e) => e.weight)
        .reduce((a, b) => a < b ? a : b);
    final maxWeight = sortedEntries
        .map((e) => e.weight)
        .reduce((a, b) => a > b ? a : b);
    final padding = (maxWeight - minWeight) * 0.1;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: true),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 50,
                getTitlesWidget: (value, meta) {
                  return Consumer<WeightProvider>(
                    builder: (context, weightProvider, child) {
                      final displayValue = weightProvider.baseToDisplay(value);
                      return Text(
                        '${displayValue.toStringAsFixed(0)} ${weightProvider.unit.name}',
                        style: const TextStyle(fontSize: 10),
                      );
                    },
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 &&
                      value.toInt() < sortedEntries.length) {
                    final entry = sortedEntries[value.toInt()];
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        DateFormat('M/d').format(entry.date),
                        style: const TextStyle(fontSize: 10),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(show: true),
          minY: minWeight - padding,
          maxY: maxWeight + padding,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: Theme.of(context).colorScheme.primary,
              barWidth: 3,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              ),
            ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  final entry = sortedEntries[spot.x.toInt()];
                  return LineTooltipItem(
                    '${context.read<WeightProvider>().formatWeight(entry.weight)}\n${DateFormat('MMM d').format(entry.date)}',
                    const TextStyle(color: Colors.white),
                  );
                }).toList();
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildList() {
    return RefreshIndicator(
      onRefresh: _loadWeightEntries,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _weightEntries.length,
        itemBuilder: (context, index) {
          final entry = _weightEntries[index];
          final previousEntry = index < _weightEntries.length - 1
              ? _weightEntries[index + 1]
              : null;
          final change = previousEntry != null
              ? entry.weight - previousEntry.weight
              : null;

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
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
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  );
                },
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(DateFormat('EEEE, MMM d, yyyy').format(entry.date)),
                  if (change != null)
                    Consumer<WeightProvider>(
                      builder: (context, weightProvider, child) {
                        final displayChange = weightProvider.baseToDisplay(
                          change,
                        );
                        final unit = weightProvider.unit.name;
                        return Row(
                          children: [
                            Icon(
                              displayChange < 0
                                  ? Icons.trending_down
                                  : Icons.trending_up,
                              size: 16,
                              color: displayChange < 0
                                  ? Colors.green
                                  : Colors.red,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${displayChange >= 0 ? '+' : ''}${displayChange.toStringAsFixed(1)} $unit',
                              style: TextStyle(
                                color: displayChange < 0
                                    ? Colors.green
                                    : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  if (entry.notes != null && entry.notes!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        entry.notes!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                ],
              ),
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    _editWeightEntry(entry);
                  } else if (value == 'delete') {
                    _deleteWeightEntry(entry);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Map<String, double?> _calculateStats() {
    if (_weightEntries.isEmpty) {
      return {'current': null, 'change': null, 'average': null};
    }

    final current = _weightEntries.first.weight;
    final oldest = _weightEntries.last.weight;
    final change = current - oldest;
    final average =
        _weightEntries.fold<double>(0, (sum, entry) => sum + entry.weight) /
        _weightEntries.length;

    return {'current': current, 'change': change, 'average': average};
  }
}
