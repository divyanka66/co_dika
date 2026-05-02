import 'package:co_dika/bloc/api_resp_state.dart';
import 'package:co_dika/bloc/cubit/cart_cubit.dart';
import 'package:co_dika/bloc/cubit/furniture_cubit.dart';
import 'package:co_dika/data/repository/furniture_repository.dart';
import 'package:co_dika/dto/furniture_dto.dart';
import 'package:co_dika/navigation/route_name.dart';
import 'package:co_dika/utils/app_colors.dart';
import 'package:co_dika/utils/utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


class FurnitureListPage extends StatefulWidget {
  const FurnitureListPage({super.key});

  @override
  State<FurnitureListPage> createState() => _FurnitureListPageState();
}

class _FurnitureListPageState extends State<FurnitureListPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _searchQuery = '';

  // ✅ Mock data — API ready hone par repository se replace karo
  final List<FurnitureDto> _allProducts = [
    FurnitureDto(
      id: '1',
      name: 'Annibale Colombo Bed',
      brand: 'Annibale Colombo',
      category: 'Beds',
      price: 1737.17,
      originalPrice: 1899.99,
      rating: 4.77,
      reviewCount: 3,
      status: 'in_stock',
      imageUrl: 'https://i.imgur.com/Ry8MBxS.png',
      sku: 'FUR-ANN-ANN-011',
      tags: ['furniture', 'beds'],
      dimensions: '28.16 x 25.36 x 17.28',
      weight: '10 kg',
      shipsInMonth: true,
      hasWarranty: true,
      hasReturnPolicy: false,
      unitsLeft: 88,
      reviews: [
        ReviewDto(initials: 'CW', name: 'Christopher West', rating: 1, comment: 'Would not recommend!'),
        ReviewDto(initials: 'VC', name: 'Vivian Carter', rating: 5, comment: 'Highly impressed!'),
        ReviewDto(initials: 'MW', name: 'Mason Wright', rating: 1, comment: 'Poor quality!'),
      ],
      galleryImages: [
        'https://i.imgur.com/Ry8MBxS.png',
        'https://i.imgur.com/Ry8MBxS.png',
        'https://i.imgur.com/Ry8MBxS.png',
      ],
    ),
    FurnitureDto(
      id: '2',
      name: 'Annibale Colombo Bed — Ivory',
      brand: 'Annibale Colombo',
      category: 'Beds',
      price: 2199.00,
      originalPrice: null,
      rating: 4.2,
      reviewCount: 5,
      status: 'in_stock',
      imageUrl: 'https://i.imgur.com/Ry8MBxS.png',
      sku: 'FUR-ANN-ANN-012',
      tags: ['furniture', 'beds'],
      dimensions: '28.16 x 25.36 x 17.28',
      weight: '12 kg',
      shipsInMonth: true,
      hasWarranty: true,
      hasReturnPolicy: false,
      unitsLeft: 20,
      reviews: [],
      galleryImages: ['https://i.imgur.com/Ry8MBxS.png'],
    ),
    FurnitureDto(
      id: '3',
      name: 'Annibale Colombo Bed — Walnut',
      brand: 'Annibale Colombo',
      category: 'Beds',
      price: 1671.99,
      originalPrice: 1899.99,
      rating: 4.9,
      reviewCount: 12,
      status: 'low_stock',
      imageUrl: 'https://i.imgur.com/Ry8MBxS.png',
      sku: 'FUR-ANN-ANN-013',
      tags: ['furniture', 'beds'],
      dimensions: '28.16 x 25.36 x 17.28',
      weight: '11 kg',
      shipsInMonth: true,
      hasWarranty: true,
      hasReturnPolicy: false,
      unitsLeft: 3,
      reviews: [],
      galleryImages: ['https://i.imgur.com/Ry8MBxS.png'],
    ),
    FurnitureDto(
      id: '4',
      name: 'Annibale Colombo Bed — Onyx',
      brand: 'Annibale Colombo',
      category: 'Beds',
      price: 2049.00,
      originalPrice: null,
      rating: 3.5,
      reviewCount: 8,
      status: 'out_of_stock',
      imageUrl: 'https://i.imgur.com/Ry8MBxS.png',
      sku: 'FUR-ANN-ANN-014',
      tags: ['furniture', 'beds'],
      dimensions: '28.16 x 25.36 x 17.28',
      weight: '13 kg',
      shipsInMonth: true,
      hasWarranty: true,
      hasReturnPolicy: false,
      unitsLeft: 0,
      reviews: [],
      galleryImages: ['https://i.imgur.com/Ry8MBxS.png'],
    ),
    FurnitureDto(
      id: '5',
      name: 'Milano Sofa — Grey',
      brand: 'Milano',
      category: 'Sofas',
      price: 3499.00,
      originalPrice: 3999.00,
      rating: 4.5,
      reviewCount: 20,
      status: 'in_stock',
      imageUrl: 'https://i.imgur.com/Ry8MBxS.png',
      sku: 'FUR-MIL-SOF-001',
      tags: ['furniture', 'sofas'],
      dimensions: '80 x 35 x 30',
      weight: '45 kg',
      shipsInMonth: true,
      hasWarranty: true,
      hasReturnPolicy: true,
      unitsLeft: 15,
      reviews: [],
      galleryImages: ['https://i.imgur.com/Ry8MBxS.png'],
    ),
  ];

  static const List<String> _categories = ['All', 'Beds', 'Sofas', 'Tables', 'Chairs'];

  List<FurnitureDto> get _filteredProducts {
    return _allProducts.where((p) {
      final matchesCategory = _selectedCategory == 'All' || p.category == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.brand.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }


  bool isLoading = true;
  bool isProductNotFound = false;
  bool _isApiCallInProgress = false;

  FurnitureCubit? _furnitureCubit;
  FurnitureDto? furnitureDto;

  @override
  void initState() {
    super.initState();
    _furnitureCubit = FurnitureCubit(FurnitureRepository());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _furnitureCubit?.close();
    _furnitureCubit = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<FurnitureCubit, ResponseState>(
          bloc: _furnitureCubit,
          listener: (context, state) {
            if (state is ResponseStateLoading) {
              _isApiCallInProgress = true;

              if (furnitureDto == null) {
                setState(() {
                  isLoading = true;
                  isProductNotFound = false;
                });
              }
            }

            else if (state is ResponseStateEmpty) {
              _isApiCallInProgress = false;
              setState(() {
                isLoading = false;
              });
            }

            else if (state is ResponseStateNoInternet) {
              _isApiCallInProgress = false;
              setState(() {
                isLoading = false;
              });

              if (furnitureDto == null) {
                Utility().showFlushBar(
                  context: context,
                  message: state.message,
                  isError: true,
                );
              }
            }

            else if (state is ResponseStateError) {
              _isApiCallInProgress = false;
              setState(() {
                isLoading = false;
              });

              if (furnitureDto == null) {
                Utility().showFlushBar(
                  context: context,
                  message: state.errorMessage,
                  isError: true,
                );
              }
            }

            else if (state is ResponseStateSuccess) {
              _isApiCallInProgress = false;

              final FurnitureDto dto = state.data as FurnitureDto;

              setState(() {
                furnitureDto = dto;
                isLoading = false;
              });

            }
          },
        ),

        BlocListener<CartCubit, CartState>(
          listenWhen: (previous, current) =>
          current.lastAddedName != null &&
              previous.lastAddedName != current.lastAddedName,

          listener: (context, state) {
            Utility().showFlushBar(
              context: context,
              message: '"${state.lastAddedName}" added to cart',
              isError: false,
            );
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.inputBorder),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (v) => setState(() => _searchQuery = v),
                          style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                          decoration: const InputDecoration(
                            hintText: 'Search furniture..',
                            hintStyle: TextStyle(color: AppColors.textHint, fontSize: 14),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () {},
                      child: const Text(
                        'Filter',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.black87 : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            cat,
                            style: TextStyle(
                              fontSize: 13,
                              color: isSelected ? AppColors.white : AppColors.textPrimary,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Text(
                  'Showing ${_filteredProducts.length} results in Furniture',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ),

              Expanded(
                child: _filteredProducts.isEmpty
                    ? const Center(
                  child: Text(
                    'No products found',
                    style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                  ),
                )
                    : ListView.separated(
                  itemCount: _filteredProducts.length,
                  separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: AppColors.divider),
                  itemBuilder: (context, index) {
                    final product = _filteredProducts[index];
                    return _ProductListTile(
                      product: product,
                      /*onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BlocProvider.value(
                            value: context.read<CartCubit>(),
                            // ✅ Detail page mein BlocListener NAHI — sirf list page handle karega
                            child: FurnitureDetailPage(product: product),
                          ),
                        ),
                      ),*/
                      onTap: () {
                        Navigator.pushNamed(context, RouteName.furnitureDetailPage,
                          arguments: {
                            "product": product ?? "",
                          },
                        );
                      },
                      onAddToCart: () => context.read<CartCubit>().addToCart(product),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductListTile extends StatelessWidget {
  final FurnitureDto product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  const _ProductListTile({
    required this.product,
    required this.onTap,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final isOutOfStock = product.status == 'out_of_stock';
    final discountPercent = product.discountPercent;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: AppColors.white,
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  width: 90,
                  height: 90,
                  color: AppColors.imageBg,
                  child: Image.network(
                    product.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                    const Icon(Icons.image, color: AppColors.textSecondary),
                  ),
                ),
                if (isOutOfStock)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    color: AppColors.soldOutBg,
                    child: const Text(
                      'Sold out',
                      style: TextStyle(fontSize: 10, color: AppColors.white),
                    ),
                  )
                else if (discountPercent != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    color: AppColors.discountBg,
                    child: Text(
                      '${discountPercent.toStringAsFixed(0)}% off',
                      style: const TextStyle(fontSize: 10, color: AppColors.discountText),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (!isOutOfStock)
                        const Icon(Icons.favorite_border, color: AppColors.favorite, size: 20),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${product.brand} · Furniture',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  _StarRating(rating: product.rating, reviewCount: product.reviewCount),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (product.originalPrice != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          '\$${product.originalPrice!.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                      const Spacer(),
                      _StatusAndCartWidget(
                        product: product,
                        onAddToCart: onAddToCart,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusAndCartWidget extends StatelessWidget {
  final FurnitureDto product;
  final VoidCallback onAddToCart;

  const _StatusAndCartWidget({required this.product, required this.onAddToCart});

  @override
  Widget build(BuildContext context) {
    if (product.status == 'out_of_stock') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.outOfStockBorder),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              'Out of Stock',
              style: TextStyle(fontSize: 11, color: AppColors.outOfStockText),
            ),
          ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () {},
            child: const Text(
              'Notify me',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: product.status == 'low_stock' ? AppColors.lowStockBg : AppColors.inStockBg,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            product.status == 'low_stock' ? 'Low Stock' : 'In Stock',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: product.status == 'low_stock' ? AppColors.lowStock : AppColors.inStock,
            ),
          ),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: onAddToCart,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.cartBtn,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              'Add to cart',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.cartBtnText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StarRating extends StatelessWidget {
  final double rating;
  final int reviewCount;

  const _StarRating({required this.rating, required this.reviewCount});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ...List.generate(5, (i) {
          if (i < rating.floor()) {
            return const Icon(Icons.star, color: AppColors.star, size: 14);
          } else if (i < rating) {
            return const Icon(Icons.star_half, color: AppColors.star, size: 14);
          } else {
            return const Icon(Icons.star_border, color: AppColors.star, size: 14);
          }
        }),
        const SizedBox(width: 4),
        Text(
          '$rating · $reviewCount reviews',
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}