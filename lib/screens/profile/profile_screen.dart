import 'package:flutter/material.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();

  ProfileScreen({super.key});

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

  @override
  Widget build(BuildContext context) {
    final user = _authService.getCurrentUser();

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Not logged in')));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => EditProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<UserProfile?>(
        stream: _userService.userProfileStream(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final profile = snapshot.data;

          if (profile == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('No profile found'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditProfileScreen(),
                        ),
                      );
                    },
                    child: const Text('Create Profile'),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                // Header with user icon
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: Icon(
                          Icons.person,
                          size: 50,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        profile.displayName ?? 'No name',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile.email,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onPrimaryContainer
                              .withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),

                // Basic Info Section
                _buildSection(
                  context,
                  title: 'Basic Information',
                  children: [
                    if (profile.age != null)
                      _buildInfoRow(
                        context,
                        icon: Icons.cake,
                        label: 'Age',
                        value: '${profile.age} years',
                      ),
                    if (profile.height != null)
                      _buildInfoRow(
                        context,
                        icon: Icons.height,
                        label: 'Height',
                        value: '${profile.height!.toStringAsFixed(1)} cm',
                      ),
                    if (profile.weight != null)
                      _buildInfoRow(
                        context,
                        icon: Icons.monitor_weight,
                        label: 'Weight',
                        value: '${profile.weight!.toStringAsFixed(1)} kg',
                      ),
                  ],
                ),

                // Activity Level Section
                _buildSection(
                  context,
                  title: 'Activity Level',
                  children: [
                    _buildInfoRow(
                      context,
                      icon: Icons.fitness_center,
                      label: 'Activity',
                      value: _getActivityLevelLabel(profile.activityLevel),
                    ),
                  ],
                ),

                // Dietary Preferences Section
                if (profile.dietaryRestrictions.isNotEmpty)
                  _buildSection(
                    context,
                    title: 'Dietary Restrictions',
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: profile.dietaryRestrictions.map((
                            restriction,
                          ) {
                            return Chip(
                              label: Text(restriction),
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.secondaryContainer,
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),

                // Ingredient Preferences Section
                if (profile.ingredientPreferences.isNotEmpty)
                  _buildSection(
                    context,
                    title: 'Ingredient Preferences',
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: profile.ingredientPreferences.map((pref) {
                            return Chip(
                              label: Text(pref),
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.tertiaryContainer,
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),

                // Custom Description Section
                if (profile.customDescription != null &&
                    profile.customDescription!.isNotEmpty)
                  _buildSection(
                    context,
                    title: 'About Me',
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          profile.customDescription!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 16),

                // Sign Out Button
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final shouldSignOut = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Sign Out'),
                            content: const Text(
                              'Are you sure you want to sign out?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Sign Out'),
                              ),
                            ],
                          ),
                        );

                        if (shouldSignOut == true && context.mounted) {
                          await _authService.signOut();
                        }
                      },
                      icon: const Icon(Icons.logout),
                      label: const Text('Sign Out'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        ...children,
      ],
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 16),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
