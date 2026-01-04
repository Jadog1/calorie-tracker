# Agent Plan: Workout Logging UI

## Objective
Build basic workout logging with routine saving.

## Screens

### 1. Workouts Screen (`lib/screens/workouts/workouts_screen.dart`)
- Tabs: "Log" and "Routines"
- Log tab: Recent workout entries
- Routines tab: Saved routines list
- FAB to add workout

### 2. Add Workout Screen (`lib/screens/workouts/add_workout_screen.dart`)
- Name text field
- Duration input (minutes)
- Description text area (optional)
- Date picker
- "Save as Routine" checkbox
- If from routine: pre-fill fields

### 3. Routines List (`lib/screens/workouts/routines_screen.dart`)
- List of saved routines
- Tap to start workout from routine
- Edit/delete routines

### 4. Add/Edit Routine Screen (`lib/screens/workouts/edit_routine_screen.dart`)
- Name field
- Description field
- Estimated duration

## Widgets

### Workout Card (`lib/widgets/workout_card.dart`)
- Display workout name, duration, date
- Brief description preview

### Routine Card (`lib/widgets/routine_card.dart`)
- Routine name and duration
- "Start Workout" button

## Implementation Notes
- Keep it simple - just name, duration, description
- Routines are templates for quick logging
- Use WorkoutService for all CRUD

## Dependencies
Requires: 02_data_models, 04_firestore_service
