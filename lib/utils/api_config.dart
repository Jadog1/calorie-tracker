import 'package:flutter_dotenv/flutter_dotenv.dart';

/// FatSecret API Configuration
class FatSecretConfig {
  // FatSecret API endpoints
  static const String baseUrl = 'https://platform.fatsecret.com/rest';
  static const String tokenEndpoint =
      'https://oauth.fatsecret.com/connect/token';
  static const String foodSearchEndpoint = '$baseUrl/foods/search/v4';

  // OAuth 2.0 Credentials loaded from environment variables
  static String get clientId => dotenv.env['FATSECRET_CLIENT_ID'] ?? '';
  static String get clientSecret => dotenv.env['FATSECRET_CLIENT_SECRET'] ?? '';

  // Default settings
  static const String defaultRegion = 'US';
  static const int defaultMaxResults = 20;
  static const String responseFormat = 'json';
}
