import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/public_service.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final Dio _dio;

  CategoryRepository(this._dio);

  Future<CategoryPageResponse> getCategories({int page = 1}) async {
    final response = await _dio.get(
      '/product-categories',
      queryParameters: <String, dynamic>{
        'page': page,
      },
    );

    final responseData = response.data;
    if (responseData is! Map<String, dynamic>) {
      throw const FormatException('Format data kategori tidak valid.');
    }

    return CategoryPageResponse.fromJson(responseData);
  }
}

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.watch(publicProvider));
});
