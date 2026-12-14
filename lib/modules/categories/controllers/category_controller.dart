import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/category_model.dart';
import '../repositories/category_repository.dart';

final categoryPageProvider =
    FutureProvider.family<CategoryPageResponse, int>((ref, page) async {
  return ref.read(categoryRepositoryProvider).getCategories(page: page);
});

final homeCategoriesProvider = FutureProvider<List<Category>>((ref) async {
  final repository = ref.read(categoryRepositoryProvider);
  final categories = <Category>[];
  var page = 1;
  var hasNextPage = true;

  while (categories.length < 5 && hasNextPage) {
    final response = await repository.getCategories(page: page);
    categories.addAll(
      response.data.where((category) => category.parentId == null),
    );
    hasNextPage = response.hasNextPage;
    page += 1;
  }

  return categories.take(5).toList();
});
