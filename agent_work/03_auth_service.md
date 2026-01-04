# Agent Plan: Authentication Service

## Objective
Implement Firebase Authentication with email/password sign-in.

## Components

### 1. Auth Service (`lib/services/auth_service.dart`)
Methods:
- `signUp(email, password)` - Create new account
- `signIn(email, password)` - Sign in existing user
- `signOut()` - Sign out
- `getCurrentUser()` - Get current Firebase User
- `authStateChanges` - Stream of auth state

### 2. Auth Provider/State (`lib/providers/auth_provider.dart`)
- Wrap AuthService for state management
- Expose current user state
- Handle loading/error states

### 3. Auth Gate Widget (`lib/widgets/auth_gate.dart`)
- Listens to auth state
- Shows login screen if not authenticated
- Shows main app if authenticated

### 4. Login Screen (`lib/screens/auth/login_screen.dart`)
- Email/password text fields
- Sign in button
- Link to sign up
- Error display

### 5. Sign Up Screen (`lib/screens/auth/signup_screen.dart`)
- Email/password fields
- Confirm password field
- Create account button
- Basic validation

## Implementation Notes
- Use `firebase_auth` package
- Handle common errors (wrong password, user not found, etc.)
- Auto-create UserProfile document on first sign-up (coordinate with Firestore service)

## Dependencies
Requires: 01_project_setup
