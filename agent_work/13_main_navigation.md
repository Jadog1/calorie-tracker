# Agent Plan: Main Navigation & Dashboard

## Objective
Build the main app shell, navigation, and home dashboard.

## Navigation Structure

### Main Shell (`lib/screens/main_shell.dart`)
Bottom navigation with tabs:
1. **Home** - Dashboard overview
2. **Meals** - Daily meal log
3. **Insights** - Charts and AI analysis
4. **Profile** - User profile and settings

Use `NavigationBar` (Material 3) or `BottomNavigationBar`.

### App Router (`lib/utils/router.dart`)
Define routes:
- `/` - Main shell (with auth gate)
- `/login` - Login screen
- `/signup` - Sign up screen
- `/meal/add` - Add meal
- `/meal/edit/:id` - Edit meal
- `/weight/add` - Add weight
- `/workout/add` - Add workout
- `/goals/edit` - Edit goal
- `/profile/edit` - Edit profile
- `/ai/recommendations` - AI recommendations
- `/ai/analysis` - AI analysis

## Home Dashboard Screen (`lib/screens/home/dashboard_screen.dart`)

### Sections:
1. **Today's Summary Card**
   - Calories consumed vs target
   - Progress ring/bar
   - Quick macro breakdown

2. **Quick Actions**
   - Add Meal button
   - Log Weight button
   - Log Workout button

3. **Recent Activity**
   - Last few meals
   - Last weight entry
   - Last workout

4. **Goal Progress Card**
   - Current goal summary
   - Days remaining
   - Weight change

5. **AI Insights Teaser**
   - Link to get recommendations
   - Link to weekly analysis

## Implementation Notes
- Use IndexedStack or similar for tab persistence
- Dashboard should use Streams for real-time data
- Responsive layout considerations

## Dependencies
Requires: All UI screens (06-12), 03_auth_service
