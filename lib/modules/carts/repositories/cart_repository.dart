import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/network_service.dart';
import '../../../core/services/secure_service.dart';
import '../../products/models/product_model.dart';
import '../models/cart_model.dart';

const _guestCartStorageKey = 'guest_cart_items';

abstract interface class CartLocalStore {
  Future<List<Map<String, dynamic>>> readItems();
  Future<void> writeItems(List<Map<String, dynamic>> items);
  Future<void> clear();
}

class SharedPreferencesCartLocalStore implements CartLocalStore {
  @override
  Future<List<Map<String, dynamic>>> readItems() async {
    final preferences = await SharedPreferences.getInstance();
    final value = preferences.getString(_guestCartStorageKey);
    if (value == null || value.isEmpty) return [];

    final decoded = jsonDecode(value);
    if (decoded is! List) {
      throw const FormatException('Stored guest cart must be a JSON list.');
    }
    return decoded.map((item) {
      if (item is! Map) {
        throw const FormatException(
          'Stored guest cart contains an invalid item.',
        );
      }
      return Map<String, dynamic>.from(item);
    }).toList();
  }

  @override
  Future<void> writeItems(List<Map<String, dynamic>> items) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _guestCartStorageKey,
      jsonEncode(items),
    );
    if (!saved) throw StateError('Gagal menyimpan keranjang lokal.');
  }

  @override
  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    final removed = await preferences.remove(_guestCartStorageKey);
    if (!removed) throw StateError('Gagal mengosongkan keranjang lokal.');
  }
}

final cartLocalStoreProvider = Provider<CartLocalStore>(
  (ref) => SharedPreferencesCartLocalStore(),
);

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return CartRepository(
    dio: ref.read(dioProvider),
    secureStorage: ref.read(secureStorageProvider),
    localStore: ref.read(cartLocalStoreProvider),
  );
});

class CartMergeException implements Exception {
  const CartMergeException(this.message);

  final String message;

  @override
  String toString() => message;
}

class CartRepository {
  CartRepository({
    required Dio dio,
    required SecureService secureStorage,
    required CartLocalStore localStore,
  }) : _dio = dio,
       _secureStorage = secureStorage,
       _localStore = localStore;

  final Dio _dio;
  final SecureService _secureStorage;
  final CartLocalStore _localStore;

  Future<CartSnapshot> getCart() async {
    if (!await _isLoggedIn()) return _getGuestCart();
    final response = await _dio.get('/cart');
    return CartSnapshot.fromApi(response.data);
  }

  Future<CartSnapshot> addItem(
    ProductModel product, {
    int quantity = 1,
    int? vehicleModelId,
  }) async {
    if (quantity <= 0) {
      throw ArgumentError.value(
        quantity,
        'quantity',
        'Must be greater than 0.',
      );
    }

    if (!await _isLoggedIn()) {
      final items = await _readGuestItems();
      final index = items.indexWhere(
        (item) =>
            item.product.id == product.id &&
            item.vehicleModelId == vehicleModelId,
      );
      if (index >= 0) {
        items[index] = items[index].copyWith(
          quantity: items[index].quantity + quantity,
        );
      } else {
        items.add(
          CartItem(
            key: _localKey(product.id, vehicleModelId),
            product: product,
            quantity: quantity,
            vehicleModelId: vehicleModelId,
          ),
        );
      }
      await _writeGuestItems(items);
      return CartSnapshot.fromGuestItems(items);
    }

    await _dio.post(
      '/cart/items',
      data: {
        'sparepart_id': product.id,
        'qty': quantity,
        'vehicle_model_id': ?vehicleModelId,
      },
    );
    return getCart();
  }

  Future<CartSnapshot> updateItem(String key, int quantity) async {
    if (quantity <= 0) {
      throw ArgumentError.value(
        quantity,
        'quantity',
        'Must be greater than 0.',
      );
    }

    if (!await _isLoggedIn()) {
      final items = await _readGuestItems();
      final index = items.indexWhere((item) => item.key == key);
      if (index < 0) throw StateError('Guest cart item "$key" was not found.');
      items[index] = items[index].copyWith(quantity: quantity);
      await _writeGuestItems(items);
      return CartSnapshot.fromGuestItems(items);
    }

    await _dio.patch(
      '/cart/items/${Uri.encodeComponent(key)}',
      data: {'qty': quantity},
    );
    return getCart();
  }

  Future<CartSnapshot> removeItem(String key) async {
    if (!await _isLoggedIn()) {
      final items = await _readGuestItems();
      items.removeWhere((item) => item.key == key);
      await _writeGuestItems(items);
      return CartSnapshot.fromGuestItems(items);
    }

    await _dio.delete('/cart/items/${Uri.encodeComponent(key)}');
    return getCart();
  }

  Future<CartSnapshot> mergeGuestCart() async {
    if (!await _isLoggedIn()) {
      throw StateError('Login diperlukan untuk menggabungkan keranjang.');
    }

    final items = await _readGuestItems();
    if (items.isEmpty) {
      return const CartSnapshot(items: [], count: 0, subtotal: 0);
    }

    final response = await _dio.post(
      '/cart/merge',
      data: {
        'items': items
            .map(
              (item) => {
                'sparepart_id': item.product.id,
                'qty': item.quantity,
                'vehicle_model_id': ?item.vehicleModelId,
              },
            )
            .toList(),
      },
    );

    await _localStore.clear();
    try {
      return CartSnapshot.fromApi(response.data);
    } on FormatException {
      return getCart();
    }
  }

  Future<bool> _isLoggedIn() async {
    final token = await _secureStorage.getToken();
    return token != null && token.isNotEmpty;
  }

  Future<CartSnapshot> _getGuestCart() async =>
      CartSnapshot.fromGuestItems(await _readGuestItems());

  Future<List<CartItem>> _readGuestItems() async =>
      (await _localStore.readItems()).map(CartItem.fromJson).toList();

  Future<void> _writeGuestItems(List<CartItem> items) =>
      _localStore.writeItems(items.map((item) => item.toGuestJson()).toList());

  String _localKey(int sparepartId, int? vehicleModelId) =>
      'local:$sparepartId:${vehicleModelId ?? 'none'}';
}
