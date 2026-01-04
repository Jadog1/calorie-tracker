# Agent Plan: User Profile UI

## Objective
Build user profile management screens.

## Screens

### 1. Profile Screen (`lib/screens/profile/profile_screen.dart`)
Main profile view with sections:
- Basic Info section
- Dietary Preferences section
- Activity Level section
- Custom Description section
- Sign Out button

### 2. Edit Profile Screen (`lib/screens/profile/edit_profile_screen.dart`)
Editable form with:

**Basic Info:**
- Display name
- Age (number input)
- Height (cm)
- Current weight (optional - can also use weight tracker)

**Activity Level:**
- Dropdown/selector: Sedentary, Lightly Active, Moderately Active, Very Active, Extremely Active

**Dietary Preferences:**
- Multi-select chips for restrictions (Vegetarian, Vegan, Gluten-Free, Dairy-Free, Nut-Free, etc.)
- Text field for custom restrictions

**Ingredient Preferences:**
- Text input for ingredients to avoid
- Text input for preferred ingredients
- Display as chips, tap to remove

**Custom Description:**
- Text area for user-defined persona/notes
- Explain this helps AI recommendations

Save button updates Firestore

## Widgets

### Preference Chips (`lib/widgets/preference_chips.dart`)
- Reusable multi-select chip widget
- Selected/unselected states

### Activity Level Selector (`lib/widgets/activity_level_selector.dart`)
- Visual selector with descriptions for each level

## Implementation Notes
- Use UserService for save/load
- Validate reasonable ranges (age, height, weight)
- Profile created on first sign-up with defaults

## Dependencies
Requires: 02_data_models, 04_firestore_service, 03_auth_service
