# Agent Plan: FatSecret API Integration

## Objective
Integrate FatSecret API for food search functionality.

## Authentication Setup
FatSecret uses OAuth 2.0. Need to:
1. Store Client ID and Client Secret securely (use environment variables or secure storage)
2. Implement token fetching and caching
3. Token endpoint: POST to get access token using client credentials

## Service Implementation (`lib/services/fatsecret_service.dart`)

### Token Management
- `_getAccessToken()` - Fetch/cache OAuth 2.0 token
- Token refresh when expired
- Store token in memory with expiry tracking

### Food Search
Method: `searchFoods(query, {page, maxResults})` → FoodSearchResponse

API Call:
```
GET https://platform.fatsecret.com/rest/foods/search/v4
Headers: Authorization: Bearer {token}
Params:
  - search_expression: query
  - page_number: page (0-based)
  - max_results: 20 (default)
  - format: json
```

Parse response into `List<FoodSearchResult>` with servings.

### Response Parsing
- Handle nested JSON structure from API
- Map `servings.serving` array to Serving models
- Extract key nutritional info (calories, protein, carbs, fat)

## Configuration
Create `lib/utils/api_config.dart`:
- FatSecret client credentials (load from env/config)
- Base URL constant
- Token endpoint URL

## Error Handling
- Network errors
- Invalid token (re-fetch)
- Rate limiting
- Empty results

## Implementation Notes
- Use `http` package for requests
- Consider caching recent searches locally
- Region defaults to "US"

## Dependencies
Requires: 01_project_setup, 02_data_models (FoodSearchResult, Serving)
