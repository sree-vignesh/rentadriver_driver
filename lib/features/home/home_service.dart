import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentadriver_companion/core/api/api_client.dart';
import 'package:rentadriver_companion/core/storage/secure_storage.dart';
import 'package:rentadriver_companion/models/auth_models.dart';
import 'package:rentadriver_companion/models/driver.dart';
import 'package:rentadriver_companion/models/driver_status.dart';
import 'package:rentadriver_companion/models/ride.dart';

final homeServiceProvider = Provider((ref) {
  final apiClient = ApiClient(secureStorage: SecureStorage());
  return HomeService(apiClient: apiClient);
});

class HomeService {
  final ApiClient _apiClient;

  HomeService({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<DriverStatus> getStatus() async {
    try {
      final response = await _apiClient.get('/driver/status');
      return DriverStatus.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Driver> getDriverInfo() async {
    try {
      final response = await _apiClient.get('/driver/info');
      if (response.data['success'] == true) {
        return Driver.fromJson(response.data['driver']);
      }
      throw 'Failed to fetch driver info';
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Ride>> getRidesFeed() async {
    try {
      final response = await _apiClient.get('/rides/feed');
      final List<dynamic> data = response.data;
      return data.map((json) => Ride.fromJson(json)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Ride> acceptRide(String rideId) async {
    try {
      final response = await _apiClient.post(
        '/rides/$rideId/accept',
        data: {},
      );
      if (response.data['success'] == true) {
        return Ride.fromJson(response.data['ride']);
      }
      throw response.data['message'] ?? 'Failed to accept ride';
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Ride> startRide(String rideId) async {
    try {
      final response = await _apiClient.post(
        '/rides/$rideId/start',
        data: {},
      );
      return Ride.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Ride> completeRide(String rideId, double actualCollected) async {
    try {
      final response = await _apiClient.post(
        '/rides/$rideId/complete',
        data: {
          'actualCollected': actualCollected,
        },
      );
      return Ride.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getTotalDue() async {
    try {
      final response = await _apiClient.get('/driver/total-due');
      if (response.data['success'] == true) {
        return response.data;
      }
      throw 'Failed to fetch dues';
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> updateProfile(ProfileRequest profile) async {
    try {
      await _apiClient.post(
        '/driver/profile',
        data: profile.toJson(),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException error) {
    if (error.response != null) {
      final message = error.response!.data?['message'] ?? 
                      error.response!.data?['error'] ?? 
                      'Server error (${error.response!.statusCode})';
      return message;
    }
    return 'Network error. Please check your connection.';
  }
}
