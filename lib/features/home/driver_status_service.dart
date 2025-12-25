import 'package:dio/dio.dart';
import 'package:rentadriver_companion/core/api/api_client.dart';
import 'package:rentadriver_companion/models/driver_status.dart';

/// Service for driver status operations
class DriverStatusService {
  final ApiClient _apiClient;

  DriverStatusService({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Get driver status
  /// GET /driver/status
  Future<DriverStatus> getStatus() async {
    try {
      final response = await _apiClient.get('/driver/status');
      return DriverStatus.fromJson(response.data);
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
      return message ?? 'Failed to load status';
    } else if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'Connection timeout. Please try again';
    } else if (error.type == DioExceptionType.connectionError) {
      return 'No internet connection';
    }
    return 'An unexpected error occurred';
  }
}
