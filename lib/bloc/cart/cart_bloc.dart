import 'package:e_commercee_app/bloc/cart/cart_event.dart';
import 'package:e_commercee_app/bloc/cart/cart_state.dart';
import 'package:e_commercee_app/models/cart_model.dart';
import 'package:e_commercee_app/services/storage_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(CartInitial()) {
    on<LoadCart>(_onLoadCart);
    on<AddToCart>(_onAddToCart);
    on<RemoveFromCart>(_onRemoveFromCart);
    on<IncreaseQuantity>(_onIncreaseQuantity);
    on<DecreaseQuantity>(_onDecreaseQuantity);
    on<ClearCart>(_onClearCart);
  }

  void _onLoadCart(LoadCart event, Emitter<CartState> emit) {
    try {
      final items = StorageService.getCart();
      final totalPrice = _calculateTotal(items);
      final totalItems = _calculateTotalItems(items);

      emit(
        CartLoaded(
          items: items,
          totalPrice: totalPrice,
          totalItems: totalItems,
        ),
      );
    } catch (e) {
      emit(CartError(e.toString()));
    }
  }

  Future<void> _onAddToCart(AddToCart event, Emitter<CartState> emit) async {
    try {
      final currentItems = state is CartLoaded
          ? (state as CartLoaded).items
          : StorageService.getCart();

      final existingIndex = currentItems.indexWhere(
        (item) => item.product.id == event.product.id,
      );

      List<CartItem> updatedItems;

      if (existingIndex != -1) {
        updatedItems = List.from(currentItems);
        updatedItems[existingIndex] = updatedItems[existingIndex].copyWith(
          quantity: updatedItems[existingIndex].quantity + 1,
        );
      } else {
        updatedItems = [
          ...currentItems,
          CartItem(product: event.product, quantity: 1),
        ];
      }

      await StorageService.saveCart(updatedItems);
      final totalPrice = _calculateTotal(updatedItems);
      final totalItems = _calculateTotalItems(updatedItems);

      emit(
        CartLoaded(
          items: updatedItems,
          totalPrice: totalPrice,
          totalItems: totalItems,
        ),
      );
    } catch (e) {
      emit(CartError(e.toString()));
    }
  }

  Future<void> _onRemoveFromCart(
    RemoveFromCart event,
    Emitter<CartState> emit,
  ) async {
    if (state is CartLoaded) {
      try {
        final currentState = state as CartLoaded;
        final updatedItems = currentState.items
            .where((item) => item.product.id != event.productId)
            .toList();

        await StorageService.saveCart(updatedItems);
        final totalPrice = _calculateTotal(updatedItems);
        final totalItems = _calculateTotalItems(updatedItems);

        emit(
          CartLoaded(
            items: updatedItems,
            totalPrice: totalPrice,
            totalItems: totalItems,
          ),
        );
      } catch (e) {
        emit(CartError(e.toString()));
      }
    }
  }

  Future<void> _onIncreaseQuantity(
    IncreaseQuantity event,
    Emitter<CartState> emit,
  ) async {
    if (state is CartLoaded) {
      try {
        final currentState = state as CartLoaded;
        final updatedItems = currentState.items.map((item) {
          if (item.product.id == event.productId) {
            return item.copyWith(quantity: item.quantity + 1);
          }
          return item;
        }).toList();

        await StorageService.saveCart(updatedItems);
        final totalPrice = _calculateTotal(updatedItems);
        final totalItems = _calculateTotalItems(updatedItems);

        emit(
          CartLoaded(
            items: updatedItems,
            totalPrice: totalPrice,
            totalItems: totalItems,
          ),
        );
      } catch (e) {
        emit(CartError(e.toString()));
      }
    }
  }

  Future<void> _onDecreaseQuantity(
    DecreaseQuantity event,
    Emitter<CartState> emit,
  ) async {
    if (state is CartLoaded) {
      try {
        final currentState = state as CartLoaded;
        final updatedItems = currentState.items.map((item) {
          if (item.product.id == event.productId && item.quantity > 1) {
            return item.copyWith(quantity: item.quantity - 1);
          }
          return item;
        }).toList();

        await StorageService.saveCart(updatedItems);
        final totalPrice = _calculateTotal(updatedItems);
        final totalItems = _calculateTotalItems(updatedItems);

        emit(
          CartLoaded(
            items: updatedItems,
            totalPrice: totalPrice,
            totalItems: totalItems,
          ),
        );
      } catch (e) {
        emit(CartError(e.toString()));
      }
    }
  }

  Future<void> _onClearCart(ClearCart event, Emitter<CartState> emit) async {
    try {
      await StorageService.clearCart();
      emit(const CartLoaded(items: [], totalPrice: 0, totalItems: 0));
    } catch (e) {
      emit(CartError(e.toString()));
    }
  }

  double _calculateTotal(List<CartItem> items) {
    return items.fold(0, (sum, item) => sum + item.totalPrice);
  }

  int _calculateTotalItems(List<CartItem> items) {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }
}
