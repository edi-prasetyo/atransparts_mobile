class CategoryParent {
  final int id;
  final String name;
  final String? iconUrl;
  final String slug;

  const CategoryParent({
    required this.id,
    required this.name,
    this.iconUrl,
    required this.slug,
  });

  factory CategoryParent.fromJson(Map<String, dynamic> json) {
    return CategoryParent(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      iconUrl: json['icon_url'] as String?,
      slug: json['slug'] as String,
    );
  }
}

class SparepartCategory {
  final int id;
  final int? parentId;
  final String name;
  final String? iconUrl;
  final String slug;
  final bool isActive;
  final CategoryParent? parent;
  final int childrenCount;
  final int sparepartsCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const SparepartCategory({
    required this.id,
    this.parentId,
    required this.name,
    this.iconUrl,
    required this.slug,
    required this.isActive,
    this.parent,
    required this.childrenCount,
    required this.sparepartsCount,
    this.createdAt,
    this.updatedAt,
  });

  factory SparepartCategory.fromJson(Map<String, dynamic> json) {
    final parentJson = json['parent'];
    return SparepartCategory(
      id: (json['id'] as num).toInt(),
      parentId: (json['parent_id'] as num?)?.toInt(),
      name: json['name'] as String,
      iconUrl: json['icon_url'] as String?,
      slug: json['slug'] as String,
      isActive: json['is_active'] as bool,
      parent: parentJson == null
          ? null
          : CategoryParent.fromJson(
              Map<String, dynamic>.from(parentJson as Map),
            ),
      childrenCount: (json['children_count'] as num).toInt(),
      sparepartsCount: (json['spareparts_count'] as num).toInt(),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
    );
  }

  static DateTime? _parseDate(Object? value) {
    return value == null ? null : DateTime.parse(value as String);
  }
}

class CategoryPageData {
  final List<SparepartCategory> categories;
  final int currentPage;
  final int lastPage;
  final int total;
  final bool hasNextPage;

  const CategoryPageData({
    required this.categories,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.hasNextPage,
  });

  factory CategoryPageData.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as List<dynamic>;
    final meta = Map<String, dynamic>.from(json['meta'] as Map);
    final links = Map<String, dynamic>.from(json['links'] as Map);
    return CategoryPageData(
      categories: data
          .map(
            (item) => SparepartCategory.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      currentPage: (meta['current_page'] as num).toInt(),
      lastPage: (meta['last_page'] as num).toInt(),
      total: (meta['total'] as num).toInt(),

      hasNextPage: links['next'] != null,
    );
  }
}
