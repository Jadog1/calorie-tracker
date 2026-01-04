# Agent Plan: Charts & Graphs

## Objective
Build visualization components for trends using fl_chart.

## Chart Components

### 1. Calorie Trend Chart (`lib/widgets/charts/calorie_chart.dart`)
- Line chart showing daily calories over time
- Configurable time range (week, month, 3 months)
- Horizontal line for calorie target (if goal set)
- Tap points for details

### 2. Weight Trend Chart (`lib/widgets/charts/weight_chart.dart`)
- Line chart of weight over time
- Show trend line
- Configurable time range
- Target weight line (if goal set)

### 3. Macro Breakdown Chart (`lib/widgets/charts/macro_chart.dart`)
- Pie/donut chart for daily macros
- Protein, carbs, fat percentages
- Legend with gram amounts

### 4. Weekly Summary Chart (`lib/widgets/charts/weekly_summary_chart.dart`)
- Bar chart of daily calories for current week
- Color coding: under/at/over target

## Screens

### Insights Screen (`lib/screens/insights/insights_screen.dart`)
- Dashboard of charts
- Weight trend section
- Calorie trend section
- Time range selector
- Summary statistics (averages, totals)

## Helper Utilities

### Chart Data Processor (`lib/utils/chart_helpers.dart`)
- Aggregate meals by date
- Calculate daily totals
- Prepare data points for charts
- Handle missing dates (interpolate or skip)

## Implementation Notes
- Use `fl_chart` package
- Consistent color scheme
- Handle empty states gracefully
- Loading states while fetching data

## Dependencies
Requires: 02_data_models, 04_firestore_service (for data fetching)
