import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/public_service.dart';
import '../models/product_model.dart';

class ProductPageResponse {
  final List<ProductModel> data;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final int from;
  final int to;
  final String? nextPageUrl;
  final String? prevPageUrl;
  final String path;

  const ProductPageResponse({
    required this.data,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.from,
    required this.to,
    this.nextPageUrl,
    this.prevPageUrl,
    required this.path,
  });

  factory ProductPageResponse.fromJson(Map<String, dynamic> json) {
    final dataList = json['data'] as List<dynamic>;
    return ProductPageResponse(
      data: dataList
          .map(
            (item) => ProductModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      currentPage: _toInt(json['current_page']) ?? 1,
      lastPage: _toInt(json['last_page']) ?? 1,
      perPage: _toInt(json['per_page']) ?? 15,
      total: _toInt(json['total']) ?? 0,
      from: _toInt(json['from']) ?? 1,
      to: _toInt(json['to']) ?? 0,
      nextPageUrl: json['next_page_url']?.toString(),
      prevPageUrl: json['prev_page_url']?.toString(),
      path: json['path']?.toString() ?? '',
    );
  }

  bool get hasNextPage => nextPageUrl != null;

  static int? _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}

class ProductRepository {
  final Dio _dio;

  ProductRepository(this._dio);

  Future<ProductPageResponse> getProducts({
    int page = 1,
    String? category,
    String? brand,
    String? search,
  }) async {
    final query = <String, dynamic>{
      'page': page,
    };
    if (category != null && category.isNotEmpty) {
      query['category'] = category;
    }
    if (brand != null && brand.isNotEmpty) {
      query['brand'] = brand;
    }
    if (search != null && search.isNotEmpty) {
      query['search'] = search;
    }

    final response = await _dio.get(
      '/products',
      queryParameters: query,
    );

    final responseData = response.data;
    if (responseData is! Map<String, dynamic>) {
      throw const FormatException('Format data produk tidak valid.');
    }

    return ProductPageResponse.fromJson(responseData);
  }

  Future<ProductModel> getProduct(int id) async {
    final response = await _dio.get('/products/$id');
    final responseData = response.data;
    if (responseData is! Map<String, dynamic>) {
      throw const FormatException('Format detail produk tidak valid.');
    }

    final nested = responseData['data'];
    final json = nested is Map
        ? Map<String, dynamic>.from(nested)
        : responseData;

    return ProductModel.fromJson(json);
  }
}

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(ref.watch(publicProvider));
});
