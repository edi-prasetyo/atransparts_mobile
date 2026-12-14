import '../../../core/models/user_role.dart';

class ProductAttribute {
  final String? partNumber;
  final String? qualityType;

  const ProductAttribute({
    this.partNumber,
    this.qualityType,
  });

  factory ProductAttribute.fromJson(Map<String, dynamic> json) {
    return ProductAttribute(
      partNumber: json['part_number']?.toString(),
      qualityType: json['quality_type']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'part_number': partNumber,
      'quality_type': qualityType,
    };
  }
}

class ProductImage {
  final int id;
  final int productId;
  final String imageUrl;
  final String thumbUrl;
  final String? altText;
  final int sortOrder;
  final bool isPrimary;

  const ProductImage({
    required this.id,
    required this.productId,
    required this.imageUrl,
    required this.thumbUrl,
    this.altText,
    required this.sortOrder,
    required this.isPrimary,
  });

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    return ProductImage(
      id: _toInt(json['id']) ?? 0,
      productId: _toInt(json['product_id']) ?? 0,
      imageUrl: json['image_url']?.toString() ?? '',
      thumbUrl: json['thumb_url']?.toString() ?? '',
      altText: json['alt_text']?.toString(),
      sortOrder: _toInt(json['sort_order']) ?? 0,
      isPrimary: json['is_primary'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'product_id': productId,
      'image_url': imageUrl,
      'thumb_url': thumbUrl,
      'alt_text': altText,
      'sort_order': sortOrder,
      'is_primary': isPrimary,
    };
  }

  static int? _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}

class ProductPrice {
  final int id;
  final int productId;
  final String priceTier;
  final int price;
  final int minQty;
  final DateTime? startsAt;
  final DateTime? endsAt;

  const ProductPrice({
    required this.id,
    required this.productId,
    required this.priceTier,
    required this.price,
    required this.minQty,
    this.startsAt,
    this.endsAt,
  });

  bool isActive(DateTime now) {
    final start = startsAt;
    final end = endsAt;
    return (start == null || !now.isBefore(start)) &&
        (end == null || !now.isAfter(end));
  }

  factory ProductPrice.fromJson(Map<String, dynamic> json) {
    return ProductPrice(
      id: _toInt(json['id']) ?? 0,
      productId: _toInt(json['product_id']) ?? 0,
      priceTier: json['price_tier']?.toString() ?? '',
      price: _toInt(json['price']) ?? 0,
      minQty: _toInt(json['min_qty']) ?? 1,
      startsAt: _toDateTime(json['starts_at']),
      endsAt: _toDateTime(json['ends_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'product_id': productId,
      'price_tier': priceTier,
      'price': price,
      'min_qty': minQty,
      'starts_at': startsAt?.toIso8601String(),
      'ends_at': endsAt?.toIso8601String(),
    };
  }

  static int? _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static DateTime? _toDateTime(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return DateTime.tryParse(value)?.toUtc();
  }
}

class ProductCategory {
  final int id;
  final String name;
  final String slug;

  const ProductCategory({
    required this.id,
    required this.name,
    required this.slug,
  });

  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    return ProductCategory(
      id: _toInt(json['id']) ?? 0,
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'slug': slug,
    };
  }

  static int? _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}

class ProductBrand {
  final int id;
  final String name;
  final String slug;

  const ProductBrand({
    required this.id,
    required this.name,
    required this.slug,
  });

  factory ProductBrand.fromJson(Map<String, dynamic> json) {
    return ProductBrand(
      id: _toInt(json['id']) ?? 0,
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'slug': slug,
    };
  }

  static int? _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}

class ProductMerchant {
  final int id;
  final String shopName;
  final String slug;

  const ProductMerchant({
    required this.id,
    required this.shopName,
    required this.slug,
  });

  factory ProductMerchant.fromJson(Map<String, dynamic> json) {
    return ProductMerchant(
      id: _toInt(json['id']) ?? 0,
      shopName: json['shop_name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'shop_name': shopName,
      'slug': slug,
    };
  }

  static int? _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}

class ProductModel {
  final int id;
  final int merchantId;
  final int productCategoryId;
  final int brandId;
  final String sku;
  final String name;
  final String slug;
  final String? description;
  final ProductAttribute? attributes;
  final int weightGram;
  final int pointPerItem;
  final double rating;
  final int sold;
  final bool isActive;
  final int lengthMm;
  final int widthMm;
  final int heightMm;
  final int stockOnHand;
  final int minStockAlert;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  final ProductCategory? category;
  final ProductBrand? brand;
  final ProductMerchant? merchant;
  final List<ProductImage> images;
  final List<ProductPrice> prices;
  final List<dynamic> variants;

  const ProductModel({
    required this.id,
    required this.merchantId,
    required this.productCategoryId,
    required this.brandId,
    required this.sku,
    required this.name,
    required this.slug,
    this.description,
    this.attributes,
    required this.weightGram,
    required this.pointPerItem,
    this.rating = 0,
    this.sold = 0,
    required this.isActive,
    required this.lengthMm,
    required this.widthMm,
    required this.heightMm,
    required this.stockOnHand,
    required this.minStockAlert,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.category,
    this.brand,
    this.merchant,
    required this.images,
    required this.prices,
    required this.variants,
  });

  /// Gambar utama (primary) atau gambar pertama yang tersedia.
  String get imageUrl {
    ProductImage? primary;
    for (final img in images) {
      if (img.isPrimary) {
        primary = img;
        break;
      }
    }
    if (primary != null && primary.imageUrl.isNotEmpty) {
      return primary.imageUrl;
    }
    if (images.isNotEmpty && images.first.imageUrl.isNotEmpty) {
      return images.first.imageUrl;
    }
    return '';
  }

  /// Nama brand untuk tampilan di UI.
  String get brandName => brand?.name ?? '';

  /// Nama kategori untuk tampilan di UI.
  String get categoryName => category?.name ?? '';

  /// Nama merchant/toko untuk tampilan di UI.
  String get merchantName => merchant?.shopName ?? '';

  /// Harga general (non-diskon) untuk referensi.
  int get generalPrice {
    for (final p in prices) {
      if (p.priceTier == 'general') return p.price;
    }
    return 0;
  }

  /// Harga default untuk tampilan (discount aktif jika ada, alih-alih general).
  int get price {
    final discount = activeDiscountPrice;
    if (discount != null && discount > 0) return discount;
    return generalPrice;
  }

  /// Harga discount yang aktif saat ini, jika ada.
  int? get activeDiscountPrice {
    final now = DateTime.now().toUtc();
    for (final p in prices) {
      if (p.priceTier == 'discount' && p.isActive(now)) return p.price;
    }
    return null;
  }

  /// Harga distributor yang aktif saat ini, jika ada.
  int? get activeDistributorPrice {
    final now = DateTime.now().toUtc();
    for (final p in prices) {
      if (p.priceTier == 'distributor' && p.isActive(now)) return p.price;
    }
    return null;
  }

  /// Harga yang berlaku untuk peran pengguna.
  /// - distributor: tier distributor (aktif) bila tersedia.
  /// - customer/unknown: harga default (general/aktif-discount).
  int priceForRole(UserRole role) {
    if (role.isDistributor) {
      final distributorPrice = activeDistributorPrice;
      if (distributorPrice != null && distributorPrice > 0) {
        return distributorPrice;
      }
    }
    final discount = activeDiscountPrice;
    if (discount != null && discount > 0) {
      return discount;
    }
    return generalPrice;
  }

  /// Harga lama untuk ditampilkan sebagai dicoret (general saat ada discount aktif).
  int? get oldPrice {
    final discount = activeDiscountPrice;
    if (discount != null && discount > 0 && discount < generalPrice) {
      return generalPrice;
    }
    return null;
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final id = _toInt(json['id']);
    if (id == null) {
      throw const FormatException('Product response is missing a valid id.');
    }

    final name = json['name']?.toString();
    if (name == null || name.trim().isEmpty) {
      throw FormatException('Product $id is missing a name.');
    }

    final categoryJson = _asJsonMap(json['category']);
    final brandJson = _asJsonMap(json['brand']);
    final merchantJson = _asJsonMap(json['merchant']);
    final attributesJson = _asJsonMap(json['attributes']);

    final images = _asJsonList(json['images'], 'images')
        .map((item) {
          if (item is! Map) return null;
          return ProductImage.fromJson(
            Map<String, dynamic>.from(item),
          );
        })
        .whereType<ProductImage>()
        .toList();

    final prices = _asJsonList(json['prices'], 'prices')
        .map((item) {
          if (item is! Map) return null;
          return ProductPrice.fromJson(
            Map<String, dynamic>.from(item),
          );
        })
        .whereType<ProductPrice>()
        .toList();

    return ProductModel(
      id: id,
      merchantId: _toInt(json['merchant_id']) ?? 0,
      productCategoryId: _toInt(json['product_category_id']) ?? 0,
      brandId: _toInt(json['brand_id']) ?? 0,
      sku: json['sku']?.toString() ?? '',
      name: name,
      slug: json['slug']?.toString() ?? '',
      description: json['description']?.toString(),
      attributes: attributesJson != null
          ? ProductAttribute.fromJson(attributesJson)
          : null,
      weightGram: _toInt(json['weight_gram']) ?? 0,
      pointPerItem: _toInt(json['point_per_item']) ?? 0,
      isActive: json['is_active'] == true,
      lengthMm: _toInt(json['length_mm']) ?? 0,
      widthMm: _toInt(json['width_mm']) ?? 0,
      heightMm: _toInt(json['height_mm']) ?? 0,
      stockOnHand: _toInt(json['stock_on_hand']) ?? 0,
      minStockAlert: _toInt(json['min_stock_alert']) ?? 0,
      rating: _toDouble(json['rating']) ?? 0,
      sold: _toInt(json['sold']) ?? 0,
      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),
      deletedAt: _toDateTime(json['deleted_at']),
      category: categoryJson != null
          ? ProductCategory.fromJson(categoryJson)
          : null,
      brand: brandJson != null ? ProductBrand.fromJson(brandJson) : null,
      merchant: merchantJson != null
          ? ProductMerchant.fromJson(merchantJson)
          : null,
      images: images,
      prices: prices,
      variants: json['variants'] is List ? json['variants'] as List : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'merchant_id': merchantId,
      'product_category_id': productCategoryId,
      'brand_id': brandId,
      'sku': sku,
      'name': name,
      'slug': slug,
      'description': description,
      'weight_gram': weightGram,
      'point_per_item': pointPerItem,
      'rating': rating,
      'sold': sold,
      'is_active': isActive,
      'length_mm': lengthMm,
      'width_mm': widthMm,
      'height_mm': heightMm,
      'stock_on_hand': stockOnHand,
      'min_stock_alert': minStockAlert,
      'category': category?.toJson(),
      'brand': brand?.toJson(),
      'merchant': merchant?.toJson(),
      'images': images.map((img) => img.toJson()).toList(),
      'prices': prices.map((p) => p.toJson()).toList(),
      'variants': variants,
    };
  }

  static Map<String, dynamic>? _asJsonMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  static List<dynamic> _asJsonList(Object? value, String field) {
    if (value == null) return const [];
    if (value is List) return value;
    throw FormatException('Product field "$field" must be a list.');
  }

  static int? _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double? _toDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static DateTime? _toDateTime(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return DateTime.tryParse(value)?.toUtc();
  }

  /// Daftar spesifikasi untuk ditampilkan di UI.
  List<String> get specifications {
    final specs = <String>[];
    if (sku.isNotEmpty) specs.add('SKU: $sku');
    final partNumber = attributes?.partNumber;
    if (partNumber != null && partNumber.isNotEmpty) {
      specs.add('Nomor part: $partNumber');
    }
    final qualityType = attributes?.qualityType;
    if (qualityType != null && qualityType.isNotEmpty) {
      specs.add('Kualitas: $qualityType');
    }
    if (weightGram > 0) {
      specs.add('Berat: $weightGram gram');
    }
    return specs;
  }

  ProductModel copyWith({
    int? id,
    int? merchantId,
    int? productCategoryId,
    int? brandId,
    String? sku,
    String? name,
    String? slug,
    String? description,
    ProductAttribute? attributes,
    int? weightGram,
    int? pointPerItem,
    double? rating,
    int? sold,
    bool? isActive,
    int? lengthMm,
    int? widthMm,
    int? heightMm,
    int? stockOnHand,
    int? minStockAlert,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    ProductCategory? category,
    ProductBrand? brand,
    ProductMerchant? merchant,
    List<ProductImage>? images,
    List<ProductPrice>? prices,
    List<dynamic>? variants,
  }) {
    return ProductModel(
      id: id ?? this.id,
      merchantId: merchantId ?? this.merchantId,
      productCategoryId: productCategoryId ?? this.productCategoryId,
      brandId: brandId ?? this.brandId,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      attributes: attributes ?? this.attributes,
      weightGram: weightGram ?? this.weightGram,
      pointPerItem: pointPerItem ?? this.pointPerItem,
      rating: rating ?? this.rating,
      sold: sold ?? this.sold,
      isActive: isActive ?? this.isActive,
      lengthMm: lengthMm ?? this.lengthMm,
      widthMm: widthMm ?? this.widthMm,
      heightMm: heightMm ?? this.heightMm,
      stockOnHand: stockOnHand ?? this.stockOnHand,
      minStockAlert: minStockAlert ?? this.minStockAlert,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      merchant: merchant ?? this.merchant,
      images: images ?? this.images,
      prices: prices ?? this.prices,
      variants: variants ?? this.variants,
    );
  }
}
