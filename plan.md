# App plan

This app is intended to be a calorie tracker using a few different services. Our main idea here is to leverage free-tier services to make expenses 0, and it will just be an app for myself. Ideally, here are the things that we will support:

1. Meal logging / calorie tracking. Users can either search for a meal item or food items to calculate calories, or enter manual calories and name for meals.
   1. Should be able to add historical meals
   2. Should be able to auto-suggest meals based on previous entries (If frequently eaten meals, etc.)
2. Graphing to show trends
3. Saving weight over time and showing weight trends
4. AI recommendations for meals. Can be regenerated whenever (Since I am only user, I know to use limits)
   1. User should be able to specify what dietary restrictions or kinds of ingredients they want to avoid/include
   2. AI should be smart enough to recommend meals targeting user's calorie goals
5. AI analysis of eating habits. Weekly or monthly summaries of eating habits, suggestions for improvement, etc.
6. Creating goals for weight loss/gain and calorie targets
7. Additionally, should be able to record some basic workout logging. This will aid AI analysis of habits.
   1. Just basic workout name, duration, brief description. Can save workout as a routine for future use.
8. Adding a user profile with basic info (age, weight, height, activity levels, other user defined personas/descriptions). This will help AI recommendations and analysis.
9. All information is tracked at a user level even though I'm the only one using it. This is to allow for future expansion if needed. Use the authentication package for this.

## Components/External APIs

1. User authentication (Firebase Auth)
2. Food database (FatSecret API). I've included documentation of the endpoints we will use in `fatsecret_docs.md`.
3. Data storage (Firebase Firestore)
4. Firebase AI (AI Logic). Used for recommending meals, analyzing eating habits, etc.
