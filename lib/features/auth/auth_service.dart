import 'package:dio/dio.dart';
import 'package:rentadriver_companion/core/api/api_client.dart';
import 'package:rentadriver_companion/models/auth_models.dart';

/// Service for authentication operations
class AuthService {
  final ApiClient _apiClient;

  AuthService({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Send OTP to phone number
  /// POST /auth/send-otp
  Future<SendOtpResponse> sendOtp(String phone) async {
    try {
      final response = await _apiClient.post(
        '/auth/send-otp',
        data: {'phone': phone},
      );

      return SendOtpResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Verify OTP
  /// POST /auth/verify-otp
  Future<VerifyOtpResponse> verifyOtp(String phone, String otp) async {
    try {
      final response = await _apiClient.post(
        '/auth/verify-otp',
        data: {
          'phone': phone,
          'otp': otp,
        },
      );

      return VerifyOtpResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Handle Dio errors and convert to user-friendly messages
  String _handleError(DioException error) {
    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      final message = error.response!.data?['message'] ?? error.response!.data?['error'];

      switch (statusCode) {
        case 400:
          return message ?? 'Invalid request';
        case 401:
          return 'Invalid OTP';
        case 404:
          return 'Service not found';
        case 500:
          return 'Server error. Please try again later';
        default:
          return message ?? 'An error occurred';
      }
    } else if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'Connection timeout. Please check your internet';
    } else if (error.type == DioExceptionType.connectionError) {
      return 'No internet connection';
    }

    return 'An unexpected error occurred';
  }
}
