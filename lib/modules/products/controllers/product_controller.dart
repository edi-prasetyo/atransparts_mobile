import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product_model.dart';
import '../repositories/product_repository.dart';

final productPageProvider =
    FutureProvider.family<ProductPageResponse, int>((ref, page) async {
  return ref.read(productRepositoryProvider).getProducts(page: page);
});

final productListProvider = FutureProvider<List<ProductModel>>((ref) async {
  final response = await ref.read(productPageProvider(1).future);
  return response.data;
});

final latestProductsProvider = FutureProvider<List<ProductModel>>((ref) async {
  final response = await ref.read(productPageProvider(1).future);
  final sorted = [...response.data]..sort((a, b) => b.id.compareTo(a.id));
  return sorted.take(4).toList();
});

final productDetailProvider =
    FutureProvider.family<ProductModel, int>((ref, id) async {
  return ref.read(productRepositoryProvider).getProduct(id);
});
