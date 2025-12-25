import 'package:dio/dio.dart';
import 'package:rentadriver_companion/core/api/api_client.dart';

class DlVerificationService {
  final ApiClient _apiClient;

  DlVerificationService({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Start DL verification session
  /// POST /driver/dl/start
  Future<Map<String, dynamic>> startVerification() async {
    try {
      final response = await _apiClient.post('/driver/dl/start', data: {});
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Submit DL + CAPTCHA
  /// POST /driver/dl/submit
  Future<Map<String, dynamic>> submitVerification({
    required String sessionId,
    required String dlNumber,
    required String dob,
    required String captcha,
  }) async {
    try {
      final response = await _apiClient.post(
        '/driver/dl/submit',
        data: {
          'sessionId': sessionId,
          'dlNumber': dlNumber,
          'dob': dob,
          'captcha': captcha,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get DL verification status
  /// GET /driver/verification-status
  Future<Map<String, dynamic>> getVerificationStatus() async {
    try {
      final response = await _apiClient.get('/driver/verification-status');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Handle Dio errors
  String _handleError(DioException error) {
    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      
      if (statusCode == 401) {
        return 'Session expired. Please login again';
      }
      
      final message = error.response!.data?['message'] ?? error.response!.data?['error'];
      return message ?? 'Request failed';
    } else if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'Connection timeout. Please try again';
    } else if (error.type == DioExceptionType.connectionError) {
      return 'No internet connection';
    }
    return 'An unexpected error occurred';
  }
}
