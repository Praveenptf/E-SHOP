import 'package:e_commercee_app/bloc/product/product_bloc.dart';
import 'package:e_commercee_app/bloc/product/product_state.dart';
import 'package:e_commercee_app/view/product_detail_screen.dart';
import 'package:e_commercee_app/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CategoryScreen extends StatefulWidget {
  final String category;

  const CategoryScreen({super.key, required this.category});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final ScrollController _scrollController = ScrollController();
  final int _itemsPerPage = 10;
  List _displayedProducts = [];
  bool _isLoadingMore = false;
  List _categoryProducts = [];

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
      final products = state.products
          .where((product) => product.category == widget.category)
          .toList();
      setState(() {
        _categoryProducts = List.from(products);
        _displayedProducts = _categoryProducts.take(_itemsPerPage).toList();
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
    final totalProducts = _categoryProducts.length;

    if (currentDisplayed < totalProducts) {
      setState(() {
        _isLoadingMore = true;
      });

      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          setState(() {
            final nextItems = _categoryProducts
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

  String _formatCategoryName(String category) {
    return category
        .split(' ')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.grey[50],

        title: Text(_formatCategoryName(widget.category)),
        elevation: 0,
      ),
      body: BlocConsumer<ProductBloc, ProductState>(
        listener: (context, state) {
          if (state is ProductLoaded) {
            final products = state.products
                .where((product) => product.category == widget.category)
                .toList();
            if (_categoryProducts.length != products.length) {
              setState(() {
                _categoryProducts = List.from(products);
                _displayedProducts = _categoryProducts
                    .take(_itemsPerPage)
                    .toList();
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
                    'No products found in this category',
                    style: TextStyle(fontSize: 18.sp, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          final hasMoreProducts =
              _displayedProducts.length < _categoryProducts.length;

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
