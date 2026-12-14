import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../modules/auth/models/auth_model.dart';
import 'api_service.dart';
import '../../modules/auth/controllers/auth_controller.dart';
import '../../core/providers/auth_provider.dart';
import 'secure_service.dart';
import '../widgets/error_display_widget.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiService.baseUrl,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
    ),
  );

  Completer<void>? refreshCompleter;

  void completeRefresh() {
    if (refreshCompleter != null && !refreshCompleter!.isCompleted) {
      refreshCompleter!.complete();
    }
    refreshCompleter = null;
  }

  dio.interceptors.add(GlobalTransientErrorInterceptor(ref));

  final retryDio = Dio(dio.options);

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await ref.read(secureStorageProvider).getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) async {
        final path = error.requestOptions.path;

        if (error.response?.statusCode == 401 &&
            error.requestOptions.headers['Authorization'] != null &&
            !path.contains('/login') &&
            !path.contains('/refresh') &&
            !path.contains('/logout')) {
          if (refreshCompleter != null) {
            final pendingRefresh = refreshCompleter!;
            await pendingRefresh.future;
            final newToken = await ref.read(secureStorageProvider).getToken();
            if (newToken == null) {
              return handler.next(error);
            }
            final opts = error.requestOptions;
            opts.headers['Authorization'] = 'Bearer $newToken';
            try {
              final retryResponse = await retryDio.fetch(opts);
              return handler.resolve(retryResponse);
            } on DioException catch (retryError) {
              return handler.next(retryError);
            }
          }

          refreshCompleter = Completer<void>();

          late final AuthResponse newData;
          try {
            final refreshToken = await ref
                .read(secureStorageProvider)
                .getRefreshToken();

            if (refreshToken == null || refreshToken.isEmpty) {
              throw StateError('Refresh token tidak tersedia.');
            }

            final refreshDio = Dio(dio.options);
            final response = await refreshDio.post(
              '/refresh',
              data: {'refresh_token': refreshToken},
            );

            newData = AuthResponse.fromJson(response.data);
            if (newData.accessToken.isEmpty) {
              throw const FormatException(
                'Refresh response tidak berisi token yang valid.',
              );
            }

            await ref
                .read(secureStorageProvider)
                .saveTokens(
                  newData.accessToken,
                  newData.refreshToken.isEmpty
                      ? refreshToken
                      : newData.refreshToken,
                  newData.expiresIn,
                );

            ref
                .read(authProvider.notifier)
                .login(newData.accessToken, isVerified: newData.isVerified, role: newData.role);

            ref.read(authControllerProvider.notifier).updateState(newData);
          } catch (refreshError) {
            await ref.read(secureStorageProvider).clearTokens();
            ref.read(authProvider.notifier).logout(requireLogin: true);
            completeRefresh();
            return handler.next(
              refreshError is DioException
                  ? refreshError
                  : DioException(
                      requestOptions: error.requestOptions,
                      error: refreshError,
                      message: 'Gagal memperbarui token akses.',
                    ),
            );
          }

          final opts = error.requestOptions;
          opts.headers['Authorization'] = 'Bearer ${newData.accessToken}';
          try {
            final retryResponse = await retryDio.fetch(opts);
            completeRefresh();
            return handler.resolve(retryResponse);
          } on DioException catch (retryError) {
            completeRefresh();
            return handler.next(retryError);
          }
        }
        return handler.next(error);
      },
    ),
  );

  return dio;
});
