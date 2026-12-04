import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/public_service.dart';
import '../models/product_model.dart';

final productListProvider = FutureProvider<List<ProductModel>>((ref) async {
  final response = await ref.read(publicProvider).get('/spareparts');
  final responseData = response.data;
  if (responseData is! Map) {
    throw const FormatException('Spareparts response must be a JSON object.');
  }

  final items = responseData['data'];
  if (items is! List) {
    throw const FormatException(
      'Spareparts response must contain a data list.',
    );
  }

  return items.map((item) {
    if (item is! Map) {
      throw const FormatException('Sparepart item must be a JSON object.');
    }
    return ProductModel.fromJson(Map<String, dynamic>.from(item));
  }).toList();
});

final latestProductsProvider = FutureProvider<List<ProductModel>>((ref) async {
  final products = await ref.watch(productListProvider.future);
  final sorted = [...products]..sort((a, b) => b.id.compareTo(a.id));
  return sorted.take(4).toList();
});

final productDetailProvider = FutureProvider.family<ProductModel?, int>((
  ref,
  id,
) async {
  final response = await ref.read(publicProvider).get('/spareparts/$id');
  final responseData = response.data;
  if (responseData is! Map) {
    throw const FormatException(
      'Sparepart detail response must be a JSON object.',
    );
  }

  final nested = responseData['data'];
  final json = nested is Map
      ? Map<String, dynamic>.from(nested)
      : Map<String, dynamic>.from(responseData);

  return ProductModel.fromJson(json);
});
