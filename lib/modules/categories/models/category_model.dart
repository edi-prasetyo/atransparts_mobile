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

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'icon_url': iconUrl,
      'slug': slug,
    };
  }

  CategoryParent copyWith({
    int? id,
    String? name,
    String? iconUrl,
    String? slug,
  }) {
    return CategoryParent(
      id: id ?? this.id,
      name: name ?? this.name,
      iconUrl: iconUrl ?? this.iconUrl,
      slug: slug ?? this.slug,
    );
  }
}

class Category {
  final int id;
  final int? parentId;
  final String name;
  final String? iconUrl;
  final String slug;
  final bool isActive;
  final CategoryParent? parent;
  final int childrenCount;
  final int productsCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Category({
    required this.id,
    this.parentId,
    required this.name,
    this.iconUrl,
    required this.slug,
    required this.isActive,
    this.parent,
    required this.childrenCount,
    required this.productsCount,
    this.createdAt,
    this.updatedAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    final parentJson = json['parent'];
    return Category(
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
      productsCount: (json['products_count'] as num).toInt(),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'parent_id': parentId,
      'name': name,
      'icon_url': iconUrl,
      'slug': slug,
      'is_active': isActive,
      'parent': parent?.toJson(),
      'children_count': childrenCount,
      'products_count': productsCount,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Category copyWith({
    int? id,
    int? parentId,
    String? name,
    String? iconUrl,
    String? slug,
    bool? isActive,
    CategoryParent? parent,
    int? childrenCount,
    int? productsCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Category(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      name: name ?? this.name,
      iconUrl: iconUrl ?? this.iconUrl,
      slug: slug ?? this.slug,
      isActive: isActive ?? this.isActive,
      parent: parent ?? this.parent,
      childrenCount: childrenCount ?? this.childrenCount,
      productsCount: productsCount ?? this.productsCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static DateTime? _parseDate(Object? value) {
    return value == null ? null : DateTime.parse(value as String);
  }

  static List<Category> fromList(List<dynamic> list) {
    return list
        .map(
          (item) => Category.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }
}

class CategoryLink {
  final String? url;
  final String label;
  final int? page;
  final bool active;

  const CategoryLink({
    this.url,
    required this.label,
    this.page,
    required this.active,
  });

  factory CategoryLink.fromJson(Map<String, dynamic> json) {
    return CategoryLink(
      url: json['url'] as String?,
      label: json['label'] as String,
      page: (json['page'] as num?)?.toInt(),
      active: json['active'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'url': url,
      'label': label,
      'page': page,
      'active': active,
    };
  }
}

class CategoryLinks {
  final String? first;
  final String? last;
  final String? prev;
  final String? next;

  const CategoryLinks({
    this.first,
    this.last,
    this.prev,
    this.next,
  });

  factory CategoryLinks.fromJson(Map<String, dynamic> json) {
    return CategoryLinks(
      first: json['first'] as String?,
      last: json['last'] as String?,
      prev: json['prev'] as String?,
      next: json['next'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'first': first,
      'last': last,
      'prev': prev,
      'next': next,
    };
  }
}

class CategoryMeta {
  final int currentPage;
  final int from;
  final int lastPage;
  final List<CategoryLink> links;
  final String path;
  final int perPage;
  final int to;
  final int total;

  const CategoryMeta({
    required this.currentPage,
    required this.from,
    required this.lastPage,
    required this.links,
    required this.path,
    required this.perPage,
    required this.to,
    required this.total,
  });

  factory CategoryMeta.fromJson(Map<String, dynamic> json) {
    final linksJson = json['links'];
    return CategoryMeta(
      currentPage: (json['current_page'] as num?)?.toInt() ?? 0,
      from: (json['from'] as num?)?.toInt() ?? 0,
      lastPage: (json['last_page'] as num?)?.toInt() ?? 0,
      links: linksJson == null
          ? const <CategoryLink>[]
          : (linksJson as List<dynamic>)
              .map(
                (item) => CategoryLink.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
              )
              .toList(),
      path: json['path'] as String? ?? '',
      perPage: (json['per_page'] as num?)?.toInt() ?? 0,
      to: (json['to'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'current_page': currentPage,
      'from': from,
      'last_page': lastPage,
      'links': links.map((item) => item.toJson()).toList(),
      'path': path,
      'per_page': perPage,
      'to': to,
      'total': total,
    };
  }
}

class CategoryPageResponse {
  final List<Category> data;
  final CategoryLinks links;
  final CategoryMeta meta;

  const CategoryPageResponse({
    required this.data,
    required this.links,
    required this.meta,
  });

  factory CategoryPageResponse.fromJson(Map<String, dynamic> json) {
    return CategoryPageResponse(
      data: Category.fromList(json['data'] as List<dynamic>),
      links: CategoryLinks.fromJson(
        Map<String, dynamic>.from(json['links'] as Map),
      ),
      meta: CategoryMeta.fromJson(
        Map<String, dynamic>.from(json['meta'] as Map),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'data': data.map((item) => item.toJson()).toList(),
      'links': links.toJson(),
      'meta': meta.toJson(),
    };
  }

  bool get hasNextPage => links.next != null;

  int get currentPage => meta.currentPage;
  int get lastPage => meta.lastPage;
  int get total => meta.total;
}
