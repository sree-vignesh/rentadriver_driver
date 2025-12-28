import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentadriver_companion/core/api/api_client.dart';
import 'package:rentadriver_companion/core/storage/secure_storage.dart';
import 'package:rentadriver_companion/models/ride.dart';

final ridesServiceProvider = Provider((ref) {
  final apiClient = ApiClient(secureStorage: SecureStorage());
  return RidesService(apiClient: apiClient);
});

class RidesService {
  final ApiClient _apiClient;

  RidesService({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<List<Ride>> getMyRides() async {
    try {
      final response = await _apiClient.get('/rides/my-rides');
      final List<dynamic> data = response.data;
      return data.map((json) => Ride.fromJson(json)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    } catch (e) {
      throw 'An unexpected error occurred';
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

final myRidesProvider = FutureProvider.autoDispose<List<Ride>>((ref) async {
  final ridesService = ref.watch(ridesServiceProvider);
  return ridesService.getMyRides();
});
