import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:dio/dio.dart';

import '../network/api_client.dart';

part 'auth_provider.g.dart';

const _storage = FlutterSecureStorage();

// Holds the current user's basic info after login
class AuthUser {
  final int id;
  final String email;
  final String fullName;
  final String role;

  const AuthUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'],
    email: json['email'],
    fullName: json['full_name'],
    role: json['role'],
  );
}

@riverpod
class AuthState extends _$AuthState {
  @override
  Future<AuthUser?> build() async {
    final token = await _storage.read(key: 'access_token');
    if (token == null) return null;
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get('/auth/me');
      return AuthUser.fromJson(response.data);
    } catch (_) {
      return null;
    }
  }

  Future<void> login(String email, String password, {String? mfaToken}) async {
    final dio = ref.read(dioProvider);
    final response = await dio.post(
      '/auth/login',
      data: {
        'email': email,
        'password': password,
        if (mfaToken != null) 'mfa_token': mfaToken,
      },
    );
    await _storage.write(
      key: 'access_token',
      value: response.data['access_token'],
    );
    await _storage.write(
      key: 'refresh_token',
      value: response.data['refresh_token'],
    );
    ref.invalidateSelf();
  }

  Future<void> register(
    String email,
    String fullName,
    String password,
    String role,
  ) async {
    final dio = ref.read(dioProvider);
    await dio.post(
      '/auth/register',
      data: {
        'email': email,
        'full_name': fullName,
        'password': password,
        'role': role,
      },
    );
  }

  Future<void> logout() async {
    await _storage.deleteAll();
    state = const AsyncValue.data(null);
  }
}
