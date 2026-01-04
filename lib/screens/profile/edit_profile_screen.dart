import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';
import '../../widgets/activity_level_selector.dart';
import '../../widgets/preference_chips.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _displayNameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _customDescriptionController =
      TextEditingController();

  // State
  ActivityLevel _selectedActivityLevel = ActivityLevel.sedentary;
  List<String> _selectedDietaryRestrictions = [];
  List<String> _ingredientPreferences = [];

  bool _isLoading = true;
  bool _isSaving = false;

  // Available dietary restrictions
  final List<String> _availableDietaryRestrictions = [
    'Vegetarian',
    'Vegan',
    'Gluten-Free',
    'Dairy-Free',
    'Nut-Free',
    'Halal',
    'Kosher',
    'Low-Carb',
    'Keto',
    'Paleo',
  ];

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = _authService.getCurrentUser();
    if (user == null) return;

    final profile = await _userService.getUserProfile(user.uid);
    if (profile != null && mounted) {
      setState(() {
        _displayNameController.text = profile.displayName ?? '';
        _ageController.text = profile.age?.toString() ?? '';
        _heightController.text = profile.height?.toString() ?? '';
        _weightController.text = profile.weight?.toString() ?? '';
        _customDescriptionController.text = profile.customDescription ?? '';
        _selectedActivityLevel = profile.activityLevel;
        _selectedDietaryRestrictions = List<String>.from(
          profile.dietaryRestrictions,
        );
        _ingredientPreferences = List<String>.from(
          profile.ingredientPreferences,
        );
        _isLoading = false;
      });
    } else if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final user = _authService.getCurrentUser();
      if (user == null) {
        throw Exception('Not logged in');
      }

      // Parse optional fields
      final age = _ageController.text.isNotEmpty
          ? int.tryParse(_ageController.text)
          : null;
      final height = _heightController.text.isNotEmpty
          ? double.tryParse(_heightController.text)
          : null;
      final weight = _weightController.text.isNotEmpty
          ? double.tryParse(_weightController.text)
          : null;

      final now = DateTime.now();

      // Check if profile exists
      final existingProfile = await _userService.getUserProfile(user.uid);

      final profile = UserProfile(
        uid: user.uid,
        email: user.email!,
        displayName: _displayNameController.text.isNotEmpty
            ? _displayNameController.text
            : null,
        age: age,
        height: height,
        weight: weight,
        activityLevel: _selectedActivityLevel,
        dietaryRestrictions: _selectedDietaryRestrictions,
        ingredientPreferences: _ingredientPreferences,
        customDescription: _customDescriptionController.text.isNotEmpty
            ? _customDescriptionController.text
            : null,
        createdAt: existingProfile?.createdAt ?? now,
        updatedAt: now,
      );

      if (existingProfile == null) {
        await _userService.createUserProfile(profile);
      } else {
        await _userService.updateUserProfile(profile);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile saved successfully')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving profile: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _customDescriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          if (_isSaving)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            IconButton(icon: const Icon(Icons.check), onPressed: _saveProfile),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic Information Section
              Text(
                'Basic Information',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _displayNameController,
                decoration: const InputDecoration(
                  labelText: 'Display Name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ageController,
                decoration: const InputDecoration(
                  labelText: 'Age',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.cake),
                  suffixText: 'years',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final age = int.tryParse(value);
                    if (age == null || age < 1 || age > 120) {
                      return 'Please enter a valid age (1-120)';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _heightController,
                decoration: const InputDecoration(
                  labelText: 'Height',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.height),
                  suffixText: 'cm',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final height = double.tryParse(value);
                    if (height == null || height < 50 || height > 300) {
                      return 'Please enter a valid height (50-300 cm)';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _weightController,
                decoration: const InputDecoration(
                  labelText: 'Current Weight (optional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.monitor_weight),
                  suffixText: 'kg',
                  helperText: 'You can also track weight separately',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final weight = double.tryParse(value);
                    if (weight == null || weight < 20 || weight > 500) {
                      return 'Please enter a valid weight (20-500 kg)';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Activity Level Section
              ActivityLevelSelector(
                selectedLevel: _selectedActivityLevel,
                onLevelChanged: (level) {
                  setState(() {
                    _selectedActivityLevel = level;
                  });
                },
              ),
              const SizedBox(height: 32),

              // Dietary Restrictions Section
              Text(
                'Dietary Restrictions',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              PreferenceChips(
                availableOptions: _availableDietaryRestrictions,
                selectedOptions: _selectedDietaryRestrictions,
                onSelectionChanged: (selected) {
                  setState(() {
                    _selectedDietaryRestrictions = selected;
                  });
                },
                label: 'Select dietary restrictions',
              ),
              const SizedBox(height: 32),

              // Ingredient Preferences Section
              Text(
                'Ingredient Preferences',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Add ingredients you prefer or want to avoid. This helps AI recommendations.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              CustomChipsInput(
                items: _ingredientPreferences,
                onItemsChanged: (items) {
                  setState(() {
                    _ingredientPreferences = items;
                  });
                },
                label: 'Ingredient Preferences',
                hintText: 'e.g., avoid onions, prefer chicken',
              ),
              const SizedBox(height: 32),

              // Custom Description Section
              Text(
                'About You',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Add any additional information to help AI provide better recommendations.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _customDescriptionController,
                decoration: const InputDecoration(
                  labelText: 'Custom Description',
                  border: OutlineInputBorder(),
                  hintText:
                      'e.g., I prefer quick meals, cook for a family of 4...',
                ),
                maxLines: 5,
              ),
              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save Profile'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
