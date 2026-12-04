import 'dart:convert';
import 'dart:typed_data';

import 'package:atransparts/core/services/public_service.dart';
import 'package:atransparts/modules/products/controllers/product_controller.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fetches and maps paginated spareparts from the public API', () async {
    final requestPaths = <String>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
    dio.httpClientAdapter = _StaticAdapter((options) {
      requestPaths.add(options.path);
      return _jsonResponse({
        'current_page': 1,
        'data': [
          {
            'id': 1,
            'sku': 'ATR-BP-AVZ01',
            'part_number': '04465-BZ140',
            'brand_name': 'Atrans Autoparts',
            'quality_type': 'aftermarket',
            'name': 'Ceramic Brake Pad',
            'description': 'Brake pad description',
            'weight_gram': 1350,
            'category': {'id': 2, 'name': 'Brake Pad'},
            'merchant': {'shop_name': 'Atrans Autoparts'},
            'images': [],
            'prices': [
              {
                'price_tier': 'general',
                'price': 245000,
                'starts_at': null,
                'ends_at': null,
              },
              {
                'price_tier': 'discount',
                'price': 210000,
                'starts_at': '2000-01-01T00:00:00Z',
                'ends_at': '2999-01-01T00:00:00Z',
              },
              {
                'price_tier': 'distributor',
                'price': 175000,
                'starts_at': null,
                'ends_at': null,
              },
            ],
          },
        ],
        'last_page': 1,
      });
    });

    final container = ProviderContainer(
      overrides: [publicProvider.overrideWithValue(dio)],
    );
    addTearDown(container.dispose);

    final products = await container.read(productListProvider.future);

    expect(requestPaths, ['/spareparts']);
    expect(products, hasLength(1));
    expect(products.single.id, 1);
    expect(products.single.name, 'Ceramic Brake Pad');
    expect(products.single.brand, 'Atrans Autoparts');
    expect(products.single.category, 'Brake Pad');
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
