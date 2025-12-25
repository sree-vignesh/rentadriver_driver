import 'package:dio/dio.dart';
import 'package:rentadriver_companion/core/api/api_client.dart';
import 'package:rentadriver_companion/models/auth_models.dart';

/// Service for profile operations
class ProfileService {
  final ApiClient _apiClient;

  ProfileService({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Submit driver profile
  /// POST /driver/profile
  Future<void> submitProfile(ProfileRequest profile) async {
    try {
      await _apiClient.post(
        '/driver/profile',
        data: profile.toJson(),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Handle Dio errors
  String _handleError(DioException error) {
    if (error.response != null) {
      final message = error.response!.data?['message'] ?? error.response!.data?['error'];
      return message ?? 'Failed to save profile';
    } else if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'Connection timeout. Please try again';
    } else if (error.type == DioExceptionType.connectionError) {
      return 'No internet connection';
    }
    return 'An unexpected error occurred';
  }
}
