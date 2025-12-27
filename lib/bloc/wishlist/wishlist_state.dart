import 'package:e_commercee_app/models/product_model.dart';
import 'package:equatable/equatable.dart';

abstract class WishlistState extends Equatable {
  const WishlistState();

  @override
  List<Object?> get props => [];
}

class WishlistInitial extends WishlistState {}

class WishlistLoading extends WishlistState {}

class WishlistLoaded extends WishlistState {
  final List<Product> items;

  const WishlistLoaded({required this.items});

  @override
  List<Object?> get props => [items];

  bool isInWishlist(int productId) {
    return items.any((item) => item.id == productId);
  }

  WishlistLoaded copyWith({List<Product>? items}) {
    return WishlistLoaded(items: items ?? this.items);
  }
}

class WishlistError extends WishlistState {
  final String message;

  const WishlistError(this.message);

  @override
  List<Object?> get props => [message];
}
