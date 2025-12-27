import 'package:e_commercee_app/models/product_model.dart';
import 'package:equatable/equatable.dart';

abstract class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object?> get props => [];
}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductLoaded extends ProductState {
  final List<Product> products;
  final List<Product> filteredProducts;
  final String? searchQuery;
  final String? selectedCategory;

  const ProductLoaded({
    required this.products,
    required this.filteredProducts,
    this.searchQuery,
    this.selectedCategory,
  });

  @override
  List<Object?> get props => [
    products,
    filteredProducts,
    searchQuery,
    selectedCategory,
  ];

  ProductLoaded copyWith({
    List<Product>? products,
    List<Product>? filteredProducts,
    String? searchQuery,
    String? selectedCategory,
    bool clearSearch = false,
    bool clearCategory = false,
  }) {
    return ProductLoaded(
      products: products ?? this.products,
      filteredProducts: filteredProducts ?? this.filteredProducts,
      searchQuery: clearSearch ? null : (searchQuery ?? this.searchQuery),
      selectedCategory: clearCategory
          ? null
          : (selectedCategory ?? this.selectedCategory),
    );
  }
}

class ProductError extends ProductState {
  final String message;

  const ProductError(this.message);

  @override
  List<Object?> get props => [message];
}
