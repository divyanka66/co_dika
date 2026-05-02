class FurnitureDto {
  final String id;
  final String name;
  final String brand;
  final String category;
  final double price;
  final double? originalPrice;
  final double rating;
  final int reviewCount;
  final String status;
  final String imageUrl;
  final String sku;
  final List<String> tags;
  final String dimensions;
  final String weight;
  final bool shipsInMonth;
  final bool hasWarranty;
  final bool hasReturnPolicy;
  final int unitsLeft;
  final List<ReviewDto> reviews;
  final List<String> galleryImages;

  FurnitureDto({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    this.originalPrice,
    required this.rating,
    required this.reviewCount,
    required this.status,
    required this.imageUrl,
    required this.sku,
    required this.tags,
    required this.dimensions,
    required this.weight,
    required this.shipsInMonth,
    required this.hasWarranty,
    required this.hasReturnPolicy,
    required this.unitsLeft,
    required this.reviews,
    required this.galleryImages,
  });

  double? get discountPercent {
    if (originalPrice != null && originalPrice! > price) {
      return ((originalPrice! - price) / originalPrice! * 100);
    }
    return null;
  }

  factory FurnitureDto.fromJson(Map<String, dynamic> json) {
    return FurnitureDto(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      brand: json['brand'] ?? '',
      category: json['category'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      originalPrice: (json['original_price'] as num?)?.toDouble(),
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: json['review_count'] ?? 0,
      status: json['status'] ?? 'in_stock',
      imageUrl: json['image_url'] ?? '',
      sku: json['sku'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      dimensions: json['dimensions'] ?? '',
      weight: json['weight'] ?? '',
      shipsInMonth: json['ships_in_month'] ?? true,
      hasWarranty: json['has_warranty'] ?? true,
      hasReturnPolicy: json['has_return_policy'] ?? false,
      unitsLeft: json['units_left'] ?? 0,
      reviews: (json['reviews'] as List<dynamic>?)
          ?.map((r) => ReviewDto.fromJson(r))
          .toList() ??
          [],
      galleryImages: List<String>.from(json['gallery_images'] ?? []),
    );
  }
}

class ReviewDto {
  final String initials;
  final String name;
  final double rating;
  final String comment;

  ReviewDto({
    required this.initials,
    required this.name,
    required this.rating,
    required this.comment,
  });

  factory ReviewDto.fromJson(Map<String, dynamic> json) {
    return ReviewDto(
      initials: json['initials'] ?? '',
      name: json['name'] ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      comment: json['comment'] ?? '',
    );
  }
}