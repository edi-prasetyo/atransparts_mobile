import 'dart:convert';
import 'dart:typed_data';

import 'package:atransparts/core/services/secure_service.dart';
import 'package:atransparts/modules/carts/repositories/cart_repository.dart';
import 'package:atransparts/modules/products/models/product_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('guest cart stays local and persists API-shaped item fields', () async {
    final store = _MemoryCartStore();
    var requestCount = 0;
    final repository = _repository(
      store: store,
      dio: _dio((_) {
        requestCount++;
        return _jsonResponse({});
      }),
    );

    final cart = await repository.addItem(
      _product(),
      quantity: 2,
      variantId: 5,
    );

    expect(requestCount, 0);
    expect(cart.count, 2);
    expect(store.items.single['product_id'], 10);
    expect(store.items.single['qty'], 2);
    expect(store.items.single['product_variant_id'], 5);
  });

  test(
    'merge posts local items and clears storage only after success',
    () async {
      final store = _MemoryCartStore()
        ..items = [
          {
            'product_id': 10,
            'qty': 2,
            'product_variant_id': 5,
            'local_key': 'local:10:5',
            'product': _product().toJson(),
          },
        ];
      Map<String, dynamic>? requestBody;
      final repository = _repository(
        store: store,
        secureStorage: _FakeSecureService(token: 'access'),
        dio: _dio((options) {
          requestBody = _requestBody(options);
          return _jsonResponse({
            'data': [
              {
                'key': 'db:123',
                'product_id': 10,
                'qty': 2,
                'product_variant_id': 5,
                'subtotal': 2000,
                'sparepart': {
                  'id': 10,
                  'name': 'Sparepart test',
                  'price': 1000,
                },
              },
            ],
            'count': 2,
            'subtotal': 2000,
          });
        }),
      );

      final cart = await repository.mergeGuestCart();

      expect(requestBody, {
        'items': [
          {'product_id': 10, 'qty': 2, 'product_variant_id': 5},
        ],
      });
      expect(cart.items.single.key, 'db:123');
      expect(cart.count, 2);
      expect(cart.subtotal, 2000);
      expect(store.items, isEmpty);
    },
  );

  test(
    'authenticated cart mutations use API keys and refresh from GET',
    () async {
      final requests = <String>[];
      Map<String, dynamic>? addRequestBody;
      final repository = _repository(
        store: _MemoryCartStore(),
        secureStorage: _FakeSecureService(token: 'access'),
        dio: _dio((options) {
          requests.add('${options.method} ${options.path}');
          if (options.method == 'POST') {
            addRequestBody = _requestBody(options);
          }
          if (options.method == 'GET') return _cartResponse();
          return _jsonResponse({'message': 'ok'});
        }),
      );

      await repository.addItem(_product(), quantity: 2);
      await repository.updateItem('db:123', 3);
      await repository.removeItem('db:123');

      expect(requests, [
        'POST /cart/items',
        'GET /cart',
        'PATCH /cart/items/db%3A123',
        'GET /cart',
        'DELETE /cart/items/db%3A123',
        'GET /cart',
      ]);
      expect(addRequestBody, {'product_id': 10, 'qty': 2});
    },
  );

  test('empty guest cart does not call merge endpoint', () async {
    var requestCount = 0;
    final repository = _repository(
      store: _MemoryCartStore(),
      secureStorage: _FakeSecureService(token: 'access'),
      dio: _dio((_) {
        requestCount++;
        return _jsonResponse({});
      }),
    );

    final cart = await repository.mergeGuestCart();

    expect(requestCount, 0);
    expect(cart.items, isEmpty);
  });

  test('failed merge preserves the guest cart', () async {
    final store = _MemoryCartStore()
      ..items = [
        {
          'product_id': 10,
          'qty': 1,
          'product_variant_id': null,
          'local_key': 'local:10:none',
          'product': _product().toJson(),
        },
      ];
    final repository = _repository(
      store: store,
      secureStorage: _FakeSecureService(token: 'access'),
      dio: _dio((_) => _jsonResponse({'message': 'failed'}, statusCode: 500)),
    );

    await expectLater(
      repository.mergeGuestCart(),
      throwsA(isA<DioException>()),
    );

    expect(store.items, hasLength(1));
  });
}

ResponseBody _cartResponse() => _jsonResponse({
  'data': [
    {
      'key': 'db:123',
      'sparepart_id': 10,
      'qty': 2,
      'subtotal': 2000,
      'sparepart': {'id': 10, 'name': 'Sparepart test', 'price': 1000},
    },
  ],
  'count': 2,
  'subtotal': 2000,
});

CartRepository _repository({
  required CartLocalStore store,
  required Dio dio,
  SecureService? secureStorage,
}) {
  return CartRepository(
    dio: dio,
    secureStorage: secureStorage ?? _FakeSecureService(),
    localStore: store,
  );
}

Dio _dio(ResponseBody Function(RequestOptions) respond) {
  return Dio(BaseOptions(baseUrl: 'https://example.test/api'))
    ..httpClientAdapter = _StaticAdapter(respond);
}

ProductModel _product() => ProductModel(
  id: 10,
  merchantId: 1,
  productCategoryId: 1,
  brandId: 1,
  sku: 'TEST-001',
  name: 'Sparepart test',
  slug: 'sparepart-test',
  brand: ProductBrand(id: 1, name: 'Brand', slug: 'brand'),
  category: ProductCategory(id: 1, name: 'Category', slug: 'category'),
  merchant: ProductMerchant(id: 1, shopName: 'Brand', slug: 'brand'),
  weightGram: 0,
  pointPerItem: 0,
  rating: 0,
  sold: 0,
  isActive: true,
  lengthMm: 0,
  widthMm: 0,
  heightMm: 0,
  stockOnHand: 100,
  minStockAlert: 0,
  images: [],
  prices: [
    ProductPrice(
      id: 1,
      productId: 10,
      priceTier: 'general',
      price: 1000,
      minQty: 1,
    ),
  ],
  variants: [],
);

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

class _MemoryCartStore implements CartLocalStore {
  List<Map<String, dynamic>> items = [];

  @override
  Future<void> clear() async => items = [];

  @override
  Future<List<Map<String, dynamic>>> readItems() async =>
      items.map(Map<String, dynamic>.from).toList();

  @override
  Future<void> writeItems(List<Map<String, dynamic>> items) async {
    this.items = items.map(Map<String, dynamic>.from).toList();
  }
}

class _FakeSecureService extends SecureService {
  _FakeSecureService({this.token});

  final String? token;

  @override
  Future<String?> getToken() async => token;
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
