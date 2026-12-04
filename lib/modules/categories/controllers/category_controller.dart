import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/public_service.dart';
import '../models/category_model.dart';

final categoryProvider = FutureProvider.family<CategoryPageData, int>((
  ref,
  page,
) async {
  final dio = ref.watch(publicProvider);
  return _fetchCategoryPage(dio, page);
});

final homeCategoriesProvider = FutureProvider<List<SparepartCategory>>((
  ref,
) async {
  final dio = ref.watch(publicProvider);
  final mainCategories = <SparepartCategory>[];
  var pageNumber = 1;
  var hasNextPage = true;

  while (mainCategories.length < 5 && hasNextPage) {
    final page = await _fetchCategoryPage(dio, pageNumber);
    mainCategories.addAll(
      page.categories.where((category) => category.parentId == null),
    );
    hasNextPage = page.hasNextPage;
    pageNumber = page.currentPage + 1;
  }

  return mainCategories.take(5).toList();
});

Future<CategoryPageData> _fetchCategoryPage(Dio dio, int page) async {
  final response = await dio.get(
    '/sparepart-categories',
    queryParameters: {'page': page},
  );
  final responseData = response.data;
  if (responseData is! Map) {
    throw const FormatException('Format data kategori tidak valid.');
  }

  return CategoryPageData.fromJson(Map<String, dynamic>.from(responseData));
}
