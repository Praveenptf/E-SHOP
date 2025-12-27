import 'package:e_commercee_app/bloc/product/product_event.dart';
import 'package:e_commercee_app/bloc/product/product_state.dart';
import 'package:e_commercee_app/services/api_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  ProductBloc() : super(ProductInitial()) {
    on<LoadProducts>(_onLoadProducts);
    on<SearchProducts>(_onSearchProducts);
    on<FilterByCategory>(_onFilterByCategory);
    on<ClearFilter>(_onClearFilter);
  }

  Future<void> _onLoadProducts(
    LoadProducts event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoading());
    try {
      final products = await ApiService.getProducts();
      emit(ProductLoaded(products: products, filteredProducts: products));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  void _onSearchProducts(SearchProducts event, Emitter<ProductState> emit) {
    if (state is ProductLoaded) {
      final currentState = state as ProductLoaded;
      final query = event.query.toLowerCase();

      if (query.isEmpty) {
        emit(
          currentState.copyWith(
            filteredProducts: currentState.products,
            searchQuery: '',
            clearSearch: true,
          ),
        );
      } else {
        final filtered = currentState.products.where((product) {
          return product.title.toLowerCase().contains(query) ||
              product.description.toLowerCase().contains(query) ||
              product.category.toLowerCase().contains(query);
        }).toList();

        emit(
          currentState.copyWith(filteredProducts: filtered, searchQuery: query),
        );
      }
    }
  }

  Future<void> _onFilterByCategory(
    FilterByCategory event,
    Emitter<ProductState> emit,
  ) async {
    if (state is ProductLoaded) {
      final currentState = state as ProductLoaded;
      emit(ProductLoading());

      try {
        final filtered = await ApiService.getProductsByCategory(event.category);
        emit(
          currentState.copyWith(
            filteredProducts: filtered,
            selectedCategory: event.category,
            clearSearch: true,
          ),
        );
      } catch (e) {
        emit(ProductError(e.toString()));
      }
    }
  }

  void _onClearFilter(ClearFilter event, Emitter<ProductState> emit) {
    if (state is ProductLoaded) {
      final currentState = state as ProductLoaded;
      emit(
        currentState.copyWith(
          filteredProducts: currentState.products,
          clearSearch: true,
          clearCategory: true,
        ),
      );
    }
  }
}
