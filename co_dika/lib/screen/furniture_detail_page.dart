import 'package:co_dika/bloc/cubit/cart_cubit.dart';
import 'package:co_dika/dto/furniture_dto.dart';
import 'package:co_dika/utils/app_colors.dart';
import 'package:co_dika/utils/image_carousel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


class FurnitureDetailPage extends StatefulWidget {
  // final FurnitureDto product;
  final Map<String, dynamic>? params;
  // const FurnitureDetailPage({super.key, required this.product});
  const FurnitureDetailPage({super.key, this.params});

  @override
  State<FurnitureDetailPage> createState() => _FurnitureDetailPageState();
}

class _FurnitureDetailPageState extends State<FurnitureDetailPage> {
  int _selectedImageIndex = 0;

  late final FurnitureDto product;

  @override
  void initState() {
    super.initState();
    if (widget.params?["product"] != null) {
      product = widget.params?["product"];
      print("Initial notification state: $product");
    }
    // _productCubit = ProductCubit(ProductRepository());
    // getProductDetails();
  }

  @override
  Widget build(BuildContext context) {
    // final p = widget.product;
    final discount = product.discountPercent;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ImageCarousel(
                    images: product.galleryImages,
                    fallbackUrl: product.imageUrl,
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(
                      children: product.galleryImages.asMap().entries.map((entry) {
                        final isSelected = entry.key == _selectedImageIndex;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedImageIndex = entry.key),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            margin: const EdgeInsets.only(right: 8),
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.selectedThumb
                                    : AppColors.unselectedThumb,
                                width: isSelected ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: Image.network(
                                entry.value,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                const Icon(Icons.image, size: 20, color: AppColors.textSecondary),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                product.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: product.status == 'low_stock'
                                    ? AppColors.lowStockBg
                                    : AppColors.inStockBg,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                product.status == 'in_stock'
                                    ? 'In Stock'
                                    : product.status == 'low_stock'
                                    ? 'Low Stock'
                                    : 'Out of Stock',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: product.status == 'low_stock'
                                      ? AppColors.lowStock
                                      : AppColors.inStock,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'by ${product.brand} · SKU: ${product.sku}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          children: product.tags.map((tag) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.tagBg,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                tag,
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.tagText),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Text(
                              '\$${product.price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (product.originalPrice != null) ...[
                              const SizedBox(width: 10),
                              Text(
                                '\$${product.originalPrice!.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (discount != null)
                                Text(
                                  '${discount.toStringAsFixed(2)}% off',
                                  style: const TextStyle(
                                      fontSize: 12, color: AppColors.textSecondary),
                                ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                ...List.generate(5, (i) {
                                  if (i < product.rating.floor()) {
                                    return const Icon(Icons.star,
                                        color: AppColors.star, size: 16);
                                  } else if (i < product.rating) {
                                    return const Icon(Icons.star_half,
                                        color: AppColors.star, size: 16);
                                  } else {
                                    return const Icon(Icons.star_border,
                                        color: AppColors.star, size: 16);
                                  }
                                }),
                                const SizedBox(width: 6),
                                Text(
                                  '${product.rating} · ${product.reviewCount} reviews',
                                  style: const TextStyle(
                                      fontSize: 12, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                            Text(
                              '${product.unitsLeft} units left',
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(color: AppColors.divider),

                        const Text(
                          'Product specs',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Dimensions (WxHxD)',
                                    style: TextStyle(
                                        fontSize: 11, color: AppColors.textSecondary),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    product.dimensions,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Weight',
                                    style: TextStyle(
                                        fontSize: 11, color: AppColors.textSecondary),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    product.weight,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(color: AppColors.divider),

                        const Text(
                          'Delivery & policy',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 10),
                        _PolicyRow(
                          icon: Icons.local_shipping_outlined,
                          color: AppColors.policyShipping,
                          text: 'Ships in 1 month',
                          show: product.shipsInMonth,
                        ),
                        _PolicyRow(
                          icon: Icons.check_circle_outline,
                          color: AppColors.policyWarranty,
                          text: '1 year warranty',
                          show: product.hasWarranty,
                        ),
                        _PolicyRow(
                          icon: Icons.cancel_outlined,
                          color: AppColors.policyNoReturn,
                          text: 'No return policy',
                          show: !product.hasReturnPolicy,
                          isNegative: true,
                        ),
                        const SizedBox(height: 16),
                        const Divider(color: AppColors.divider),

                        const Text(
                          'Customer reviews',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 10),
                        ...product.reviews.map((review) => _ReviewTile(review: review)),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.white,
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withValues(alpha: 0.08),
                  offset: const Offset(0, -2),
                  blurRadius: 8,
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: product.status != 'out_of_stock'
                    ? () => context.read<CartCubit>().addToCart(product)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.cartBtn,
                  disabledBackgroundColor: AppColors.textSecondary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  product.status != 'out_of_stock'
                      ? 'Add to cart · \$${product.price.toStringAsFixed(2)}'
                      : 'Out of Stock',
                  style: const TextStyle(
                    color: AppColors.cartBtnText,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PolicyRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  final bool show;
  final bool isNegative;

  const _PolicyRow({
    required this.icon,
    required this.color,
    required this.text,
    required this.show,
    this.isNegative = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!show && !isNegative) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final ReviewDto review;

  const _ReviewTile({required this.review});

  @override
  Widget build(BuildContext context) {
    final colorIndex = review.name.length % AppColors.avatarColors.length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.avatarColors[colorIndex],
            child: Text(
              review.initials,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                review.name,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Row(
                children: List.generate(5, (i) {
                  return Icon(
                    i < review.rating ? Icons.star : Icons.star_border,
                    color: AppColors.star,
                    size: 14,
                  );
                }),
              ),
              Text(
                review.comment,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}