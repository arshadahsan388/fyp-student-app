import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_response.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/config/app_config.dart';
import '../../../core/models/user_model.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../../mock/mock_data.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(apiClientProvider));
});

class AuthRepository {
  AuthRepository(this._dio);

  final Dio _dio;

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    if (AppConfig.useMockData) {
      await MockData.simulateNetworkDelay();
      if (email == AppConfig.demoEmail && password == AppConfig.demoPassword) {
        await SecureStorageService.saveToken(MockData.mockToken);
        return AuthResponse(token: MockData.mockToken, user: MockData.student);
      }
      throw Exception('Invalid email or password. Use demo credentials.');
    }

    final response = await _dio.post(
      ApiEndpoints.login,
      data: {'email': email.trim().toLowerCase(), 'password': password},
    );
    final auth = AuthResponse.fromJson(
      ApiResponse.asMap(response.data),
    );
    if (auth.token.isEmpty) {
      throw Exception('Login failed: no token received.');
    }
    await SecureStorageService.saveToken(auth.token);
    return auth;
  }

  Future<void> logout() async {
    if (!AppConfig.useMockData) {
      try {
        await _dio.post(ApiEndpoints.logout);
      } catch (_) {}
    }
    await SecureStorageService.deleteToken();
  }

  Future<StudentProfile?> restoreSession() async {
    final token = await SecureStorageService.getToken();
    if (token == null || token.isEmpty) return null;

    if (AppConfig.useMockData) {
      return MockData.student;
    }

    final response = await _dio.get(ApiEndpoints.me);
    return StudentProfile.fromJson(ApiResponse.object(response.data));
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (AppConfig.useMockData) {
      await MockData.simulateNetworkDelay();
      if (currentPassword != AppConfig.demoPassword) {
        throw Exception('Current password is incorrect.');
      }
      if (newPassword.length < 6) {
        throw Exception('New password must be at least 6 characters.');
      }
      return;
    }

    await _dio.put(
      ApiEndpoints.changePassword,
      data: {
        'oldPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }
}
