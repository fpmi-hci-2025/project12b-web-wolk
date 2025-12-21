import 'dart:developer' as developer;
import 'package:dio/dio.dart';

/// API Client configuration and setup
class ApiClient {
  static Dio? _dio;

  /// Base URL for the API
  /// Can be overridden via environment variables or config
  static String get baseUrl {
    // In production, this should come from environment variables
    // For now, using empty string as per Swagger spec (relative URLs)
    final url = 'https://speech-processing-service-production.up.railway.app';
    developer.log(
      '🔧 API Base URL: ${url.isEmpty ? "(empty - using relative URLs)" : url}',
      name: 'ApiClient',
    );
    return url;
  }

  /// Get or create Dio instance
  static Dio get dio {
    if (_dio != null) return _dio!;

    final url = baseUrl;
    developer.log(
      '🔧 Initializing Dio client with baseUrl: ${url.isEmpty ? "(empty)" : url}',
      name: 'ApiClient',
    );

    _dio = Dio(
      BaseOptions(
        baseUrl: url,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptors for logging (in debug mode)
    _dio!.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
        logPrint: (obj) => developer.log(
          obj.toString(),
          name: 'Dio',
        ),
      ),
    );

    developer.log(
      '✅ Dio client initialized successfully',
      name: 'ApiClient',
    );

    return _dio!;
  }

  /// Set authentication token
  static void setAuthToken(String? token) {
    if (token != null) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      dio.options.headers.remove('Authorization');
    }
  }

  /// Reset Dio instance (useful for testing)
  static void reset() {
    _dio = null;
  }
}

