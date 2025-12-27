import 'package:e_commercee_app/bloc/wishlist/wishlist_event.dart';
import 'package:e_commercee_app/bloc/wishlist/wishlist_state.dart';
import 'package:e_commercee_app/services/storage_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WishlistBloc extends Bloc<WishlistEvent, WishlistState> {
  WishlistBloc() : super(WishlistInitial()) {
    on<LoadWishlist>(_onLoadWishlist);
    on<ToggleWishlist>(_onToggleWishlist);
    on<RemoveFromWishlist>(_onRemoveFromWishlist);
    on<ClearWishlist>(_onClearWishlist);
  }

  void _onLoadWishlist(LoadWishlist event, Emitter<WishlistState> emit) {
    try {
      final items = StorageService.getWishlist();
      emit(WishlistLoaded(items: items));
    } catch (e) {
      emit(WishlistError(e.toString()));
    }
  }

  Future<void> _onToggleWishlist(
    ToggleWishlist event,
    Emitter<WishlistState> emit,
  ) async {
    try {
      await StorageService.toggleWishlist(event.product);
      final items = StorageService.getWishlist();
      emit(WishlistLoaded(items: items));
    } catch (e) {
      emit(WishlistError(e.toString()));
    }
  }

  Future<void> _onRemoveFromWishlist(
    RemoveFromWishlist event,
    Emitter<WishlistState> emit,
  ) async {
    if (state is WishlistLoaded) {
      try {
        final currentState = state as WishlistLoaded;
        final product = currentState.items.firstWhere(
          (item) => item.id == event.productId,
        );
        await StorageService.toggleWishlist(product);
        final items = StorageService.getWishlist();
        emit(WishlistLoaded(items: items));
      } catch (e) {
        emit(WishlistError(e.toString()));
      }
    }
  }

  Future<void> _onClearWishlist(
    ClearWishlist event,
    Emitter<WishlistState> emit,
  ) async {
    try {
      await StorageService.clearWishlist();
      emit(const WishlistLoaded(items: []));
    } catch (e) {
      emit(WishlistError(e.toString()));
    }
  }
}
