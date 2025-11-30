/// API Constants - Backend base URL and endpoints
/// This file is auto-updated by the startup script if backend switches to port 5001
class ApiConstants {
  // Backend base URL - Will be updated to 5001 if AirPlay is using 5000
  static const String baseUrl = 'http://localhost:5001/api/v1';

  // API Endpoints
  static const String products = '/products';
  static const String productConfiguration = '/products';
  static const String qrCodes = '/qr-codes/validate';
  static const String forms = '/forms';

  // Timeout settings
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Get base URL
  static String getBaseUrl() {
    return baseUrl;
  }
}
