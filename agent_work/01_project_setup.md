# Agent Plan: Project Setup & Core Infrastructure

## Objective
Set up the Flutter project structure, dependencies, and core infrastructure.

## Requirements

### 1. Dependencies (pubspec.yaml)
Add the following packages:
- `firebase_core` - Firebase initialization
- `firebase_auth` - Authentication
- `cloud_firestore` - Database
- `firebase_vertexai` - AI features (Firebase AI)
- `http` - API calls to FatSecret
- `fl_chart` - Graphing/charts
- `provider` or `riverpod` - State management
- `intl` - Date formatting
- `shared_preferences` - Local caching

### 2. Folder Structure
Create under `lib/`:
```
lib/
  models/          # Data models
  services/        # API and Firebase services
  providers/       # State management
  screens/         # UI screens
  widgets/         # Reusable widgets
  utils/           # Helpers, constants
```

### 3. App Entry Point
- Update `main.dart` with Firebase initialization
- Set up app theme (Material 3)
- Configure routing structure
- Wrap with state management provider

### 4. Constants File
Create `lib/utils/constants.dart` with:
- FatSecret API base URL: `https://platform.fatsecret.com/rest/`
- Collection names for Firestore
- Default values (page sizes, etc.)

## Dependencies
None - this runs first.

## Outputs
- Configured pubspec.yaml
- Folder structure created
- main.dart with Firebase init
- Constants file
