import 'dart:convert';
import 'dart:typed_data';

import 'package:atransparts/core/providers/auth_provider.dart';
import 'package:atransparts/core/services/public_service.dart';
import 'package:atransparts/core/services/secure_service.dart';
import 'package:atransparts/modules/carts/repositories/cart_repository.dart';
import 'package:atransparts/modules/auth/controllers/auth_controller.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('preserves verification status returned by login', () async {
    final requestPaths = <String>[];
    Map<String, dynamic>? loginBody;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.httpClientAdapter = _StaticAdapter((options) {
      requestPaths.add(options.path);
      if (options.path.endsWith('/login')) {
        loginBody = _requestBody(options);
        return _jsonResponse({
          'access_token': 'login-access',
          'refresh_token': 'login-refresh',
          'expires_in': 3600,
          'is_verified': 0,
          'user': {'is_verified': 0, 'email': 'user@example.test'},
        });
      }

      return _jsonResponse({
        'access_token': 'refreshed-access',
        'refresh_token': 'refreshed-refresh',
        'expires_in': 3600,
        'is_verified': 1,
        'user': {'is_verified': 1, 'email': 'user@example.test'},
      });
    });

    final container = ProviderContainer(
      overrides: [
        publicProvider.overrideWithValue(dio),
        secureStorageProvider.overrideWithValue(_FakeSecureService()),
        cartLocalStoreProvider.overrideWithValue(_MemoryCartStore()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authControllerProvider.future);

    await container
        .read(authControllerProvider.notifier)
        .login('user@example.test', 'password');

    expect(requestPaths, ['/login']);
    expect(loginBody?['email'], 'user@example.test');
    expect(loginBody?.containsKey('identifier'), isFalse);
    expect(container.read(authControllerProvider).asData?.value?.isVerified, 0);
    expect(container.read(authProvider).isVerified, 0);
  });

  test('does not log in when the API returns a validation error', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.httpClientAdapter = _StaticAdapter(
      (_) => _jsonResponse({
        'message': 'The email field is required.',
        'errors': {
          'email': ['The email field is required.'],
        },
      }, statusCode: 422),
    );
    final container = ProviderContainer(
      overrides: [
        publicProvider.overrideWithValue(dio),
        secureStorageProvider.overrideWithValue(_FakeSecureService()),
        cartLocalStoreProvider.overrideWithValue(_MemoryCartStore()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authControllerProvider.future);

    await container
        .read(authControllerProvider.notifier)
        .login('user@example.test', 'password');

    expect(container.read(authControllerProvider).hasError, isTrue);
    expect(container.read(authProvider).isLoggedIn, isFalse);
  });
}

Map<String, dynamic> _requestBody(RequestOptions options) {
  final data = options.data;
  if (data is String) return jsonDecode(data) as Map<String, dynamic>;
  return Map<String, dynamic>.from(data as Map);
}

ResponseBody _jsonResponse(Map<String, Object?> data, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );
}

class _StaticAdapter implements HttpClientAdapter {
  _StaticAdapter(this.respond);

  final ResponseBody Function(RequestOptions options) respond;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}

class _FakeSecureService extends SecureService {
  String? token;
  String? refreshToken;
  String? expiresIn;

  @override
  Future<String?> getToken() async => token;

  @override
  Future<String?> getRefreshToken() async => refreshToken;

  @override
  Future<String?> getExpiresIn() async => expiresIn;

  @override
  Future<void> saveTokens(String access, String refresh, int expires) async {
    token = access;
    refreshToken = refresh;
    expiresIn = expires.toString();
  }

  @override
  Future<void> savePendingOtpContact({
    required String email,
    String? phone,
  }) async {}

  @override
  Future<void> clearPendingOtpContact() async {}
}

class _MemoryCartStore implements CartLocalStore {
  @override
  Future<void> clear() async {}

  @override
  Future<List<Map<String, dynamic>>> readItems() async => [];

  @override
  Future<void> writeItems(List<Map<String, dynamic>> items) async {}
}
