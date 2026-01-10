import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/meal_entry.dart';
import '../../models/food_search_result.dart';
import '../../models/serving.dart';
import '../../models/saved_meal.dart';
import '../../models/meal_recommendation.dart';
import '../../providers/meal_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/saved_meal_service.dart';
import '../../widgets/food_search.dart';
import '../../widgets/meal_suggestions.dart';

/// Screen for adding or editing meal entries
class AddMealScreen extends StatefulWidget {
  final MealEntry? mealToEdit;

  const AddMealScreen({super.key, this.mealToEdit});

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();
  final SavedMealService _savedMealService = SavedMealService();

  // Form fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _caloriesController = TextEditingController();
  final TextEditingController _proteinController = TextEditingController();
  final TextEditingController _carbsController = TextEditingController();
  final TextEditingController _fatController = TextEditingController();
  final TextEditingController _servingAmountController =
      TextEditingController();

  DateTime _selectedDate = DateTime.now();
  MealType _selectedMealType = MealType.breakfast;

  // For search mode
  FoodSearchResult? _selectedFood;
  Serving? _selectedServing;

  // Batch meal additions
  final List<MealEntry> _batchMeals = [];
  bool _isBatchExpanded = false; // Collapsible state for batch summary

  bool _isSaving = false;

  // Templates state
  List<SavedMeal> _savedMeals = [];
  bool _isLoadingSavedMeals = false;
  String _templateSearchQuery = '';
  String _templateSortOption =
      'last_used'; // last_used, created_at, alphabetical

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);

    // Initialize with editing data if provided
    if (widget.mealToEdit != null) {
      final meal = widget.mealToEdit!;
      _nameController.text = meal.name;
      _caloriesController.text = meal.calories.toString();
      _proteinController.text = meal.protein?.toString() ?? '';
      _carbsController.text = meal.carbs?.toString() ?? '';
      _fatController.text = meal.fat?.toString() ?? '';
      _selectedDate = meal.date;
      _selectedMealType = meal.mealType;

      // If editing, go to manual tab
      _tabController.index = 1;
    } else {
      _servingAmountController.text = '1';
      // Smart auto-select meal type based on current time
      _selectedMealType = _getSmartMealType();
    }

    _loadSavedMeals();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _servingAmountController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _onFoodSelected(FoodSearchResult food) {
    setState(() {
      _selectedFood = food;
      _selectedServing = food.servings.isNotEmpty ? food.servings.first : null;
      _servingAmountController.text = '1';
    });

    // Show serving selector dialog
    _showServingSelector(food);
  }

  void _onSuggestionSelected(MealEntry meal) {
    // Pre-fill the manual entry form with the suggested meal
    setState(() {
      _nameController.text = meal.name;
      _caloriesController.text = meal.calories.toString();
      _proteinController.text = meal.protein?.toString() ?? '';
      _carbsController.text = meal.carbs?.toString() ?? '';
      _fatController.text = meal.fat?.toString() ?? '';
      // Keep selected meal type as is, per user workflow
      // _selectedMealType = meal.mealType;
      _tabController.index = 1; // Switch to manual entry tab
    });
  }

  void _addSuggestionToBatch(MealEntry suggestion) {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.user == null) return;

    final meal = MealEntry(
      id: '${DateTime.now().millisecondsSinceEpoch}_${_batchMeals.length}',
      userId: authProvider.user!.uid,
      name: suggestion.name,
      calories: suggestion.calories,
      protein: suggestion.protein,
      carbs: suggestion.carbs,
      fat: suggestion.fat,
      mealType: _selectedMealType,
      date: _selectedDate,
      foodId: suggestion.foodId,
      servingId: suggestion.servingId,
      servingAmount: suggestion.servingAmount,
      isManualEntry: suggestion.isManualEntry,
      createdAt: DateTime.now(),
    );

    setState(() {
      _batchMeals.add(meal);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${suggestion.name} added to batch')),
    );
  }

  void _showServingSelector(FoodSearchResult food) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) {
          return StatefulBuilder(
            builder: (context, setModalState) {
              return Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                food.foodName,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                        if (food.brandName != null)
                          Text(
                            food.brandName!,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                      ],
                    ),
                  ),

                  // Serving amount input
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      controller: _servingAmountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Serving Amount',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => setModalState(() {}),
                    ),
                  ),

                  // Servings list
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: food.servings.length,
                      itemBuilder: (context, index) {
                        final serving = food.servings[index];
                        final isSelected = _selectedServing == serving;
                        final servingAmount =
                            double.tryParse(_servingAmountController.text) ??
                            1.0;

                        return RadioListTile<Serving>(
                          value: serving,
                          groupValue: _selectedServing,
                          onChanged: (value) {
                            setModalState(() {
                              _selectedServing = value;
                            });
                            setState(() {
                              _selectedServing = value;
                            });
                          },
                          title: Text(serving.description),
                          subtitle: Text(
                            '${(serving.calories * servingAmount).toStringAsFixed(0)} kcal • '
                            'P: ${(serving.protein * servingAmount).toStringAsFixed(1)}g • '
                            'C: ${(serving.carbs * servingAmount).toStringAsFixed(1)}g • '
                            'F: ${(serving.fat * servingAmount).toStringAsFixed(1)}g',
                          ),
                          selected: isSelected,
                        );
                      },
                    ),
                  ),

                  // Add buttons
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _selectedServing != null
                                ? () {
                                    Navigator.pop(context);
                                    _addMealToBatch();
                                  }
                                : null,
                            child: const Text('Add to Batch'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _selectedServing != null
                                ? () {
                                    Navigator.pop(context);
                                    _saveMealFromSearch();
                                  }
                                : null,
                            child: const Text('Save Now'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _saveMealFromSearch() async {
    if (_selectedFood == null || _selectedServing == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a food and serving')),
      );
      return;
    }

    final servingAmount = double.tryParse(_servingAmountController.text) ?? 1.0;
    final authProvider = context.read<AuthProvider>();
    final mealProvider = context.read<MealProvider>();

    if (authProvider.user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User not authenticated')));
      return;
    }

    setState(() => _isSaving = true);

    try {
      final meal = MealEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: authProvider.user!.uid,
        name: _selectedFood!.foodName,
        calories: _selectedServing!.calories * servingAmount,
        protein: _selectedServing!.protein * servingAmount,
        carbs: _selectedServing!.carbs * servingAmount,
        fat: _selectedServing!.fat * servingAmount,
        mealType: _selectedMealType,
        date: _selectedDate,
        foodId: _selectedFood!.foodId,
        servingId: _selectedServing!.servingId,
        servingAmount: servingAmount,
        isManualEntry: false,
        createdAt: DateTime.now(),
      );

      await mealProvider.addMeal(meal);

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to save meal: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _addMealToBatch() {
    if (_selectedFood == null || _selectedServing == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a food and serving')),
      );
      return;
    }

    final servingAmount = double.tryParse(_servingAmountController.text) ?? 1.0;
    final authProvider = context.read<AuthProvider>();

    if (authProvider.user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User not authenticated')));
      return;
    }

    final meal = MealEntry(
      id: '${DateTime.now().millisecondsSinceEpoch}_${_batchMeals.length}',
      userId: authProvider.user!.uid,
      name: _selectedFood!.foodName,
      calories: _selectedServing!.calories * servingAmount,
      protein: _selectedServing!.protein * servingAmount,
      carbs: _selectedServing!.carbs * servingAmount,
      fat: _selectedServing!.fat * servingAmount,
      mealType: _selectedMealType,
      date: _selectedDate,
      foodId: _selectedFood!.foodId,
      servingId: _selectedServing!.servingId,
      servingAmount: servingAmount,
      isManualEntry: false,
      createdAt: DateTime.now(),
    );

    setState(() {
      _batchMeals.add(meal);
      // Reset selections
      _selectedFood = null;
      _selectedServing = null;
      _servingAmountController.text = '1';
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${meal.name} added to batch')));
  }

  void _addManualMealToBatch() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final authProvider = context.read<AuthProvider>();

    if (authProvider.user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User not authenticated')));
      return;
    }

    final meal = MealEntry(
      id: '${DateTime.now().millisecondsSinceEpoch}_${_batchMeals.length}',
      userId: authProvider.user!.uid,
      name: _nameController.text.trim(),
      calories: double.parse(_caloriesController.text),
      protein: _proteinController.text.isNotEmpty
          ? double.parse(_proteinController.text)
          : null,
      carbs: _carbsController.text.isNotEmpty
          ? double.parse(_carbsController.text)
          : null,
      fat: _fatController.text.isNotEmpty
          ? double.parse(_fatController.text)
          : null,
      mealType: _selectedMealType,
      date: _selectedDate,
      isManualEntry: true,
      createdAt: DateTime.now(),
    );

    setState(() {
      _batchMeals.add(meal);
      // Reset form
      _nameController.clear();
      _caloriesController.clear();
      _proteinController.clear();
      _carbsController.clear();
      _fatController.clear();
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${meal.name} added to batch')));
  }

  void _removeMealFromBatch(int index) {
    setState(() {
      _batchMeals.removeAt(index);
    });
  }

  Future<void> _saveAllMeals({bool saveAsTemplate = false}) async {
    if (_batchMeals.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No meals to save')));
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final mealProvider = context.read<MealProvider>();

    if (authProvider.user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User not authenticated')));
      return;
    }

    setState(() => _isSaving = true);

    try {
      // If requested, save as template
      if (saveAsTemplate) {
        final success = await _showSaveAsTemplateDialog(authProvider.user!.uid);
        if (!success) {
          return;
        }
      }

      // Save all meals
      for (final meal in _batchMeals) {
        await mealProvider.addMeal(meal);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${_batchMeals.length} meal(s) saved')),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to save meals: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<bool> _showSaveAsTemplateDialog(String userId) async {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save as Template'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Template Name',
                hintText: 'e.g., My Breakfast Combo',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                hintText: 'e.g., High protein breakfast',
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a name')),
                );
                return;
              }
              Navigator.pop(context, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == true && nameController.text.trim().isNotEmpty) {
      // Calculate totals
      final totalCalories = _batchMeals.fold<double>(
        0,
        (sum, meal) => sum + meal.calories,
      );

      // Combine all ingredients/meal names
      final ingredients = _batchMeals.map((m) => m.name).toList();

      final savedMeal = SavedMeal(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        name: nameController.text.trim(),
        description: descriptionController.text.trim().isNotEmpty
            ? descriptionController.text.trim()
            : 'Contains ${_batchMeals.length} item(s)',
        estimatedCalories: totalCalories.round(),
        mealType: _selectedMealType.toString().split('.').last,
        ingredients: ingredients,
        savedAt: DateTime.now(),
      );

      final newSavedMeal = await _savedMealService.saveMeal(
        userId,
        // Convert SavedMeal to MealRecommendation format
        _convertSavedMealToRecommendation(savedMeal),
      );

      // Update local state
      setState(() {
        _savedMeals.insert(0, newSavedMeal);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Template saved successfully')),
        );
      }
      return true;
    }
    return false;
  }

  // Helper to convert SavedMeal format
  MealRecommendation _convertSavedMealToRecommendation(SavedMeal meal) {
    // Create a simple object that matches MealRecommendation structure
    return MealRecommendation(
      name: meal.name,
      description: meal.description,
      estimatedCalories: meal.estimatedCalories,
      mealType: meal.mealType,
      ingredients: meal.ingredients,
    );
  }

  void _onSavedMealSelected(SavedMeal savedMeal) async {
    // Add all items from the saved meal template to batch
    final authProvider = context.read<AuthProvider>();

    if (authProvider.user == null) {
      return;
    }

    // For saved meals, we'll create a single combined entry
    // or you could parse the ingredients to create multiple entries
    final meal = MealEntry(
      id: '${DateTime.now().millisecondsSinceEpoch}_${_batchMeals.length}',
      userId: authProvider.user!.uid,
      name: savedMeal.name,
      calories: savedMeal.estimatedCalories.toDouble(),
      protein: null,
      carbs: null,
      fat: null,
      mealType: _selectedMealType,
      date: _selectedDate,
      isManualEntry: true,
      createdAt: DateTime.now(),
    );

    setState(() {
      _batchMeals.add(meal);
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${savedMeal.name} added to batch')));

    // Update last used timestamp
    await _savedMealService.updateLastUsed(
      authProvider.user!.uid,
      savedMeal.id,
    );
    // Refresh list locally to reflect last used time changes immediately if we want,
    // or just rely on next load. For sorting to update we should reload or update local state.
    // Let's update local state manually to avoid network call
    setState(() {
      final index = _savedMeals.indexWhere((m) => m.id == savedMeal.id);
      if (index != -1) {
        // Create a copy with updated lastUsed
        final updatedMeal = SavedMeal(
          id: savedMeal.id,
          userId: savedMeal.userId,
          name: savedMeal.name,
          description: savedMeal.description,
          estimatedCalories: savedMeal.estimatedCalories,
          mealType: savedMeal.mealType,
          ingredients: savedMeal.ingredients,
          savedAt: savedMeal.savedAt,
          isAiGenerated: savedMeal.isAiGenerated,
          originalAiResponse: savedMeal.originalAiResponse,
          lastUsed: DateTime.now(),
        );
        _savedMeals[index] = updatedMeal;
      }
    });
  }

  Future<void> _loadSavedMeals() async {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.user == null) return;

    setState(() => _isLoadingSavedMeals = true);

    try {
      final meals = await _savedMealService.getSavedMeals(
        authProvider.user!.uid,
      );
      if (mounted) {
        setState(() {
          _savedMeals = meals;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to load templates: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingSavedMeals = false);
      }
    }
  }

  Future<void> _saveMealManual() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final mealProvider = context.read<MealProvider>();

    if (authProvider.user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User not authenticated')));
      return;
    }

    setState(() => _isSaving = true);

    try {
      final meal = MealEntry(
        id:
            widget.mealToEdit?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        userId: authProvider.user!.uid,
        name: _nameController.text.trim(),
        calories: double.parse(_caloriesController.text),
        protein: _proteinController.text.isNotEmpty
            ? double.parse(_proteinController.text)
            : null,
        carbs: _carbsController.text.isNotEmpty
            ? double.parse(_carbsController.text)
            : null,
        fat: _fatController.text.isNotEmpty
            ? double.parse(_fatController.text)
            : null,
        mealType: _selectedMealType,
        date: _selectedDate,
        foodId: widget.mealToEdit?.foodId,
        servingId: widget.mealToEdit?.servingId,
        servingAmount: widget.mealToEdit?.servingAmount,
        isManualEntry: true,
        createdAt: widget.mealToEdit?.createdAt ?? DateTime.now(),
      );

      if (widget.mealToEdit != null) {
        await mealProvider.updateMeal(meal);
      } else {
        await mealProvider.addMeal(meal);
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to save meal: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalBatchCalories = _batchMeals.fold<double>(
      0,
      (sum, meal) => sum + meal.calories,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mealToEdit != null ? 'Edit Meal' : 'Add Meal'),
        bottom: widget.mealToEdit == null
            ? TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Search'),
                  Tab(text: 'Manual'),
                  Tab(text: 'Templates'),
                  Tab(text: 'Suggestions'),
                ],
              )
            : null,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Date and meal type selector (always visible)
            Card(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              elevation: 0,
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    // Date picker
                    Expanded(
                      flex: 4,
                      child: InkWell(
                        onTap: () => _selectDate(context),
                        borderRadius: BorderRadius.circular(4),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Date',
                            border: OutlineInputBorder(),
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            suffixIcon: Icon(Icons.calendar_today, size: 18),
                          ),
                          child: Text(
                            DateFormat.MMMd().format(_selectedDate),
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Meal type selector
                    Expanded(
                      flex: 5,
                      child: DropdownButtonFormField<MealType>(
                        value: _selectedMealType,
                        decoration: const InputDecoration(
                          labelText: 'Meal Type',
                          border: OutlineInputBorder(),
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                        items: MealType.values.map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(
                              _getMealTypeName(type),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedMealType = value;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Content based on selected tab
            Expanded(
              child: widget.mealToEdit != null
                  ? _buildManualEntryForm()
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        FoodSearchWidget(onFoodSelected: _onFoodSelected),
                        _buildManualEntryForm(),
                        _buildSavedMealsTab(),
                        MealSuggestionsWidget(
                          onMealSelected: _onSuggestionSelected,
                          onAddToBatch: _addSuggestionToBatch,
                          mealType: _selectedMealType,
                        ),
                      ],
                    ),
            ),

            // Batch summary section (only show when not editing and batch has items)
            if (widget.mealToEdit == null && _batchMeals.isNotEmpty)
              _buildBatchSummary(totalBatchCalories),
          ],
        ),
      ),
    );
  }

  Widget _buildManualEntryForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Name field
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Meal Name*',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a meal name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Calories field (required)
            TextFormField(
              controller: _caloriesController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Calories*',
                border: OutlineInputBorder(),
                suffixText: 'kcal',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter calories';
                }
                if (double.tryParse(value) == null) {
                  return 'Please enter a valid number';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Protein field (optional)
            TextFormField(
              controller: _proteinController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Protein (optional)',
                border: OutlineInputBorder(),
                suffixText: 'g',
              ),
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Carbs field (optional)
            TextFormField(
              controller: _carbsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Carbs (optional)',
                border: OutlineInputBorder(),
                suffixText: 'g',
              ),
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Fat field (optional)
            TextFormField(
              controller: _fatController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Fat (optional)',
                border: OutlineInputBorder(),
                suffixText: 'g',
              ),
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Save button
            if (widget.mealToEdit != null)
              ElevatedButton(
                onPressed: _isSaving ? null : _saveMealManual,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Update Meal'),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _addManualMealToBatch,
                      child: const Text('Add to Batch'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveMealManual,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onPrimary,
                      ),
                      child: _isSaving
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            )
                          : const Text('Save Now'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  String _getMealTypeName(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.dinner:
        return 'Dinner';
      case MealType.snack:
        return 'Snack';
    }
  }

  /// Smart meal type selection based on current time
  /// 3am-11am: Breakfast
  /// 11am-2pm: Lunch
  /// 2pm-5pm: Snack
  /// 5pm-9pm: Dinner
  /// 9pm-3am: Snack
  MealType _getSmartMealType() {
    final hour = DateTime.now().hour;

    if (hour >= 3 && hour < 11) {
      return MealType.breakfast;
    } else if (hour >= 11 && hour < 14) {
      return MealType.lunch;
    } else if (hour >= 14 && hour < 17) {
      return MealType.snack;
    } else if (hour >= 17 && hour < 21) {
      return MealType.dinner;
    } else {
      // 9pm-3am
      return MealType.snack;
    }
  }

  Widget _buildBatchSummary(double totalCalories) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Collapsible Header
          InkWell(
            onTap: () {
              setState(() {
                _isBatchExpanded = !_isBatchExpanded;
              });
            },
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    _isBatchExpanded ? Icons.expand_more : Icons.expand_less,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${_batchMeals.length} items • ${totalCalories.toStringAsFixed(0)} kcal',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const Spacer(),
                  if (!_isBatchExpanded)
                    TextButton.icon(
                      onPressed: _isSaving
                          ? null
                          : () => _saveAllMeals(saveAsTemplate: false),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Save All'),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                ],
              ),
            ),
          ),

          if (_isBatchExpanded) ...[
            const Divider(height: 1),

            // Batch items list
            Container(
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _batchMeals.length,
                itemBuilder: (context, index) {
                  final meal = _batchMeals[index];
                  return ListTile(
                    dense: true,
                    leading: CircleAvatar(
                      radius: 16,
                      child: Text('${index + 1}'),
                    ),
                    title: Text(
                      meal.name,
                      style: const TextStyle(fontSize: 14),
                    ),
                    subtitle: Text(
                      '${meal.calories.toStringAsFixed(0)} kcal',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => _removeMealFromBatch(index),
                    ),
                  );
                },
              ),
            ),

            const Divider(height: 1),

            // Action buttons
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isSaving
                          ? null
                          : () => _saveAllMeals(saveAsTemplate: true),
                      icon: const Icon(Icons.bookmark_add, size: 20),
                      label: const Text('Save & Template'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isSaving
                          ? null
                          : () => _saveAllMeals(saveAsTemplate: false),
                      icon: _isSaving
                          ? const SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check, size: 20),
                      label: const Text('Save All'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSavedMealsTab() {
    final authProvider = context.read<AuthProvider>();

    if (authProvider.user == null) {
      return const Center(child: Text('Please log in'));
    }

    if (_isLoadingSavedMeals && _savedMeals.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Filter and Sort Logic
    var filteredMeals = _savedMeals.where((meal) {
      if (_templateSearchQuery.isEmpty) return true;
      final query = _templateSearchQuery.toLowerCase();
      return meal.name.toLowerCase().contains(query) ||
          meal.description.toLowerCase().contains(query);
    }).toList();

    // Sorting
    filteredMeals.sort((a, b) {
      switch (_templateSortOption) {
        case 'created_at':
          return b.savedAt.compareTo(a.savedAt);
        case 'alphabetical':
          return a.name.compareTo(b.name);
        case 'last_used':
        default:
          // Sort by lastUsed descending. If null, it comes last (or first depending on pref, usually last compared to recently used).
          // But here, let's say never used is older than used.
          final aTime = a.lastUsed ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bTime = b.lastUsed ?? DateTime.fromMillisecondsSinceEpoch(0);
          final cmp = bTime.compareTo(aTime);
          if (cmp != 0) return cmp;
          // Tie breaker: savedAt
          return b.savedAt.compareTo(a.savedAt);
      }
    });

    // Separation
    final aiMeals = filteredMeals.where((m) => m.isAiGenerated).toList();
    final manualMeals = filteredMeals.where((m) => !m.isAiGenerated).toList();

    return Column(
      children: [
        // Search and Sort Header
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search templates...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  isDense: true,
                ),
                onChanged: (value) {
                  setState(() {
                    _templateSearchQuery = value;
                  });
                },
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text('Sort by: '),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: _templateSortOption,
                    isDense: true,
                    underline: Container(), // Remove underline
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'last_used',
                        child: Text('Last Used'),
                      ),
                      DropdownMenuItem(
                        value: 'created_at',
                        child: Text('Recent'),
                      ),
                      DropdownMenuItem(
                        value: 'alphabetical',
                        child: Text('Name (A-Z)'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _templateSortOption = value;
                        });
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),

        // List Content
        Expanded(
          child: filteredMeals.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.bookmark_border,
                        size: 64,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _savedMeals.isEmpty
                            ? 'No saved meal templates'
                            : 'No matching templates',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (_savedMeals.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            'Add multiple items and save as a template',
                            style: Theme.of(context).textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    if (aiMeals.isNotEmpty) ...[
                      _buildSectionHeader('AI Generated'),
                      ...aiMeals.map(_buildSavedMealCard),
                      const SizedBox(height: 16),
                    ],
                    if (manualMeals.isNotEmpty) ...[
                      _buildSectionHeader('My Templates'),
                      ...manualMeals.map(_buildSavedMealCard),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
          color: Theme.of(context).colorScheme.outline,
        ),
      ),
    );
  }

  Widget _buildSavedMealCard(SavedMeal meal) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: meal.isAiGenerated
                  ? Theme.of(context).colorScheme.primaryContainer
                  : null,
              child: meal.isAiGenerated
                  ? Icon(
                      Icons.auto_awesome,
                      size: 20,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : Text(
                      // Show calorie count or generic icon
                      (meal.estimatedCalories / 100).round().toString(),
                      style: const TextStyle(fontSize: 10),
                    ),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    meal.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                if (meal.isAiGenerated)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'AI',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(
                          context,
                        ).colorScheme.onTertiaryContainer,
                      ),
                    ),
                  ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (meal.description.isNotEmpty)
                  Text(
                    meal.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 4),
                Text(
                  '${meal.ingredients.length} item(s) • ${meal.estimatedCalories} kcal',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                if (meal.lastUsed != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      'Used ${DateFormat.MMMd().format(meal.lastUsed!)}',
                      style: TextStyle(
                        fontSize: 10,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
              ],
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'delete') {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Template'),
                      content: Text(
                        'Are you sure you want to delete "${meal.name}"?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    final authProvider = context.read<AuthProvider>();
                    await _savedMealService.deleteSavedMeal(
                      authProvider.user!.uid,
                      meal.id,
                    );
                    setState(() {
                      _savedMeals.removeWhere((m) => m.id == meal.id);
                    });
                  }
                } else if (value == 'view_context') {
                  _showAiContextDialog(meal);
                }
              },
              itemBuilder: (context) => [
                if (meal.isAiGenerated)
                  const PopupMenuItem(
                    value: 'view_context',
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, size: 20),
                        SizedBox(width: 8),
                        Text('View Context'),
                      ],
                    ),
                  ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, size: 20, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
            isThreeLine: true,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _onSavedMealSelected(meal),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add to Batch'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAiContextDialog(SavedMeal meal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.auto_awesome,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Text('AI Recommendation'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(meal.name, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                meal.description,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              const Text(
                'Ingredients:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: meal.ingredients.map((ingredient) {
                  return Chip(
                    label: Text(
                      ingredient,
                      style: const TextStyle(fontSize: 12),
                    ),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.flash_on, size: 16, color: Colors.orange),
                  const SizedBox(width: 4),
                  Text('${meal.estimatedCalories} kcal'),
                  const Spacer(),
                  Text(
                    'Generated: ${DateFormat.yMMMd().format(meal.savedAt)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _onSavedMealSelected(meal);
            },
            child: const Text('Use This Meal'),
          ),
        ],
      ),
    );
  }
}
