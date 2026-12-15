import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_provider.dart';
import '../../products/models/product_model.dart';
import '../models/cart_model.dart';
import '../repositories/cart_repository.dart';

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  ref.watch(authProvider.select((state) => state.isLoggedIn));
  final notifier = CartNotifier(ref.read(cartRepositoryProvider));
  unawaited(notifier.load());
  return notifier;
});

class CartState {
  final CartSnapshot cart;
  final bool isLoading;
  final Object? error;

  const CartState({
    this.cart = const CartSnapshot(items: [], count: 0, subtotal: 0),
    this.isLoading = true,
    this.error,
  });

  List<CartItem> get items => cart.items;
  int get totalItems => cart.count;
  int get totalPrice => cart.subtotal;

  CartState copyWith({
    CartSnapshot? cart,
    bool? isLoading,
    Object? error,
    bool clearError = false,
  }) {
    return CartState(
      cart: cart ?? this.cart,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class CartNotifier extends StateNotifier<CartState> {
  CartNotifier(this._repository) : super(const CartState());

  final CartRepository _repository;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      state = state.copyWith(
        cart: await _repository.getCart(),
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(isLoading: false, error: error);
    }
  }

  Future<bool> addItem(
    ProductModel product, {
    int quantity = 1,
    int? variantId,
    List<String>? options,
  }) async {
    return _runMutation(
      () => _repository.addItem(
        product,
        quantity: quantity,
        variantId: variantId,
        options: options,
      ),
    );
  }

  Future<bool> updateQuantity(String key, int quantity) async {
    if (quantity <= 0) {
      return removeItem(key);
    }
    return _runMutation(() => _repository.updateItem(key, quantity));
  }

  Future<bool> removeItem(String key) async {
    return _runMutation(() => _repository.removeItem(key));
  }

  Future<bool> increment(String key) async {
    final item = state.items.firstWhere((item) => item.key == key);
    return updateQuantity(key, item.quantity + 1);
  }

  Future<bool> decrement(String key) async {
    final item = state.items.firstWhere((item) => item.key == key);
    return updateQuantity(key, item.quantity - 1);
  }

  Future<void> mergeGuestCart() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      state = state.copyWith(
        cart: await _repository.mergeGuestCart(),
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(isLoading: false, error: error);
      rethrow;
    }
  }

  void clearCart() {
    state = const CartState(isLoading: false);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  Future<bool> _runMutation(Future<CartSnapshot> Function() mutation) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      state = state.copyWith(cart: await mutation(), isLoading: false);
      return true;
    } catch (error) {
      state = state.copyWith(isLoading: false, error: error);
      return false;
    }
  }
}
