import 'package:e_commercee_app/bloc/product/product_bloc.dart';
import 'package:e_commercee_app/bloc/product/product_state.dart';
import 'package:e_commercee_app/view/product_detail_screen.dart';
import 'package:e_commercee_app/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AllProductsScreen extends StatefulWidget {
  const AllProductsScreen({super.key});

  @override
  State<AllProductsScreen> createState() => _AllProductsScreenState();
}

class _AllProductsScreenState extends State<AllProductsScreen> {
  final ScrollController _scrollController = ScrollController();
  final int _itemsPerPage = 10;
  List _displayedProducts = [];
  bool _isLoadingMore = false;
  List _allProducts = [];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialProducts();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _loadInitialProducts() {
    final state = context.read<ProductBloc>().state;
    if (state is ProductLoaded && mounted) {
      setState(() {
        _allProducts = List.from(state.filteredProducts);
        _displayedProducts = _allProducts.take(_itemsPerPage).toList();
      });
    }
  }

  void _onScroll() {
    if (_isLoadingMore) return;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      _loadMoreProducts();
    }
  }

  void _loadMoreProducts() {
    if (_isLoadingMore) return;

    final currentDisplayed = _displayedProducts.length;
    final totalProducts = _allProducts.length;

    if (currentDisplayed < totalProducts) {
      setState(() {
        _isLoadingMore = true;
      });

      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          setState(() {
            final nextItems = _allProducts
                .skip(currentDisplayed)
                .take(_itemsPerPage)
                .toList();
            _displayedProducts.addAll(nextItems);
            _isLoadingMore = false;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('All Products'),
        elevation: 0,
        backgroundColor: Colors.grey[50],
      ),
      body: BlocConsumer<ProductBloc, ProductState>(
        listener: (context, state) {
          if (state is ProductLoaded) {
            if (_allProducts.length != state.filteredProducts.length) {
              setState(() {
                _allProducts = List.from(state.filteredProducts);
                _displayedProducts = _allProducts.take(_itemsPerPage).toList();
                _isLoadingMore = false;
              });
            }
          }
        },
        builder: (context, state) {
          if (state is ProductLoading && _displayedProducts.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ProductError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 60.sp, color: Colors.red),
                  SizedBox(height: 16.h),
                  Text(
                    'Error: ${state.message}',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16.sp),
                  ),
                ],
              ),
            );
          }

          if (_displayedProducts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 60.sp, color: Colors.grey[400]),
                  SizedBox(height: 16.h),
                  Text(
                    'No products found',
                    style: TextStyle(fontSize: 18.sp, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          final hasMoreProducts =
              _displayedProducts.length < _allProducts.length;

          return Column(
            children: [
              Expanded(
                child: GridView.builder(
                  controller: _scrollController,
                  padding: EdgeInsets.all(16.r),
                  physics: const AlwaysScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.6,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount:
                      _displayedProducts.length + (hasMoreProducts ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _displayedProducts.length) {
                      return Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.r),
                          child: _isLoadingMore
                              ? const CircularProgressIndicator()
                              : const SizedBox.shrink(),
                        ),
                      );
                    }

                    final product = _displayedProducts[index];
                    return ProductCard(
                      key: ValueKey(product.id),
                      product: product,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ProductDetailScreen(product: product),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
