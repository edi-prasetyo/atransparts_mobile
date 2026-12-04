class ProductModel {
  final int id;
  final String name;
  final String brand;
  final String category;
  final int price;
  final int? oldPrice;
  final double rating;
  final int sold;
  final String imageUrl;
  final String? description;
  final List<String>? specifications;
  final String? route;

  ProductModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    this.oldPrice,
    required this.rating,
    required this.sold,
    required this.imageUrl,
    this.description,
    this.specifications,
    this.route,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final id = _toInt(json['id']);
    if (id == null) {
      throw const FormatException('Sparepart response is missing a valid id.');
    }

    final name = json['name']?.toString();
    if (name == null || name.trim().isEmpty) {
      throw FormatException('Sparepart $id is missing a name.');
    }

    final categoryJson = _asJsonMap(json['category']);
    final merchantJson = _asJsonMap(json['merchant']);
    final priceRows = _asJsonList(
      json['prices'],
      'prices',
    ).map((row) => _asJsonMap(row)).whereType<Map<String, dynamic>>().toList();
    final generalPrice = _priceForTier(priceRows, 'general');
    final discountPrice = _activePriceForTier(priceRows, 'discount');

    int? price;
    int? oldPrice;
    if (generalPrice != null) {
      price = generalPrice;
      if (discountPrice != null && discountPrice < generalPrice) {
        price = discountPrice;
        oldPrice = generalPrice;
      }
    } else {
      price =
          discountPrice ??
          _priceForTier(
            priceRows.where((row) => row['price_tier'] != 'distributor'),
            null,
          );
    }

    if (price == null) {
      throw FormatException('Sparepart $id is missing a public price.');
    }

    return ProductModel(
      id: id,
      name: name,
      brand:
          json['brand_name']?.toString() ??
          merchantJson?['shop_name']?.toString() ??
          '',
      category: categoryJson?['name']?.toString() ?? '',
      price: price,
      oldPrice: oldPrice,
      rating: _toDouble(json['rating']) ?? 0,
      sold: _toInt(json['sold']) ?? 0,
      imageUrl: _firstImageUrl(json['images']),
      description: json['description']?.toString(),
      specifications: _buildSpecifications(json),
      route: json['slug']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'category': category,
      'price': price,
      'old_price': oldPrice,
      'rating': rating,
      'sold': sold,
      'image_url': imageUrl,
      'description': description,
      'specifications': specifications,
      'route': route,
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
    throw FormatException('Sparepart field "$field" must be a list.');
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

  static int? _priceForTier(
    Iterable<Map<String, dynamic>> prices,
    String? tier,
  ) {
    for (final row in prices) {
      if (tier != null && row['price_tier'] != tier) continue;
      final price = _toInt(row['price']);
      if (price != null && price >= 0) return price;
    }
    return null;
  }

  static int? _activePriceForTier(
    Iterable<Map<String, dynamic>> prices,
    String tier,
  ) {
    final now = DateTime.now().toUtc();
    for (final row in prices) {
      if (row['price_tier'] != tier || !_isActive(row, now)) continue;
      final price = _toInt(row['price']);
      if (price != null && price >= 0) return price;
    }
    return null;
  }

  static bool _isActive(Map<String, dynamic> price, DateTime now) {
    final startsAt = _toDateTime(price['starts_at']);
    final endsAt = _toDateTime(price['ends_at']);
    return (startsAt == null || !now.isBefore(startsAt)) &&
        (endsAt == null || !now.isAfter(endsAt));
  }

  static DateTime? _toDateTime(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return DateTime.tryParse(value)?.toUtc();
  }

  static String _firstImageUrl(Object? value) {
    if (value is! List) return '';
    for (final image in value) {
      if (image is String && image.isNotEmpty) return image;
      final imageJson = _asJsonMap(image);
      if (imageJson == null) continue;
      for (final key in ['url', 'image_url', 'image_path', 'path']) {
        final url = imageJson[key]?.toString();
        if (url != null && url.isNotEmpty) return url;
      }
    }
    return '';
  }

  static List<String> _buildSpecifications(Map<String, dynamic> json) {
    final specifications = <String>[];
    _addSpecification(specifications, 'SKU', json['sku']);
    _addSpecification(specifications, 'Nomor part', json['part_number']);
    _addSpecification(specifications, 'Kualitas', json['quality_type']);

    final weight = _toInt(json['weight_gram']);
    if (weight != null && weight > 0) {
      specifications.add('Berat: $weight gram');
    }

    return specifications;
  }

  static void _addSpecification(
    List<String> specifications,
    String label,
    Object? value,
  ) {
    final text = value?.toString();
    if (text != null && text.isNotEmpty) {
      specifications.add('$label: $text');
    }
  }
}
