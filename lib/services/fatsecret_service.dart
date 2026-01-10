import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/food_search_result.dart';
import '../models/serving.dart';
import '../utils/api_config.dart';

/// Exception thrown when FatSecret API operations fail
class FatSecretException implements Exception {
  final String message;
  final int? statusCode;

  FatSecretException(this.message, [this.statusCode]);

  @override
  String toString() =>
      'FatSecretException: $message${statusCode != null ? ' (Status: $statusCode)' : ''}';
}

/// Service for interacting with the FatSecret API
class FatSecretService {
  // Token caching
  String? _accessToken;
  DateTime? _tokenExpiry;

  /// Get a valid access token, fetching a new one if needed
  Future<String> _getAccessToken() async {
    // Check if we have a valid cached token
    if (_accessToken != null &&
        _tokenExpiry != null &&
        DateTime.now().isBefore(_tokenExpiry!)) {
      return _accessToken!;
    }

    // Fetch a new token
    try {
      final credentials = base64Encode(
        utf8.encode(
          '${FatSecretConfig.clientId}:${FatSecretConfig.clientSecret}',
        ),
      );

      final response = await http.post(
        Uri.parse(FatSecretConfig.tokenEndpoint),
        headers: {
          'Authorization': 'Basic $credentials',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {'grant_type': 'client_credentials', 'scope': 'premier'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _accessToken = data['access_token'];

        // Set expiry to slightly before actual expiry for safety
        final expiresIn = data['expires_in'] as int;
        _tokenExpiry = DateTime.now().add(Duration(seconds: expiresIn - 60));

        return _accessToken!;
      } else {
        throw FatSecretException(
          'Failed to obtain access token: ${response.body}',
          response.statusCode,
        );
      }
    } catch (e) {
      if (e is FatSecretException) rethrow;
      throw FatSecretException('Error fetching access token: $e');
    }
  }

  /// Search for foods in the FatSecret database
  ///
  /// [query] - The search term to look for
  /// [page] - Zero-based page number (default: 0)
  /// [maxResults] - Maximum number of results per page (default: 20, max: 50)
  /// [region] - Region to filter results (default: 'US')
  ///
  /// Returns a list of [FoodSearchResult] matching the search criteria
  Future<List<FoodSearchResult>> searchFoods({
    required String query,
    int page = 0,
    int maxResults = 20,
    String region = FatSecretConfig.defaultRegion,
  }) async {
    if (query.trim().isEmpty) {
      throw FatSecretException('Search query cannot be empty');
    }

    if (maxResults > 50) {
      throw FatSecretException('maxResults cannot exceed 50');
    }

    try {
      final token = await _getAccessToken();

      final uri = Uri.parse(FatSecretConfig.foodSearchEndpoint).replace(
        queryParameters: {
          'search_expression': query.trim(),
          'page_number': page.toString(),
          'max_results': maxResults.toString(),
          'region': region,
          'format': FatSecretConfig.responseFormat,
        },
      );

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        // Check for API errors even with 200 status
        final responseBody = response.body;
        if (responseBody.contains('"error"')) {
          final errorData = json.decode(responseBody);
          if (errorData['error'] != null) {
            final errorCode = errorData['error']['code'];
            final errorMessage = errorData['error']['message'];
            throw FatSecretException(
              'API Error ($errorCode): $errorMessage',
              response.statusCode,
            );
          }
        }
        return _parseFoodSearchResponse(responseBody);
      } else if (response.statusCode == 401) {
        // Token might be invalid, clear it and retry once
        _accessToken = null;
        _tokenExpiry = null;

        final newToken = await _getAccessToken();
        final retryResponse = await http.get(
          uri,
          headers: {
            'Authorization': 'Bearer $newToken',
            'Content-Type': 'application/json',
          },
        );

        if (retryResponse.statusCode == 200) {
          return _parseFoodSearchResponse(retryResponse.body);
        } else {
          throw FatSecretException(
            'Food search failed: ${retryResponse.body}',
            retryResponse.statusCode,
          );
        }
      } else {
        throw FatSecretException(
          'Food search failed: ${response.body}',
          response.statusCode,
        );
      }
    } catch (e) {
      if (e is FatSecretException) rethrow;
      throw FatSecretException('Error searching foods: $e');
    }
  }

  /// Parse the FatSecret API response into a list of FoodSearchResult objects
  List<FoodSearchResult> _parseFoodSearchResponse(String responseBody) {
    try {
      final data = json.decode(responseBody);
      final foodsSearch = data['foods_search'];

      if (foodsSearch == null) {
        throw FatSecretException(
          'Unexpected API response structure: missing foods_search field',
        );
      }

      final results = foodsSearch['results'];
      if (results == null) {
        throw FatSecretException(
          'Unexpected API response structure: missing results field',
        );
      }

      final foodsData = results['food'];
      if (foodsData == null) {
        // This might actually mean no results found, which is valid
        final totalResults = results['total_results'];
        if (totalResults != null && totalResults == '0') {
          return []; // Legitimately no results
        }
        throw FatSecretException(
          'Unexpected API response structure: missing food field',
        );
      }

      // Handle both single food item and list of foods
      final List<dynamic> foodsList = foodsData is List
          ? foodsData
          : [foodsData];

      return foodsList.map((foodData) {
        return _parseFoodItem(foodData as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      if (e is FatSecretException) rethrow;
      throw FatSecretException('Error parsing food search response: $e');
    }
  }

  /// Parse a single food item from the API response
  FoodSearchResult _parseFoodItem(Map<String, dynamic> foodData) {
    final servingsData = foodData['servings']?['serving'];
    final List<Serving> servings = [];

    if (servingsData != null) {
      final List<dynamic> servingsList = servingsData is List
          ? servingsData
          : [servingsData];

      for (var servingData in servingsList) {
        servings.add(_parseServing(servingData as Map<String, dynamic>));
      }
    }

    return FoodSearchResult(
      foodId: foodData['food_id'].toString(),
      foodName: foodData['food_name'] as String,
      brandName: foodData['brand_name'] as String?,
      foodType: foodData['food_type'] as String,
      servings: servings,
    );
  }

  /// Parse a single serving from the API response
  Serving _parseServing(Map<String, dynamic> servingData) {
    return Serving(
      servingId: servingData['serving_id'].toString(),
      description: servingData['serving_description'] as String,
      calories: _parseDouble(servingData['calories']),
      protein: _parseDouble(servingData['protein']),
      carbs: _parseDouble(servingData['carbohydrate']),
      fat: _parseDouble(servingData['fat']),
      metricAmount: servingData['metric_serving_amount'] != null
          ? _parseDouble(servingData['metric_serving_amount'])
          : null,
      metricUnit: servingData['metric_serving_unit'] as String?,
    );
  }

  /// Safely parse a value to double
  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  /// Clear cached token (useful for testing or forcing re-authentication)
  void clearToken() {
    _accessToken = null;
    _tokenExpiry = null;
  }
}
