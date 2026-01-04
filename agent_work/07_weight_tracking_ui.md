# Agent Plan: Weight Tracking UI

## Objective
Build weight entry and history viewing interface.

## Screens

### 1. Weight Screen (`lib/screens/weight/weight_screen.dart`)
- Current weight display (latest entry)
- Quick-add weight button
- Weight history list (recent entries)
- Link to full chart view

### 2. Add Weight Dialog (`lib/widgets/add_weight_dialog.dart`)
- Weight input (number with decimal)
- Date picker (defaults to today)
- Optional notes field
- Save/Cancel buttons

### 3. Weight History Screen (`lib/screens/weight/weight_history_screen.dart`)
- Full list of weight entries
- Edit/delete options
- Sort by date

## Widgets

### Weight Trend Card (`lib/widgets/weight_trend_card.dart`)
- Shows current weight
- Shows change from last week/month
- Arrow indicator (up/down/stable)

## State Management
- WeightProvider for weight data
- Stream latest weight for real-time updates

## Implementation Notes
- Use WeightService for CRUD
- Weight in kg (can add unit preference later)
- Simple validation (reasonable weight range)

## Dependencies
Requires: 02_data_models, 04_firestore_service
