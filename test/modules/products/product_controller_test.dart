import 'dart:convert';
import 'dart:typed_data';

import 'package:atransparts/core/services/public_service.dart';
import 'package:atransparts/modules/products/controllers/product_controller.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fetches and maps paginated products from the public API', () async {
    final requestPaths = <String>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
    dio.httpClientAdapter = _StaticAdapter((options) {
      requestPaths.add(options.path);
      return _jsonResponse({
        'current_page': 1,
        'data': [
          {
            'id': 1,
            'merchant_id': 1,
            'product_category_id': 46,
            'brand_id': 1,
            'sku': 'ATR-BP-AVZ01',
            'name': 'Kampas Rem Depan Toyota Avanza / Daihatsu Xenia',
            'slug': 'atrans-ceramic-brake-pad-front-avanza-xenia',
            'description': 'Kampas rem depan formula ceramic.',
            'attributes': {
              'part_number': '04465-BZ140',
              'quality_type': 'aftermarket',
            },
            'weight_gram': 1350,
            'point_per_item': 15,
            'is_active': true,
            'length_mm': 0,
            'width_mm': 0,
            'height_mm': 0,
            'stock_on_hand': 100,
            'min_stock_alert': 15,
            'created_at': '2026-12-12T15:00:15.000000Z',
            'updated_at': '2026-12-12T15:00:15.000000Z',
            'deleted_at': null,
            'category': {'id': 46, 'name': 'Kampas rem depan (brake pad)', 'slug': 'kampas-rem-depan-brake-pad'},
            'brand': {'id': 1, 'name': 'Atrans Autoparts', 'slug': 'atrans-autoparts'},
            'merchant': {'id': 1, 'shop_name': 'Atrans Autoparts', 'slug': 'atrans-autoparts'},
            'images': [],
            'prices': [
              {
                'id': 1,
                'product_id': 1,
                'price_tier': 'general',
                'price': 245000,
                'min_qty': 1,
                'starts_at': null,
                'ends_at': null,
              },
              {
                'id': 2,
                'product_id': 1,
                'price_tier': 'discount',
                'price': 210000,
                'min_qty': 1,
                'starts_at': '2000-01-01T00:00:00Z',
                'ends_at': '2999-01-01T00:00:00Z',
              },
              {
                'id': 3,
                'product_id': 1,
                'price_tier': 'distributor',
                'price': 175000,
                'min_qty': 5,
                'starts_at': null,
                'ends_at': null,
              },
            ],
            'variants': [],
          },
        ],
        'last_page': 1,
        'per_page': 15,
        'total': 1,
        'from': 1,
        'to': 1,
        'next_page_url': null,
        'prev_page_url': null,
        'path': 'http://localhost:8000/api/products',
      });
    });

    final container = ProviderContainer(
      overrides: [publicProvider.overrideWithValue(dio)],
    );
    addTearDown(container.dispose);

    final products = await container.read(productListProvider.future);

    expect(requestPaths, ['/products']);
    expect(products, hasLength(1));
    expect(products.single.id, 1);
    expect(products.single.name, 'Kampas Rem Depan Toyota Avanza / Daihatsu Xenia');
    expect(products.single.brandName, 'Atrans Autoparts');
    expect(products.single.categoryName, 'Kampas rem depan (brake pad)');
    expect(products.single.merchantName, 'Atrans Autoparts');
    expect(products.single.price, 210000);
    expect(products.single.oldPrice, 245000);
    expect(products.single.imageUrl, isEmpty);
    expect(products.single.rating, 0);
    expect(products.single.sold, 0);
    expect(products.single.specifications, [
      'SKU: ATR-BP-AVZ01',
      'Nomor part: 04465-BZ140',
      'Kualitas: aftermarket',
      'Berat: 1350 gram',
    ]);
  });

  test('product detail provider fetches single product', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
    dio.httpClientAdapter = _StaticAdapter((options) {
      return _jsonResponse({
        'id': 1,
        'sku': 'ATR-BP-AVZ01',
        'name': 'Ceramic Brake Pad',
        'brand': {'id': 1, 'name': 'Atrans Autoparts', 'slug': 'atrans-autoparts'},
        'category': {'id': 2, 'name': 'Brake Pad', 'slug': 'brake-pad'},
        'prices': [
          {'price_tier': 'general', 'price': 245000, 'min_qty': 1},
        ],
        'images': [],
        'variants': [],
      });
    });

    final container = ProviderContainer(
      overrides: [publicProvider.overrideWithValue(dio)],
    );
    addTearDown(container.dispose);

    final product = await container.read(productDetailProvider(1).future);

    expect(product.id, 1);
    expect(product.name, 'Ceramic Brake Pad');
    expect(product.brandName, 'Atrans Autoparts');
    expect(product.categoryName, 'Brake Pad');
  });
}

ResponseBody _jsonResponse(Map<String, Object?> data) {
  return ResponseBody.fromString(
    jsonEncode(data),
    200,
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
